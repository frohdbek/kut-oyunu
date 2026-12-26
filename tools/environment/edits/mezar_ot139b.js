// OT-139 (ikinci tur): Albastı'ya inen yol → mezar_ot139b.txt (mezar_cikinti'den sonra uygulanır)
// Eski arenanın yeri beşikler salonu olur; altında demirli oda, canların suyu, eşyalar koridoru ve yeni arena.
// Arenanın ardından canların kuyusuyla eski dönüş kuyusuna çıkılır.
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const post = (x, y0, y1) => fill(x, y0, x, y1, "|");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);
const M = "objects/mezar/", D = "objects/decor/";
const move = (name, x, y) => o(`move ${name} ${Math.round(x * 16 + 8)} ${y * 16}`);
const lore = (...lines) => `lines=PackedStringArray(${lines.map((l) => `"${l}"`).join(", ")})`;
o("# OT-139: bu dosyayı mezar_ot139b.js üretir");
fill(0, 75, 119, 124, "S"); fill(35, 69, 119, 74, "S");

// 1. Beşikler salonu (x44–93, zemin 64). Dönüş kuyusuyla arası kapı
fill(94, 48, 97, 63, "S"); carve(94, 60, 97, 63); fill(94, 64, 97, 64, "S");
carve(55, 64, 63, 67); step(55, 56, 66); step(62, 63, 66);
carve(72, 64, 85, 67); step(72, 73, 66); step(84, 85, 66);
add("Ninni", M + "ninni_salonu", 43.5, 64, "size=Vector2(736,256)");
add("Besik1", M + "sallanan_besik", 59, 48, "rope=250.0", "swing=44.0", "period=4.6");
add("Besik2", M + "sallanan_besik", 75.4, 48, "rope=250.0", "swing=38.0", "period=4.2", "phase=0.25");
add("Besik3", M + "sallanan_besik", 81.6, 48, "rope=250.0", "swing=38.0", "period=5.0", "phase=0.7");
[[47.5, 118, 0.1], [51.5, 150, 0.5], [58, 60, 0.3], [61.5, 84, 0.8], [91.5, 112, 0.9]].forEach((b, i) =>
	add("BesikSus" + (i + 1), M + "sallanan_besik", b[0], 48, "is_solid=false", `rope=${b[1]}.0`, `swing=${14 + i * 2}.0`, `period=${3.4 + i * 0.3}`, `phase=${b[2]}`, "z_index=-3", "modulate=Color(0.62,0.6,0.7,1)"));
// Üst kat: çıkışı saç tutar; saçın tarağına asılı beşiklerden gidilir
fill(88, 48, 89, 57, "S"); step(86, 87, 61); step(83, 84, 58); step(86, 87, 55);
add("Besik4", M + "sallanan_besik", 80.4, 48, "rope=112.0", "swing=36.0", "period=4.4");
add("Besik5", M + "sallanan_besik", 74.8, 48, "rope=112.0", "swing=36.0", "period=4.4", "phase=0.45");
add("Besik6", M + "sallanan_besik", 69.4, 48, "rope=112.0", "swing=30.0", "period=3.9", "phase=0.2");
step(62, 66, 55); add("SacBesik", M + "sac_perde", 88.5, 64);
add("Tarak", M + "sac_taragi", 63.6, 55, 'lever_id="mezar_tarak"', "bound=@SacBesik", "strand=PackedVector2Array(0,-26,-6,-70,30,-104,200,-100,372,-104,384,-60,392,44)");
add("BesikBak", "objects/lore_spot", 53, 64, lore("Beşiklerin içi boş, bezleri ılık.", "Boncukları tek tek kopmuş. Koruyan el çekilince ip de tutmamış."), 'flag="mezar:besik"');
add("YankiBesik", "objects/spirit/spirit_echo", 68, 62, 'line="Ninniyi ana söyler. Burada söyleyen ana değil."');
add("DonusKapisi", "objects/shortcut_gate", 95, 64, 'gate_id="mezar_donus"', "opens_from=1", 'old_flag="res://scenes/levels/oba/yagmalanmis_oba.tscn:albasti"');
[["KemikArena1", 58, 68], ["KemikArena2", 78, 68]].forEach((k) => move(...k));

