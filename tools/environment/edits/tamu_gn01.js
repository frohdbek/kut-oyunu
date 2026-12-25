// GN-01: Tamu'nun 240 × 110 karoluk haritasını yazar → tamu_gn01.txt (node tools/environment/edits/tamu_gn01.js)
// Katlar: giriş ve Ocak, kıl köprüler, demirhane ve Pay-Tengis kıyısı, ölülerin yolu ve otağ; doğu kanadı sarı çöl
const fs = require("fs"), out = [], o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1, open) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, open ? "," : "w"); };
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${y * 16} ${props.map(esc).join(" ")}`);
const goods = (name, id, x, y, title, desc, ...more) => add(name, "objects/goods_pickup", x, y, `goods=Resource("res://data/items/${id}.tres")`, `title="${title}"`, `description="${desc}"`, ...more);
const TAMU = "res://scenes/levels/tamu/tamu.tscn";

o("# GN-01: bu dosyayı tamu_gn01.js üretir");
for (const n of ["Brazier1", "Brazier2", "Ocak", "Yek1", "Yek2", "Yek3", "Yek4", "OrsKurbagasi1", "OrsKurbagasi2", "OrsKurbagasi3", "Kordoy1", "Kordoy2", "Aldaci1", "Aldaci2", "Yutpa", "TemirKan", ...Array.from({ length: 18 }, (_, i) => "Kirik" + (i + 1))]) o("remove " + n);
fill(0, 0, 239, 109, "."); fill(0, 0, 239, 109, "#");

// 1. kat: ata mağarasının dibi ve Ocak
carve(0, 5, 68, 11); carve(16, 2, 35, 4); carve(44, 4, 60, 4); fill(46, 11, 54, 11, "S");
carve(62, 12, 68, 29);

// 2. kat: kıl köprüler; köprülerin altında kam iskeletlerinin yolu
carve(28, 23, 61, 29); carve(62, 20, 83, 29); carve(84, 17, 166, 29, true); carve(167, 20, 192, 29);
[[62, 65, 15], [65, 68, 18], [62, 65, 21], [65, 68, 24], [62, 65, 27]].forEach((s) => step(...s));
fill(101, 30, 116, 31, "S"); fill(131, 30, 146, 31, "S"); fill(84, 30, 88, 31, "S"); fill(163, 30, 168, 31, "S");
for (const [a, b] of [[89, 100], [117, 130], [147, 162]]) carve(a, 30, b, 41, true);
carve(84, 36, 166, 41); for (const [a, b] of [[89, 100], [117, 130], [147, 162]]) fill(a, 36, b, 41, ",");
[[89, 91, 39], [92, 95, 36], [89, 91, 33], [160, 162, 39], [156, 159, 36], [160, 162, 33]].forEach((s) => step(...s));
carve(76, 38, 83, 41); // Kırılan duvarın ardındaki kovuk
carve(186, 30, 192, 45);

// 3. kat, doğu: Erlik'in demirhanesi
carve(122, 46, 236, 57); fill(122, 58, 236, 59, "S"); fill(150, 46, 170, 46, "#"); carve(194, 44, 203, 45); fill(148, 51, 156, 51, "r"); fill(206, 51, 216, 51, "r");
for (const [a, b] of [[157, 160], [170, 172], [203, 205], [213, 216]]) fill(a, 58, b, 58, "_");
for (let i = 0; i < 8; i++) i % 2 ? step(189, 192, 33 + i * 3) : step(186, 189, 33 + i * 3);
step(186, 189, 56);
[[134, 137, 55], [138, 141, 52], [142, 147, 49]].forEach((s) => step(...s));
// 3. kat, batı: Pay-Tengis kıyısı
carve(118, 46, 121, 59); carve(44, 44, 117, 61, true); carve(58, 62, 104, 67, true); fill(78, 62, 83, 67, "S");
fill(118, 58, 121, 59, "_"); fill(118, 58, 121, 59, "w"); fill(105, 62, 109, 63, "S"); fill(53, 62, 57, 63, "S");
carve(12, 51, 43, 61); carve(44, 62, 52, 83); step(44, 47, 62);
[[44, 48, 64], [49, 52, 66], [44, 48, 69], [49, 52, 72], [44, 48, 75]].forEach((s) => step(...s));

// 4. kat: ölülerin yolu, otağın basamakları, otağ
carve(0, 77, 77, 83); carve(56, 74, 77, 76); step(49, 52, 78); step(44, 48, 81);
for (let i = 0; i < 5; i++) { const x = 78 + i * 4, f = 87 + i * 3; carve(x, 74 + i * 2, x + 3, f - 1, i > 0); fill(x, f, x + 3, f, "S"); }
carve(98, 84, 107, 101); carve(108, 96, 111, 101); carve(112, 84, 149, 101); fill(96, 102, 151, 103, "S"); fill(114, 87, 147, 88, "r");
for (const x of [116, 125, 134, 146]) fill(x, 89, x, 101, "|");

// Doğu kanadı: kamların sarı çölü (karanlık geçit)
carve(230, 58, 236, 79); [[230, 233, 61], [233, 236, 64], [230, 233, 67], [233, 236, 70], [230, 233, 73], [233, 236, 76]].forEach((s) => step(...s));
carve(166, 71, 229, 79, true); fill(166, 71, 177, 79, "w"); fill(166, 71, 177, 73, "#"); fill(166, 74, 177, 75, "#"); fill(176, 71, 177, 75, "S");
fill(208, 79, 211, 79, "#"); fill(189, 79, 193, 79, "#"); fill(190, 78, 192, 78, "#");
[[230, 233, 78], [198, 201, 77], [194, 197, 74]].forEach((s) => step(...s));

// Geçitler ve dinlenme yerleri
add("Ocak", "objects/ocak/ocak", 24.5, 12, 'tree_id="tamu_ocak"', 'guide_lines=PackedStringArray("Burada ağaç yok. Erlik\'in ocağı söner mi hiç? Isın, geç.", "Kıl köprüden ağır geçen düşer. Hafif ol.", "Düğümü çözülen kıl kopmaz. Elinle değil, ruhunla.")');
add("OcakOtag", "objects/ocak/ocak", 103, 102, 'tree_id="tamu_otag"', 'guide_lines=PackedStringArray("Ötesi otağ. Borcunu soracak, sen de kimin borcu olduğunu sor.", "Beş ateş yakar, hiçbiri ısıtmaz.")');
add("ExitToOba", "objects/level_exit", 1, 84, 'target_level="res://scenes/levels/oba/yagmalanmis_oba.tscn"', 'exit_id="tamu_oba"', "arrival_offset=Vector2(56,0)", "mouth_length=40.0", "mouth_height=112.0");
o(`move ErlikArena ${112 * 16} ${102 * 16}`); o(`move OtagYanki ${109 * 16} ${102 * 16 - 28}`); o(`move Arbag ${32 * 16 + 8} ${30 * 16}`); o(`move SpiritEcho1 ${108 * 16} ${30 * 16 - 10}`);

// Köprüler, düğümler, tuzaklar
const bridge = (n, a, b, holds) => add(n, "objects/traps/hair_bridge", (a + b) / 2, 30, `length=${(b - a + 1) * 16}.0`, `holds=${holds}`);
bridge("KilKopru1", 89, 100, 1); bridge("KilKopru2", 117, 130, 1); bridge("KilKopru3", 147, 162, 0);
const seal = (n, id, x, y, bound) => { add(n, "objects/spirit/spirit_seal", x, y, `seal_id="${id}"`, `bound=@${bound}`); };
o(`add KilDugum2 res://scenes/objects/spirit/spirit_seal.tscn ${124 * 16} ${23 * 16} seal_id="kil_kopru_2" bound=@KilKopru2`);
o(`add KilDugum3 res://scenes/objects/spirit/spirit_seal.tscn ${155 * 16} ${23 * 16} seal_id="kil_kopru_3" bound=@KilKopru3`);
add("KovukDuvari", "objects/walls/breakable_wall", 83.5, 42, 'wall_id="kam_kovugu"', "size=Vector2(16,64)", "stone=Color(0.3,0.2,0.2)", "mortar=Color(0.1,0.06,0.07)");
[[157, 160], [170, 172], [203, 205], [213, 216]].forEach(([a, b], i) => add("Kursun" + (i + 1), "objects/traps/molten_lead", (a + b) / 2, 58, `width=${(b - a + 1) * 16}.0`));
[[153, 0], [165, 0.9], [177, 0.4], [209, 0], [219, 1.1]].forEach(([x, p], i) => add("Cekic" + (i + 1), "objects/traps/forge_hammer", x, 58, `phase=${p.toFixed(1)}`, `chain=${x > 150 && x < 170 ? 36 : 52}.0`));
add("KaraSu1", "objects/traps/black_water", 94, 62, "size=Vector2(336,96)"); add("KaraSu2", "objects/traps/black_water", 67.5, 62, "size=Vector2(320,96)");
[100, 94, 88, 74, 68, 62].forEach((x, i) => add("BatanTas" + (i + 1), "objects/traps/sinking_stone", x, 62));
[[42, 5], [110, 36], [138, 36], [66, 74]].forEach(([x, y], i) => add("Sarkit" + (i + 1), "objects/traps/stalactite", x, y));

