// Kod, sahne ve verideki ses adlarını dosyalarla karşılaştırır → qa/sesler.txt
const fs=require('fs'),path=require('path');
const walk=d=>fs.existsSync(d)?fs.readdirSync(d,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(d+'/'+e.name):[d+'/'+e.name]):[];
const audio=walk('assets/audio').filter(f=>/\.(wav|ogg|mp3)$/.test(f));const base=f=>path.basename(f).replace(/\.\w+$/,'');
const names=new Set(audio.map(base));const has=n=>names.has(n)||names.has(n+'_1');
const used={};const put=(n,w)=>{if(n)(used[n]??=new Set()).add(w)};
const V=JSON.parse(fs.readFileSync('qa/veri/veri.json')),S=JSON.parse(fs.readFileSync('qa/veri/sahneler.json'));
for(const p in V)for(const k in V[p])if(/sound$/.test(k))put(V[p][k],p+' '+k);
for(const p in S)for(const n of S[p])for(const k in n.deger)if(/(_sound|^sound)$/.test(k)&&typeof n.deger[k]=='string')put(n.deger[k],p+' '+n.yol+' '+k);
const src=[...walk('scenes'),...walk('scripts')].filter(f=>f.endsWith('.gd'));const all=src.map(f=>[f,fs.readFileSync(f,'utf8')]);
for(const [f,t] of all)t.split('\n').forEach((l,i)=>{for(const m of l.matchAll(/(?:play_at|play|_hoof_sound|duck)\((.*)/g))for(const q of m[1].matchAll(/&?"([a-z0-9_]+)"/g))put(q[1],f+':'+(i+1));
 for(const m of l.matchAll(/(\w*sound\w*)[^"]*(?::=|=|return).*?&"([a-z0-9_]+)"/g))put(m[2],f+':'+(i+1))});
const out=['# Sesi olmayan adlar'];for(const n in used)if(!has(n))out.push(n+'  ← '+[...used[n]].slice(0,4).join(', '));
const text=all.map(a=>a[1]).join('\n')+walk('data').concat(walk('scenes')).filter(f=>/\.(tres|tscn)$/.test(f)).map(f=>fs.readFileSync(f,'utf8')).join('\n');
out.push('','# Kodda, sahnede, veride adı hiç geçmeyen ses dosyaları');for(const f of audio){const b=base(f),r=b.replace(/_\d+$/,'');if(!text.includes('"'+b+'"')&&!text.includes('"'+r+'"')&&!text.includes(path.basename(f)))out.push(f)}
out.push('','# PEAKS');for(const f of walk('tools/audio').filter(f=>f.endsWith('.gd'))){const t=fs.readFileSync(f,'utf8');const m=t.match(/const PEAKS[^{]*\{([\s\S]*?)\n\}/);if(!m)continue;for(const q of m[1].matchAll(/&?"?([a-z][a-z0-9_]+)"?\s*[:=]/g))if(!has(q[1]))out.push(f+' PEAKS dosyasız: '+q[1]);const pk=new Set([...m[1].matchAll(/&?"?([a-z][a-z0-9_]+)"?\s*[:=]/g)].map(q=>q[1]));(globalThis.P??=new Set());pk.forEach(x=>P.add(x))}
for(const n of names)if(!P.has(n)&&!P.has(n.replace(/_\d+$/,'')))out.push('PEAKS listesinde yok: '+n);
out.push('','# Müzik');for(const p in S)for(const n of S[p])for(const k of ['music','rage_music'])if(/Arena|^\.$/.test(n.yol)&&k in n.deger&&(/arena/i.test(p+n.yol)||p.includes('levels')))out.push(p+' '+n.yol+' '+k+' = '+n.deger[k]);
fs.writeFileSync('qa/sesler.txt',out.join('\n'));console.log(out.join('\n'));
