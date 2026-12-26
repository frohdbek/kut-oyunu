// Oyunun ölçeği: yol uzunluğu, düşman yoğunluğu, içerik dağılımı, en kısa oynama süresi, bağlantı grafiği.
// Önce dump_data.gd ile qa/veri/ üretilmiş olmalı. Çalıştırma: node tools/qa/olcek.js → qa/olcek.txt
const fs = require("fs");
const scenes = JSON.parse(fs.readFileSync("qa/veri/sahneler.json"));
const data = JSON.parse(fs.readFileSync("qa/veri/veri.json"));
const WALK = 100 / 16, SPRINT = 155 / 16, RIDE = 240 / 16; // karo/sn (PlayerStats)
const DPS = 2700 / 127; // Erlik'in canı / test_erlik_savas.gd sürücüsünün kazandığı savaşların ortalama süresi (136, 121 ve 127 sn'nin ortancası)
// Bölüm: ana yolun durakları (karo). Kapılar ve kuyular gerçek sırayla; isteğe bağlı sapaklar ayrı
const L = {
	oba: { ad: "Oba", dosya: "oba/yagmalanmis_oba", yol: [[22, 19], [159, 19], [171, 30], [60, 34], [20, 34], [37, 54], [88, 54], [110, 54]], sapak: [[[20, 25], [32, 25]], [[132, 40], [169, 40]], [[93, 13], [93, 19]]] },
	mezar: { ad: "Mezar Yolu", dosya: "oba/mezar_yolu", yol: [[3, 13], [66, 13], [69, 27], [74, 29], [97, 30], [101, 9], [117, 9]], sapak: [[[69, 27], [40, 27]], [[85, 35], [47, 41]], [[92, 18], [74, 18]]] },
	kurgan: { ad: "Kurgan Yazısı", dosya: "yazi/kurgan_yazisi", bozkir: true, yol: [[9, 19], [374, 19]], sapak: [[[178, 29], [215, 29]], [[178, 29], [226, 42]], [[226, 42], [322, 42]], [[304, 42], [322, 54]], [[322, 42], [338, 30]], [[338, 30], [370, 30]]] },
	orman: { ad: "Kara Orman", dosya: "orman/kara_orman", yol: [[9, 23], [112, 24], [118, 42], [156, 42], [156, 23], [238, 23]], sapak: [[[112, 36], [62, 36]]] },
	magara: { ad: "Mağara", dosya: "magara/tepegoz_magarasi", yol: [[9, 23], [100, 29], [170, 41], [180, 53], [110, 53], [110, 71], [155, 71]], sapak: [[[110, 53], [50, 53]], [[33, 61], [17, 61]]] },
	ak_yazi: { ad: "Ak Yazı", dosya: "yazi/ak_yazi", bozkir: true, yol: [[11, 19], [375, 19]], sapak: [[[184, 26], [206, 26]]] },
	bayterek: { ad: "Bayterek", dosya: "bayterek/bayterek_dallari", yol: [[4, 163], [48, 160], [38, 133], [50, 112], [98, 111], [102, 105], [90, 99], [44, 99], [29, 90], [89, 90], [104, 84], [94, 78], [48, 78], [19, 75], [48, 63], [94, 60], [104, 54], [94, 48], [26, 48], [19, 45], [40, 39], [48, 24], [30, 15], [107, 18]], sapak: [[[40, 109], [15, 111]], [[48, 78], [18, 78]], [[34, 63], [16, 64]], [[24, 48], [16, 55]], [[16, 55], [31, 55]]] },
	yer_ucu: { ad: "Yer Ucu", dosya: "yer_ucu/yer_ucu", bozkir: true, yol: [[11, 19], [257, 19]], sapak: [] },
	tamu: { ad: "Tamu", dosya: "tamu/tamu", yol: [[4, 11], [60, 11], [66, 29], [185, 29], [188, 57], [112, 61], [57, 61], [48, 83], [77, 83], [102, 101], [142, 101]], sapak: [[[48, 83], [2, 83]], [[190, 57], [232, 57]], [[232, 57], [169, 79]], [[46, 61], [14, 61]], [[90, 41], [160, 41]]] },
};
const MINI = ["balbal_beyi", "ulu_arcura", "asci_basi", "tugrul", "yutpa", "temir_kan"];
const BOSS = { oba: "sari_albasti", mezar: "albasti", orman: "yelbegen", magara: "tepegoz", bayterek: "kara_kus", tamu: "erlik" };
const SKIP = ["sleeping_balbal"];

