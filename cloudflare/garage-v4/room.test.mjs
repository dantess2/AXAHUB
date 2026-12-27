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
  assert.equal((await send({...msg("2",drone(1)),more:"!".repeat(2100)})).status,400);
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
