// GN-03: Kurgan Yazısı'nın yeraltı → kurgan_gn03.txt (node tools/environment/edits/kurgan_gn03.js)
// Mezar odasının altından doğuya kurganlar zinciri; hendeğin yayayı yutan tabanı; sonunda Siyah Tilki'nin odası
const fs = require("fs"), out = [], o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${y * 16} ${props.map(esc).join(" ")}`);
const goods = (name, id, x, y, title, desc, ...more) => add(name, "objects/goods_pickup", x, y, `goods=Resource("res://data/items/${id}.tres")`, `title="${title}"`, `description="${desc}"`, ...more);

o("# GN-03: bu dosyayı kurgan_gn03.js üretir");
fill(0, 46, 379, 61, "#");

// Mezar odasının altı: iniş ve alt geçit
carve(172, 26, 175, 38); carve(172, 35, 218, 38);
[[172, 173, 30], [174, 175, 33], [172, 173, 36]].forEach((s) => step(...s));
// At gömütü
carve(216, 33, 248, 42); fill(216, 39, 218, 42, "#"); fill(219, 40, 220, 42, "#"); fill(221, 41, 222, 42, "#"); fill(223, 42, 224, 42, "#");
fill(228, 35, 238, 35, "r");
// Çürük geçit
carve(249, 38, 263, 42); carve(253, 43, 258, 45);
// Tilkinin çukuru: yüzeydeki hendeğin tabanı yayanın altında çöker
carve(264, 32, 294, 42); carve(277, 23, 280, 31);
step(273, 284, 35); [[277, 278, 32], [279, 280, 29], [277, 278, 26], [268, 270, 40], [270, 272, 37], [285, 287, 37], [287, 289, 40]].forEach((s) => step(...s));
// Balballı oda ve altındaki mahzen
carve(295, 39, 299, 42); carve(300, 33, 325, 42); carve(303, 43, 306, 54); carve(298, 50, 324, 54);
[[303, 304, 46], [305, 306, 49], [303, 304, 52]].forEach((s) => step(...s));
fill(309, 35, 318, 35, "r");
// Tilkinin odası: batıda zincirden çıkış, ortada in ağzı, doğuda kolla açılan göz
carve(326, 24, 329, 42); carve(326, 24, 357, 30); carve(348, 19, 350, 23); carve(358, 27, 372, 30);
[[326, 327, 40], [328, 329, 37], [326, 327, 34], [348, 349, 22], [349, 350, 25], [348, 349, 28]].forEach((s) => step(...s));
fill(332, 26, 344, 26, "r"); fill(330, 31, 372, 32, "S");

// Kapılar, çöken zeminler, bulmacalar
add("ZincirKapisi", "objects/kurgan_kapi_gate", 214, 39, 'gate_id="kurgan_zincir"', "opens_from=-1");
o(`add TilkiCukuru res://scenes/objects/traps/false_ground.tscn ${279 * 16} ${23 * 16} columns=4`);
o(`add TilkiIni res://scenes/objects/traps/false_ground.tscn ${349 * 16 + 8} ${19 * 16} columns=3 by_foot=false`);
o("set SiyahTilki den=@TilkiIni");
add("MahzenPerdesi", "objects/spirit/spirit_veil", 317, 55);
o(`add MahzenDugumu res://scenes/objects/spirit/spirit_seal.tscn ${300 * 16} ${52 * 16} seal_id="kurgan_mahzen" hold_time=3.2 bound=@MahzenPerdesi`);
add("TilkiKapisi", "objects/shortcut_gate", 359, 31, "collision_layer=32", 'gate_id="kurgan_tilki_kol"', "opens_from=0");
add("TilkiKolu", "objects/lever", 342, 31, 'lever_id="kurgan_tilki"', "bound=@TilkiKapisi");
o(`add TilkiDugumu res://scenes/objects/spirit/spirit_seal.tscn ${364 * 16} ${30 * 16 - 8} seal_id="kurgan_tilki_kol" hold_time=5.0 bound=@TilkiKolu`);
o("set TilkiKolu partner=@TilkiDugumu");

