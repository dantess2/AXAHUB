import {readFileSync} from "node:fs";
import assert from "node:assert/strict";

const src=readFileSync(new URL("../../cloudflare/garage-v4/room.mjs",import.meta.url),"utf8")
  .replace('import { DurableObject } from "cloudflare:workers";',"class DurableObject {}");
const {clean}=await import("data:text/javascript;base64,"+Buffer.from(src).toString("base64"));
const rows=readFileSync(process.argv[2],"utf8").trim().split("\n");
let max=0,previous=-1;
assert.ok(rows.length>1);
for(const line of rows){
  const m=JSON.parse(line);
  assert.ok(m.seq>previous);
  previous=m.seq;
  if(m.seq===0){
    const items=clean(m.state).kit.items;
    assert.equal(items.length,240);
    assert.deepEqual(items[0].f,[-123.25,4,99.304,0,-1.571,0]);
    assert.equal(items[0].c,"abfe".repeat(295)+"abc");
    assert.equal(items[9].c,"e7".repeat(528)+"0");
    assert.equal(items[10].c,"4d");
    assert.equal(items[15].c,"a1");
    assert.equal(items[45].c,"ff".repeat(35)+"0");
    assert.equal(items[45].alt,true);
    assert.equal(items[239].c,"e8");
    assert.equal(items[118].ammo,7);
  }
  assert.ok(clean(m.state),`Worker rejected seq ${m.seq}: ${line.slice(0,400)}`);
  max=Math.max(max,Buffer.byteLength(line));
}
assert.ok(max<=40960);
console.log(`Worker accepted ${rows.length} simulated client packets, maximum ${max} bytes`);