// Karanlık geçit
add("KaranlikGecit", "objects/ocak/dark_zone", 165.5, 70, "size=Vector2(1024,176)");
add("ColKapisi", "objects/shortcut_gate", 178, 80, 'gate_id="kam_kapisi"', "opens_from=0", 'lever_text="Kapının ocakları soğuk"', "z_index=-1");
[[221, 80], [204, 80], [185, 80]].forEach(([x, y], i) => add("SonukOcak" + (i + 1), "objects/ocak/cold_hearth", x, y, `hearth_id="tamu_col_${i + 1}"`, 'hearth_set="tamu_col"', "bound=@ColKapisi"));

// Düşmanlar
const foe = (kind, list) => list.forEach(([x, y], i) => add({ yek: "Yek", ors_kurbagasi: "OrsKurbagasi", kordoy: "Kordoy", aldaci: "Aldaci", uzut: "Uzut", kara_golge: "KaraGolge", kalkanli_golge: "KalkanliGolge" }[kind] + (i + 1), `enemies/${kind}/${kind}`, x, y));
foe("yek", [[80, 30], [108, 30], [138, 30], [147, 58], [130, 58], [34, 84], [88, 93]]);
foe("ors_kurbagasi", [[50, 11], [58, 12], [182, 58], [167, 58], [207, 58]]);
foe("kordoy", [[124, 26], [155, 26], [95, 57], [70, 57]]);
foe("aldaci", [[174, 30], [206, 80]]);
foe("uzut", [[122, 42], [142, 42], [215, 80], [196, 80]]);
foe("kara_golge", [[42, 30], [62, 84], [69, 84]]); // Yerlerini OT-107 değiştirdi (tamu_ot107.txt)
foe("kalkanli_golge", [[24, 84]]);
add("TemirKan", "enemies/temir_kan/temir_kan", 223, 58); add("Yutpa", "enemies/yutpa/yutpa", 28, 62);

