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

test("v7 full garage, independent limits, crate, alternate structures, parked and spent launchers",()=>{
  const state=loaded();
  state.kit.items.push(...Array.from({length:10},(_,i)=>({k:"crate",i:70+i,x:true,f:frame})));
  state.kit.items[1].alt=state.kit.items[12].alt=true;
  const fleet=[1,2,3,4].flatMap(k=>Array.from({length:5},(_,i)=>({
    i:100+10*k+i,k,f:frame,...(k<3?{t:[0,0,0]}:{m:i%2?2:0})
  })));
  state.v={...fleet[0],glass:5};
  state.p=fleet[5];
  state.d=fleet[10];
  state.fleet=fleet.filter(r=>![110,120,130].includes(r.i));
  const checked=clean(state);
  assert.equal(checked.kit.items.length,60);
  assert.ok(checked.kit.items[1].alt && checked.kit.items[12].alt && checked.kit.items[50].x);
  assert.equal(checked.v.glass,5);
  assert.equal(checked.fleet.length,17);
  for(const x of [{...state.v,glass:8},{...state.d,m:1,fly:frame},{...state.p,g:true},
    {...state.v,i:999},{...state.d,i:999},{...state.d,i:888,k:5}]){
    assert.equal(clean({...state,fleet:[...state.fleet.slice(0,-1),x]}),null);
  }
  assert.equal(clean({...state,v:{...state.v,glass:12}}),null);
  assert.equal(clean({...state,kit:{...state.kit,items:[{i:8,k:"crate",alt:true,f:frame}]}}),null);
  const a=ws(),b=ws(),g=new Garage({getWebSockets:()=>[]});
  g.update(msg("1",state),a,1000);
  assert.ok(a.a.state.partial && a.a.state.kit.partial);
  g.update(msg("2",state),b,1200);
  assert.equal(b.sent.peers[0].state.fleet.length,17);
  assert.equal(b.sent.peers[1].state.kit.items.length,60);
});
test("a parked van takes a hit without ejecting a driver from another van",()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const player=()=>({...van(),fleet:[{...van().v,i:66,k:1}]});
  g.update(msg("1",player()),null,1000);
  g.update(msg("2",drone(1)),null,1010);
  g.update(msg("2",{...drone(2),e:{k:1,i:2,h,to:"1",slot:"v",id:66}},2),null,1210);
  let state=g.peers.get("1").state;
  assert.equal(state.a,1);
  assert.ok(state.fleet[0].h && !state.v.h);
  const swapped=player();
  swapped.v.i=66;swapped.fleet[0].i=11;
  g.update(msg("1",swapped,2),null,1450);
  state=g.peers.get("1").state;
  assert.ok(state.v.h && !state.fleet[0].h);
  assert.equal(state.a,0);
});
test("same place but different JobId, zero JobId and WebSocket room mismatch",async()=>{
  const rooms=new Map();
  const env={ROOMS:{getByName(k){
    if(!rooms.has(k))rooms.set(k,new Garage({getWebSockets:()=>[]}));
    return {fetch:(url,init)=>rooms.get(k).fetch(new Request(url,init))};
  }}};
  const room="19:"+"f".repeat(32);
  const row=msg("1",van());
  const post=(id,m)=>worker.fetch(new Request("https://unit/v4/state",{method:"POST",
    headers:{"content-type":"application/json"},body:JSON.stringify({...m,room:id})}),env);
  assert.equal((await post(room,row)).status,200);
  const other="19:"+"a".repeat(32);
  assert.deepEqual((await (await post(other,msg("2",van()))).json()).peers.map(p=>p.uid),["2"]);
  assert.equal((await post("19:"+"0".repeat(32),row)).status,400);
  const socket=ws();socket.a={room};socket.close=code=>socket.code=code;
  rooms.get(room).webSocketMessage(socket,JSON.stringify({...msg("3",van()),room:other}));
  assert.equal(socket.code,4003);
  assert.equal(rooms.get(room).peers.size,1);
});

