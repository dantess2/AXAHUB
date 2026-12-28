import { DurableObject } from "cloudflare:workers";

// Ephemeral, per-instance cosmetic state. No chat, assets, code or license keys.
const TTL = 18000, CAP = 32, LIMIT = 40960, CLASSIC = 16384;
const json = (body,status=200) => Response.json(body,{status,headers:{"Cache-Control":"no-store"}});
const fail = (error,status=400) => json({error},status);
const uid = s => typeof s==="string" && /^[1-9]\d{0,15}$/.test(s);
const session = s => typeof s==="string" && /^[a-f0-9-]{32,40}$/i.test(s);
const room = s => typeof s==="string" && /[1-9a-f]/i.test(s.split(":")[1]||"") && /^\d{1,17}:[a-f0-9-]{25,46}$/i.test(s);
const int = (n,l=1,h=2147483647) => Number.isSafeInteger(n) && n>=l && n<=h;
const number = (v,h) => Number.isFinite(v) && Math.abs(v)<=h;
const tuple = (a,n,limit) => Array.isArray(a) && a.length===n && a.every((v,i)=>number(v,i<3?1e6:limit));
const pose = a => tuple(a,6,7);
const hit = a => tuple(a,6,1.001) && Math.abs(Math.hypot(...a.slice(3))-1)<0.02;
const dist = (a,b) => Math.hypot(a[0]-b[0],a[1]-b[1],a[2]-b[2]);

const limits={house:10,flats:2,block:120,slab:120,net:25,bike:10,auto:10,gun:10,crate:1,sack:25,wall:10,
  scout:2,scope:2,deck:1,bird:1,battery:2,barricade:10,lamp:6,bridge:6,ramp:6,tower:4};
const legacy=["bike","gun","auto","house","net","crate"];
const codes={b:"bike",a:"auto",g:"gun",h:"house",n:"net",c:"crate",s:"scout",f:"bird",d:"deck",
  k:"battery",e:"flats",u:"block",y:"slab",w:"wall",p:"sack",r:"scope",l:"lamp",t:"tower",j:"bridge",m:"ramp",v:"barricade"};
const added=["block","slab","flats"];
const structures=["net","house",...added];
const construction=new Set([...structures,"sack","barricade","lamp","tower"]);
const budget=m=>m?.sync===true && m.state?.kit?.v===73 && m.state.kit.build===76 ? LIMIT : CLASSIC;
const masks={house:1183,flats:1057,net:71,block:2,slab:2};
function expand(data,large){
  if(typeof data!=="string"||!data.length||data.length>(large?LIMIT:CLASSIC))return null;
  let i=0;
  const items=[];
  function read(width){
    let n=0;
    for(let j=0;j<width;j++){
      const d="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_".indexOf(data[i++]);
      if(d<0)throw Error("digit");
      n+=d*64**j;
    }
    return n;
  }
  try{
    while(i<data.length){
      if(items.length>=(large?240:120))return null;
      const k=codes[data[i++]];
      if(!k)return null;
      const o={k,i:read(5)},flags=read(1);
      ["alt","x","o","lid","air","crack"].forEach((key,j)=>{if(flags&(1<<j))o[key]=true});
      o.f=Array.from({length:6},(_,j)=>((j<3?read(6)-1e9:read(3)-7000)/1000));
      if(k==="bike")o.t=(read(2)-70)/100;
      if(k==="battery"||k==="bird")o.ammo=read(1);
      if(k==="auto"||k==="battery")o.d=Array.from({length:3},()=>(read(2)-100)/100);
      if(structures.includes(k)||k==="wall"){
        const len=read(2);
        if(len>1183)return null;
        if(len){
          let c="";
          for(let j=0;j<len;j+=3)c+=read(2).toString(16).padStart(3,"0");
          o.c=c.slice(0,len);
        }
      }
      items.push(o);
    }
    return items;
  }catch{return null}
}


