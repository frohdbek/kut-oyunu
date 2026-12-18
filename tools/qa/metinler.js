// Oyuncuya görünen metinleri qa/metinler.md'ye döker. Önce dump_data.gd. Çalıştırma: node tools/qa/metinler.js
const fs=require('fs'),path=require('path');
const S=JSON.parse(fs.readFileSync('qa/veri/sahneler.json')),V=JSON.parse(fs.readFileSync('qa/veri/veri.json'));
const KEYS=/^(text|title|description|line|lines|locked_text|locked_lines|open_text|lever_text|stuck_line|refusal|guide_lines|caught_lines|prompt_text|display_name|intro_epithet|victory_text|placeholder_text|tooltip_text|epithet|lore|note_text|subtitle|.*_text|.*_line|.*_lines)$/;
const out=['# Oyuncuya görünen metinler','','`tools/qa/metinler.js` üretir. Elle düzenleme.',''];const all=[];
const add=(sec,where,key,val)=>{for(const v of [].concat(val))if(typeof v=='string'&&/\p{L}{2}/u.test(v)&&!v.startsWith('res://'))all.push({sec,where,key,v})};
for(const p in S){if(p.includes('test_level'))continue;for(const n of S[p]){const own=n.sahne&&n.yol!='.';
 // aynı alt sahneyi her yerde tekrar yazma: yalnızca kendi dosyasında ya da bölümde
 for(const k in n.deger)if(KEYS.test(k))add('Sahneler',p.replace('res://scenes/','')+' › '+n.yol,k,n.deger[k]);}}
for(const p in V)for(const k in V[p])if(KEYS.test(k))add('Veri',p.replace('res://',''),k,V[p][k]);
const walk=d=>fs.readdirSync(d,{withFileTypes:true}).flatMap(e=>e.isDirectory()?walk(path.join(d,e.name)):e.name.endsWith('.gd')?[path.join(d,e.name)]:[]);
for(const f of [...walk('scenes'),...walk('scripts')]){fs.readFileSync(f,'utf8').split('\n').forEach((l,i)=>{const code=l.replace(/(^|\s)##?.*$/,(m)=>/"/.test(m)?m:'');if(/push_error|printerr|assert\(|push_warning|@export_group/.test(l))return;
 for(const m of code.matchAll(/"((?:[^"\\]|\\.)*)"/g)){const s=m[1];if(/^(res:|user:|@|%)/.test(s)&&!/ /.test(s))continue;if(/[çğıöşüÇĞİÖŞÜâîû]| /.test(s)&&/\p{L}{2}/u.test(s)||/^\p{Lu}\p{L}+$/u.test(s)&&/show_|text|title|=/.test(l))add('Kod',f.replace(/\\/g,'/')+':'+(i+1),'',s)}})}
const seen=new Set();let sec='';for(const a of all){const id=a.sec+a.v+(a.sec=='Sahneler'?a.where.split('›')[1]:'');if(seen.has(id))continue;seen.add(id);if(a.sec!=sec){sec=a.sec;out.push('','## '+sec,'')}out.push(`- \`${a.where}\`${a.key?' · '+a.key:''}: ${a.v.replace(/\n/g,' ⏎ ')}`)}
fs.writeFileSync('qa/metinler.md',out.join('\n'));fs.writeFileSync('qa/veri/metin.json',JSON.stringify(all));console.log(out.length)
