// Düşman ve silah saldırısı tabloları. Çalıştırma: node tools/qa/veri_tablosu.js → qa/veri_tablosu.md
const fs = require("fs");
const get = (text, key) => { const m = text.match(new RegExp("^" + key + " = (.*)$", "m")); return m ? m[1].replace(/"/g, "") : "-"; };
const read = (path) => fs.readFileSync(path, "utf8");
let out = '# Veri tabloları (data/*.tres)\n\n"-": dosyada yazmıyor, sınıfın varsayılanı geçerli ya da saldırı sahnede veriliyor.\n\n';
out += "| Düşman | Ad | Can | Kut | Duruş | Saldırı hasarı | Ganimet |\n|---|---|---|---|---|---|---|\n";
for (const file of fs.readdirSync("data/enemies")) {
	const text = read("data/enemies/" + file);
	if (!/max_health/.test(text)) continue;
	const attacks = [...text.matchAll(/path="res:\/\/(data\/attacks\/[^"]+)"/g)].map((m) => get(read(m[1]), "damage").replace(".0", ""));
	const drops = /^drops/m.test(text) ? [...text.matchAll(/ExtResource\("([^"]+)"\): ([\d.]+)/g)].map((m) => {
		const path = text.match(new RegExp('path="([^"]+)" id="' + m[1] + '"'));
		return path[1].split("/").pop().replace(".tres", "") + " %" + +(m[2] * 100).toFixed(1);
	}).join(", ") : "-";
	out += `| ${file.replace(".tres", "")} | ${get(text, "display_name")} | ${get(text, "max_health")} | ${get(text, "kut_reward")} | ${get(text, "max_poise") != "-" ? get(text, "max_poise") : get(text, "poise")} | ${attacks.join("/") || "-"} | ${drops} |\n`;
}
out += "\n| Saldırı | Hasar | Dayanıklılık | Duruş | Hazırlık | Etkin | Toparlanma |\n|---|---|---|---|---|---|---|\n";
for (const file of fs.readdirSync("data/attacks")) {
	if (!/^(sword|axe|spear|comak|yay)_/.test(file)) continue;
	const text = read("data/attacks/" + file);
	const time = (key) => get(text, key) != "-" ? get(text, key) : get(text, key + "_time");
	out += `| ${file.replace(".tres", "")} | ${get(text, "damage")} | ${get(text, "stamina_cost")} | ${get(text, "poise_damage")} | ${time("windup")} | ${time("active")} | ${time("recovery")} |\n`;
}
fs.writeFileSync("qa/veri_tablosu.md", out);