// Tuzaklar
add("Sarkit1", "objects/traps/stalactite", 188, 35); add("Sarkit2", "objects/traps/stalactite", 204, 35);
add("CurukTahta1", "objects/traps/rotten_plank", 254, 43); add("CurukTahta2", "objects/traps/rotten_plank", 257, 43);
[[254, 46], [257, 46], [277, 43], [280, 43]].forEach(([x, y], i) => add("Kazik" + (i + 1), "objects/traps/spikes", x, y));

// Düşmanlar
add("Uzut2", "enemies/uzut/uzut", 196, 38.5); add("Uzut3", "enemies/uzut/uzut", 269, 42.5); add("Uzut4", "enemies/uzut/uzut", 338, 30.5);
add("KaraGolge1", "enemies/kara_golge/kara_golge", 230, 43); add("KaraGolge2", "enemies/kara_golge/kara_golge", 291, 43); add("KaraGolge3", "enemies/kara_golge/kara_golge", 318, 43);
add("KalkanliGolge2", "enemies/kalkanli_golge/kalkanli_golge", 242, 43); add("KalkanliGolge3", "enemies/kalkanli_golge/kalkanli_golge", 311, 55);

// Ödüller
goods("ArdicGomut", "ardic", 234, 43, "ARDIÇ TÜTSÜSÜ", "Atla birlikte konmuş.  I: Heybe", 'pickup_flag="sarf:kurgan_ardic"', "amount=2");
goods("KurutCukur", "kurut", 283, 43, "KURUT", "Düşenin azığı.  I: Heybe", 'pickup_flag="sarf:kurgan_kurut"', "amount=2");
add("TilsimMahzen", "objects/spirit/tin_relic", 322, 55, 'relic_id="kurgan_mahzen"', 'title="ATA TILSIMI"', 'description="Atalarının nefesi. Kutun bedeninden daha uzun ayrı kalır."');
goods("PoladTilki", "kara_polad", 368, 31, "KARA POLAD", "Demirci ister.  I: Heybe", 'pickup_flag="polad:tilki"');
add("TilkiBorku", "objects/talisman_pickup", 334, 31, 'talisman=Resource("res://data/talismans/kara_tilki_borku.tres")', 'title="KARA TİLKİ BÖRKÜ"', 'description="Seni geç fark ederler.  I: Heybe"', 'needs_flag="tilki:kurgan"');

// Yankılar
const echo = (n, x, y, line) => o(`add ${n} res://scenes/objects/spirit/spirit_echo.tscn ${Math.round(x * 16)} ${y * 16 - 18} line="${esc(line)}"`);
echo("YankiAt", 227, 43, "Atımı eyeriyle yanıma koydular. Yol uzun, dediler, yaya gitme.");
echo("YankiCukur", 275, 35, "Tilki kaçtı, ben koştum. Atımdan inmiştim.");
echo("YankiTilki", 337, 31, "Babam ölüleri sayar, ben yaşayanları. Seni üç kez saydım.");

// Çevre
const deco = (n, s, x, y, ...p) => add(n, "objects/decor/" + s, x, y, ...p);
deco("AtIskeleti1", "at_iskeleti", 229, 43); deco("AtIskeleti2", "at_iskeleti", 238, 43, "scale=Vector2(-1,1)"); deco("AtIskeleti3", "at_iskeleti", 246, 43);
[[200, 39], [266, 43], [321, 43], [300, 55], [353, 31]].forEach(([x, y], i) => deco("KemikAlt" + (i + 1), "bone_pile", x, y));
[[308, 43], [313, 43], [322, 43], [331, 31], [345, 31]].forEach(([x, y], i) => deco("BalbalAlt" + (i + 1), "balbal", x, y, i % 2 ? "scale=Vector2(-1,1)" : "scale=Vector2(1,1)"));
[[192, 39], [225, 43], [242, 43], [261, 43], [292, 43], [315, 43], [308, 55], [356, 31]].forEach(([x, y], i) => deco("Mangal" + (i + 1), "brazier", x, y));
deco("TilkiOcagi", "campfire", 340, 31);
[[180, 39], [210, 39], [226, 43], [262, 43], [293, 43], [301, 43], [313, 55], [350.5, 31], [371, 31]]
	.forEach(([x, y], i) => add("KirikAlt" + (i + 1), "objects/breakables/breakable", x, y, `data=Resource("res://data/breakables/${["comlek", "kemik"][i % 2]}.tres")`));
fs.writeFileSync(__dirname + "/kurgan_gn03.txt", out.join("\n") + "\n");