test("7.1 explicit participation, separate rooms, HTTP revisions, shots, cuts, leave and rejoin",async()=>{
  const rooms=new Map();
  const env={ROOMS:{getByName(k){
    if(!rooms.has(k))rooms.set(k,new Garage({getWebSockets:()=>[]}));
    return {fetch:(u,init)=>rooms.get(k).fetch(new Request(u,init))};
  }}};
  const room="19:"+"f".repeat(32);
  const post=(m,route="sync/state")=>worker.fetch(new Request("https://unit/v4/"+route,{method:"POST",
    headers:{"content-type":"application/json"},body:JSON.stringify({room,...m})}),env);
  const alice={...msg("1",loaded()),sync:true},bob={...msg("2",van()),sync:true};
  assert.equal((await post(msg("1",van()))).status,400);
  assert.equal((await post(alice,"state")).status,400);
  assert.equal((await post({...alice,sync:"true"})).status,400);
  await post(alice);
  const legacy=await (await post(msg("3",van()),"state")).json();
  assert.deepEqual(legacy.peers.map(p=>p.uid),["3"]);
  const initial=await (await post(bob)).json();
  assert.deepEqual(initial.peers.map(p=>p.uid),["1","2"]);
  const [a,b]=initial.peers;
  assert.equal(a.state.kit.items.length,50);
  assert.deepEqual(b.state,{});
  assert.ok(a.rev);
  const known={"1":a.rev};
  const delta=await (await post({...bob,known,seq:2})).json();
  assert.equal(delta.peers[0].state,undefined);
  assert.equal(delta.peers[0].same,true);
  assert.ok(JSON.stringify(delta).length<JSON.stringify(initial).length/5);
  const g=rooms.get("sync71:"+room);
  g.peers.get("1").at-=220;
  const kit=alice.state.kit;
  kit.shots=[{n:3,k:2,a:[0,0,1],z:[1,0,0],s:"house",u:"2",j:5}];
  kit.seq=3;
  kit.items[0].c="a1";
  await post({...alice,seq:2});
  const update=await (await post({...bob,known,seq:3})).json();
  assert.notEqual(update.peers[0].rev,a.rev);
  assert.equal(update.peers[0].state.kit.shots[0].n,3);
  assert.equal(update.peers[0].state.kit.items[0].c,"a1");
  await post({...alice,seq:4,leave:true});
  await post({...alice,seq:3});
  assert.deepEqual((await (await post({...bob,seq:4})).json()).peers.map(p=>p.uid),["2"]);
  await post({...alice,seq:5});
  assert.equal(g.peers.size,2);
  assert.equal((await (await post({...bob,room:"19:"+"e".repeat(32)})).json()).peers.length,1);
});
test("7.1 WS opt-in and HTTP vehicle hit invalidate previously cached revisions",()=>{
  const a=ws(),b=ws(),g=new Garage({getWebSockets:()=>[]});
  const room="19:"+"f".repeat(32);
  a.a={room,sync:true};
  a.close=code=>a.code=code;
  g.webSocketMessage(a,JSON.stringify({...msg("1",van()),room}));
  assert.equal(a.code,4003);
  assert.equal(g.peers.size,0);
  b.a={room,sync:true};
  const m=(id,state,seq=1)=>({...msg(id,state,seq),sync:true,room});
  g.update(m("1",van()),null,1000);
  g.update(m("2",drone(1)),b,1010);
  const known={"1":b.sent.peers[0].rev};
  g.update(m("2",{...drone(2),e:{k:1,i:2,h,to:"1",slot:"v",id:11}},2),b,1110);
  assert.deepEqual(g.poll({uid:"1",sync:true},1120).peers[0].state.v.h,h);
  assert.deepEqual(g.poll({uid:"2",sync:true,known},1120).peers[0].state.v.h,h);
  g.sweep(9050);
  assert.equal(b.sent.gone,"1");
});
test("7.1 experience relay drops rows without consent",async()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const env={ROOMS:{getByName:id=>{
    assert.equal(id,"sync71:1:"+"e".repeat(32));
    return {fetch:(u,init)=>g.fetch(new Request(u,init))};
  }}};
  const rows=[msg("1",van()),{...msg("2",loaded()),sync:true}];
  const result=await worker.fetch(new Request("https://unit/v4/sync/batch",{method:"POST",
    headers:{"content-type":"application/json"},body:JSON.stringify({room:"1:"+"e".repeat(32),rows})}),env);
  assert.deepEqual((await result.json()).peers.map(p=>p.uid),["2"]);
});
const synced=(id,state,seq=1,options={})=>({...msg(id,state,seq),sync:true,delta:true,...options});
const village=()=>({...van(),kit:{w:0,life:5,seq:0,items:[
  ...items(),...Array.from({length:10},(_,i)=>({k:"crate",i:70+i,x:true,f:frame}))]}});