// Optional v5 equipment. Legacy clients still publish and consume v4 poses.
function cleanKit(k){
  if(!k || !int(k.life) || !int(k.seq,0) || !int(k.w,0,3))return null;
  const item={life:k.life,seq:k.seq,w:k.w,dead:k.dead===true};
  const modern=k.v===73;
  if(modern){
    // Retain the 7.3 layout tag for mixed rooms (house masks use this tag).
    item.v=73;
    if(k.build===74||k.build===75||k.build===76)item.build=k.build;
    if(k.skip===true)item.skip=true;
    if(k.compact!==undefined){
      if(k.items!==undefined)return null;
      const items=expand(k.compact,item.build===76);
      if(!items)return null;
      k={...k,items};
    }
    if(k.pilot!==undefined&&!k.items)return null;
  }
  if(k.aim){
    if(!tuple(k.aim,3,1)||Math.abs(Math.hypot(...k.aim)-1)>.035)return null;
    item.aim=k.aim;
  }
  if(k.reload!==undefined){
    if(!number(k.reload,1)||k.reload<0)return null;
    item.reload=k.reload;
  }
  for(const name of ["bike","gun"]){
    if(!k[name])continue;
    if(!pose(k[name]))return null;
    item[name]=k[name];
  }
  for(const name of ["house","net"]){
    const p=k[name];
    if(!p)continue;
    if(!int(p.i)||!pose(p.f)||typeof p.cut!=="string"||!/^[01]{0,320}$/.test(p.cut))return null;
    item[name]={i:p.i,f:p.f,cut:p.cut};
  }
  if(k.items){
    if(!Array.isArray(k.items)||k.items.length>(item.build===76?240:modern?120:60))return null;
    const ids=new Map(), counts=new Map();
    item.items=[];
    for(const o of k.items){
      if(!o||!int(o.i)||ids.has(o.i)||!pose(o.f)||typeof o.k!=="string"||!(modern?Object.hasOwn(limits,o.k):legacy.includes(o.k)))return null;
      if(added.includes(o.k)&&!(item.build>=75))return null;
      if(item.build>=75&&["bridge","ramp","wall"].includes(o.k))return null;
      const key=modern && o.k==="net" && o.alt===true?"canopy":o.k;
      const n=(counts.get(key)||0)+1;
      if(n>(modern?limits[o.k]*(item.build===76&&construction.has(o.k)?2:1):10))return null;
      ids.set(o.i,o.k);counts.set(key,n);
      if((counts.get("house")||0)+(counts.get("flats")||0)>(item.build===76?20:10))return null;
      const q={i:o.i,k:o.k,f:o.f};
      if(o.alt===true){
        if(!["house","net"].includes(o.k))return null;
        q.alt=true;
      }
      if(o.c!==undefined){
        const max=item.build>=75 ? (o.alt&&o.k==="house"?395:masks[o.k]) :
          modern ? (o.k==="house"?600:["net","wall"].includes(o.k)?32:0) :
          ["net","house"].includes(o.k)?200:0;
        if(!max||typeof o.c!=="string"||o.c.length>max||!/^[a-f0-9]+$/.test(o.c))return null;
        q.c=o.c;
      }
      if(o.o===true&&(o.k==="house"||o.k==="flats"))q.o=true;
      if(o.x===true&&(modern?![...structures,"wall","deck"].includes(o.k):["bike","auto","gun","crate"].includes(o.k)))q.x=true;
      if(modern){
        if(o.lid===true&&(o.k==="house"||o.k==="flats"))q.lid=true;
        if(o.crack===true&&o.k==="bird")q.crack=true;
        if(o.air===true&&["scout","bird"].includes(o.k)&&!q.x)q.air=true;
        if(o.ammo!==undefined){
          // A pre-7.4 pilot may still report a second rack. Keep the
          // session alive, but never replicate more than seven cells.
          const bird=o.k==="bird";
          if((!bird&&o.k!=="battery")||!int(o.ammo,0,bird?(item.build>=74?7:14):16))return null;
          q.ammo=bird?Math.min(o.ammo,7):o.ammo;
        }
      }
      if(o.t!==undefined){
        if(o.k!=="bike"||!number(o.t,.7))return null;
        q.t=o.t;
      }
      if(o.d){
        if((o.k!=="auto"&&!(modern&&o.k==="battery"))||!tuple(o.d,3)||Math.abs(Math.hypot(...o.d)-1)>.035)return null;
        q.d=o.d;
      }
      item.items.push(q);
    }
    if(modern&&k.pilot!==undefined){
      if(k.mount!==undefined||k.riding!==undefined||k.w!==0||
        !item.items.some(o=>o.k==="bird"&&o.i===k.pilot&&o.air))return null;
      item.pilot=k.pilot;
    }
    if(k.riding!==undefined){
      if(ids.get(k.riding)!=="bike"||k.mount!==undefined)return null;
      item.riding=k.riding;
    }
    if(k.mount!==undefined){
      if(ids.get(k.mount)!=="gun"||k.w!==3)return null;
      item.mount=k.mount;
    }
  }
  if(k.shots){
    if(!Array.isArray(k.shots)||k.shots.length>6)return null;
    item.shots=[];
    let previous=0;
    for(const s of k.shots){
      if(!int(s?.n,previous+1,k.seq)||!int(s.k,1,5)||!tuple(s.a,3)||!tuple(s.z,3)
          ||dist(s.a,s.z)>(s.k===4?16:920))return null;
      const shot={n:s.n,k:s.k,a:s.a,z:s.z};
      if(s.k===4&&s.light===true)shot.light=true;
      if(modern&&s.air===true&&s.k===2)shot.air=true;
      if(modern&&s.arc!==undefined){
        if(s.k!==2||!number(s.arc,120)||s.arc<0)return null;
        shot.arc=s.arc;
      }
      if(s.s){
        if(typeof s.s!=="string"||!(["user","d","v","p","door",...legacy].includes(s.s)||
          (modern&&(s.s==="hatch"||Object.hasOwn(limits,s.s))))||!uid(s.u)||!int(s.j))return null;
        Object.assign(shot,{s:s.s,u:s.u,j:s.j});
      }
      if((s.k===5)!==(s.s==="door"||s.s==="hatch"))return null;
      previous=s.n;
      item.shots.push(shot);
    }
  }
  // Impact confirmations cannot designate an avatar or change health.
  if(k.impacts!==undefined){
    if(!Array.isArray(k.impacts)||k.impacts.length>6)return null;
    item.impacts=[];
    const seen=new Set();
    for(const s of k.impacts){
      if(!int(s?.n,1,k.seq)||seen.has(s.n)||![2,4].includes(s.k)||!tuple(s.z,3))return null;
      const impact={n:s.n,k:s.k,z:s.z};
      if(s.k===4&&s.light===true)impact.light=true;
      if(s.s!==undefined){
        if(!structures.includes(s.s)||!uid(s.u)||!int(s.j))return null;
        Object.assign(impact,{s:s.s,u:s.u,j:s.j});
      }
      seen.add(s.n);
      item.impacts.push(impact);
    }
  }
  return item;
}


