// GN-04: Mezar Yolu → mezar_yolu.tscn (iskelet) ve mezar_gn04.txt; Oba ucu → oba_gn04.txt
// Albastı'nın arenasının ardı: mezar koridoru, tabanı çöken balballı salon, alt salon, köklerin sardığı yarık, Kara Orman
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${y * 16} ${props.map(esc).join(" ")}`);
const goods = (name, id, x, y, title, desc, ...more) => add(name, "objects/goods_pickup", x, y, `goods=Resource("res://data/items/${id}.tres")`, `title="${title}"`, `description="${desc}"`, ...more);

// Sahnenin iskeleti Tamu'nunkinden: katmanlar, oyuncu ve arayüz; karosuz
const ROOT = __dirname + "/../../../", KEEP = ["Tamu", "Background", "BackTiles", "Tiles", "Rocks", "Shade", "Lips", "Tops", "Bank", "Weeds", "Grass", "Air", "SpawnPoint", "Player", "HUD", "RestMenu", "DeathScreen", "PauseMenu"];
const blocks = fs.readFileSync(ROOT + "scenes/levels/tamu/tamu.tscn", "utf8").replace(/\r\n/g, "\n").split(/\n(?=\[)/);
const nodes = blocks.filter((b) => b.startsWith("[node") && KEEP.includes(b.match(/name="([^"]+)"/)[1])).map((b) => b.replace(/tile_map_data = .*\n/, ""));
const used = new Set([...nodes.join("\n").matchAll(/ExtResource\("([^"]+)"\)/g)].map((m) => m[1]));
const head = blocks.filter((b) => b.startsWith("[ext_resource") && used.has(b.match(/ id="([^"]+)"/)[1]));
let scene = ["[gd_scene format=4]\n", ...head.map((b) => b.trimEnd()), "", ...nodes.map((b) => b.trimEnd() + "\n")].join("\n")
	.replace('name="Tamu"', 'name="MezarYolu"').replace('"TAMU"', '"MEZAR YOLU"').replace("tamu/tamu_background", "oba/oba_background").replace("tamu_tileset", "oba_tileset").replace("kut_light = true\n", "")
	.replace(/\nambient = .*/, "\nambient = Color(0.84, 0.82, 0.94, 1)").replace(/deep_ambient = .*/, "deep_ambient = Color(0.84, 0.82, 0.94, 1)").replace(/moon_energy = .*/, "moon_energy = 0.0").replace(/ uid="[^"]+"/g, "");
fs.writeFileSync(ROOT + "scenes/levels/oba/mezar_yolu.tscn", scene);

o("# GN-04: bu dosyayı mezar_gn04.js üretir");
fill(0, 0, 34, 49, "S"); fill(35, 0, 119, 49, "#");
carve(0, 9, 34, 13); fill(8, 10, 16, 10, "r");            // Mezar koridoru
carve(35, 6, 70, 13); fill(40, 8, 48, 8, "r");             // Balballı salon
carve(50, 14, 53, 19); carve(67, 14, 70, 27);              // Çöken tabanın altı ve doğu kuyusu
carve(38, 20, 71, 27); fill(41, 22, 47, 22, "r");          // Alt salon
[[69, 70, 25], [67, 68, 22], [69, 70, 19], [67, 68, 16]].forEach((s) => step(...s));
carve(72, 25, 104, 30); fill(72, 29, 72, 30, "#"); fill(73, 30, 73, 30, "#"); // Çürük geçit
carve(82, 31, 87, 35); step(86, 87, 33);
carve(70, 33, 81, 35); carve(44, 33, 69, 41); fill(67, 39, 69, 41, "#"); fill(52, 35, 60, 35, "r"); // Kırılan duvarın ardı: ana ile çocuğun mezarı
carve(88, 5, 104, 30); fill(88, 5, 89, 15, "#"); fill(88, 19, 89, 24, "#"); // Kök yarığı
carve(78, 15, 87, 24); carve(73, 15, 77, 18);              // Kamın oyuğu ve önündeki boşluk
[[98, 104, 28], [88, 95, 25], [98, 104, 22], [90, 94, 19], [97, 104, 16], [90, 94, 13]].forEach(([a, b, y]) => fill(a, y, b, y, "#"));
carve(97, 5, 119, 9); fill(97, 10, 104, 10, "#");          // Orman'ın altı

// Geçitler
step(96, 97, 22); // Düşeni yarı yolda tutar; batısı açık, aşağı inilir
add("ExitToOba", "objects/level_exit", 2.5, 14, 'target_level="res://scenes/levels/oba/yagmalanmis_oba.tscn"', 'exit_id="oba_mezar"', "arrival_offset=Vector2(52,0)", "mouth_length=48.0", "mouth_height=80.0");
add("ExitToForest", "objects/level_exit", 116.5, 10, 'target_level="res://scenes/levels/orman/kara_orman.tscn"', 'exit_id="mezar_orman"', "arrival_offset=Vector2(-44,0)", "mouth_length=48.0", "mouth_height=80.0");
o(`move SpawnPoint ${7 * 16} ${14 * 16}`); o(`move Player ${7 * 16} ${14 * 16}`);

// Tuzaklar
add("Sarkit1", "objects/traps/stalactite", 17, 9); add("Sarkit2", "objects/traps/stalactite", 77, 25);
o(`add CokenTaban res://scenes/objects/traps/false_ground.tscn ${52 * 16} ${14 * 16} columns=4`);
add("CurukTahta1", "objects/traps/rotten_plank", 83, 31); add("CurukTahta2", "objects/traps/rotten_plank", 86, 31);
add("Kapan1", "objects/traps/jaw_trap", 102, 10);