// 2. Kuyu ve tırnaklı geçit (x64–93, zemin 79): duvarın ardından biri geçer
carve(90, 64, 93, 78); [[90, 91, 67], [92, 93, 70], [90, 91, 73], [92, 93, 76]].forEach((s) => step(...s));
carve(64, 73, 93, 78); fill(70, 75, 86, 75, "r"); post(69, 73, 78); post(88, 73, 78);
[[91.5, 77], [82, 77], [74, 76], [66, 77]].forEach((t, i) => add("Tirnak" + (i + 1), M + "tirnak_izi", t[0], t[1], `scale=Vector2(${i % 2 ? -1 : 1},1)`));
add("IzGecit", M + "albasti_izi", 84, 79, "zone=Rect2(-60,-90,120,100)", "route=PackedVector2Array(110,-88,-60,-92,-250,-88)", "time=3.0", 'end_sound=&"al_gulus"');
[["MangalGecit1", 90, 79], ["MangalGecit2", 79.5, 79], ["MangalGecit3", 68, 79]].forEach((m) => add(m[0], D + "brazier", m[1], m[2]));
add("Sarkit5", "objects/traps/stalactite", 76, 73); add("KemikGecit", D + "bone_pile", 73, 79);
// Demirci eşiği ardından bağlamış: düğüm tavandaki oyukta, süreli; alp eşiğe koşar
carve(76, 69, 82, 71); carve(78, 72, 80, 72);
add("DemirciPerdesi", "objects/spirit/spirit_veil", 62.5, 79, "size=Vector2(12,64)", "color=Color(0.95,0.42,0.2,1)");
add("DemirciDugumu", "objects/spirit/spirit_seal", 81.6, 70.6, 'seal_id="mezar_demirci"', "bound=@DemirciPerdesi", "hold_time=4.6");
add("EsikBak", "objects/lore_spot", 65, 79, lore("Kızgın demirle dağlanmış bir eşik. Demirci girince ardından bağlamış.", "Düğümü geride, tırnakların altında. Çözülünce uzun durmaz."), 'flag="mezar:esik"');
add("PatikGecit", M + "asili_patik", 85, 73); add("BilezikGecit", M + "asili_bilezik", 71, 73);

// 3. Demirli oda (x30–61, zemin 79): giremediği yer, ağaç, kısa yol kapağı
carve(62, 75, 63, 78); carve(36, 71, 61, 78); fill(52, 73, 59, 73, "r"); post(45, 71, 78); post(51, 71, 78); post(39, 71, 78);
add("Esik1", M + "demirli_esik", 60.5, 71); add("Esik2", M + "demirli_esik", 41.5, 71, "scale=Vector2(-1,1)");
add("AgacDemirli", "objects/rest/ardicli_mezar", 56.5, 79, 'tree_id="mezar_demirli"',
	`guide_lines=PackedStringArray("Demirin asılı olduğu yere giremez. Burada soluklan.", "Aldığı canı suya atar. Su saklar, ateş gösterir.", "Aşağıda kendi sesini duyarsan durma. Seninki değildir.")`);
add("OcakDemirli", D + "campfire", 52, 79);
add("DemirciYazi", "objects/lore_spot", 46.3, 79, lore("Duvara çekiçle kazınmış: «Demirci geldi!»", "Yedi kez yazılmış, her biri bir öncekinden alçakta. Sonuncusu bir çocuk boyunda."), 'flag="mezar:demirci"');
carve(47, 79, 50, 117); add("DemirKapak", "objects/traps/false_ground", 48.5, 79, "by_foot=false", "one_way=false", 'plate=Resource("res://assets/sprites/demir_kapak_lit.tres")');
step(49, 50, 79);
for (let y = 82, i = 0; y <= 115; y += 3, i++) step(i % 2 ? 49 : 47, i % 2 ? 50 : 48, y);

