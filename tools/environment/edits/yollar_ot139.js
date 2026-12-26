// OT-139: bosslar arası kısa yolları uzatan bölümler → orman_ot139.txt, magara_ot139.txt, tamu_ot139.txt
// Her birinde bir keşif, bir gizli yer, bir kısa yol ve bir hikâye izi vardır.
const fs = require("fs"); let out;
const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);
const at = (name, scene, px, py, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${px} ${py} ${props.map(esc).join(" ")}`);
const move = (n, x, y) => o(`move ${n} ${x * 16 + 8} ${y * 16}`);
const set = (n, ...props) => o(`set ${n} ${props.map(esc).join(" ")}`);
const save = (name, body) => { out = ["# OT-139: bu dosyayı yollar_ot139.js üretir"]; body(); fs.writeFileSync(`${__dirname}/${name}_ot139.txt`, out.join("\n") + "\n"); };

// Kara Orman: dikenlerin düğümü köklerindedir. Batı kuyusundan inilir, dipteki kol doğu kuyusunun kapağını düşürür.
save("orman", () => {
	carve(176, 24, 181, 41); [[176, 178, 27], [179, 181, 30], [176, 178, 33], [179, 181, 36], [176, 178, 39]].forEach((s) => step(...s));
	carve(182, 36, 213, 41); fill(184, 38, 187, 38, "r"); fill(203, 38, 207, 38, "r");
	carve(189, 42, 196, 45); step(189, 189, 44); step(196, 196, 44);
	carve(199, 24, 204, 35); [[199, 201, 27], [202, 204, 30], [199, 201, 33], [202, 204, 36], [199, 201, 39]].forEach((s) => step(...s));
	carve(166, 38, 174, 41); carve(175, 39, 175, 41);
	at("KokKapak", "objects/traps/false_ground", 202 * 16, 24 * 16, "by_foot=false", "one_way=false", "columns=6");
	add("KapakKolu", "objects/lever", 208, 42, 'lever_id="orman_kapak"', "bound=@KokKapak");
	o(`move SealThorns ${212 * 16} ${39 * 16}`);
	set("SpiritEcho3", 'line="Yedi ağız, tek soluk. Dikenin düğümü kökündedir, kökü aşağıda."');
	add("GaleriTahta1", "objects/traps/rotten_plank", 191, 42); add("GaleriTahta2", "objects/traps/rotten_plank", 194, 42);
	add("GaleriDiken1", "objects/traps/spikes", 191, 46); add("GaleriDiken2", "objects/traps/spikes", 194, 46);
	add("GaleriDuvar", "objects/walls/breakable_wall", 175, 42, 'wall_id="orman_kok"', "size=Vector2(16,48)", "stone=Color(0.17,0.19,0.18,1)", "mortar=Color(0.08,0.09,0.09,1)");
	add("GaleriMerhem", "objects/goods_pickup", 169, 42, 'goods=Resource("res://data/items/merhem.tres")', "amount=2", 'pickup_flag="merhem:orman_kok"');
	add("KayinKoku", "objects/lore_spot", 172, 42, 'lines=PackedStringArray("Ak bir kök. Obanın kayınından buraya kadar uzanmış.", "Ucu kurumuş. Kesildiği gün, burada da duyulmuş.")', 'flag="orman:kayin_koku"');
	add("GaleriYanki", "objects/spirit/spirit_echo", 186, 40, 'line="Üstte orman susar. Altta kök konuşur."');
	add("Arcura8", "enemies/arcura/arcura", 185, 42); add("Arcura9", "enemies/arcura/arcura", 204, 42);
	add("KalkanliGolge4", "enemies/kalkanli_golge/kalkanli_golge", 199, 42); add("Kormos1", "enemies/kormos/kormos", 189, 39);
	[["GaleriKutuk1", 187, 42], ["GaleriKutuk2", 202, 42]].forEach((k) => add(k[0], "objects/decor/stump", k[1], k[2]));
	[["GaleriMantar1", 182, 42], ["GaleriMantar2", 198, 42], ["GaleriMantar3", 210, 42], ["GaleriMantar4", 167, 42]].forEach((k) => add(k[0], "objects/decor/glow_mushrooms", k[1], k[2]));
	[["GaleriKok1", 183, 36], ["GaleriKok2", 192, 36], ["GaleriKok3", 206, 36], ["GaleriKok4", 211, 36], ["GaleriKok5", 170, 38]].forEach((k) => add(k[0], "objects/decor/sarkan_kok", k[1], k[2]));
});

// Tepegöz'ün Mağarası: yatağın kuyusunu taş kapak tutar. Batıdaki kuyudan sürünün gömüldüğü galeriye inilir, yatağın dibine çıkılır.
save("magara", () => {
	at("YatakKapagi", "objects/traps/false_ground", 99 * 16 + 8, 54 * 16, "by_foot=false", "one_way=false", "columns=3");
	carve(46, 54, 49, 67); [[46, 47, 57], [48, 49, 60], [46, 47, 63], [48, 49, 66]].forEach((s) => step(...s));
	carve(50, 62, 97, 67);
	carve(64, 58, 76, 61); step(66, 73, 62); step(74, 76, 65);          // Kolun durduğu sergen
	fill(82, 62, 87, 63, "S");                                          // Kapının boğazı
	carve(56, 68, 60, 70); step(56, 56, 69); step(60, 60, 69);          // Çukur
	carve(38, 64, 44, 67); carve(45, 65, 45, 67);                       // Saklı ağıl
	fill(52, 64, 54, 64, "r"); fill(89, 65, 94, 65, "r"); fill(68, 60, 72, 60, "r");
	add("SuruKapisi", "objects/shortcut_gate", 84, 68, 'gate_id="suru_kapisi"', "opens_from=0");
	add("SuruKolu", "objects/lever", 67, 62, 'lever_id="magara_suru"', "bound=@SuruKapisi");
	add("KapakKolu", "objects/lever", 95, 68, 'lever_id="magara_yatak"', "bound=@YatakKapagi");
	add("SuruTahta", "objects/traps/rotten_plank", 58, 68);
	add("SuruDiken", "objects/traps/spikes", 58, 71);
	add("SuruDuvar", "objects/walls/breakable_wall", 45, 68, 'wall_id="magara_suru"', "size=Vector2(16,48)");
	add("SuruMerhem", "objects/goods_pickup", 40, 68, 'goods=Resource("res://data/items/merhem.tres")', "amount=2", 'pickup_flag="merhem:magara_suru"');
	add("SuruCentik", "objects/lore_spot", 53, 68, 'lines=PackedStringArray("Duvarda iki sıra çentik. Biri koyunların, öbürü insanların.", "Koyun sırası daha uzun. İnsan sırası daha derin kazınmış.")', 'flag="magara:suru_centigi"');
	add("CobanDegnegi", "objects/lore_spot", 42, 68, 'lines=PackedStringArray("Bir çoban değneği. Sürüsünü buraya saklamış, kapıyı içeriden örmüş.", "Sürü kurtulmuş mu, belli değil. Çoban çıkmamış.")', 'flag="magara:coban"');
	add("SuruYanki", "objects/spirit/spirit_echo", 91, 66, 'line="Her gün sayıldık. Sayanın karnı doymadı."');
	move("Kulakli3", 54, 54); move("DevKaburga2", 53, 54);
	add("Kulakli5", "enemies/kulakli/kulakli", 63, 68); add("Kazanci5", "enemies/kazanci/kazanci", 78, 68); add("Kulakli6", "enemies/kulakli/kulakli", 91, 68);
	add("AbasiOkcu3", "enemies/abasi_okcu/abasi_okcu", 72, 62);
	[["SuruSarkit1", 70, 58], ["SuruSarkit2", 80, 62], ["SuruSarkit3", 53, 62]].forEach((k) => add(k[0], "objects/traps/stalactite", k[1], k[2]));
	[["SuruKemik1", 61, 68], ["SuruKemik2", 76, 68], ["SuruKemik3", 89, 68], ["SuruKemik4", 39, 68]].forEach((k) => add(k[0], "objects/decor/bone_pile", k[1], k[2]));
	[["SuruMangal1", 51, 68], ["SuruMangal2", 80, 68], ["SuruMangal3", 93, 68]].forEach((k) => add(k[0], "objects/decor/brazier", k[1], k[2]));
});

// Tamu: otağa inen basamakların başı sürgülü. Yol adakların odasından dolanır, kapı otağ yanından açılır.
save("tamu", () => {
	fill(75, 74, 78, 79, "_"); fill(75, 74, 78, 79, "#");
	add("OtagSurgusu", "objects/shortcut_gate", 76, 84, 'gate_id="otag_surgusu"', "opens_from=1", 'old_flag="res://scenes/levels/tamu/tamu.tscn:erlik_han"',
		'locked_lines=PackedStringArray("Kapı öbür yandan sürgülü.", "Han buradan inmemiş. Batıda bir kuyu var, adaklar oradan inmiş.")');
	move("Balbal4", 72, 84);
});