// Bulmacalar: kırılan duvar, ruhla uzayan kök köprü
add("AnaDuvari", "objects/walls/breakable_wall", 76, 36, 'wall_id="mezar_ana"', "size=Vector2(16,48)", "stone=Color(0.2,0.17,0.23,1)", "mortar=Color(0.09,0.07,0.11,1)");
o(`add KamKoprusu res://scenes/objects/spirit/root_bridge.tscn ${83 * 16} ${19 * 16}`);
o(`add KamDugumu res://scenes/objects/spirit/spirit_seal.tscn ${78 * 16} ${17 * 16} seal_id="mezar_kopru" bound=@KamKoprusu`);

// Düşmanlar
add("Uzut1", "enemies/uzut/uzut", 26, 13.5); add("KalkanliGolge1", "enemies/kalkanli_golge/kalkanli_golge", 60, 14);
add("KaraGolge1", "enemies/kara_golge/kara_golge", 46, 28, "start_facing=1"); add("KaraGolge2", "enemies/kara_golge/kara_golge", 60, 28);
add("Uzut2", "enemies/uzut/uzut", 55, 41.5); add("Uzut3", "enemies/uzut/uzut", 97, 30.5); add("Arcura1", "enemies/arcura/arcura", 106, 10);

// Ödüller
goods("KurutSalon", "kurut", 40, 28, "KURUT", "Ölünün yol azığı.  I: Heybe", 'pickup_flag="sarf:mezar_kurut"', "amount=2");
goods("MerhemAna", "merhem", 47, 42, "DAĞ ÇİÇEĞİ MERHEMİ", "Beşiğin yanında duruyordu.  I: Heybe", 'pickup_flag="sarf:mezar_merhem"', "amount=2");
goods("PoladKam", "kara_polad", 74, 19, "KARA POLAD", "Demirci ister.  I: Heybe", 'pickup_flag="polad:mezar"');

