// GN-02: Bayterek'in Dalları'nın 110 × 170 karoluk haritasını yazar → bayterek_gn02.txt (node tools/environment/edits/bayterek_gn02.js)
// Aşağıdan yukarıya: kök dibi, gövdenin içi, bulut ve yıldırım, kaz geçidi, Demir Kazık, ay dalı, güneş dalı, yuva
const fs = require("fs"), out = [], o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const bough = (x0, x1, y, deep = 2) => fill(x0, y, x1, y + deep - 1, "S");
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);
const move = (name, x, y) => o(`move ${name} ${Math.round(x * 16 + 8)} ${y * 16}`);
const goods = (name, id, x, y, title, desc, ...more) => add(name, "objects/goods_pickup", x, y, `goods=Resource("res://data/items/${id}.tres")`, `title="${title}"`, `description="${desc}"`, ...more);

o("# GN-02: bu dosyayı bayterek_gn02.js üretir");
for (const n of ["Kuzgun1", "Kuzgun2", "Kuzgun3", "Kuzgun4", "KaraKiz1", "KaraKiz2", "Hollotuk1", "Hollotuk2", ...Array.from({ length: 12 }, (_, i) => "Kirik" + (i + 1))]) o("remove " + n);
fill(0, 0, 109, 169, ".");

// Kök dibi ve gövdenin içi: dokuz kertik, aralarında basamaklar
fill(0, 164, 109, 169, "#");
fill(30, 112, 33, 158, "S"); fill(64, 112, 67, 158, "S"); fill(34, 112, 63, 163, "w"); fill(30, 159, 33, 163, "w"); fill(64, 159, 67, 163, "w");
for (const [x, y, h] of [[42, 150, 4], [60, 145, 4], [38, 139, 4], [59, 132, 4], [37, 127, 4], [59, 120, 4], [47, 115, 3]]) fill(x, y, x, y + h - 1, ","); // Kabuktaki ince yarıklar
[2, 3, 1, 2, 4, 4, 2, 1, 3, 2, 1, 1, 3, 4, 2, 2, 1, 3, 2, 4, 3, 1, 2].forEach((h, i) => fill(41 + i, 112 - h, 41 + i, 111, "w")); // Kırık gövdenin ağzı
[158, 146, 134, 122].forEach((y) => fill(34, y, 41, y, "S")); [152, 140, 128, 116].forEach((y) => fill(56, y, 63, y, "S")); fill(34, 110, 40, 111, "S");
[161, 155, 143, 131, 119].forEach((y) => step(44, 53, y)); step(44, 53, 113); step(54, 59, 111);

// Bulut ve yıldırım
bough(14, 33, 112); bough(64, 104, 112); fill(34, 112, 40, 112, "S");
bough(78, 96, 100); bough(40, 66, 100);
// Kaz geçidi
bough(14, 30, 91); bough(88, 106, 91);
// Demir Kazık
step(100, 103, 88); step(104, 107, 85); step(100, 103, 82);
bough(74, 98, 79); bough(14, 51, 79); step(54, 70, 87); step(69, 71, 84); step(71, 73, 81);
// Ay dalı
step(18, 21, 76); bough(34, 62, 64); bough(84, 104, 61); bough(14, 20, 65);
// Güneş dalı
step(100, 103, 58); step(104, 107, 55); step(100, 103, 52);
bough(62, 98, 49); bough(24, 55, 49); bough(14, 36, 56); fill(34, 51, 36, 55, "S"); fill(24, 51, 33, 55, "w"); step(17, 19, 53); step(20, 22, 51);
// Yuvaya çıkış ve yuva
step(18, 21, 46); step(23, 26, 43); bough(28, 44, 40);
[[46, 49, 37], [51, 54, 34], [46, 49, 31], [51, 54, 28], [46, 49, 25], [51, 54, 22], [47, 51, 19]].forEach((s) => step(...s));
bough(20, 45, 16, 3); bough(54, 77, 16, 3); step(46, 53, 16); bough(78, 84, 17, 3); bough(85, 92, 18, 3); bough(93, 109, 19, 3);

// Geçitler, ağaçlar
o(`move ExitToYazi 24 ${164 * 16}`); o(`move SpawnPoint 200 ${164 * 16}`); o(`move Player 200 ${164 * 16}`);
o(`move ExitToYerUcu ${109 * 16 - 8} ${19 * 16}`); o(`move KokEsigi ${106 * 16} ${19 * 16}`);
move("TreeFifth", 93, 79); move("Tugrul", 36, 33); move("KartalTuyu", 38, 40);
o(`set TreeFifth guide_lines=${esc('PackedStringArray("Dokuz kertik çıktın. Kamlar burada soluklanır, sonra göğe ad sorar.", "Yayuçı dokur. Kopan ipliği o da bağlayamaz.", "Cevabı bende arama. Aşağıda, ölülerin dilinde.")')}`);
add("TreeSun", "objects/sacred_tree", 94, 49, 'tree_id="bayterek_gunes"', 'guide_lines=PackedStringArray("Buradan öte gölgeden gölgeye. Işık da yakar, karanlık gibi.", "Yuvada bir ana var. Yavrularının boynundaki düğümü boyun bağladı.", "Düğümü çözmek yetmez, koyacak yer ister. Surete bırak.")');
add("Katlar", "levels/bayterek/katlar", 0, 0);