export function clean(x) {
  if (!x || !int(x.a,0,2) || !int(x.z,1,4)) return null;
  const s={a:x.a,z:x.z,u:x.u===true,c:x.c===true,b:x.b===true,l:x.l===true,
    br:x.br===true,rv:x.rv===true};
  if (s.c && s.a) return null;
  if (x.kit){
    s.kit=cleanKit(x.kit);
    if(!s.kit)return null;
  }
  for (const k of ["v","p"]) {
    const r=x[k], active=s.a===(k==="v"?1:2);
    if (!r) { if(active)return null; continue }
    if (!int(r.i)||!pose(r.f)||!tuple(r.t,3,7)||r.t.some(n=>Math.abs(n)>7)) return null;
    const o=s[k]={i:r.i,f:r.f,t:r.t};
    if(r.wear!==undefined){
      if(k!=="p"||!int(r.wear,0,4095))return null;
      o.wear=r.wear;
    }
    if (r.glass!==undefined){
      if(k!=="v"||!int(r.glass,0,7))return null;
      o.glass=r.glass;
    }
    if (r.g===true && k==="p" && !active) o.g=true;
    if (r.h) {
      if (active || o.g || !hit(r.h) || dist(r.h,r.f)>18) return null;
      o.h=r.h;
      if(r.h2){
        if(k!=="v"||!hit(r.h2)||dist(r.h2,r.f)>18)return null;
        o.h2=r.h2;
      }
    }
  }
  if (x.d) {
    const d=x.d;
    if (!int(d.i)||!int(d.k,3,4)||!pose(d.f)||!int(d.m,0,2)) return null;
    s.d={i:d.i,k:d.k,f:d.f,m:d.m};
    if(d.m===1){
      if(s.a||!pose(d.fly)) return null;
      s.d.fly=d.fly;
    }
  }
  if(x.fleet!==undefined){
    if(!Array.isArray(x.fleet)||x.fleet.length>17)return null;
    const ids=new Set([s.v?.i,s.p?.i,s.d?.i]);
    const counts=[0,+!!s.v,+!!s.p,+(s.d?.k===3),+(s.d?.k===4)];
    s.fleet=[];
    for(const r of x.fleet){
      if(!r||!int(r.k,1,4)||ids.has(r.i)||++counts[r.k]>5||r.g||r.fly||r.m===1)return null;
      ids.add(r.i);
      const slot=r.k===1?"v":r.k===2?"p":"d";
      const parked=clean({a:0,z:s.z,[slot]:r})?.[slot];
      if(!parked)return null;
      s.fleet.push({...parked,k:r.k});
    }
  }
  if(x.e){
    const e=x.e;
    if(!int(e.i)||!int(e.k,1,3)) return null; // impact, horn, launch
    s.e={i:e.i,k:e.k};
    if(e.k===1){
      if(!hit(e.h))return null;
      s.e.h=e.h;
      if(e.to){
        if(!uid(e.to)||!int(e.id)||!["v","p"].includes(e.slot)) return null;
        Object.assign(s.e,{to:e.to,id:e.id,slot:e.slot});
      }
    }
  }
  return s;
}
async function read(req,limit) {
  const reader=req.body?.getReader();
  if(!reader) return;
  const bytes=new Uint8Array(limit);
  let length=0;
  try {
    for(;;) {
      const {value,done}=await reader.read();
      if(done) break;
      if(length+value.length>limit){await reader.cancel();return}
      bytes.set(value,length); length+=value.length;
    }
    return JSON.parse(new TextDecoder().decode(bytes.subarray(0,length)));
  } catch {return}
}
function vehicle(state,k,id){
  if(!state)return;
  if(state[k]?.i===id)return state[k];
  return state.fleet?.find(r=>r.k===(k==="v"?1:2)&&r.i===id);
}
function valid(m) {
  return uid(m?.uid)&&(m.sync===undefined||typeof m.sync==="boolean")&&session(m.sid)&&int(m.seq)&&(m.leave===true||clean(m.state)!==null);
}
function close(ws,code=1000){try{ws?.close(code,"end")}catch{}}
function send(ws,data){try{ws.send(data)}catch{close(ws,4004)}}

