// OT-166: Tamu'nun dibi → tamu_ot166.txt. Adakların odasından ocağa giden dar geçidi demir kapı tutar; yol zemindeki kuyudan
// iner: alacak terazisi (iki kefe) → kara deniz ve Abra → düşmansız kıyı, ocak → son kefe, geçide çıkar.
// Kapı ocak yanından açılır (kısa yol). Harita aşağı doğru büyür. Bir kez uygulanır.
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const open = (x0, y0, x1, y1, back = "w") => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, back); };
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);
const D = "objects/decor/", T = "objects/tamu/";
const lore = (...lines) => `lines=PackedStringArray(${lines.map((l) => `"${l}"`).join(", ")})`;
o("# OT-166: bu dosyayı tamu_ot166.js üretir");
fill(0, 110, 239, 151, "#"); fill(0, 105, 111, 110, "#");
// Geçidin kapısı
fill(40, 97, 41, 98, "S");
add("AdakKapisi", "objects/shortcut_gate", 40, 102, 'gate_id="adak_gecidi"', "opens_from=1", 'locked_lines=PackedStringArray("Kapı öteden sürgülü. Zemindeki kuyudan zincir sesi geliyor.")');
o(`move KamAdak ${12 * 16 + 8} ${102 * 16}`); o(`move KirikAdak2 ${9 * 16 + 8} ${102 * 16}`);
// Kuyu ve ön oda
open(34, 102, 38, 107); open(39, 104, 48, 107); fill(34, 105, 35, 105, "=");
add("TeraziMangal0", D + "brazier", 41, 108);
add("KuyuYazisi", "objects/lore_spot", 38.4, 108, lore("Duvara çentik atılmış. Her çentik bir can, hepsi aynı elden.", "Son çentik yarım kalmış. Ödeyen çekip gitmiş."), 'flag="tamu:centik"');
open(45, 108, 48, 125); [[111, 45], [114, 47], [117, 45], [120, 47], [123, 45]].forEach(([y, x]) => fill(x, y, x + 1, y, "="));
// Alacak terazisi
open(2, 111, 44, 125); fill(24, 117, 27, 125, "S"); fill(6, 117, 9, 125, "S");
add("Terazi1", T + "terazi", 31, 126, 'terazi_id="ilk"', 'hint="Kutu içinde olan ağırdır. Boş beden tüy kadar çeker."');
add("Terazi2", T + "terazi", 13, 126, 'terazi_id="iki"', "arm=72.0", "up_speed=95.0", 'load_image="res://assets/sprites/terazi_kilic_lit.tres"');
add("TeraziPerdesi", "objects/spirit/spirit_veil", 7.5, 117, "size=Vector2(10,96)");
add("TeraziDugumu", "objects/spirit/spirit_seal", 19.5, 114, 'seal_id="terazi"', "bound=@TeraziPerdesi", "hold_time=6.0");
add("KilicBak", "objects/lore_spot", 21.5, 126, lore("Karşı kefede hanın kılıcı duruyor. Çok ağır, ama han değil.", "Alacaklı kılıcı tartmış, geri koymuş."), 'flag="tamu:kilic"');
[[36, 126, 1], [18, 126, 2]].forEach(([x, y, i]) => add("TeraziMangal" + i, D + "brazier", x, y));
add("TeraziKam", D + "kam_iskeleti", 40.5, 126); add("TeraziKemik", D + "bone_pile", 11, 126);
// Batı kuyusu ve iskele
open(2, 111, 5, 139); [[119, 4], [122, 2], [125, 4], [128, 2], [131, 4], [134, 2], [137, 4]].forEach(([y, x]) => fill(x, y, x + 1, y, "="));
open(6, 130, 9, 139); open(10, 129, 49, 146, ","); open(50, 116, 93, 146, ",");
fill(20, 129, 22, 130, "#"); fill(36, 129, 41, 130, "#"); fill(66, 116, 70, 119, "#"); fill(67, 120, 69, 122, "#"); fill(80, 116, 86, 117, "#");
add("SuretYigini", T + "suret_yigini", 7.2, 140);
add("SuretBak", "objects/lore_spot", 6.2, 140, lore("Avuç içi kadar suretler. Her birinin yüzü başka.", "Han önce bunları yollamış. Alacaklı sahtesini almamış."), 'flag="tamu:suret"');
add("YankiAbra", "objects/spirit/spirit_echo", 4, 139, 'line="Abra hem onundur hem bizim. Önüne bir şey koyanı boğmaz."');
add("Abra", T + "abra", (230 - 8) / 16, 2232 / 16, "travel=1158.0", "dives=PackedVector2Array(454,862)", "hands=PackedFloat32Array(120,290,985)", "gaze=905.0", 'gaze_hint="Abra durdu. Tavanda asılı kalan hakkına bakıyor."');
add("AsiliSuret1", T + "asili_suret", (1086 - 8) / 16, 2092 / 16, 'suret_id="bir"', "chain=140.0", "drop=140.0");
add("AsiliSuret2", T + "asili_suret", (1196 - 8) / 16, 2068 / 16, 'suret_id="iki"', "chain=216.0", "drop=164.0");
add("SuretYankisi", "objects/spirit/spirit_echo", 73, 137.5, 'line="Boyumuzun saçını bunlara örmüş. Suya atmaya eli varmamış."');
add("KaraDeniz", "objects/traps/black_water", (832 - 8) / 16, 140, "size=Vector2(1344,112)");
add("SuretAdagi", "objects/offering", 8.6, 140, 'offering_id="tamu_suret"', "gift=4", "bound=@Abra", 'line="Suret battı. Suyun dibinde bir şey döndü."');
fill(48, 137, 50, 137, "="); fill(54, 135, 56, 135, "="); fill(60, 137, 62, 137, "="); fill(91, 140, 93, 140, "=");
add("IskeleMangal", D + "brazier", 2.6, 140);
// Kıyı ve son kefe
open(94, 128, 116, 139); open(95, 105, 106, 127); open(95, 102, 101, 104); fill(95, 102, 101, 102, "S"); fill(96, 102, 100, 102, "=");
add("Terazi3", T + "terazi", 98, 137.5, 'terazi_id="son"', "rise=572.0", "arm=40.0", "head=70.0", "has_beam=false", "locked=true", 'hint="Kefe yere zincirli. Zincir doğudaki duvarın içine giriyor."', "up_speed=150.0", "down_speed=24.0");
add("OcakAbra", "objects/ocak/ocak", 111, 140, 'tree_id="tamu_abra"', 'guide_lines=PackedStringArray("Su seni tanıdı. Bir daha sormaz.", "Son kefe yukarı çıkar. Zincirlemişler, kimse kalkmasın diye. Zincirin ucu doğuda.", "Tartılan sen değilsin. Yine de üstüne çık.")');
add("TasBak", "objects/lore_spot", 105.4, 140, lore("Bir kefede obanın taşları. Öbürüne han çıkacakmış.", "Çıkmamış. Kefeyi de zincirlemiş, kimse tartılmasın diye."), 'flag="tamu:sonkefe"');
add("KiyiMangal", D + "brazier", 115, 140);
[[95.4, 140], [108, 140]].forEach(([x, y], i) => add("KiyiMantar" + i, D + "glow_mushrooms", x, y));
add("KiyiKam", D + "kam_iskeleti", 107, 140);
// Taşların salonu: bu kez kefeyi obanın taşları doldurur, kapı kalkar; dipteki kol son kefenin zincirini çözer
open(117, 134, 121, 139); open(122, 126, 151, 139);
add("TasKefesi1", T + "tas_kefesi", 127, 140, 'scale_id="oba"');
add("TasBak2", "objects/lore_spot", 123.4, 140, lore("Tavandaki taşlarda boyunun damgası var.", "Kefeye inseler kapı kalkardı. Kimse indirmemiş."), 'flag="tamu:tavan"');
add("SalonMangal1", D + "brazier", 119.5, 140); add("SalonMangal2", D + "brazier", 150, 140);
add("KefeKolu", "objects/lever", 146.5, 140, 'lever_id="son_kefe"', "bound=@Terazi3");
add("YongaBak", "objects/lore_spot", 142, 140, lore("Taşlar burada yontulmuş. Yongaları hâlâ yerde.", "Köşede bir taş daha var. Yontmaya başlamış, bırakmış."), 'flag="tamu:yonga"');
add("SalonKemik", D + "bone_pile", 143.5, 140); add("SalonMantar", D + "glow_mushrooms", 139.5, 140);
fs.writeFileSync(__dirname + "/tamu_ot166.txt", out.join("\n") + "\n");