test("7.2 cached uploads, 60 static objects plus movement, full late join, removal, cache miss",()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const base=village(), own={uid:"1",sync:true,delta:true};
  const get=(known,delta=true)=>g.poll({uid:"2",sync:true,known,delta},now).peers[0];
  let now=1000;
  g.update(synced("1",base,1,{cache:1}),null,now);
  assert.equal(g.poll(own,now).peers[0].cache,1);
  const known={1:get().rev};
  let large=0,compact=0;
  for(let i=2;i<=101;++i){
    now+=125;
    const packet=structuredClone(base);
    packet.v.f[0]=i;
    const small=structuredClone(packet);
    delete small.kit.items;
    const m=synced("1",small,i,{cache:1,reuse:true});
    assert.equal(g.update(m,null,now),200);
    const full=get(known,false),delta=get(known);
    assert.equal(delta.state.v.f[0],i);
    assert.equal(delta.state.kit.partial,true);
    assert.ok(!delta.state.kit.items);
    assert.equal(full.state.kit.items.length,60);
    known[1]=delta.rev;
    const bytes=o=>Buffer.byteLength(JSON.stringify(o));
    large+=bytes(full)+bytes(synced("1",packet,i));
    compact+=bytes(delta)+bytes(m);
  }
  console.log("100 vehicle updates, 60 props, upload + peer row in bytes",large,compact);
  assert.ok(compact<large*.15);
  assert.equal(get().state.kit.items.length,60);
  assert.equal(get(known).same,true);
  const miss=synced("1",{...van(),kit:{life:5,w:0,seq:1}},102,{cache:9,reuse:true});
  assert.equal(g.update(miss,null,now+=125),428);
  assert.equal(get().state.kit.items.length,60);
  assert.equal(g.update({...miss,uid:"3",cache:1},null,now),428);
  base.kit.items.pop();
  g.update(synced("1",base,103,{cache:2}),null,now+=125);
  assert.equal(get(known).state.kit.items.length,59);
  g.update(synced("1",van(),104),null,now+=125);
  assert.ok(!get(known).state.kit);
});
test("7.2 WS receiver acknowledges the base, ongoing motion, hibernation and resync",()=>{
  const a=ws(),b=ws(),host={getWebSockets:()=>[a,b]};
  let g=new Garage(host);
  const base=village();
  g.update(synced("1",base,1,{cache:7}),a,1000);
  assert.equal(a.sent.peers[0].cache,7);
  assert.deepEqual(a.sent.peers[0].state,{});
  g.update(synced("2",van()),b,1010);
  const known={1:b.sent.peers[0].rev};
  assert.equal(b.sent.peers[0].state.kit.items.length,60);
  g.update(synced("2",van(),2,{known}),b,1100);
  const moving=structuredClone(base);
  moving.v.f[1]=2;
  delete moving.kit.items;
  const next=synced("1",moving,2,{cache:7,reuse:true});
  g.update(next,a,1150);
  assert.equal(b.sent.peers[0].state.kit.partial,true);
  assert.equal(b.sent.peers[0].state.v.f[1],2);
  assert.ok(!b.sent.peers[0].state.kit.items);
  g=new Garage(host);
  assert.equal(g.update({...next,seq:3},a,1260),428);
  assert.equal(a.sent.refresh,true);
  g.update(synced("1",base,4,{cache:7}),a,1350);
  assert.equal(b.sent.peers[0].state.kit.items.length,60);
});
test("7.2 structural cuts accumulate by ID and reset on replacement",()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const put=(seq,c,i=1)=>{
    const kit={life:5,seq,w:1,items:[{i,k:"house",f:frame,c}]};
    g.update(synced("1",{...van(),kit},seq),null,seq*200);
    return g.peers.get("1").state.kit.items[0].c;
  };
  assert.equal(put(1,"a1"),"a1");
  assert.equal(put(2,"4b"),"eb");
  assert.equal(put(3),"eb");
  assert.equal(put(4,"00",9),"00");
});
test("7.2 old-client RPG is recoverable, expires once and never extends user damage",()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const rocket={n:1,k:2,a:[0,1,1],z:[1,1,1],s:"net",u:"2",j:11};
  const kit={life:5,seq:2,w:2,shots:[rocket,{...rocket,n:2,s:"user"}]};
  const poll=t=>g.snapshot(t).peers[0].state.kit.shots;
  g.update(synced("1",{...van(),kit}),null,1000);
  g.update(synced("1",{...van(),kit},2),null,1800);
  delete kit.shots;
  g.update(synced("1",{...van(),kit},3),null,2200);
  assert.deepEqual(poll(5000),[rocket]);
  assert.equal(poll(5510)?.length||0,0);
  const valid={n:2,k:4,z:[1,2,3],s:"house",u:"2",j:7};
  for(const invalid of [{...valid,s:"user"},{...valid,k:1},{...valid,n:4},{...valid,z:[1]}])
    assert.equal(clean({...van(),kit:{...kit,impacts:[invalid]}}),null);
  assert.equal(clean({...van(),kit:{...kit,impacts:[valid,valid]}}),null);
  assert.deepEqual(clean({...van(),kit:{...kit,impacts:[valid]}}).kit.impacts,[valid]);
});
const fieldKit=(items,overrides={})=>({a:0,z:1,kit:{life:10,v:73,seq:4,w:0,items,...overrides}});
test("7.3 independent net limits, scout pair, armory, airfield and house mask",()=>{
  const props=(k,n,id=1,extra={})=>Array.from({length:n},(_,i)=>({k,i:id+i,f:frame,...extra}));
  const nets=[...props("net",25),...props("net",25,26,{alt:true})];
  const kit=fieldKit([...nets,...props("scout",2,51,{air:true}),...props("bird",1,53,{ammo:14,air:true}),
    {i:54,k:"house",f:frame,c:"f".repeat(592),lid:true},{i:55,k:"wall",f:frame,c:"008"},
    {i:56,k:"battery",f:frame,ammo:13,d:[0,0,-1]},{i:57,k:"deck",f:frame}],
    {skip:true,pilot:53,shots:[{n:4,k:2,a:[1,2,3],z:[44,0,10],arc:11}]});
  const received=clean(kit).kit;
  assert.equal(received.pilot,53);
  assert.equal(received.items[53].c.length,592);
  assert.equal(received.items[53].lid,true);
  assert.equal(received.shots[0].arc,11);
  for(const [k,max] of Object.entries({crate:1,deck:1,bird:1,scout:2,sack:25,wall:10,net:25})){
    assert.ok(clean(fieldKit(props(k,max))));
    assert.equal(clean(fieldKit(props(k,max+1))),null);
  }
  for(const extra of [{k:"net",i:73},{k:"net",i:73,alt:true},{k:"scout",i:60},{k:"bird",i:70},
    {k:"house",i:72,c:"f".repeat(601)},{k:"wall",i:74,c:"f".repeat(33)},{k:"__proto__",i:80}]){
    assert.equal(clean(fieldKit([...received.items,{...extra,f:frame}])),null);
  }
  assert.equal(clean(fieldKit(props("bird",1,1,{ammo:15}))),null);
  assert.equal(clean(fieldKit(props("scout",1),{pilot:1})),null);
  for(const compact of ["","h","a*1",null,"n".repeat(16385)])assert.equal(clean(fieldKit(undefined,{compact})),null);
});
test("7.3 poses and new props stay distinct from legacy clients after WS and HTTP exchange",()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const modern=ws(),old=ws();
  const pub=(id,state)=>({...msg(id,state),sync:true,delta:true});
  const house={k:"house",i:10,f:frame,lid:true,c:"8".repeat(592)};
  const state=fieldKit([house,{k:"bird",i:20,air:true,ammo:13,f:frame}],{pilot:20});
  const m=pub("1",state),v=pub("2",van()),j=pub("3",fieldKit([]));
  g.update(v,old,1000);g.update(m,modern,1110);
  assert.equal(old.sent.peers[0].state.kit.items.length,1);
  assert.equal(old.sent.peers[0].state.kit.items[0].c,undefined);
  assert.equal(g.poll(v,1120).peers[1].state.kit.items.length,1);
  const items=g.poll(j,1130).peers[1].state.kit.items;
  assert.equal(items[0].c,house.c);
  assert.equal(items[1].ammo,7);
});