// 4. Canların suyu (x2–43, zemin 100)
carve(40, 79, 43, 83); carve(2, 84, 43, 99); [[40, 41, 82], [42, 43, 85], [40, 41, 88], [42, 43, 91], [40, 41, 94], [42, 43, 97]].forEach((s) => step(...s));
fill(31, 84, 33, 93, "S"); fill(13, 84, 14, 93, "S"); fill(7, 84, 8, 93, "S");
carve(19, 100, 30, 108); post(36, 84, 99); post(17, 84, 99); fill(23, 88, 28, 88, "r");
add("CanSuyu", "objects/traps/black_water", 24.5, 100, "size=Vector2(192,144)", "deep=Color(0.02,0.02,0.045,1)", "face=Color(0.08,0.09,0.19,1)", "shine=Color(0.45,0.5,0.8,1)");
add("SuTas1", "objects/traps/sinking_stone", 27, 100); add("SuTas2", "objects/traps/sinking_stone", 21.8, 100);
add("Can1", M + "can_isigi", 29.3, 104); add("Can2", M + "can_isigi", 21.6, 104.6);
add("SacPerde1", M + "sac_perde", 32, 100); add("SacPerde2", M + "sac_perde", 13, 100); add("SacPerde3", M + "sac_perde", 7, 100);
add("Kandil1", M + "can_kandili", 36.5, 100, "bound=@SacPerde1"); add("Kandil2", M + "can_kandili", 17.4, 100, "bound=@SacPerde2");
add("Kandil3", M + "can_kandili", 9, 100, "bound=@SacPerde3", "settles=true"); add("Kandil4", M + "can_kandili", 11.2, 100, "bound=@SacPerde3", "settles=true");
carve(9, 77, 12, 83); [[12, 12, 97], [9, 9, 94], [12, 12, 91], [9, 9, 88]].forEach((s) => step(...s)); add("Can3", M + "can_isigi", 10.2, 79);
add("SuBak", "objects/lore_spot", 34.8, 100, lore("Suyun dibinde bir şey atıyor. Balık değil.", "Almış, buraya atmış. Çanaklar boş, yakan olmamış."), 'flag="mezar:can_suyu"');
add("YankiSu", "objects/spirit/spirit_echo", 11, 98, 'line="Ardında bıraktığın ışık da yürür. Çağır, gelsin."');
[["TarakSu", "asili_tarak", 38.5, 84], ["PatikSu", "asili_patik", 29, 84], ["BilezikSu", "asili_bilezik", 19.5, 84]].forEach((h) => add(h[0], M + h[1], h[2], h[3]));
add("MantarSu1", D + "glow_mushrooms", 42, 100); add("MantarSu2", D + "glow_mushrooms", 15.2, 100);

// 5. Eşyalar koridoru (x2–50, zemin 118)
carve(2, 100, 6, 117); [[2, 4, 103], [5, 6, 106], [2, 4, 109], [5, 6, 112], [2, 4, 115]].forEach((s) => step(...s));
carve(34, 30, 37, 31); step(97, 97, 10); // Batı kuyusundan salona baş çarpmadan inilir; kök yarığının son zıplayışına pay
carve(2, 111, 50, 117); step(47, 48, 112); step(49, 50, 115); step(5, 6, 112); step(2, 4, 115); [12, 22, 32, 42].forEach((x) => post(x, 111, 117)); fill(14, 113, 20, 113, "r"); fill(34, 113, 40, 113, "r");
[14.5, 24.5, 35].forEach((x, i) => add("Esya" + (i + 1), M + "esya_yigini", x, 118, `scale=Vector2(${i % 2 ? -1 : 1},1)`));
[["patik", 9], ["tarak", 11], ["patik", 16.5], ["bilezik", 18.5], ["patik", 20.5], ["tarak", 26], ["patik", 28], ["patik", 30], ["bilezik", 34.5], ["patik", 36.5], ["patik", 38], ["patik", 39.5], ["tarak", 41], ["patik", 44.5], ["patik", 45.7]].forEach((h, i) =>
	add("Asili" + (i + 1), M + "asili_" + h[0], h[1], 111));
