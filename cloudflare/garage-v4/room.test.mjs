// Run with node --test room.test.mjs. Only the runtime base class is substituted.
import {readFileSync} from "node:fs";
import test from "node:test";
import assert from "node:assert/strict";
const src=readFileSync(new URL("./room.mjs",import.meta.url),"utf8")
  .replace('import { DurableObject } from "cloudflare:workers";',"class DurableObject {}");
const {Garage,clean,default:worker}=await import("data:text/javascript;base64,"+Buffer.from(src).toString("base64"));
const frame=[0,1,3,0,0,0],h=[0,2,3,0,1,0];
const van=()=>({a:1,z:1,v:{i:11,f:frame,t:[0,0,0]}});
const drone=m=>({a:0,z:1,d:{i:12,k:4,m,f:frame,fly:frame}});
const msg=(uid,state,seq=1)=>({uid,sid:uid.repeat(32),seq,state});
const ws=()=>({serializeAttachment(a){this.a=structuredClone(a)},deserializeAttachment(){return this.a},send(s){this.sent=JSON.parse(s)},close(){}});
test("rooms, late join, HTTP fallback, leave, size limits",async()=>{
  const rooms=new Map();
  const env={ROOMS:{getByName(k){
    if(!rooms.has(k))rooms.set(k,new Garage({getWebSockets:()=>[]}));
    return {fetch:(u,init)=>rooms.get(k).fetch(new Request(u,init))};
  }}};
  const send=(m,n=1)=>worker.fetch(new Request("https://example/v4/state",{method:"POST",
    headers:{"content-type":"application/json"},body:JSON.stringify({room:n+":"+"f".repeat(32),...m})}),env);
  assert.equal((await send(msg("1",van()))).status,200);
  assert.equal((await (await send(msg("2",drone(1)))).json()).peers.length,2);
  assert.equal((await (await send(msg("2",drone(1)),2)).json()).peers.length,1);
  assert.equal((await send({...msg("1",van()),sid:"d".repeat(32)})).status,409);
  assert.equal((await (await send({...msg("1",null,3),leave:true})).json()).peers.length,1);
  assert.equal((await send({...msg("2",drone(1)),more:"!".repeat(16385)})).status,400);
  assert.equal((await send({...msg("1",van()),room:""})).status,400);
});
test("reject malformed transforms and drop arbitrary fields",()=>{
  assert.equal(clean({...van(),v:{...van().v,f:[1,NaN]}}),null);
  assert.equal(clean({...drone(1),e:{i:1,k:1,h:frame}}),null);
  assert.equal(clean({...van(),c:true}),null);
  assert.equal(clean({...van(),url:"unused"}).url,undefined);
});
test("WS deltas, hibernation, duplicate and delayed packets, persistent wreck, replacement",()=>{
  const a=ws(),b=ws(),host={getWebSockets:()=>[a,b]};
  let g=new Garage(host);
  const event={k:1,i:2,h,to:"1",slot:"v",id:11};
  g.update(msg("1",van()),a,1000);g.update(msg("2",drone(1)),b,1010);
  assert.equal(b.sent.peers.length,2);
  assert.equal(a.sent.full,false);
  g=new Garage(host);
  g.update(msg("2",{...drone(2),e:event},2),b,1110);
  assert.equal(a.sent.peers.length,2);
  assert.deepEqual(a.a.state.v.h,h);
  assert.equal(a.a.state.a,0);
  g.update(msg("1",van(),2),a,1160);
  assert.deepEqual(a.a.state.v.h,h);
  const next=van();next.v.i++;
  g.update(msg("1",next,3),a,1260);
  assert.equal(a.a.state.v.h,undefined);
  assert.equal(g.update(msg("1",van(),2),a,1360),202);
  g.update(msg("2",{...drone(2),e:event},3),b,1420);
  assert.equal(a.a.state.v.h,undefined);
  assert.equal(g.snapshot(5000).peers[1].state.e,undefined);
  g.webSocketClose(b);assert.equal(a.sent.gone,"2");
  g.sweep(30000);assert.equal(g.peers.size,0);
});
test("distant, stale or wrong generation hit cannot damage a vehicle",()=>{
  for(const [x,id,now] of [[500,11,1200],[0,11,4000],[0,99,1200]]){
    const g=new Garage({getWebSockets:()=>[]});
    const d=drone(1);d.d.fly=[x,...frame.slice(1)];
    g.update(msg("1",van()),null,1000);g.update(msg("2",d),null,1000);
    g.update(msg("2",{...drone(2),e:{k:1,i:2,h,to:"1",slot:"v",id}},2),null,now);
    assert.equal(g.peers.get("1").state.v.h,undefined);
  }
});
test("server relay batches valid participants, isolating malformed state",async()=>{
  const garage=new Garage({getWebSockets:()=>[]});
  const env={ROOMS:{getByName:()=>({fetch:(u,init)=>garage.fetch(new Request(u,init))})}};
  const request=rows=>worker.fetch(new Request("https://example/v4/batch",{method:"POST",
    headers:{"content-type":"application/json"},body:JSON.stringify({room:"3:"+"b".repeat(36),rows})}),env);
  const rows=[msg("1",van()),msg("2",drone(1)),msg("3",{})];
  const res=await (await request(rows)).json();
  assert.equal(res.peers.length,2);
  assert.equal(res.peers[0].sid,undefined);
  assert.equal((await request(Array(33).fill(rows[0]))).status,400);
  const leave=await (await request([{...rows[0],seq:10,leave:true}])).json();
  assert.deepEqual(leave.peers.map(x=>x.uid),["2"]);
});
test("second impact persists across old snapshots; a third hit does not replace it",()=>{
  const g=new Garage({getWebSockets:()=>[]});
  g.update(msg("1",van()),null,1000);
  for(let i=1;i<=3;i++){
    const d=drone(1);d.d.i=i;
    const spent=drone(2);spent.d.i=i;
    g.update(msg("2",d,2*i),null,1000+500*i);
    const e={k:1,i,h:[i,2,3,0,1,0],to:"1",slot:"v",id:11};
    g.update(msg("2",{...spent,e},2*i+1),null,1200+500*i);
    g.update(msg("1",van(),i+1),null,1300+500*i);
  }
  const v=g.peers.get("1").state.v;
  assert.equal(v.h[0],1);assert.equal(v.h2[0],2);
});
test("bounded loadouts, panels, shot history and sleep recovery",()=>{
  const a=ws(),host={getWebSockets:()=>[a]};
  let g=new Garage(host);
  const shot={n:1,k:1,a:[1,3,4],z:[1,3,22],s:"d",u:"2",j:13};
  const kit={life:32,w:1,seq:1,bike:frame,gun:frame,aim:[0,0,-1],
    house:{i:15,f:frame,cut:"1010"},net:{i:18,f:frame,cut:"01"},shots:[shot]};
  g.update(msg("1",{a:0,z:1,kit}),a,1000);
  assert.equal(a.sent.peers[0].state.kit.shots[0].s,"d");
  g=new Garage(host);
  const restored=g.snapshot(2000).peers[0].state.kit;
  assert.equal(restored.house.cut,"1010");assert.equal(restored.shots,undefined);
  for(const bad of [{shots:Array(7).fill(shot)},{house:{...kit.house,cut:"x"}},{aim:[0,0,0]},
    {shots:[{...shot,z:[0,0,2400]}]},{shots:[{...shot,s:"code"}]},{w:8}]){
    assert.equal(clean({a:0,z:1,kit:{...kit,...bad}}),null);
  }
});
const items=()=>["house","net","bike","gun","auto"].flatMap((k,j)=>
  Array.from({length:10},(_,i)=>({k,i:1+j*10+i,f:frame,
    ...(k==="house"?{o:true,c:"8eff".repeat(38)}:k==="bike"?{t:-.45}:k==="auto"?{d:[0,0,-1]}:{})})));