// Only accumulate damage on the same physical structure. A replacement has a new ID.
function keepDamage(before,kit){
  if(!before?.items || !kit?.items || before.v!==kit.v||before.build!==kit.build)return;
  const items=new Map(before.items.map(o=>[o.i,o]));
  for(const o of kit.items){
    const was=items.get(o.i);
    if(!was?.c||was.k!==o.k||was.alt!==o.alt||o.f.some((v,i)=>v!==was.f[i]))continue;
    if(!o.c)o.c=was.c;
    else if(o.c!==was.c&&o.c.length===was.c.length){
      o.c=o.c.replace(/./g,(v,i)=>(parseInt(v,16)|parseInt(was.c[i],16)).toString(16));
    }
  }
}
// 7.1 dropped RPGs after 980 ms. Retain only structure shots, without
// extending the lifetime of player hits, drone splash or door commands.
function bufferRockets(old,k,now){
  if(!k)return;
  const same=old?.state.kit?.life===k.life;
  const recent=same ? (old.rockets||[]).filter(r=>now-r.at<4500) : [];
  for(const shot of k.shots||[]){
    if(shot.k===2 && (structures.includes(shot.s) || !shot.s)
      && (!same || shot.n>old.state.kit.seq))recent.push({shot,at:now});
  }
  return recent.slice(-4);
}
function ownDamage(row){
  const s=row.state;
  row.state={};
  for(const k of ["v","p"])if(s[k]?.h)row.state[k]=s[k];
  const damaged=s.fleet?.filter(r=>r.h);
  if(damaged?.length)row.state.fleet=damaged;
}
// Old replicas do not know the new item types or tile order. Preserve
// ordinary equipment; never overlay a new damage map on the old geometry.
function compatible(snap,receiver){
  if(receiver?.build>=75)return snap;
  const modern=receiver?.v===73;
  for(const row of snap.peers){
    const kit=row.state?.kit;
    if(kit?.v!==73||!kit.items||(modern&&!(kit.build>=75)))continue;
    const items=kit.items.filter(o=>modern?!added.includes(o.k):legacy.includes(o.k)).map(o=>{
      if(!o.c||!(o.k==="house"||(o.k==="net"&&kit.build>=75)))return o;
      const {c,...base}=o;
      return base;
    });
    row.state={...row.state,kit:{...kit,items}};
  }
  return snap;
}
function compact(row,rev){
  if(!row.rev||!rev)return;
  if(row.rev===rev){delete row.state;row.same=true;return}
  // A known object revision permits a motion-only row. Full joins, damage,
  // additions, removals and changed attachments always use a complete layout.
  if(typeof rev!=="string"||!rev.includes(".")||rev.split(".")[0]!==row.rev.split(".")[0])return;
  const s=row.state;
  if(s.fleet || s.kit?.items)row.patch=true;
  if(s.fleet){delete s.fleet;s.partial=true}
  if(s.kit?.items){
    s.kit={...s.kit,partial:true};
    delete s.kit.items;
  }
}
export class Garage extends DurableObject {
  constructor(ctx,env) {
    super(ctx,env);
    this.host=ctx;this.peers=new Map();
    this.departures=new Map();
    for(const ws of ctx.getWebSockets()){
      const a=ws.deserializeAttachment();
      if(a?.uid)this.peers.set(a.uid,{...a,ws});
    }
  }
  save(p) {
    const {ws,rockets,known,...row}=p;
    if(ws){
      // Shots expire in under a second; never replay a burst after hibernation.
      const state={...row.state};
      if(state.kit){state.kit={...state.kit};delete state.kit.shots;delete state.kit.impacts}
      const saved={...row,state};
      if(JSON.stringify(saved).length>1830&&state.fleet){
        delete state.fleet;
        state.partial=true;
      }
      if(JSON.stringify(saved).length>1830&&state.kit?.items){
        delete state.kit.items;
        state.kit.partial=true;
      }
      if(JSON.stringify(saved).length>1830)delete state.kit;
      // The next client heartbeat restores optional metadata.
      try{ws.serializeAttachment(saved)}catch{ws.serializeAttachment({uid:row.uid,sid:row.sid,sync:row.sync,room:row.room,at:row.at,seq:row.seq,state:{a:0,z:1}})}
    }
    this.peers.set(p.uid,p);
  }
  sweep(now) {
    for (const [id,p] of this.peers) if(now-p.at>(p.sync?8000:TTL)){
      this.peers.delete(id);close(p.ws,4001);
      if(p.sync)this.notify({v:4,gone:id});
    }
    for(const [id,p] of this.departures)if(now-p.at>TTL)this.departures.delete(id);
  }
  // HTTP polls still include the complete membership list. A client only
  // acknowledges revisions it has successfully applied and still holds.
  poll(m,now) {
    const snap=this.snapshot(now);
    if(!m.sync)return snap;
    for(const row of snap.peers){
      if(row.uid===m.uid){
        ownDamage(row);
        if(m.delta)row.cache=this.peers.get(row.uid).cache||0;
      }
      else {
        const rev=m.known?.[row.uid];
        if(m.delta===true||rev===row.rev)compact(row,rev);
      }
    }
    return compatible(snap,m.state?.kit);
  }
  snapshot(now,rows=this.peers.values(),full=true){
    const peers=[];
    for (const p of rows) {
      const state={...p.state};
      if(now-p.eventAt>1800)delete state.e;
      if(state.kit && now-p.at>1200){
        state.kit={...state.kit};delete state.kit.shots;
      }
      if(p.rockets?.length && state.kit){
        const shots=[...(state.kit.shots||[])];
        for(const {shot,at} of p.rockets){
          if(now-at<4500 && !shots.some(s=>s.n===shot.n) && shots.length<6)shots.push(shot);
        }
        state.kit={...state.kit,shots:shots.sort((a,b)=>a.n-b.n)};
      }
      if(state.kit?.impacts && now-p.at>4500){
        state.kit={...state.kit};delete state.kit.impacts;
      }
      peers.push({uid:p.uid,state,rev:p.rev,age:Math.max(0,now-p.at)});
    }
    return {v:4,full,peers};
  }
  notify(snap,except) {
    let body;
    for(const p of this.peers.values())if(p.ws&&p.ws!==except)send(p.ws,body??=JSON.stringify(snap));
  }
  update(m,ws,now) {
    this.sweep(now);
    const old=this.peers.get(m.uid);
    const left=this.departures.get(m.uid);
    if(left && left.sid===m.sid && m.seq<=left.seq)return 202;
    if(old && old.sid!==m.sid)return 409;
    if(old && m.seq<=old.seq)return 202;
    if(m.leave===true){
      if(m.sync){
        if(this.departures.size>=CAP*2)this.departures.delete(this.departures.keys().next().value);
        this.departures.set(m.uid,{sid:m.sid,seq:m.seq,at:now});
      }
      if(old){this.peers.delete(m.uid);this.notify({v:4,gone:m.uid},ws);if(ws!==old.ws)close(old.ws)}
      return 200;
    }
    if(!old && this.peers.size>=CAP)return 429;
    if(old && old.ws===ws && now-old.at<(ws?45:m.sync?95:145))return 202;
    const state=clean(m.state);
    // Reuse is a reference into this sender's own acknowledged session only.
    // Ask for a full retry after eviction or a missing hibernation attachment.
    if(m.sync && m.reuse===true){
      if(!int(m.cache)||old?.cache!==m.cache||!old.state.kit?.items||!state.kit||
          state.kit.build!==old.state.kit.build||state.kit.items||state.kit.mount||state.kit.riding){
        if(ws)send(ws,JSON.stringify({v:4,full:false,refresh:true,peers:[]}));
        return 428;
      }
      state.kit.items=old.state.kit.items;
    }
    if(old?.ws && old.ws!==ws)close(old.ws,4002);
    // Keep an accepted hit until the owner actually replaces that vehicle.
    for(const [k,next] of [["v",state.v],["p",state.p],
      ...(state.fleet||[]).filter(r=>r.k<=2).map(r=>[r.k===1?"v":"p",r])]){
      if(!next)continue;
      const last=vehicle(old?.state,k,next.i);
      if(last?.h){
        next.h=last.h;next.f=last.f;delete next.g;
        if(last.h2)next.h2=last.h2;
        if(next===state[k]&&state.a===(k==="v"?1:2))state.a=0;
      }
    }
    const e=state.e, fresh=e && e.i!==old?.lastEvent;
    const row={uid:m.uid,sid:m.sid,room:ws?.deserializeAttachment()?.room,seq:m.seq,state,at:now,ws,
      lastEvent:e?.i??old?.lastEvent??0,eventAt:fresh?now:old?.eventAt??0};
    if(m.sync){
      row.sync=true;
      row.delta=m.delta===true;
      if(row.delta && state.kit?.items && int(m.cache))row.cache=m.cache;
      if(ws && row.delta && m.known && typeof m.known==="object"){
        row.known={};
        for(const id of this.peers.keys()){
          const rev=m.known[id];
          if(typeof rev==="string"&&rev.length<=56)row.known[id]=rev;
        }
      }
      if(!m.reuse)keepDamage(old?.state.kit,state.kit);
      row.rockets=bufferRockets(old,state.kit,now);
      const prior=old?.state;
      const prev=prior?.kit,k=state.kit;
      const stable=old?.rev?.includes(".") && !prior.partial && !prev?.partial &&
        prev?.v===k?.v && prev?.build===k?.build && prev?.riding===k?.riding && prev?.mount===k?.mount &&
        (prev?.items===k?.items || JSON.stringify(prev?.items)===JSON.stringify(k?.items)) &&
        JSON.stringify(prior.fleet)===JSON.stringify(state.fleet);
      const layout=stable?old.rev.split(".")[0]:crypto.randomUUID();
      const motion=s=>JSON.stringify({...s,fleet:undefined,kit:s.kit&&{...s.kit,items:undefined}});
      row.rev=stable && motion(prior)===motion(state)?old.rev:layout+"."+m.seq;
    }
    const changed=[row];
    if(fresh && e.to && e.to!==m.uid){
      const target=this.peers.get(e.to), r=vehicle(target?.state,e.slot,e.id);
      const drone=old?.state.d;
      // Only accept recent, nearby flights and the exact vehicle generation.
      if(r && (!r.h || (e.slot==="v" && !r.h2)) && r.i===e.id && drone?.m===1 && state.d?.i===drone.i &&
          state.d.m===2 && now-old.at<1400 &&
          dist(e.h,r.f)<(e.slot==="v"?15:9) && dist(e.h,drone.fly)<12+.17*(now-old.at)){
        if(r.h)r.h2=e.h;
        else r.h=e.h;
        if(e.slot==="v" && drone.k===3)r.h2=e.h;
        delete r.g;
        if(target.state[e.slot]===r && target.state.a===(e.slot==="v"?1:2))target.state.a=0;
        if(target.sync)target.rev=crypto.randomUUID();
        this.save(target);changed.push(target);
      } else {
        delete e.to;delete e.id;delete e.slot;
      }
    }
    this.save(row);
    const join=ws && old?.ws!==ws;
    if(!m.sync){
      if(join)send(ws,JSON.stringify(this.snapshot(now)));
      this.notify(this.snapshot(now,changed,false),join?ws:null);
      return 200;
    }
    // A socket is ordered, but a newly joined receiver may not yet have seen
    // this sender. Only compress after the receiver has acknowledged the base.
    let full,older,previous,patch,unchanged;
    for(const p of this.peers.values()){
      if(!p.ws)continue;
      if(p===row){
        const ack=join?this.snapshot(now):this.snapshot(now,changed,false);
        const self=ack.peers.find(r=>r.uid===m.uid);
        ownDamage(self);
        if(row.delta)self.cache=row.cache||0;
        send(ws,JSON.stringify(compatible(ack,state.kit)));
      }else if(p.delta && p.known?.[row.uid]===row.rev){
        if(!unchanged){
          const snap=this.snapshot(now,changed,false);
          compact(snap.peers[0],row.rev);
          unchanged=JSON.stringify(snap);
        }
        send(p.ws,unchanged);
      }else if(p.delta && p.known?.[row.uid]?.includes(".") &&
          p.known[row.uid].split(".")[0]===row.rev.split(".")[0]){
        if(!patch){
          const snap=this.snapshot(now,changed,false);
          compact(snap.peers[0],p.known[row.uid]);
          patch=JSON.stringify(snap);
        }
        send(p.ws,patch);
      }else{
        if(p.state.kit?.v!==73 && state.kit?.v===73)
          send(p.ws,older??=JSON.stringify(compatible(this.snapshot(now,changed,false))));
        else if(!(p.state.kit?.build>=75) && state.kit?.build>=75)
          send(p.ws,previous??=JSON.stringify(compatible(this.snapshot(now,changed,false),p.state.kit)));
        else send(p.ws,full??=JSON.stringify(this.snapshot(now,changed,false)));
      }
    }
    return 200;
  }
  async fetch(req){
    if(new URL(req.url).pathname==="/health")return json({protocol:4,room:"ready",limit:CAP,equipment:7,sync:71,build:76,props:240,net:50,canopy:50});
    if(req.headers.get("Upgrade")?.toLowerCase()==="websocket"){
      this.sweep(Date.now());
      if(this.host.getWebSockets().length>=CAP+4)return fail("busy",429);
      const [client,server]=Object.values(new WebSocketPair());
      this.host.acceptWebSocket(server);
      const u=new URL(req.url);
      server.serializeAttachment({opened:Date.now(),room:u.searchParams.get("room"),sync:u.pathname==="/v4/sync/live"});
      if(!await this.host.storage.getAlarm())await this.host.storage.setAlarm(Date.now()+TTL);
      return new Response(null,{status:101,webSocket:client});
    }
    const m=await req.json();
    if(new URL(req.url).pathname==="/batch"){
      const now=Date.now();
      for(const row of m)this.update(row,null,now);
      return json(this.snapshot(now));
    }
    const status=this.update(m,null,Date.now());
    if(status===428)return json({v:4,full:false,refresh:true,peers:[]});
    if(status>=400)return fail(status===409?"occupied":"busy",status);
    return json(this.poll(m,Date.now()));
  }
  webSocketMessage(ws,data) {
    let m;
    try{if(typeof data==="string"&&data.length<=LIMIT){m=JSON.parse(data);if(data.length>budget(m))m=null}}catch{}
    const prev=ws.deserializeAttachment();
    if(!valid(m)||!!prev?.sync!==(m.sync===true)||(prev?.room&&m.room!==prev.room)||(prev?.uid&&(m.uid!==prev.uid||m.sid!==prev.sid)))return close(ws,4003);
    const status=this.update(m,ws,Date.now());
    if(status===428)return;
    if(status>=400||m.leave)close(ws,status===409?4009:status===429?4029:1000);
  }
  webSocketClose(ws){
    const uid=ws.deserializeAttachment()?.uid;
    if(this.peers.get(uid)?.ws===ws){
      this.peers.delete(uid);this.notify({v:4,gone:uid});
    }
    close(ws);
  }
  webSocketError(ws){this.webSocketClose(ws)}
  async alarm(){
    const now=Date.now();this.sweep(now);
    for(const ws of this.host.getWebSockets()){
      const a=ws.deserializeAttachment();
      if(a?.uid ? this.peers.get(a.uid)?.ws!==ws : now-(a?.opened??0)>TTL)close(ws,4001);
    }
    if(this.host.getWebSockets().length)await this.host.storage.setAlarm(now+TTL);
  }
}