// Yankılar
const echo = (n, x, y, line) => o(`add ${n} res://scenes/objects/spirit/spirit_echo.tscn ${Math.round(x * 16)} ${y * 16 - 18} line="${esc(line)}"`);
echo("YankiYol", 12, 14, "Bu yol ölüler içindi. Sen dirisin, yine de bizimle yürüyorsun.");
echo("YankiAna", 50, 42, "Oğlumu yanıma koydular. Umay elini çekeli uyumuyor.");
echo("YankiKam", 92, 19, "Davulumu parçalayıp köke astılar, beni dibine yatırdılar. Kök çürüyor, duyuyorum.");

// Çevre
const deco = (n, s, x, y, ...p) => add(n, "objects/decor/" + s, x, y, ...p), L = "scale=Vector2(-1,1)", R = "scale=Vector2(1,1)";
[[9, 14], [15, 14], [21, 14], [31, 14], [39, 14], [44, 14], [57, 14], [64, 14], [43, 28], [64, 28]].forEach(([x, y], i) => deco("Balbal" + (i + 1), "balbal", x, y, i % 2 ? L : R));
[[6, 14], [33, 14], [47, 14], [62, 14], [53, 28], [75, 31], [65, 39 + 3]].forEach(([x, y], i) => deco("Mangal" + (i + 1), "brazier", x, y));
[[28, 14], [57, 28], [80, 31], [49, 42], [61, 42]].forEach(([x, y], i) => deco("Kemik" + (i + 1), "bone_pile", x, y));
[[91, 31], [101, 31], [103, 22], [92, 13], [110, 10]].forEach(([x, y], i) => deco("Mantar" + (i + 1), "glow_mushrooms", x, y));
deco("Kutuk1", "stump", 109, 10); deco("Kutuk2", "stump", 104, 31, L);
deco("KirikDavul", "kirik_davul", 76, 15);
[[81, 15, R], [90, 5, L], [95, 5, R], [100, 11, L], [103, 5, R], [108, 5, L], [93, 14, R], [101, 17, R], [92, 20, L], [65, 6, R], [55, 33, L]].forEach(([x, y, s], i) => deco("SarkanKok" + (i + 1), "sarkan_kok", x, y, s));
[[11, 14], [30, 14], [36, 14], [66, 14], [39, 28], [66, 28], [79, 31], [46, 42], [63, 42], [100, 31], [58, 14], [51, 28], [54, 42]].forEach(([x, y], i) => add("Kirik" + (i + 1), "objects/breakables/breakable", x, y, `data=Resource("res://data/breakables/${["comlek", "kemik"][i % 2]}.tres")`));
fs.writeFileSync(__dirname + "/mezar_gn04.txt", out.join("\n") + "\n");

// Oba: merdivenin yerine düz mezar koridoru
out = []; o("# GN-04: bu dosyayı mezar_gn04.js üretir");
o("remove ArenaMerdiveni"); o("remove @StaticBody2D@2"); o("remove @Node2D@3"); o("remove ExitToForest"); o("remove Balbal14");
fill(88, 37, 118, 54, "S"); fill(88, 37, 118, 54, ","); fill(88, 50, 111, 54, "_"); fill(88, 50, 111, 54, "w"); fill(93, 51, 99, 51, "r");
add("ExitToMezar", "objects/level_exit", 108, 55, 'target_level="res://scenes/levels/oba/mezar_yolu.tscn"', 'exit_id="oba_mezar"', "arrival_offset=Vector2(-44,0)", "mouth_length=56.0", "mouth_height=80.0");
deco("Balbal14", "balbal", 92, 55); deco("Balbal15", "balbal", 101, 55, L); deco("MangalMezar", "brazier", 96, 55);
// Doğu ucunun işareti (OBA-07): hanın sefer yolu
deco("TugDogu", "tug", 175, 20); deco("BalbalDogu", "balbal", 182, 20);
add("TugDoguLore", "objects/lore_spot", 175, 20, `lines=PackedStringArray("Tuğun ucu doğuya bakıyor. Boy bu yoldan sefere çıkardı.", "Giden atların izi derin. Dönenlerin izi yok.")`);
fs.writeFileSync(__dirname + "/oba_gn04.txt", out.join("\n") + "\n");
