// Hiçbir yerden çağrılmayan dosyalar, kopuk yollar, uid uyuşmazlıkları → qa/referanslar.txt
const fs=require('fs'),path=require('path');
const walk=d=>fs.readdirSync(d,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(d+'/'+e.name):[d+'/'+e.name]);
const dirs=['assets','data','scenes','scripts'];const files=dirs.flatMap(walk);const txt=f=>/\.(gd|tscn|tres|gdshader|gdshaderinc)$/.test(f);
const tools=walk('tools').concat(walk('tests')).filter(txt);
const T=Object.fromEntries(files.concat(tools).filter(txt).map(f=>[f,fs.readFileSync(f,'utf8')]));T['project.godot']=fs.readFileSync('project.godot','utf8');T['export_presets.cfg']=fs.readFileSync('export_presets.cfg','utf8');
const uid={};for(const f of files){if(f.endsWith('.uid'))uid[f.slice(0,-4)]=fs.readFileSync(f,'utf8').trim();else if(f.endsWith('.import')){const m=fs.readFileSync(f,'utf8').match(/uid="(uid:[^"]+)"/);if(m)uid[f.slice(0,-7)]=m[1]}else if(/\.(tscn|tres)$/.test(f)){const m=T[f].match(/^\[gd_\w+[^\]]*uid="(uid:[^"]+)"/);if(m)uid[f]=m[1]}}
const out=[];const byUid={};for(const f in uid)(byUid[uid[f]]??=[]).push(f);for(const u in byUid)if(byUid[u].length>1)out.push('AYNI UID '+u+': '+byUid[u].join(', '));
for(const f in T)for(const m of T[f].matchAll(/(?:uid="(uid:[^"]+)" )?path="res:\/\/([^"]+)"/g)){if(!fs.existsSync(m[2]))out.push('KOPUK '+f+' → '+m[2]);else if(m[1]&&uid[m[2]]&&uid[m[2]]!=m[1])out.push('UID UYUŞMUYOR '+f+' → '+m[2])}
for(const f in T)if(f.endsWith('.gd'))for(const m of T[f].matchAll(/"res:\/\/([^"%]+\.\w+)"/g))if(!fs.existsSync(m[1]))out.push('KOPUK (kod) '+f+' → '+m[1]);
const classOf={};for(const f in T){const m=f.endsWith('.gd')&&T[f].match(/^class_name (\w+)/m);if(m)classOf[f]=m[1]}
const game=Object.keys(T).filter(f=>!f.startsWith('tools/')&&!f.startsWith('tests/'));
const refd=(f,set)=>set.some(g=>{if(g==f)return false;const t=T[g];return t.includes('res://'+f)||(uid[f]&&t.includes(uid[f]))||(classOf[f]&&new RegExp('\\b'+classOf[f]+'\\b').test(t))});
out.push('','# Oyunda hiç çağrılmayanlar (araç/test kullanıyorsa yanında yazar)');
for(const f of files){if(/\.(uid|import|md)$/.test(f)||/\.(wav|ogg)$/.test(f)||/_n\.png$/.test(f))continue;if(refd(f,game))continue;const b=path.basename(f);const dyn=/(ui\/maps|ui\/runes|ui\/frames)/.test(f)&&game.some(g=>T[g].includes('%s'));out.push(f+(refd(f,Object.keys(T))?'  [yalnızca araç/test]':'')+(dyn?'  [ad ile yüklenebilir]':''))}
out.push('','# Normal map');for(const f of files)if(/_n\.png$/.test(f)){const o=f.replace('_n.png','.png');if(!fs.existsSync(o))out.push('ASLI YOK '+f)}
fs.writeFileSync('qa/referanslar.txt',out.join('\n'));console.log(out.join('\n'))