// Operator smoke test. Opens only short-lived synthetic sessions in a fresh room.
const checkPage = `<!doctype html><html lang="ru"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>AXAHUB · Проверка гаража</title>
<style>
*{box-sizing:border-box}body{background:#101820;color:#f1f5f8;font:16px/1.5 system-ui;margin:0;padding:9vh 6vw}
main{max-width:560px;margin:auto}small{font:600 13px monospace;letter-spacing:2px;color:#67ebc8}
h1{font-size:clamp(23px,6vw,36px);line-height:1.16}p{color:#bccbd8}
ol{list-style:none;padding:0;margin:32px 0}li{display:flex;justify-content:space-between;gap:14px;padding:14px 0;border-bottom:1px solid #344450}
b{color:#67ebc8}button{background:#67ebc8;color:#101820;border:0;border-radius:10px;padding:14px 19px;font:inherit;font-weight:650;cursor:pointer}
button:disabled{opacity:.55} #status{min-height:3em}</style>
<main><small>AXAHUB / GARAGE 7.6</small><h1>Проверка синхронизации</h1>
<p>Два тестовых игрока подключатся в отдельную комнату Cloudflare. Проверка не затрагивает игровые серверы Roblox.</p>
<ol><li>Первое подключение<b>—</b></li><li>Бусик у второго игрока<b>—</b></li>
<li>Общий урон от FPV<b>—</b></li><li>Второе попадание в бусик<b>—</b></li>
<li>Экипировка, стрельба и постройки<b>—</b></li><li>Обломки при позднем входе по HTTP<b>—</b></li><li>60 объектов и дверь дома<b>—</b></li><li>Передача 60 объектов из HTTP в WebSocket<b>—</b></li><li>Обмен без повтора построек<b>—</b></li><li>Отдельная комната для старых версий<b>—</b></li><li>Движение без повторной загрузки объектов<b>—</b></li><li>Сохранение попадания после паузы<b>—</b></li><li>Сохранение разрушенных секций<b>—</b></li><li>Сетки, люк, разведчики и Little Bird<b>—</b></li><li>Пятиэтажка, два слоя блоков, сетка и самолёт<b>—</b></li><li>240 объектов, включая по 50 сеток и навесов<b>—</b></li><li>Выход из комнаты<b>—</b></li></ol>
<button>Запустить проверку</button><p id="status" role="status"></p></main>
<script>
const button=document.querySelector("button"), marks=document.querySelectorAll("b"), statusLine=document.getElementById("status");
button.onclick=async()=>{
  button.disabled=true;marks.forEach(m=>m.textContent="—");statusLine.textContent="Подключаемся…";
  const room="0:"+crypto.randomUUID(), sockets=[],ids=[0,1,2,3].map(()=>crypto.randomUUID());
  const frame=[0,1,3,0,0,0],h=[0,2,3,0,1,0];
  const msg=(n,seq,state)=>JSON.stringify({uid:String(n),sid:ids[n],room,sync:true,seq,state,leave:!state});
  const pause=n=>new Promise(r=>setTimeout(r,n));
  const ok=i=>marks[i].textContent="Готово";
  const start=n=>{
    const ws=new WebSocket("wss://"+location.host+"/v4/sync/live?room="+room);
    ws.rows={};sockets.push(ws);
    ws.onmessage=e=>{const m=JSON.parse(e.data);if(m.gone)delete ws.rows[m.gone];for(const row of m.peers||[])ws.rows[row.uid]=row.state};
    return ws;
  };
  const wait=async fn=>{for(let i=0;i<100;i++){if(fn())return;await pause(60)}throw Error("Тайм-аут")};
  const post=async data=>{const r=await fetch("/v4/sync/state",{method:"POST",headers:{"Content-Type":"application/json"},body:data});if(!r.ok)throw Error("HTTP "+r.status);return r.json()};
  try{
    const a=start(1);
    await wait(()=>a.readyState===1);
    a.send(msg(1,1,{a:0,z:1,v:{i:11,f:frame,t:[0,0,0]}}));
    await wait(()=>a.rows[1]);ok(0);
    const b=start(2);
    await wait(()=>b.readyState===1);
    b.send(msg(2,1,{a:0,z:1,d:{k:4,i:12,m:1,f:frame,fly:frame}}));
    await wait(()=>b.rows[1]?.v?.i===11 && a.rows[2]?.d?.m===1);ok(1);
    await pause(120);
    b.send(msg(2,2,{a:0,z:1,d:{k:4,i:12,m:2,f:frame},e:{k:1,i:55,h,to:"1",slot:"v",id:11}}));
    await wait(()=>a.rows[1]?.v?.h && b.rows[1]?.v?.h);ok(2);
    await pause(120);
    b.send(msg(2,3,{a:0,z:1,d:{k:3,i:13,m:1,f:frame,fly:frame}}));
    await wait(()=>a.rows[2]?.d?.i===13);await pause(120);
    b.send(msg(2,4,{a:0,z:1,d:{k:3,i:13,m:2,f:frame},e:{k:1,i:56,h,to:"1",slot:"v",id:11}}));
    await wait(()=>a.rows[1]?.v?.h2 && b.rows[1]?.v?.h2);ok(3);
    await pause(120);
    const kit={life:31,w:1,seq:1,bike:frame,gun:frame,house:{i:28,f:frame,cut:"1010"},
      net:{i:29,f:frame,cut:"01"},shots:[{n:1,k:1,a:[0,1,3],z:[1,3,7]}]};
    b.send(msg(2,5,{a:0,z:1,kit}));
    await wait(()=>a.rows[2]?.kit?.house?.cut==="1010" && a.rows[2]?.kit?.shots?.[0]?.n===1);ok(4);
    const s=await post(msg(3,1,{a:0,z:1}));
    if(!s.peers.some(r=>r.uid==="1" && r.state.v?.h2))throw Error("Нет обломков");
    ok(5);await pause(240);
    const items=["house","net","bike","gun","auto","crate"].flatMap((k,j)=>
      Array.from({length:10},(_,i)=>({k,i:1+j*10+i,f:frame,...(k==="house"?{o:true,c:"1".repeat(170)}:{})})));
    items[0].alt=true;items[50].x=true;
    const fleet=Array.from({length:5},(_,i)=>({k:1,i:100+i,f:frame,t:[0,0,0],glass:i}));
    b.send(msg(2,6,{a:0,z:1,fleet,kit:{life:55,seq:0,w:1,items,riding:21}}));
    await wait(()=>a.rows[2]?.kit?.items?.length===60);
    const snapshot=await post(msg(3,2,{a:0,z:1}));
    const remote=snapshot.peers.find(p=>p.uid==="2")?.state.kit;
    if(a.rows[2].fleet?.[4]?.glass!==4||!remote?.items[50].x||!remote.items[0].alt||!a.rows[2].kit.items[0].o||remote?.items?.length!==60||remote?.riding!==21)throw Error("Проверка снимка HTTP");
    await pause(240);
    ok(6);
    const reverse=await post(msg(3,3,{a:0,z:1,kit:{life:56,seq:0,w:1,items,riding:21}}));
    // A compact poll does not echo the sender's own objects. Verify delivery
    // at both receivers, including the final item and the damaged crate.
    await wait(()=>a.rows[3]?.kit?.items?.length===60 && b.rows[3]?.kit?.riding===21);
    if(!reverse.peers.some(p=>p.uid==="3") || !b.rows[3].kit.items[50].x ||
        a.rows[3].kit.items[59].i!==60)throw Error("Проверка передачи по HTTP");
    ok(7);
    const known={"2":reverse.peers.find(p=>p.uid==="2").rev};
    await pause(230);
    const delta=await post(JSON.stringify({...JSON.parse(msg(3,4,{a:0,z:1})),known}));
    if(!delta.peers.some(p=>p.uid==="2"&&p.same&&!p.state))throw Error("Повтор сцены");
    ok(8);
    const legacy=await fetch("/v4/state",{method:"POST",headers:{"Content-Type":"application/json"},
      body:JSON.stringify({uid:"1",sid:ids[1],room,seq:1,leave:true})});
    if(!legacy.ok||(await legacy.json()).peers.length||!b.rows[1])throw Error("Изоляция комнат");
    ok(9);
    const shot={n:1,k:2,a:[0,1,6],z:[0,1,3],s:"house",u:"3",j:1};
    const packet=(seq,kit,extra={})=>JSON.stringify({...JSON.parse(msg(2,seq,{a:0,z:1,
      v:{i:200,f:[seq,1,3,0,0,0],t:[0,0,0]},kit:{life:55,w:2,seq:1,...kit}})),delta:true,cache:1,...extra});
    b.send(packet(7,{items,shots:[shot]}));
    await wait(()=>a.rows[2]?.kit?.shots?.[0]?.j===1);
    const sample=await post(msg(3,5,{a:0,z:1}));
    const base=sample.peers.find(p=>p.uid==="2").rev;
    await pause(180);
    b.send(packet(8,{},{reuse:true}));
    await wait(()=>a.rows[2]?.v?.f[0]===8);
    await pause(1320);
    const recovery=await post(JSON.stringify({...JSON.parse(msg(3,6,{a:0,z:1})),delta:true,known:{2:base}}));
    const k=recovery.peers.find(p=>p.uid==="2").state.kit;
    if(!k.partial||k.items)throw Error("Повтор списка объектов");
    ok(10);
    if(k.shots?.[0]?.j!==1)throw Error("Потеря попадания");
    ok(11);
    const repaired=structuredClone(items);
    repaired[0].c="0".repeat(170);
    b.send(packet(9,{items:repaired},{cache:2}));
    await wait(()=>a.rows[2]?.v?.f[0]===9);
    if(a.rows[2].kit.items[0].c!==items[0].c)throw Error("Потеря разрушений");
    ok(12);await pause(180);
    const field={v:73,build:74,life:55,w:0,seq:4,pilot:54,skip:true,items:[
      ...Array.from({length:50},(_,i)=>({k:"net",i:i+1,alt:i>=25,f:frame})),
      {k:"house",i:51,lid:true,c:"8".repeat(592),f:frame},
      {k:"scout",i:52,air:true,f:frame},{k:"scout",i:53,air:true,f:frame},
      {k:"bird",i:54,ammo:6,air:true,f:frame},{k:"deck",i:55,f:frame}]};
    b.send(msg(2,10,{a:0,z:1,kit:field}));
    await wait(()=>a.rows[2]?.kit?.v===73);
    const modern=await post(msg(3,7,{a:0,z:1,kit:{v:73,build:74,life:56,w:0,seq:0}}));
    const received=modern.peers.find(r=>r.uid==="2")?.state.kit;
    if(received?.items?.length!==55||received.build!==74||received.items[53].ammo!==6||!received.items[50].lid||
      !received.items[52].air||received.pilot!==54)throw Error("Обмен 7.4");
    ok(13);await pause(180);
    const dense={v:73,build:75,life:55,w:0,seq:4,items:[
      {k:"house",i:56,c:"c".repeat(1183),f:frame},
      {k:"flats",i:57,c:"1".repeat(1057),lid:true,f:[25,1,3,0,0,0]},
      {k:"block",i:58,c:"0a",f:[50,1,3,0,0,0]},
      {k:"block",i:59,f:[50,1,4.18,0,0,0]},
      {k:"slab",i:60,f:[50,4,3,0,0,0]},
      {k:"net",i:61,alt:true,c:"8".repeat(71),f:[70,1,3,0,0,0]}]};
    b.send(msg(2,11,{a:0,z:1,kit:dense,p:{i:201,f:frame,t:[0,0,0],wear:1032}}));
    await wait(()=>a.rows[2]?.kit?.build===75);
    if(a.rows[2].kit.items.some(o=>o.c||["block","flats","slab"].includes(o.k)))throw Error("Старая геометрия");
    const updated=await post(msg(3,8,{a:0,z:1,kit:{v:73,build:75,life:56,w:0,seq:0}}));
    const replica=updated.peers.find(r=>r.uid==="2")?.state;
    const blocks=replica?.kit?.items;
    if(replica?.p?.wear!==1032||blocks?.length!==6||!blocks[1].lid||
      !dense.items.every((o,i)=>o.k===blocks[i].k&&o.c===blocks[i].c&&o.f[2]===blocks[i].f[2]))throw Error("Обмен 7.5");
    ok(14);await pause(180);
    const expanded={v:73,build:76,life:55,w:0,seq:4,items:Array.from({length:240},(_,i)=>({
      i:i+100,k:i<100?"net":i<170?"block":"slab",f:[i*2,0,3,0,0,0],
      ...(i<100?{alt:i>=50,c:"8".repeat(71)}:{c:"a1"})
    }))};
    b.send(msg(2,12,{a:0,z:1,kit:expanded}));
    await wait(()=>a.rows[2]?.kit?.build===76);
    const latest=await post(msg(3,9,{a:0,z:1,kit:{v:73,build:76,life:56,w:0,seq:0}}));
    const pieces=latest.peers.find(r=>r.uid==="2")?.state?.kit?.items;
    if(pieces?.length!==240||pieces.filter(o=>o.k==="net"&&!o.alt).length!==50||
      pieces.filter(o=>o.alt).length!==50||pieces[239].c!=="a1")throw Error("Лимиты 7.6");
    ok(15);await pause(170);await post(msg(3,10));b.close();
    await wait(()=>!a.rows[2] && !a.rows[3]);ok(16);
    statusLine.textContent="Все 17 проверок прошли. Соединения WebSocket и HTTP работают в этом браузере.";
  }catch(e){statusLine.textContent="Проверка не завершена. "+e.message}
  finally{for(const s of sockets)s.close();button.disabled=false}
};
</script></html>`;