[[8, 116], [23.5, 115], [33, 116], [43.5, 115], [46.5, 116]].forEach((t, i) => add("TirnakDip" + (i + 1), M + "tirnak_izi", t[0], t[1], `scale=Vector2(${i % 2 ? -1 : 1},1)`));
add("EsyaBak", "objects/lore_spot", 17, 118, lore("Patikler eşlenmiş, küçükten büyüğe asılmış.", "Atmamış. Tek tek saymış."), 'flag="mezar:esya"');
add("EsyaBak2", "objects/lore_spot", 37, 118, lore("Hiçbirinde toz yok. En eskisi, kayının kesildiği yıldan.", "Dizinin ucunda boş bir ilmek duruyor."), 'flag="mezar:ilmek"');
[["MangalDip1", 13, 118], ["MangalDip2", 27, 118], ["MangalDip3", 41, 118]].forEach((m) => add(m[0], D + "brazier", m[1], m[2]));
add("IzDip1", M + "albasti_izi", 20, 118, "zone=Rect2(-40,-90,80,100)", "route=PackedVector2Array(-180,-96,60,-100,190,-96)", 'sound=&"al_soluk"', "sound_every=1.3", "time=3.2");
add("IzDip2", M + "albasti_izi", 38, 118, "zone=Rect2(-40,-90,80,100)", "route=PackedVector2Array(-60,-100,90,-100,220,-96)", "time=2.4", 'end_sound=&"al_gulus"');
add("Sagnak", M + "sac_sagnagi", 7.5, 118, "size=Vector2(600,112)", "fires=[@MangalDip1,@MangalDip2,@MangalDip3]");
o(`add DemirKol res://scenes/objects/lever.tscn ${44 * 16 + 8} ${118 * 16} lever_id="mezar_demirli" bound=@DemirKapak`);

// 6. Arena (x52–103, zemin 118)
carve(51, 111, 51, 117); carve(52, 102, 103, 117); [55, 69, 83, 97].forEach((x) => post(x, 102, 117)); [58, 72, 86].forEach((x) => fill(x, 108, x + 8, 108, "r"));
o("move AlbastiArena 832 1888"); move("CalinanCan", 78, 118); move("KemikArena3", 93, 118);
[["SarkanKokDip6", 86, 48], ["SarkanKokDip7", 92, 48]].forEach((k) => move(...k));
[62, 76, 90].forEach((x, i) => add("SarkanKokArena" + (i + 1), D + "sarkan_kok", x, 102));

// 7. Canların kuyusu (x106–117): Albastı ölünce yükselen canlarla çıkılır
carve(104, 112, 105, 117); carve(106, 56, 117, 117); carve(102, 60, 105, 63); fill(98, 64, 107, 64, "S"); fill(98, 60, 101, 63, "_"); fill(98, 60, 101, 63, "w"); step(98, 99, 61);
add("CanKuyusu", M + "can_kuyusu", 105.5, 118);
const L = [106, 109], R = [114, 117]; [[R, 109], [L, 100], [R, 91], [L, 82], [R, 73]].forEach(([s, y]) => fill(s[0], y, s[1], y, "S"));
[[L, 118], [R, 109], [L, 100], [R, 91], [L, 82], [R, 73]].forEach(([s, y], i) => { const right = s === L;
	add(`Yukselen${i * 2 + 1}`, M + "yukselen_can", right ? 111 : 112, y - 0.4, "rise=128.0", `phase=${(i * 0.37) % 1}`);
	if (i % 2) add(`Yukselen${i * 2 + 2}`, M + "yukselen_can", right ? 113 : 110, y - 4, "rise=112.0", `phase=${(i * 0.37 + 0.45) % 1}`); });
for (let i = 0; i < 6; i++) post(106 + (i % 2) * 11, 58 + i * 9, 63 + i * 9);
add("KuyuBak", "objects/lore_spot", 108, 118, lore("Kuyu ısınmış. Işıklar yukarı gidiyor, hiçbiri dönüp bakmıyor.", "Sayıları çok. Obanın ocaklarından da çok."), 'flag="mezar:donen_canlar"');
move("MangalDonus", 100, 118);
add("YankiKuyu", "objects/spirit/spirit_echo", 116, 71, 'line="Biri durdu, elimi tuttu. Sonra o da gitti."');
fs.writeFileSync(__dirname + "/mezar_ot139b.txt", out.join("\n") + "\n");
