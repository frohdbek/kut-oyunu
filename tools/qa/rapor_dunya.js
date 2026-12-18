// qa/veri/sahneler.json'dan bölüm özetleri. Çalıştırma: node tools/qa/rapor_dunya.js
const fs=require('fs');const S=JSON.parse(fs.readFileSync('qa/veri/sahneler.json'));
const c=v=>(v/16).toFixed(1);
const lv=Object.keys(S).filter(p=>p.includes('/levels/')&&S[p].some(n=>n.sinif=='Level'));
for(const p of lv){const N=S[p];console.log('\n##',p);const r=N[0];const d=r.deger;
console.log('level',JSON.stringify(Object.fromEntries(Object.entries(d).filter(([k])=>!['z_index'].includes(k)))));
const top=N.filter(n=>n.yol.split('/').length<=2);
const g={};for(const n of top){if(n.sahne.includes('/enemies/'))(g[n.sahne.split('/').pop().replace('.tscn','')]??=[]).push(`${c(n.x)},${c(n.y)}`)}
console.log('DÜŞMAN',Object.entries(g).map(([k,v])=>k+' '+v.length+' ['+v.join(' ')+']').join(' | '));
const want=/LevelExit|SacredTree|HitchingPost|Pickup|Gate|Lever|SpiritSeal|RockPlug|Veil|Thorn|Bridge|LoreSpot|TinRelic|Offering|Echo|HorseZone|BossArena|ErlikArena|Horse|Bezirgan|Tarkan|Landmark|BreakableWall|KapakTasi|RiderBridge|SleepingBalbal|Stele|Tilki|Arena/;
for(const n of N){if(want.test(n.sinif)&&n.yol.split('/').length<=3){const q={...n.deger};delete q.position;delete q.collision_mask;delete q.collision_layer;console.log(n.sinif,n.yol,`(${c(n.x)},${c(n.y)})`,n.gorunur?'':'GİZLİ',JSON.stringify(q).slice(0,420))}}
const cnt={};for(const n of N){if(n.yol.split('/').length<=2&&n.sahne&&!want.test(n.sinif)&&!n.sahne.includes('/enemies/')){const k=n.sahne.split('/').pop();(cnt[k]??=[]).push(c(n.x)+','+c(n.y))}}
console.log('DİĞER',Object.entries(cnt).map(([k,v])=>k+' '+v.length+' ['+v.join(' ')+']').join(' | '));}