export default {
  async fetch(req,env){
    const u=new URL(req.url);
    if(req.method==="GET" && u.pathname==="/check")
      return new Response(checkPage,{headers:{"Content-Type":"text/html; charset=utf-8","Cache-Control":"no-store"}});
    if(req.method==="GET" && u.pathname==="/health")
      return env.ROOMS.getByName("health").fetch("https://room/health");
    // Separate Durable Objects prevent legacy, always-on clients from
    // receiving opted-in data, even when the Roblox JobId is identical.
    const sync=u.pathname.startsWith("/v4/sync/");
    const route=sync?u.pathname.replace("/v4/sync/","/v4/"):u.pathname;
    const channel=id=>env.ROOMS.getByName(sync?"sync71:"+id:id);
    const accepts=m=>valid(m)&&(m.sync===true)===sync;
    if(req.method==="GET" && route==="/v4/live" && req.headers.get("Upgrade")?.toLowerCase()==="websocket"){
      const id=u.searchParams.get("room");
      if(!room(id))return fail("room");
      return channel(id).fetch(req);
    }
    if(req.method==="POST" && route==="/v4/batch"){
      if(!req.headers.get("content-type")?.toLowerCase().startsWith("application/json"))return fail("json",415);
      const m=await read(req,LIMIT*CAP+128);
      if(!room(m?.room)||!Array.isArray(m.rows)||!int(m.rows.length,1,CAP))return fail("invalid");
      const rows=m.rows.filter(r=>!r?.reuse&&accepts(r)&&JSON.stringify(r).length<=budget(r));
      if(!rows.length)return fail("invalid");
      return channel(m.room).fetch("https://room/batch",{method:"POST",body:JSON.stringify(rows)});
    }
    if(req.method==="POST" && route==="/v4/state"){
      if(!req.headers.get("content-type")?.toLowerCase().startsWith("application/json"))return fail("json",415);
      const m=await read(req,LIMIT);
      if(!room(m?.room)||!accepts(m)||JSON.stringify(m).length>budget(m))return fail("invalid");
      return channel(m.room).fetch("https://room/state",{method:"POST",body:JSON.stringify(m)});
    }
    return fail("not_found",404);
  }
};