const loaded=()=>({a:0,z:1,kit:{w:1,life:8,seq:2,riding:21,items:items(),shots:[
  {k:4,s:"net",light:true,n:1,u:"2",j:17,a:[0,3,4],z:[0,3,5]},
  {k:5,s:"door",n:2,u:"2",j:3,a:[0,3,4],z:[0,3,4]}]}});
test("50 objects per participant, compact masks, mount validation and action types",()=>{
  const {kit}=loaded();
  const valid=clean(loaded()).kit;
  assert.equal(valid.items.length,50);
  assert.equal(valid.items[0].o,true);
  assert.equal(valid.shots[0].light,true);
  assert.equal(valid.shots[1].s,"door");
  assert.equal(valid.items[20].t,-.45);
  assert.deepEqual(valid.items[40].d,[0,0,-1]);
  const extras=kit.items.slice(0,10);
  for(const bad of [{items:[...extras,{i:56,k:"house",f:frame}]},{items:[extras[0],extras[0]]},
    {items:[{...extras[0],c:"f".repeat(201)}]},{riding:31},{mount:31},{riding:21,w:3,mount:31},
    {items:[{k:"bike",t:.95,i:1,f:frame}]},{items:[{k:"auto",d:[1,1,1],i:1,f:frame}]},
    {shots:[{...kit.shots[0],k:5}]},{shots:[{...kit.shots[1],k:2}]}]){
    assert.equal(clean({a:0,z:1,kit:{...kit,riding:undefined,...bad}}),null);
  }
  assert.equal(clean({a:0,z:1,kit:{...kit,w:3,riding:undefined,mount:31}}).kit.mount,31);
});
test("separate owners, hibernation recovery, full HTTP batch and WebSocket round trip",async()=>{
  const a=ws(),b=ws(),host={getWebSockets:()=>[a,b]};
  let g=new Garage(host);
  const t=Date.now()-2000;
  g.update(msg("1",loaded()),a,t);
  g.update(msg("2",loaded()),b,t);
  assert.equal(b.sent.peers[0].state.kit.items.length,50);
  assert.equal(b.sent.peers[1].state.kit.items.length,50);
  assert.equal(b.a.state.kit.partial,true);
  g=new Garage(host);
  g.update(msg("1",loaded(),2),a,t+500);
  assert.equal(b.sent.peers[0].state.kit.items.length,50);
  const env={ROOMS:{getByName:()=>({fetch:(u,init)=>g.fetch(new Request(u,init))})}};
  const request=new Request("https://example/v4/batch",{method:"POST",
    headers:{"content-type":"application/json"},body:JSON.stringify({room:"3:"+"b".repeat(36),rows:[msg("3",loaded())]})});
  const snap=await (await worker.fetch(request,env)).json();
  assert.equal(snap.peers.find(p=>p.uid==="1").state.kit.items[0].c.length,152);
  assert.equal(a.sent.peers[0].state.kit.items.length,50);
  assert.equal(a.sent.peers[0].uid,"3");
});
test("one Geran hit breaks both van stages and survives an outdated owner update",()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const flight=m=>({a:0,z:1,d:{i:77,k:3,m,f:frame,fly:frame}});
  g.update(msg("1",van()),null,1000);
  g.update(msg("2",flight(1)),null,1000);
  g.update(msg("2",{...flight(2),e:{k:1,i:2,h,to:"1",slot:"v",id:11}},2),null,1200);
  g.update(msg("1",van(),2),null,1300);
  const owner=g.peers.get("1").state;
  assert.deepEqual(owner.v.h,h);
  assert.deepEqual(owner.v.h2,h);
  assert.equal(owner.a,0);
});
