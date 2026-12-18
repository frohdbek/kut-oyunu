// Bayraklar, eşyaların yerleri, bölgelerin Kut geliri → qa/denge.txt
const fs=require('fs');const S=JSON.parse(fs.readFileSync('qa/veri/sahneler.json')),V=JSON.parse(fs.readFileSync('qa/veri/veri.json'));
const L=Object.keys(S).filter(p=>p.includes('/levels/')&&!/test_level|landmark|backdrop|atmosphere/.test(p));const out=[];
out.push('# Bölümdeki bayrak, ödül ve eşya düğümleri');
const val=x=>typeof x=='string'?x.replace('res://',''):JSON.stringify(x);
for(const p of L){out.push('## '+p.split('/').pop());for(const n of S[p]){const d=n.deger;const ks=['flag','needs_flag','pickup_flag','relic_id','weapon','armor','talisman','spell','goods','item','amount','once_id','boss_flag','defeat_id','arena_id','gate_id','kut_reward','kut','tin','bound','kind','post_id','tree_id','exit_id'].filter(k=>d[k]!==undefined&&d[k]!==''&&d[k]!==null&&d[k]!==0);if(ks.some(k=>/flag|weapon|armor|talisman|spell|goods|item|once|relic|_id|bound/.test(k)))out.push('- '+n.yol+' ['+n.sinif+'] '+ks.map(k=>k+'='+val(d[k])).join(' '))}}
out.push('','# Kut geliri (bir tur)');const stat={};for(const p in V)if(p.includes('data/enemies'))stat[p]=V[p];let cum=0;
for(const p of L){const c={};let sum=0;for(const n of S[p]){const s=n.deger.stats;if(typeof s=='string'&&stat[s]&&stat[s].kut_reward!==undefined){const k=stat[s].display_name;(c[k]??=[0,0]);c[k][0]++;c[k][1]+=stat[s].kut_reward;sum+=stat[s].kut_reward}}out.push(p.split('/').pop()+': '+sum+'  '+Object.entries(c).map(([k,v])=>k+'×'+v[0]+'='+v[1]).join(', '))}
out.push('','# Seviye bedeli (80·1.3^n ya da koda göre)');out.push([...Array(30).keys()].map(n=>n+':'+Math.round(80*1.3**n)).join(' '));
fs.writeFileSync('qa/denge.txt',out.join('\n'));console.log(out.join('\n'))