// Ödüller
goods("MerhemTamu", "merhem", 38, 30, "DAĞ ÇİÇEĞİ MERHEMİ", "Bir kam buraya kadar taşımış.  I: Heybe", 'pickup_flag="sarf:tamu_merhem"', "amount=2");
goods("ArdicKovuk", "ardic", 78, 42, "ARDIÇ TÜTSÜSÜ", "Yanmamış. Yakacak vakti olmamış.  I: Heybe", 'pickup_flag="sarf:tamu_ardic"', "amount=3");
goods("KakEtAda", "kak_et", 80.5, 62, "KAK ET", "Suyun ortasında, birinin azığı.  I: Heybe", 'pickup_flag="sarf:tamu_kak_et"', "amount=2");
goods("ArdicOrs", "ardic", 145, 49, "ARDIÇ TÜTSÜSÜ", "Demirhanenin isinden uzakta.  I: Heybe", 'pickup_flag="sarf:tamu_ardic_2"', "amount=2");
goods("KurutYol", "kurut", 8, 84, "KURUT", "Geldiğin yerin azığı.  I: Heybe", 'pickup_flag="sarf:tamu_kurut"', "amount=3");
goods("PoladTemir", "kara_polad", 227, 58, "KARA POLAD", "Demirci ister.  I: Heybe", 'pickup_flag="polad:temir_kan"', `needs_flag="${TAMU}:temir_kan"`);
goods("PoladCol", "kara_polad", 195, 74, "KARA POLAD", "Demirci ister.  I: Heybe", 'pickup_flag="polad:tamu_col"');
add("TilsimYutpa", "objects/spirit/tin_relic", 15, 62, 'relic_id="yutpa"', 'title="ATA TILSIMI"', 'description="Yutpa\'nın yuttuğu kamın tılsımı. Tin arttı."', `needs_flag="${TAMU}:yutpa"`);
add("Cingirak", "objects/talisman_pickup", 170, 80, 'talisman=Resource("res://data/talismans/kam_cingiragi.tres")', 'title="KAM ÇINGIRAĞI"', 'description="Ruhun yolda oyalanmaz.  I: Heybe"');