function map(file) { // ASCII harita: ilk (ön) katman
	const out = {}; let x0 = 0, y0 = 0, w = 0, seen = new Set();
	for (const line of fs.readFileSync(file, "utf8").split(/\r?\n/)) {
		const r = line.match(/^rect \[P: \((-?\d+), (-?\d+)\), S: \((\d+), (\d+)\)/);
		if (r && !w) { x0 = +r[1]; y0 = +r[2]; w = +r[3]; out.h = +r[4]; continue; }
		const m = line.match(/^\s*(-?\d+) (.{20,})$/);
		if (!m || seen.has(+m[1]) || +m[1] < y0) continue;
		if (/^[0-9]+$/.test(m[2])) continue;
		seen.add(+m[1]); out[+m[1]] = m[2];
	}
	return { w, h: out.h, x0, y0, at: (x, y) => (out[y] || "")[x - x0] || (x < x0 || x >= x0 + w || y >= y0 + out.h ? "#" : ".") };
}
// En kısa yol: 2 karo yüksek beden, sekiz yön. Yerçekimini saymaz, bu yüzden alttan sınırdır
function route(m, a, b) {
	const open = (x, y) => x >= m.x0 && x < m.x0 + m.w && y >= m.y0 - 4 && y < m.y0 + m.h && !"#S".includes(m.at(x, y)) && !"#S".includes(m.at(x, y - 1));
	const key = (x, y) => (y + 10) * 1000 + x, dist = new Map([[key(...a), 0]]);
	const buckets = [[a]]; // maliyet x10
	for (let c = 0; c < buckets.length; c++) for (const [x, y] of buckets[c] || []) {
		if (dist.get(key(x, y)) < c) continue;
		if (Math.abs(x - b[0]) <= 1 && Math.abs(y - b[1]) <= 2) return c / 10;
		for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) {
			if (!dx && !dy || !open(x + dx, y + dy)) continue;
			const n = c + (dx && dy ? 14 : 10), k = key(x + dx, y + dy);
			if (n < (dist.get(k) ?? 1e9)) { dist.set(k, n); (buckets[n] ??= []).push([x + dx, y + dy]); }
		}
	}
	return NaN;
}
const stat = (id) => Object.entries(data).find(([k]) => k.endsWith(`data/enemies/${id}.tres`))?.[1] || {};
const rows = [], lines = [], say = (s = "") => lines.push(s);
for (const [id, l] of Object.entries(L)) {
	const path = `res://scenes/levels/${l.dosya}.tscn`, nodes = scenes[path].filter((n) => n.sahne && !n.yol.includes("/"));
	const m = map(`qa/veri/harita_${l.dosya.split("/")[1]}.txt`);
	const legs = l.yol.slice(1).map((p, i) => route(m, l.yol[i], p));
	const side = l.sapak.map(([a, b]) => route(m, a, b));
	const name = (n) => n.sahne.split("/").pop().replace(".tscn", "");
	const foes = nodes.filter((n) => n.sahne.startsWith("res://scenes/enemies/") && !SKIP.includes(name(n)));
	const normal = foes.filter((n) => !MINI.includes(name(n))), mini = foes.filter((n) => MINI.includes(name(n)));
	const hp = (n) => stat(name(n)).max_health ?? 0;
	const count = (re) => nodes.filter((n) => re.test(name(n))).length;
	// Karşılaşma: aralarında 12 karodan az olan düşmanlar bir kümedir
	const groups = []; for (const n of normal) { const g = groups.find((g) => g.some((o) => Math.hypot(o.x - n.x, (o.y - n.y) * 2) < 12 * 16)); g ? g.push(n) : groups.push([n]); }
	// Ana yolun hiç düşman görülmeyen (ekran yarısı 15 karo) payı yerine: düşman başına düşen yol
	const boss = BOSS[id] ? stat(BOSS[id]).max_health * (id == "orman" ? 2.5 : 1) : 0;
	rows.push({ id, ad: l.ad, bozkir: !!l.bozkir, w: m.w, h: m.h, yol: legs.reduce((a, b) => a + b, 0), legs, side: side.reduce((a, b) => a + b, 0), sides: side,
		normal: normal.length, tur: new Set(normal.map(name)).size, kume: groups.length, mini: mini.length, boss: BOSS[id] ? 1 : 0,
		can: normal.reduce((s, n) => s + hp(n), 0), miniCan: mini.reduce((s, n) => s + hp(n), 0), bossCan: boss,
		agac: count(/^(sacred_tree|ocak)$/), kisayol: count(/shortcut_gate|_gate$/) - count(/root_gate/) + nodes.filter((n) => n.ad === "KutukInis").length, tuzak: count(/jaw_trap|spikes|rotten_plank|hair_bridge|sinking_stone|molten_lead|forge_hammer|black_water|swinging_log|stalactite|lightning_mark|wind_zone|cloud_step|moon_step|sun_zone|false_ground/),
		bulmaca: count(/spirit_seal|cold_hearth|lever|breakable_wall|yayuci|pole_wheel/), odul: count(/pickup|relic|planted|fallen_|kuyak|asili_/), npc: count(/bezirgan|tarkan|yayuci|kam$/), soz: count(/lore_spot|spirit_echo|stele/) });
}
const sum = (f, of = rows) => of.reduce((s, r) => s + f(r), 0), f1 = (x) => x.toFixed(1), mm = (s) => `${Math.floor(s / 60)}:${String(Math.round(s % 60)).padStart(2, "0")}`;
say("# Ölçek"); say();
say("bölüm | boyut | ana yol | sapak | düşman(tür) | küme | düşman/100 karo | mini | boss | ağaç | kısayol | tuzak | bulmaca | ödül | NPC | söz");
for (const r of rows) say([r.ad, `${r.w}x${r.h}`, Math.round(r.yol), Math.round(r.side), `${r.normal}(${r.tur})`, r.kume, f1(r.normal / (r.yol + r.side) * 100), r.mini, r.boss, r.agac, r.kisayol, r.tuzak, r.bulmaca, r.odul, r.npc, r.soz].join(" | "));
say(["TOPLAM", "", Math.round(sum((r) => r.yol)), Math.round(sum((r) => r.side)), sum((r) => r.normal), sum((r) => r.kume), f1(sum((r) => r.normal) / sum((r) => r.yol + r.side) * 100), sum((r) => r.mini), sum((r) => r.boss), sum((r) => r.agac), sum((r) => r.kisayol), sum((r) => r.tuzak), sum((r) => r.bulmaca), sum((r) => r.odul), sum((r) => r.npc), sum((r) => r.soz)].join(" | "));
say(); say("Bacaklar: " + rows.map((r) => `${r.ad} ${r.legs.map((x) => Math.round(x)).join("+")} / sapak ${r.sides.map((x) => Math.round(x)).join("+")}`).join("; "));
const time = (r, all) => { const tiles = r.yol + (all ? 2 * r.side : 0); return { yol: tiles / WALK, at: r.yol / RIDE, dus: r.can / DPS, mini: all ? r.miniCan / DPS : 0, boss: r.bossCan / DPS }; };
say(); say(`Süre: yürüyerek ${WALK} karo/sn, vuruş gücü ${f1(DPS)} can/sn. Ölüm, duraksama, menü ve okuma yok`);
for (const all of [false, true]) {
	say(all ? "\n## Her şey (sapak gidiş dönüş, mini bosslar)" : "\n## Yalnızca ana yol (yol üstündeki bütün normal düşmanlar ve bosslar)");
	let total = 0, fight = 0, walk = 0;
	for (const r of rows) { const t = time(r, all), s = t.yol + t.dus + t.mini + t.boss; total += s; walk += t.yol; fight += s - t.yol; say(`${r.ad}: yol ${mm(t.yol)}${r.bozkir ? " (atla " + mm(t.at) + ")" : ""}, düşman ${mm(t.dus)}, mini ${mm(t.mini)}, boss ${mm(t.boss)} = ${mm(s)}`); }
	say(`TOPLAM ${mm(total)} (yol ${mm(walk)}, dövüş ${mm(fight)})`);
	for (const k of [1, 2, 3, 5]) say(`  x${k}: ${f1(total * k / 3600)} saat`);
	for (const h of [8, 10, 15]) say(`  ${h} saat için her şeyi ${f1(h * 3600 / total)} kez yapmak gerekir`);
}
const steppe = rows.filter((r) => r.bozkir), early = rows.filter((r) => ["oba", "orman", "magara"].includes(r.id)), late = rows.filter((r) => ["bayterek", "tamu"].includes(r.id));
say(); say(`Bozkırların ana yoldaki payı: %${Math.round(sum((r) => r.yol, steppe) / sum((r) => r.yol) * 100)}, normal düşmanların payı: %${Math.round(sum((r) => r.normal, steppe) / sum((r) => r.normal) * 100)}`);
say(`İlk üç savaş bölgesi: ortalama ${f1(sum((r) => r.normal, early) / 3)} düşman, ${f1(sum((r) => r.tuzak, early) / 3)} tuzak, ${f1(sum((r) => r.bulmaca, early) / 3)} bulmaca, ${f1(sum((r) => r.odul, early) / 3)} ödül, ${f1(sum((r) => r.kisayol, early) / 3)} kısayol, yol ${Math.round(sum((r) => r.yol, early) / 3)}`);
say(`Son iki savaş bölgesi: ortalama ${f1(sum((r) => r.normal, late) / 2)} düşman, ${f1(sum((r) => r.tuzak, late) / 2)} tuzak, ${f1(sum((r) => r.bulmaca, late) / 2)} bulmaca, ${f1(sum((r) => r.odul, late) / 2)} ödül, ${f1(sum((r) => r.kisayol, late) / 2)} kısayol, yol ${Math.round(sum((r) => r.yol, late) / 2)}`);
// Bağlantı grafiği
const links = {}; for (const [id, l] of Object.entries(L)) for (const n of scenes[`res://scenes/levels/${l.dosya}.tscn`]) if (n.sinif === "LevelExit") (links[n.deger.exit_id] ??= []).push(id);
const E = Object.entries(links), deg = {}; for (const [, v] of E) v.forEach((x) => deg[x] = (deg[x] || 0) + 1);
say(); say(`Bağlantı: ${rows.length} bölüm, ${E.length} geçit, ${E.length - rows.length + 1} halka. Geçitler: ${E.map(([k, v]) => k + " " + v.join("-")).join(", ")}`); say("Bölüm başına geçit: " + JSON.stringify(deg));
fs.writeFileSync("qa/olcek.txt", lines.join("\n")); console.log(lines.join("\n"));