// Tehlikeler
[149, 137, 125].forEach((y, r) => [45.5, 48.5, 51.5].forEach((x, i) => add("CurukKertik" + (r * 3 + i + 1), "objects/traps/rotten_plank", x, y)));
add("CurukDal", "objects/traps/rotten_plank", 58.5, 49);
[[100, 109], [104, 106], [100, 103], [74.5, 100], [69.5, 100], [36, 97], [32, 94]].forEach(([x, y], i) => add("Bulut" + (i + 1), "objects/bayterek/cloud_step", x, y));
[[73, 112, 0], [82, 112, 0.9], [91, 112, 1.8], [90, 100, 0.4], [81, 100, 1.5], [60, 100, 0.2], [50, 100, 1.2]].forEach(([x, y, p], i) => add("Yildirim" + (i + 1), "objects/bayterek/lightning_mark", x, y, `phase=${p.toFixed(1)}`, ...(y === 112 ? ["height=160.0"] : [])));
add("Yel1", "objects/bayterek/wind_zone", 70, 104, "size=Vector2(512,132)", "push=-62.0"); add("Yel2", "objects/bayterek/wind_zone", 41, 92, "size=Vector2(400,132)", "push=58.0", "phase=2.0");
add("YelDugumu", "objects/bayterek/wind_zone", 17, 104, "size=Vector2(272,132)", "push=230.0", "rest_time=0.0", 'knot_id="bayterek_bati"', "knot_at=Vector2(168,104)", "streaks=34");
add("DemirKazik", "objects/bayterek/pole_wheel", 62, 79, "radius=Vector2(112,52)");
const moon = (n, list, ...p) => list.forEach(([x, y, ph], i) => add(n + (i + 1), "objects/bayterek/moon_step", x, y, `phase=${ph.toFixed(1)}`, ...p));
moon("AyBasamak", [[23, 73, 0], [27, 70, 4.6], [31, 67, 3.9], [65, 63, 0], [70, 62, 4.6], [75, 62, 3.9], [80, 61, 3.2]]);
moon("AyGizli", [[29, 65, 0], [24, 65, 2.4]], "lit_time=0.9", "dark_time=2.6", "blink_time=0.4");
add("AyBulutu", "objects/bayterek/moon_cloud", 25, 60, 'steps=[@AyGizli1,@AyGizli2]');
add("GunesAlani", "objects/bayterek/sun_zone", 23.5, 41, `size=Vector2(${64 * 16},136)`, "grace=1.2", 'first_words="Işık burada yakar. Gölgeden gölgeye."');
[[84, 80], [74, 80], [65, 80], [53, 72], [30, 96]].forEach(([x, w], i) => add("Golge" + (i + 1), "objects/bayterek/shade", x, 49, `size=Vector2(${w},92)`));
add("GolgeDali", "objects/bayterek/shade", 43, 49, "size=Vector2(112,92)", "is_furled=true");

// Ruhun işleri
const seal = (n, id, x, y, bound, ...p) => add(n, "objects/spirit/spirit_seal", x, y, `seal_id="${id}"`, `bound=@${bound}`, ...p);
add("GokKazi", "objects/bayterek/goose_ride", 33.5, 91, "travel=Vector2(816,0)");
seal("KazDugumu", "gok_kazi", 36, 86, "GokKazi");
add("KazInis", "objects/bayterek/goose_ride", 9, 79, `travel=Vector2(0,${83 * 16})`, "speed=175.0");
seal("KazInisDugumu", "kaz_inis", 9, 73, "KazInis");
seal("AyDugumu", "ay_bulutu", 27, 60.5, "AyBulutu", "hold_time=11.0");
seal("GolgeDugumu", "golge_dali", 44, 43.5, "GolgeDali", "hold_time=9.0");
add("BulutKapi", "objects/bayterek/cloud_gate", 26, 79, 'gate_id="yayuci_kapisi"');
add("Yayuci", "npcs/yayuci/yayuci", 36, 79, "bound=@BulutKapi");
add("KovukDuvari", "objects/walls/breakable_wall", 23.5, 56, 'wall_id="gurz_kovugu"', "size=Vector2(16,80)", "stone=Color(0.78,0.75,0.72)", "mortar=Color(0.4,0.37,0.38)");