test("7.4 reports seven visible cells and refuses an eighth without changing other launchers",()=>{
  const send=(ammo,k="bird",build=74)=>clean(fieldKit([{k,i:1,f:frame,ammo}],{build}));
  for(let n=0;n<=7;n++){
    const {kit}=send(n);
    assert.equal(kit.build,74);
    assert.equal(kit.v,73);
    assert.equal(kit.items[0].ammo,n);
  }
  for(const n of [-1,0.5,8,14,15,"7"])assert.equal(send(n),null);
  assert.equal(send(14,"bird",73).kit.items[0].ammo,7);
  assert.equal(send(16,"battery").kit.items[0].ammo,16);
  assert.equal(send(17,"battery"),null);
});

test("7.5 validates dense masks, plane wear, object counts and old receivers",()=>{
  const make=(k,i,n)=>({k,i,f:frame,c:"8".repeat(n)});
  const items=[make("house",1,1183),make("flats",2,1057),make("block",3,2),
    make("slab",4,2),make("net",5,71),{k:"scout",i:6,f:frame}];
  const state=fieldKit(items,{build:75});
  state.p={i:34,f:frame,t:[0,0,0],wear:273};
  assert.deepEqual(clean(state).kit.items,items);
  assert.equal(clean(state).p.wear,273);
  assert.equal(clean({...state,p:{...state.p,wear:4096}}),null);
  assert.equal(clean({...van(),v:{...van().v,wear:2}}),null);
  for(const item of items.slice(0,5)){
    assert.equal(clean(fieldKit([{...item,c:item.c+"0"}],{build:75})),null);
  }
  assert.equal(clean(fieldKit([make("flats",1,1)],{build:74})),null);
  assert.equal(clean(fieldKit(Array.from({length:3},(_,i)=>make("flats",i+1,1)),{build:75})),null);
  assert.ok(clean(fieldKit(Array.from({length:120},(_,i)=>make("block",i+1,2)),{build:75})));
  for(const k of ["bridge","wall","ramp"])assert.equal(clean(fieldKit([{k,i:1,f:frame}],{build:75})),null);
  const g=new Garage({getWebSockets:()=>[]});
  const old=fieldKit([],{build:74}),oldSocket=ws(),newSocket=ws();
  g.update(synced("2",old),oldSocket,1000);
  g.update(synced("3",fieldKit([],{build:75})),newSocket,1000);
  g.update(synced("1",state),null,1100);
  for(const snap of [oldSocket.sent,g.poll(synced("2",old),1200)]){
    const kit=snap.peers.find(p=>p.uid==="1").state.kit;
    assert.deepEqual(kit.items.map(v=>v.k),["house","net","scout"]);
    assert.equal(kit.items[0].c,undefined);
    assert.equal(kit.items[1].c,undefined);
  }
  assert.deepEqual(newSocket.sent.peers[0].state.kit.items,items);
});

