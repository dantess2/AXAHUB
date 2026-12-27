import {readFileSync} from "node:fs";
import assert from "node:assert/strict";

const src=readFileSync(new URL("../../cloudflare/garage-v4/room.mjs",import.meta.url),"utf8")
  .replace('import { DurableObject } from "cloudflare:workers";',"class DurableObject {}");
const {clean}=await import("data:text/javascript;base64,"+Buffer.from(src).toString("base64"));
const rows=readFileSync(process.argv[2],"utf8").trim().split("\n");
let max=0,previous=0;
assert.ok(rows.length>1);
for(const line of rows){
  const m=JSON.parse(line);
  assert.ok(m.seq>previous);
  previous=m.seq;
  assert.ok(clean(m.state),`Worker rejected seq ${m.seq}: ${line.slice(0,400)}`);
  max=Math.max(max,Buffer.byteLength(line));
}
assert.ok(max<=16384);
console.log(`Worker accepted ${rows.length} simulated client packets, maximum ${max} bytes`);
