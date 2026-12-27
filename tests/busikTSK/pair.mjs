// Pipe both Lua clients through the actual Worker HTTP routes and a fake clock.
import {readFileSync} from "node:fs";
import {spawn} from "node:child_process";
import {createInterface} from "node:readline";
import assert from "node:assert/strict";
import {fileURLToPath} from "node:url";
const src=readFileSync(new URL("../../cloudflare/garage-v4/room.mjs",import.meta.url),"utf8")
  .replace('import { DurableObject } from "cloudflare:workers";',"class DurableObject {}");
const {Garage,default:worker}=await import("data:text/javascript;base64,"+Buffer.from(src).toString("base64"));
const g=new Garage({getWebSockets:()=>[]});
const env={ROOMS:{getByName:id=>{
  assert.equal(id,"sync71:123:"+"a".repeat(36));
  return {fetch:(u,init)=>g.fetch(new Request(u,init))};
}}};
function tokens(v){
  if(typeof v!=="object"){
    const s=typeof v==="string"?"s":typeof v==="boolean"?"b":"n";
    assert.doesNotMatch(String(v),/[|\r\n]/);
    return s+v;
  }
  const out=["{"];
  for(const [k,val] of Object.entries(v))out.push(tokens(Array.isArray(v)?Number(k)+1:k),tokens(val));
  return [...out,"}"].join("|");
}
let time=100000,done=false,skipped=0,packets=0;
Date.now=()=>time;
const path=name=>fileURLToPath(new URL(name,import.meta.url));
const scenario=process.argv[3]||"normal";
let start=0,missed=0;
const bus=[],sockets=new Map();
function frame(m){
  if(!sockets.has(m.uid)){
    sockets.set(m.uid,{
      meta:{room:m.room,sync:true},
      deserializeAttachment(){return this.meta},
      serializeAttachment(a){this.meta=structuredClone(a)},
      send(body){bus.push({id:m.uid,packet:JSON.parse(body)})},
      close(code){assert.equal(code,1000);sockets.delete(m.uid)}
    });
  }
  g.webSocketMessage(sockets.get(m.uid),JSON.stringify(m));
  const outgoing=bus.splice(0);
  for(const {packet} of outgoing)skipped+=(packet.peers||[]).filter(r=>r.same).length;
  proc.stdin.write(tokens(outgoing)+"\n");
}
const proc=spawn(process.argv[2],[path("pair.lua"),path("simulation.lua"),scenario],{stdio:["pipe","pipe","inherit"]});
const exit=new Promise(resolve=>proc.once("exit",resolve));
try{
  for await(const line of createInterface({input:proc.stdout})){
    if(line==="TICK"){time+=25;continue}
    if(line==="PAIR OK"){done=true;continue}
    if(!line.startsWith("POST ")){console.log(line);continue}
    const m=JSON.parse(line.slice(5));
    if(scenario==="ws"){frame(m);packets++;continue}
    const rpg=m.uid==="2" && m.state?.kit?.shots?.find(x=>x.k===2);
    if(rpg && !start)start=time;
    const loss=start && time-start<1550;
    if(scenario==="upstream" && m.uid==="2" && loss){
      ++missed;
      proc.stdin.write(tokens({v:4,full:false,peers:[]})+"\n");
      continue;
    }
    const res=await worker.fetch(new Request("https://test/v4/sync/state",{method:"POST",
      headers:{"content-type":"application/json"},body:line.slice(5)}),env);
    assert.equal(res.status,200,line.slice(0,300));
    const reply=await res.json();
    if(scenario==="downstream" && m.uid==="1" && loss){
      ++missed;
      reply.peers=reply.peers.filter(r=>r.uid==="1");
      reply.full=false;
    }
    skipped+=reply.peers.filter(r=>r.same).length;
    packets++;
    proc.stdin.write(tokens(reply)+"\n");
  }
  assert.equal(await exit,0);
  assert.ok(done && skipped>0);
  assert.equal(g.peers.size,0);
  if(scenario==="upstream"||scenario==="downstream")assert.ok(missed>0);
  console.log(scenario,missed,"missed requests or replies");
  console.log("Two clients: opt-in, RPG damage round trip, rejoin, deletion, vehicle, elimination and opt-out OK.",packets,"messages,",skipped,"unchanged rows skipped");
}finally{proc.kill()}
