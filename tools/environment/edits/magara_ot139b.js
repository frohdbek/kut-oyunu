// OT-139 (ikinci tur): Tepegöz'ün Mağarası'nın alt katı → magara_ot139b.txt. Sürü galerisinin kolu artık kapıyı değil çukurun
// kapağını açar: peri pınarı (kabaran su, sallar, kepenek), çobanın ocağı (düşmansız, ağaçlı), sayım ağılı (sayan el), devin sepeti.
// Sepet galerinin sonuna çıkarır; kapı o yandan açılır (kısayol). Bir kez uygulanır.
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const open = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);
const D = "objects/decor/", M = "objects/magara/";
const lore = (...lines) => `lines=PackedStringArray(${lines.map((l) => `"${l}"`).join(", ")})`;
o("# OT-139: bu dosyayı magara_ot139b.js üretir");
fill(0, 78, 195, 118, "S");
// Çukur: kapak koldan açılır, altında kuyu
["SuruTahta", "SuruDiken"].forEach((n) => o("remove " + n));
open(56, 68, 60, 78); fill(56, 70, 57, 70, "="); fill(59, 73, 60, 73, "="); fill(56, 76, 57, 76, "=");
add("SuruKapak", "objects/traps/false_ground", 58, 68, "columns=5", "by_foot=false", "one_way=false");
o("set SuruKolu bound=@SuruKapak"); o("set SuruKapisi opens_from=1");
o(`move Kulakli6 ${53 * 16 + 8} ${79 * 16}`); o(`move SuruKemik3 ${93 * 16} ${68 * 16}`);
// Peri pınarı
open(48, 74, 55, 78); open(17, 73, 47, 98); open(6, 74, 16, 78);
fill(36, 85, 38, 98, "S"); fill(17, 85, 21, 98, "S"); fill(28, 73, 29, 75, "S");
fill(46, 84, 47, 84, "="); fill(46, 82, 47, 82, "=");
[[24, 80], [33, 78], [42, 80], [43, 90], [25, 92], [33, 93]].forEach(([x, y]) => fill(x, y, x + 1, y, "r"));
add("Kepenek", M + "kepenek", 28, 79.6);
add("PinarSuyu", M + "pinar_suyu", 31.5, 85.6, "size=Vector2(496,210)", "cloak=@Kepenek");
add("Sal1", M + "sal", 43, 92, "water=@PinarSuyu"); add("Sal2", M + "sal", 33.3, 92, "water=@PinarSuyu", "drift=-148.0", "ferry=Vector2(-138,72)");
add("Sal3", M + "sal", 19.2, 84.7, "water=@PinarSuyu", "is_beached=true");
add("PinarDugumu1", M + "pinar_dugumu", 31.2, 87.6, 'seal_id="pinar_1"', "bound=@PinarSuyu"); add("PinarDugumu3", M + "pinar_dugumu", 44, 90.4, 'seal_id="pinar_3"', "bound=@PinarSuyu"); add("PinarDugumu4", M + "pinar_dugumu", 23.6, 91.4, 'seal_id="pinar_4"', "bound=@PinarSuyu");
add("PinarDugumu2", M + "pinar_dugumu", 25, 80.6, 'seal_id="pinar_2"', "bound=@PinarSuyu");
add("PinarBak", "objects/lore_spot", 50, 79, lore("Suyun ağzına çoban kepeneği gerilmiş. Altında biri soluk alıyor gibi.", "Keçenin kıvrımında tül kalmış. Dokuması insan işi değil."), 'flag="magara:pinar"');
add("YankiPinar", "objects/spirit/spirit_echo", 14.4, 78, 'line="Çoban kepeneğini attı, periyi tuttu. Suç bu suda başladı."');
[[51.6, 79, 1], [13, 79, 2]].forEach(([x, y, i]) => add("PinarMangal" + i, D + "brazier", x, y));
[[48.4, 79], [55, 79], [15.8, 79], [37.4, 85]].forEach(([x, y], i) => add("PinarMantar" + i, D + "glow_mushrooms", x, y));
[[41, 73], [33, 73], [23, 73], [19, 73]].forEach(([x, y], i) => add("PinarKok" + i, D + "sarkan_kok", x, y));
// İnen kuyu
open(6, 79, 11, 109); fill(6, 86, 8, 86, "="); fill(9, 93, 11, 93, "="); fill(6, 100, 8, 100, "=");
// Çobanın ocağı
open(6, 103, 36, 109);
add("OcakAtes", D + "campfire", 17.6, 110); add("AgacOcak", "objects/rest/kutlu_pinar", 23, 110, 'tree_id="magara_ocak"', 'guide_lines=PackedStringArray("Dev uyurken de sayar. Sayan göz değil, el.","Çoban burada ısınırdı. Suçunu da burada sakladı.","Yatağa sepetle çıkılır. İçine giren sayılmıştır.")');
add("YunYigini1", M + "yun_yigini", 13.6, 110); add("YunYigini2", M + "yun_yigini", 27.4, 110);
add("SuruResmi", M + "suru_resmi", 32.4, 108.6);
add("ResimBak", "objects/lore_spot", 32.4, 110, lore("Beş koyun, üstlerinde bir el. Birinin ayakları insan ayağı.", "Çizen sağ çıkmış. Nasıl çıktığını da çizmiş."), 'flag="magara:resim"');
// Sayım ağılı
open(37, 101, 85, 109);
[50, 63, 76].forEach((x, i) => add("AgilKapisi" + (i + 1), M + "agil_kapisi", x, 110));
add("SayimAgili", M + "sayim_agili", 36.5, 110, "size=Vector2(784,144)", "gates=[@AgilKapisi1,@AgilKapisi2,@AgilKapisi3]", 'agil_id="sayim"', "arena=@TepegozArena");
[43, 57, 70, 82].forEach((x, i) => add("AgilMangal" + (i + 1), D + "brazier", x, 110));
[47, 60, 73].forEach((x, i) => add("AgilPost" + (i + 1), D + "asili_post", x, 101));
[39, 53.4, 66.4, 79.4].forEach((x, i) => add("AgilKemik" + (i + 1), D + "bone_pile", x, 110));
add("SayimBak", "objects/lore_spot", 84, 110, lore("Eli yüne değdi mi saydı demektir. Kimi saydığına bakmaz.", "Han da taşları böyle sayardı: dokunur, adını sormazdı."), 'flag="magara:sayim"');
// Devin sepeti
open(86, 68, 89, 110);
add("DevSepeti", M + "dev_sepeti", 87.5, 110, "travel=Vector2(0,-672)", "arena=@TepegozArena");
fs.writeFileSync(__dirname + "/magara_ot139b.txt", out.join("\n") + "\n");