// Yankılar
const echo = (n, x, y, line) => o(`add ${n} res://scenes/objects/spirit/spirit_echo.tscn ${Math.round(x * 16)} ${y * 16 - 14} line="${esc(line)}"`);
echo("YankiKam", 86, 42, "Dokuz köprünün sekizini geçtim. Dokuzuncusunda günahım ağır geldi.");
echo("YankiOrs", 197, 58, "Her vuruşta bir yaratık. Durdurmak için önce ona iş vermemek gerekirdi.");
echo("YankiSu", 82, 62, "Su değil bu. Gizlenen her suç buraya damlar.");
echo("YankiBalbal", 66, 84, "Bizi dikip saydılar. Saydıkları her taş, hanın bir zaferi.");
echo("YankiObaYolu", 14, 84, "Bu yol yukarı çıkar. Han buraya kadar indi, dönerken yalnızdı.");
echo("YankiCol", 224, 80, "Burada kuzgun uçmaz. Ateşini yanında getirmeyen yolunu bulamaz.");

// Çevre
const deco = (n, s, x, y, ...p) => add(n, "objects/decor/" + s, x, y, ...p);
deco("Ors", "erlik_orsu", 198, 58); deco("Koruk", "erlik_korugu", 193, 58); deco("Ors2", "erlik_orsu", 140, 58, "scale=Vector2(-1,1)");
deco("Taht", "erlik_tahti", 137, 102); [114, 121, 130, 147].forEach((x, i) => deco("Direk" + (i + 1), "otag_diregi", x, 102, i % 2 ? "scale=Vector2(-1,1)" : "scale=Vector2(1,1)"));
[[92, 42], [106, 42], [127, 42], [150, 42], [79.5, 42], [35, 30], [216, 80], [199, 80], [180, 80]].forEach(([x, y], i) => deco("KamIskeleti" + (i + 1), "kam_iskeleti", x, y, i % 2 ? "scale=Vector2(-1,1)" : "scale=Vector2(1,1)"));
[[98, 42], [134, 42], [112, 42], [56, 84], [40, 62], [20, 62], [31, 62], [226, 80], [210, 79], [170, 80]].forEach(([x, y], i) => deco("Kemik" + (i + 1), "bone_pile", x, y));
[[70, 30], [183, 30], [126, 58], [188, 58], [234, 58], [110, 62], [55, 62], [74, 84], [20, 84], [40, 84]].forEach(([x, y], i) => deco("Mangal" + (i + 1), "brazier", x, y));
[[52.5, 84], [60, 84], [66, 84], [74.5, 84], [30, 84], [26, 84]].forEach(([x, y], i) => deco("Balbal" + (i + 1), "balbal", x, y));

// Kırılabilir kaplar
[[5, 12], [12, 12], [33, 12], [40, 12], [60, 12], [31, 30], [47, 30], [56, 30], [75, 30], [86, 30], [103, 30], [114, 30], [133, 30], [165, 30], [179, 30], [125, 42], [156, 42], [124, 58], [151, 58], [175, 58], [185, 58], [201, 58], [221, 58], [112, 62], [107, 62], [42, 62], [36, 62], [18, 84], [38, 84], [57, 84], [72, 84], [101, 102], [106, 102], [188, 80], [218, 80], [173, 80]]
	.forEach(([x, y], i) => add("Kirik" + (i + 1), "objects/breakables/breakable", x, y, `data=Resource("res://data/breakables/${i % 2 ? "kara_comlek" : "kara_kup"}.tres")`));
fs.writeFileSync(__dirname + "/tamu_gn01.txt", out.join("\n") + "\n");