test("7.6 doubles construction, preserves gear and old clients' limits",()=>{
  const rows=(k,n,id=1,extra={})=>Array.from({length:n},(_,i)=>({k,i:id+i,f:frame,...extra}));
  const state=(items,build=76)=>fieldKit(items,{build});
  for(const [k,n] of Object.entries({block:240,slab:240,net:50,sack:50,house:20,flats:4,
      barricade:20,tower:8,lamp:12,gun:10,auto:10,battery:2,bird:1,deck:1,scout:2})){
    assert.ok(clean(state(rows(k,n))),k);
    assert.equal(clean(state(rows(k,n+1))),null,k);
  }
  const both=[...rows("net",50),...rows("net",50,51,{alt:true})];
  assert.ok(clean(state(both)));
  assert.equal(clean(state([...both,...rows("net",1,101,{alt:true})])),null);
  assert.equal(clean(state([...rows("house",17),...rows("flats",4,18)])),null);
  assert.equal(clean(state([...both,...rows("block",141,101)])),null);
  assert.equal(clean(state(rows("net",26),75)),null);
  assert.equal(clean(state(rows("slab",121),75)),null);
  assert.equal(clean(state(rows("net",50),77)),null);
  for(const k of ["bridge","wall","ramp"])assert.equal(clean(state(rows(k,1))),null);
});
test("7.6 large snapshots pass HTTP, batch, WS and late join with bounded size",async()=>{
  const g=new Garage({getWebSockets:()=>[]});
  const env={ROOMS:{getByName:()=>({fetch:(u,init)=>g.fetch(new Request(u,init))})}};
  const room="0:"+"e".repeat(32);
  const items=Array.from({length:240},(_,i)=>({i:i+1,k:i<100?"net":"block",f:frame,
    ...(i<100?{alt:i>=50,c:"a".repeat(71)}:{c:"aa"})}));
  const data=uid=>({...synced(uid,fieldKit(items,{build:76}),1),room});
  const post=(route,m)=>worker.fetch(new Request("https://example/v4/sync/"+route,
    {method:"POST",headers:{"content-type":"application/json"},body:JSON.stringify(m)}),env);
  assert.ok(JSON.stringify(data("1")).length>16384);
  assert.equal((await post("state",data("1"))).status,200);
  assert.equal((await post("batch",{room,rows:[data("2")]})).status,200);
  const socket=ws();socket.a={sync:true,room};
  g.webSocketMessage(socket,JSON.stringify(data("3")));
  const late=await post("state",{...synced("4",fieldKit([],{build:76}),1),room});
  const rows=(await late.json()).peers.filter(p=>p.uid!=="4");
  assert.equal(rows.length,3);
  assert.ok(rows.every(p=>p.state.kit.items.length===240 && p.state.kit.items[49].c.length===71));
  assert.equal((await post("state",{...data("5"),extra:"!".repeat(40960)})).status,400);
});