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
const proc=spawn(process.argv[2],[path("pair.lua"),path("simulation.lua")],{stdio:["pipe","pipe","inherit"]});
const exit=new Promise(resolve=>proc.once("exit",resolve));
try{
  for await(const line of createInterface({input:proc.stdout})){
    if(line==="TICK"){time+=25;continue}
    if(line==="PAIR OK"){done=true;continue}
    if(!line.startsWith("POST ")){console.log(line);continue}
    const res=await worker.fetch(new Request("https://test/v4/sync/state",{method:"POST",
      headers:{"content-type":"application/json"},body:line.slice(5)}),env);
    assert.equal(res.status,200,line.slice(0,300));
    const reply=await res.json();
    skipped+=reply.peers.filter(r=>r.same).length;
    packets++;
    proc.stdin.write(tokens(reply)+"\n");
  }
  assert.equal(await exit,0);
  assert.ok(done && skipped>0);
  assert.equal(g.peers.size,0);
  console.log("Two clients: opt-in, RPG damage round trip, rejoin, deletion, vehicle, elimination and opt-out OK.",packets,"POSTs,",skipped,"unchanged rows skipped");
}finally{proc.kill()}
