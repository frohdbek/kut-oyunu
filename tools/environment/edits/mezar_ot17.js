// OT-16, OT-17: Kara Albastı'nın arenası Mezar Yolu'nun dibine iner, Oba'daki eski oda Sarı Albastı'nın olur → mezar_ot17.txt, oba_ot17.txt
// mezar_gn04.js'ten sonra uygulanır (o betik sahneyi baştan yazar)
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${y * 16} ${props.map(esc).join(" ")}`);
const L = "scale=Vector2(-1,1)", R = "scale=Vector2(1,1)";

o("# OT-17: bu dosyayı mezar_ot17.js üretir");
fill(0, 50, 34, 74, "S"); fill(35, 50, 119, 74, "#"); fill(26, 45, 103, 68, "S");
carve(28, 58, 43, 63); fill(30, 60, 35, 60, "r");          // Dibi: ağacın oyuğu
carve(38, 28, 41, 63);                                     // Salonun batı ucundan inen kuyu
for (let y = 31, i = 0; y <= 61; y += 3, i++) step(i % 2 ? 38 : 40, i % 2 ? 39 : 41, y);
carve(44, 48, 95, 63);                                     // Arena
for (const x of [50, 64, 78]) fill(x, 54, x + 8, 54, "r");
for (const x of [47, 61, 75, 89]) fill(x, 48, x, 63, "|");
carve(96, 59, 101, 63); carve(98, 42, 101, 63);            // Ardı: yukarı dönen yol, çürük tahtaların altındaki çukura çıkar
carve(84, 41, 101, 45); carve(84, 36, 87, 45); fill(84, 36, 87, 36, "=");
[[98, 99, 61], [100, 101, 58], [98, 99, 55], [100, 101, 52], [98, 99, 49], [86, 87, 43], [84, 85, 40], [86, 87, 38]].forEach((s) => step(...s));

o(`add AlbastiArena res://scenes/bosses/albasti/albasti_arena.tscn ${44 * 16} ${64 * 16}`);
add("AgacMezar", "objects/sacred_tree", 32, 64, 'tree_id="mezar_dibi"', 'guide_lines=PackedStringArray("Sarısı kaçar, karası kaçmaz. Aşağıda duran odur.", "Üç yüzü var. Sonuncusuna demir değmez, kutun değer.", "Al karısı ateşten korkar. Ocaklı kamın alazı onu da yakar.")');
add("CalinanCan", "objects/goods_pickup", 70, 64, 'goods=Resource("res://data/items/calinan_can.tres")', 'title="ÇALINAN CAN"', 'description="Kök düğümünü ruhunla çöz.  I: Heybe"', 'needs_flag="res://scenes/levels/oba/yagmalanmis_oba.tscn:albasti"');
add("KokDuvari", "objects/thorn_wall", 91, 31, "height=80.0");
add("KokDugumu", "objects/spirit/spirit_seal", 95, 29, 'seal_id="mezar_kok"', "bound=@KokDuvari", 'needs_item=Resource("res://data/items/calinan_can.tres")', 'refusal="Kök bırakmıyor. Çalınanı geri istiyor: can, Albastı\'nın avucunda."');
o(`add YankiKok res://scenes/objects/spirit/spirit_echo.tscn ${86 * 16} ${31 * 16 - 34} line="${esc("Canımı aldı, aşağı indirdi. Kuyu salonun batı ucunda. Canım dönmeden kök bırakmaz.")}"`);
// Kuyunun yerini boşaltanlar
const move = (n, x, y) => o(`move ${n} ${x * 16 + 8} ${y * 16}`);
move("KurutSalon", 48, 28); move("Kirik5", 45, 28);
const deco = (n, s, x, y, ...p) => add(n, "objects/decor/" + s, x, y, ...p);
deco("MangalKuyu", "brazier", 43, 28); deco("BalbalDip1", "balbal", 29, 64); deco("BalbalDip2", "balbal", 36, 64, L); deco("MangalDip", "brazier", 35, 64);
deco("KemikArena1", "bone_pile", 55, 64); deco("KemikArena2", "bone_pile", 68, 64, L); deco("KemikArena3", "bone_pile", 85, 64);
deco("KemikKuyu", "bone_pile", 40, 64); deco("MangalDonus", "brazier", 97, 64); deco("MantarDonus", "glow_mushrooms", 95, 46); deco("MantarDonus2", "glow_mushrooms", 89, 46);
[[39, 28, R], [46, 48, L], [54, 48, R], [66, 48, L], [73, 48, R], [86, 48, L], [93, 48, R], [92, 41, R], [99, 42, L]].forEach(([x, y, s], i) => deco("SarkanKokDip" + (i + 1), "sarkan_kok", x, y, s));
fs.writeFileSync(__dirname + "/mezar_ot17.txt", out.join("\n") + "\n");

out = []; o("# OT-16: bu dosyayı mezar_ot17.js üretir");
o("remove AlbastiArena"); o(`add SariArena res://scenes/bosses/sari_albasti/sari_arena.tscn 576 880`);
o('set Alazlama needs_flag="res://scenes/levels/oba/yagmalanmis_oba.tscn:sari_albasti"');
fs.writeFileSync(__dirname + "/oba_ot17.txt", out.join("\n") + "\n");