// Düşmanlar
const foe = (id, name, list) => list.forEach(([x, y], i) => add(name + (i + 1), `enemies/${id}/${id}`, x, y));
foe("kuzgun", "Kuzgun", [[48, 152], [42, 139], [57, 121], [22, 105], [60, 85], [62, 71], [70, 42], [39, 42]]);
foe("hollotuk", "Hollotuk", [[86, 112], [84, 100], [55, 100], [47, 49]]);
foe("kara_kiz", "KaraKiz", [[23, 86], [47, 60], [73, 57], [94, 57]]);
foe("uzut", "Uzut", [[55, 64], [98, 61]]);

// Ödüller
add("BoriCagrisi", "objects/spell_pickup", 30, 79, 'spell=Resource("res://data/spells/bori_cagrisi.tres")', 'title="BÖRİ ÇAĞRISI"', 'description="Soyunu bildin; o da seni.  I: Heybe, Kam"', 'needs_flag="yayuci"');
add("KamElbisesi", "objects/asili_elbise", 18, 79);
add("Gurz", "objects/planted_gurz", 31, 56);
add("TilsimAy", "objects/spirit/tin_relic", 16, 65, 'relic_id="bayterek_ay"', 'title="ATA TILSIMI"', 'description="Ayın önünü açan bir kamdan kalma. Tin arttı."');
goods("PoladBayterek", "kara_polad", 15, 112, "KARA POLAD", "Yelin sakladığı demir.  I: Heybe", 'pickup_flag="polad:bayterek"');
goods("ArdicKertik", "ardic", 61, 140, "ARDIÇ TÜTSÜSÜ", "Kertiğe sıkıştırılmış.  I: Heybe", 'pickup_flag="sarf:bayterek_ardic"', "amount=2");
goods("MerhemBulut", "merhem", 95, 100, "DAĞ ÇİÇEĞİ MERHEMİ", "Bulutun ıslattığı bez içinde.  I: Heybe", 'pickup_flag="sarf:bayterek_merhem"', "amount=2");
goods("KurutKaz", "kurut", 15, 91, "KURUT", "Kazın önüne bırakılmış.  I: Heybe", 'pickup_flag="sarf:bayterek_kurut"', "amount=2");
goods("KakEtAy", "kak_et", 103, 61, "KAK ET", "Ay ışığında kurumuş.  I: Heybe", 'pickup_flag="sarf:bayterek_kak_et"', "amount=2");

// Yankılar: ilk üçü Yayuçı'nın sorularının cevabıdır
const echo = (n, x, y, line) => o(`add ${n} res://scenes/objects/spirit/spirit_echo.tscn ${Math.round(x * 16)} ${y * 16 - 14} line="${esc(line)}"`);
echo("YankiKertik", 38, 134, "Doğmadan önce hepimiz bu dalların arasında kuştuk. Kimimiz inmek istemedi.");
echo("YankiBulut", 93, 112, "Boyumuzu mağarada bir kurt emzirdi. Gök gürleyince çocuklar hâlâ ona sığınır.");
echo("YankiKaz", 21, 91, "Kökü düşman kesmedi. Borcu olan kesti; kendi hanımız.");
echo("YankiKazik", 80, 79, "Gök bu demirin çevresinde döner. Çakan usta bile gevşediğini söylüyor.");
echo("YankiAy", 41, 64, "Ay her gece biraz daha yeniyor. Ülgen sarıyor, yetişemiyor.");
echo("YankiGunes", 72, 49, "Güneş kimseye kızmaz. Gölgesini satan yanar.");
echo("YankiYuva", 32, 40, "Kuş yukarıda bekliyor. Seni değil, hanını.");

// Çevre
[[18, 112, 1], [101, 112, -1], [66, 112, 1], [44, 100, 1], [93, 100, -1], [26, 91, 1], [92, 91, 1], [104, 91, -1], [85, 79, 1], [45, 79, -1], [17, 79, 1], [37, 64, 1], [60, 64, -1], [88, 61, 1], [96, 49, -1], [41, 40, -1]]
	.forEach(([x, y, s], i) => add("Yaprak" + (i + 1), "objects/decor/yaprak_tac", x, y - 5, `scale=Vector2(${s * (0.8 + (i % 3) * 0.15)},${0.8 + (i % 3) * 0.15})`));
[[18, 164], [26, 164], [72, 164], [84, 164], [97, 164], [58, 152], [37, 146], [60, 128], [70, 112], [88, 112], [99, 112], [29, 112], [80, 100], [63, 100], [43, 100], [18, 91], [28, 91], [90, 91], [103, 91], [78, 79], [88, 79], [48, 79], [41, 79], [20, 79], [44, 64], [58, 64], [87, 61], [68, 49], [89, 49], [28, 49], [37, 49], [43, 40]]
	.forEach(([x, y], i) => add("Kirik" + (i + 1), "objects/breakables/breakable", x, y, `data=Resource("res://data/breakables/${i % 2 ? "yuva" : "dal"}.tres")`));

fs.writeFileSync(__dirname + "/bayterek_gn02.txt", out.join("\n") + "\n");
