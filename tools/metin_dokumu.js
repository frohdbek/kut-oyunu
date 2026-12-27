// Oyundaki bütün metinleri tek dosyaya döker (sahne, betik, veri): yazım taraması ve çeviri için.
// Çalıştırma: node tools/metin_dokumu.js <çıktı.txt>   Her satır: dosya, sekme, metin.
const fs=require("fs"),p=require("path");const out=new Map();
const walk=d=>{for(const e of fs.readdirSync(d,{withFileTypes:true})){const f=p.join(d,e.name).replace(/\\/g,"/");if(e.isDirectory())walk(f);else if(/\.(gd|tscn|tres)$/.test(f)&&!/_frames\.tres|_eye\.tres/.test(f))scan(f)}};
const add=(s,f)=>{s=s.replace(/\\"/g,'"').replace(/\\n/g," / ");if(!/[a-zA-ZçğıöşüÇĞİÖŞÜ]{2}/.test(s))return;if(!out.has(s))out.set(s,f)};
function scan(f){let t=fs.readFileSync(f,"utf8").replace(/\r\n/g,"\n");
 if(f.endsWith(".gd")){for(const l of t.split("\n")){const c=l.replace(/(^|\s)#.*$/,"");for(const m of c.matchAll(/(?<![&^\w])"((?:[^"\\]|\\.)*)"/g)){const s=m[1];if(/^(res|user):|^[\w\/.:%*-]+$/.test(s)||!/\s/.test(s)&&!/[çğıöşüÇĞİÖŞÜ]/.test(s))continue;add(s,f)}}}
 else{for(const b of t.split(/\n(?=\[)/)){for(const m of b.matchAll(/^(\w+) = ("(?:[^"\\]|\\.)*"|PackedStringArray\([\s\S]*?\)\n|\{[\s\S]*?\n\})/gm)){const k=m[1];if(/path|flag|_id|script|name$|animation|bus|code|region|track|sound|music|^id$|_file|save/i.test(k)&&!/description|display_name/.test(k)&&k!=="boss_name")continue;for(const q of m[2].matchAll(/"((?:[^"\\]|\\.)*)"/g)){const s=q[1];if(/^(res|user):/.test(s)||/^[a-z_0-9\/:.]+$/.test(s))continue;add(s,f)}}}}}
for(const d of ["scenes","scripts","data"])walk(d);
const rows=[...out];fs.writeFileSync(process.argv[2],rows.map(([s,f])=>f.split("/").slice(-1)[0]+"\t"+s).join("\n"));
console.log(rows.length,"metin",rows.reduce((a,[s])=>a+s.length,0),"harf");
