// OT-90: Bayterek'in üç yeni düşmanı. Önce tek tek (Abırga gövdede, Kara Tiyin bulutta, Pura kaz dalında), sonra ikili.
// Kutsal ağaçların, Yayuçı'nın ve Kara Kuş'a çıkan yolun yanına konmaz (tests/test_bayterek_dusman.gd).
// Çalıştırma: node bu dosya; sonra level_map.gd -- apply ... bayterek_ot90.txt
const fs = require("fs");
const out = ["# OT-90: bu dosyayı bayterek_ot90.js üretir"];
const foe = (id, name, list) => list.forEach(([x, y, ...p], i) =>
	out.push(`add ${name}${i + 1} res://scenes/enemies/${id}/${id}.tscn ${x * 16 + 8} ${y * 16} ${p.join(" ")}`.trim()));
foe("abirga", "Abirga", [[59, 129], [17, 58], [85, 51]]); // y: dalın alt kıyısı
foe("tiyin", "Tiyin", [[78, 112], [103, 91], [78, 100]]);
foe("pura", "Pura", [[20, 91], [96, 91], [44, 64]]);
fs.writeFileSync(__dirname + "/bayterek_ot90.txt", out.join("\n") + "\n");
