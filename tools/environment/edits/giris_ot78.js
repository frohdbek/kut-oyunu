// OT-78: Gözcü Sırtı → gozcu_sirti.tscn (iskelet) ve giris_ot78.txt. Odaların sütunları gozcu_sirti.gd içindeki COLUMN ile aynıdır.
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const esc = (s) => s.replace(/ /g, "\\s").replace(/\n/g, "\\n");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);

// Sahnenin iskeleti Yer Ucu'nunkinden: katmanlar, oyuncu ve arayüz; karosuz
const ROOT = __dirname + "/../../../", KEEP = ["YerUcu", "Background", "BackTiles", "Tiles", "Rocks", "Shade", "Lips", "Tops", "Bank", "Weeds", "Grass", "Air", "SpawnPoint", "Player", "HUD", "RestMenu", "DeathScreen", "PauseMenu", "HorseZone", "BozAt", "Birds1"];
const blocks = fs.readFileSync(ROOT + "scenes/levels/yer_ucu/yer_ucu.tscn", "utf8").replace(/\r\n/g, "\n").split(/\n(?=\[)/);
const nodes = blocks.filter((b) => b.startsWith("[node") && KEEP.includes(b.match(/name="([^"]+)"/)[1])).map((b) => b.replace(/tile_map_data = .*\n/, "").trimEnd() + "\n");
const used = new Set([...nodes.join("\n").matchAll(/ExtResource\("([^"]+)"\)/g)].map((m) => m[1]));
const head = blocks.filter((b) => b.startsWith("[ext_resource") && used.has(b.match(/ id="([^"]+)"/)[1]) && !/bozkir.wav|kurgan.wav/.test(b)).map((b) => b.trimEnd());
const res = (type, path, id) => head.push(`[ext_resource type="${type}" path="res://${path}" id="${id}"]`);
res("Resource", "scenes/levels/giris/alaca.tres", "alaca"); res("Resource", "scenes/levels/giris/gece.tres", "gece"); res("Resource", "scenes/levels/giris/kizil.tres", "kizil");
res("Script", "scenes/levels/giris/uzak_vadi.gd", "vadi"); res("Script", "scenes/objects/giris/at_alistirma.gd", "alistirma");
res("Texture2D", "assets/sprites/light.png", "isik"); res("SpriteFrames", "assets/sprites/ak_kayin_frames.tres", "kayin");
const lights = [[-34, -1], [-22, 1], [-9, -2], [4, 0], [15, -1], [28, 1], [41, 0]].map(([x, y], i) => `[node name="Ocak${i + 1}" type="Sprite2D" parent="UzakVadi/Oba"]\nmaterial = SubResource("add")\nposition = Vector2(${x}, ${y})\ntexture = ExtResource("isik")\n`);
const extra = [
	`[node name="UzakVadi" type="Node2D" parent="."]\nz_index = -19\nscript = ExtResource("vadi")\n`,
	`[node name="Tree" type="Node2D" parent="UzakVadi"]\nmodulate = Color(0.34, 0.32, 0.5, 0.92)\n`,
	`[node name="Sprite" type="AnimatedSprite2D" parent="UzakVadi/Tree"]\nsprite_frames = ExtResource("kayin")\nanimation = &"Idle"\nautoplay = "Idle"\ncentered = false\noffset = Vector2(-76, -137)\nscale = Vector2(0.62, 0.62)\ntexture_filter = 2\n`,
	`[node name="Oba" type="Node2D" parent="UzakVadi"]\n`, ...lights,
	`[node name="AtAlistirma" type="Node" parent="." node_paths=PackedStringArray("horse")]\nscript = ExtResource("alistirma")\nhorse = NodePath("../BozAt")\n`,
	`[node name="Tip" type="CanvasLayer" parent="."]\nlayer = 3\n`,
	`[node name="Top" type="ColorRect" parent="Tip"]\nscale = Vector2(1, 0)\noffset_right = 480.0\noffset_bottom = 28.0\nmouse_filter = 2\ncolor = Color(0, 0, 0, 1)\n`,
	`[node name="Bottom" type="ColorRect" parent="Tip"]\nscale = Vector2(1, 0)\noffset_top = 242.0\noffset_right = 480.0\noffset_bottom = 270.0\npivot_offset = Vector2(0, 28)\nmouse_filter = 2\ncolor = Color(0, 0, 0, 1)\n`,
	`[node name="Center" type="CenterContainer" parent="Tip"]\noffset_top = 62.0\noffset_right = 480.0\noffset_bottom = 90.0\nmouse_filter = 2\n`,
	`[node name="Box" type="PanelContainer" parent="Tip/Center"]\nlayout_mode = 2\nmouse_filter = 2\ntheme_type_variation = &"StripPanel"\n`,
	`[node name="Label" type="Label" parent="Tip/Center/Box"]\nlayout_mode = 2\nhorizontal_alignment = 1\n`,
	`[node name="Line" type="Label" parent="Tip"]\nmodulate = Color(1, 1, 1, 0)\noffset_top = 214.0\noffset_right = 480.0\noffset_bottom = 238.0\ntheme_type_variation = &"LoreLabel"\nhorizontal_alignment = 1\n`,
];
const at = nodes.findIndex((b) => b.includes('name="SpawnPoint"'));
nodes.splice(at < 0 ? nodes.length : at, 0, ...extra);
const scene = ["[gd_scene format=4]\n", ...head, '\n[sub_resource type="CanvasItemMaterial" id="add"]\nblend_mode = 1\nlight_mode = 1\n', ...nodes].join("\n")
	.replace('name="YerUcu"', 'name="GozcuSirti"').replace('"YER UCU"', '"GÖZCÜ SIRTI"').replace("scenes/levels/level.gd", "scenes/levels/giris/gozcu_sirti.gd").replace("yer_ucu/yer_ucu_background", "oba/oba_background")
	.replace("ambience/yazi_sabah.wav", "ambience/yazi_gece.wav").replace(/music = .*\n/, "").replace(/deep_ambience = .*\n/, "").replace(/deep_y = .*\n/, 'moods = Array[ExtResource("bakis")]([ExtResource("alaca"), ExtResource("gece"), ExtResource("kizil")])\nsky_top = 0\n')
	.replace("needs_seal = false", "needs_seal = true").replace(/ uid="[^"]+"/g, "").replace(/ unique_id=\d+/g, "")
	.replace('\n[sub_resource', '[ext_resource type="Script" path="res://scenes/levels/floor_look.gd" id="bakis"]\n\n[sub_resource');
fs.writeFileSync(ROOT + "scenes/levels/giris/gozcu_sirti.tscn", scene);

o("# OT-78: bu dosyayı giris_ot78.js üretir");
const W = 420, B = 59;
fill(0, 20, 24, B, "#"); fill(0, 9, 2, 19, "S");              // 1 Gözcü ateşi, batı kayası
fill(18, 18, 20, 19, "#"); fill(21, 15, 24, 19, "#");
fill(25, 21, 63, B, "#"); fill(25, 15, 31, 15, "=");          // Gözcü iskelesi: tek çıkış tahtadan aşağı
fill(32, 4, 34, 16, "S"); fill(35, 8, 61, 14, "S");           // 2 Dar geçit
fill(32, 17, 34, 20, "w"); fill(35, 15, 61, 20, "w");
fill(64, 22, 160, B, "#");                                     // 3 Balballar
fill(90, 19, 90, 21, "S");
carve(113, 22, 136, 31); fill(113, 22, 136, 31, ".");         // 4 Köprü ve altındaki dere
fill(116, 22, 133, 23, "S"); fill(118, 24, 119, 31, "S"); fill(130, 24, 131, 31, "S");
[[113, 115, 29], [113, 115, 26], [113, 115, 23], [134, 136, 29], [134, 136, 26], [134, 136, 23]].forEach(([a, b, y]) => fill(a, y, b, y, "="));
fill(138, 9, 142, 17, "S"); fill(138, 18, 142, 21, "w");      // Köprü kapısı
fill(173, 22, 233, B, "#");                                    // 6 Yarık (161–172) ve karşı kıyı
fill(152, 5, 184, 8, "S"); fill(176, 9, 184, 17, "S"); fill(176, 18, 184, 21, "w");
fill(197, 11, 213, 17, "S"); fill(197, 18, 213, 21, "w");     // 7 Perde
fill(234, 22, W - 1, B, "#");                                  // 8 Yalnız ağaç, 9 Çöken yol
carve(232, 24, 247, 32); fill(236, 22, 243, 23, "_"); fill(236, 22, 243, 23, "w");
fill(232, 26, 235, 26, "="); fill(238, 29, 241, 29, "=");
fill(244, 10, 254, 23, "#"); carve(248, 29, 256, 32);
fill(255, 12, W - 1, 32, ".");                                 // 10 Yılkı düzü
fill(255, 13, 256, 28, "#"); fill(257, 17, 257, 28, "#"); fill(255, 29, 257, 32, "w"); 
fill(320, 33, 327, 37, "."); fill(320, 35, 321, 35, "=");      // Hendek


const deco = (name, scene, x, y, ...p) => add(name, "objects/decor/" + scene, x, y, ...p);
deco("GozcuAtesi", "campfire", 7.5, 20); deco("Tug1", "tug", 4.5, 20); deco("Sur1", "palisade", 14, 20);
add("Kutuk", "objects/traps/swinging_log", 44, 15, "length=74.0", "swing=40.0", "period=3.4", "deadly_speed=0.72");
add("CikmazOrgu", "objects/walls/breakable_wall", 59.5, 21, 'wall_id="cikmaz"', "size=Vector2(16,96)", "by_hand=false", "stone=Color(0.2,0.17,0.23,1)", "mortar=Color(0.09,0.07,0.11,1)");
add("TikacKaya", "objects/giris/tikac_kaya", 57.5, 15, "bound=@CikmazOrgu", "warn_time=0.95");
add("KazikHafif", "objects/giris/curuk_kazik", 78, 22, "kind=0"); add("KazikAgir", "objects/giris/curuk_kazik", 84, 22, "kind=1"); add("KazikHava", "objects/giris/curuk_kazik", 90.5, 19, "kind=2");
add("Balbal1", "enemies/balbal_beyi/sleeping_balbal", 101, 22); add("Balbal2", "enemies/balbal_beyi/sleeping_balbal", 107, 22);
deco("BalbalEski1", "balbal", 71, 22); deco("BalbalEski2", "balbal", 98, 22);
add("KalkanliGolge1", "enemies/kalkanli_golge/kalkanli_golge", 126, 22);
add("KopruKapisi", "objects/shortcut_gate", 140, 22, 'gate_id="giris_kopru"', "opens_from=0", 'lever_text="Kapıyı mızraklı gölge tutuyor"');
deco("GozcuCadiri", "keregu", 149, 22); deco("CadirAtesi", "campfire", 145, 22);
deco("Tug2", "tug", 151.5, 22);
add("Tulum", "objects/giris/tulum_pickup", 146.6, 22);
add("KeceKulu", "objects/goods_pickup", 148.8, 22, 'goods=Resource("res://data/items/kece_kulu.tres")', 'title="Keçe Külü"', 'description="Yaraya basılır, kanı durdurur. Kemerde durur."', 'pickup_flag="sarf:giris_kul"');
// Köprü ipleri: düz, çapraz, yukarı
add("IpDuz", "objects/giris/kopru_ipi", 174, 20.4, "tie=Vector2(30,-70)", "hang=Vector2(-22,-60)");
add("IpCapraz", "objects/giris/kopru_ipi", 162.5, 11.5, "tie=Vector2(-8,-40)", "hang=Vector2(4,62)");
add("IpYukari", "objects/giris/kopru_ipi", 157, 13.2, "is_thick=true", "tie=Vector2(0,-67)", "hang=Vector2(70,35)");
add("Kopru", "objects/giris/asma_kopru", 167, 22, "ropes=[@IpDuz,@IpCapraz,@IpYukari]");
add("OduncYay", "objects/giris/odunc_yay", 154.5, 22);
// Perde
add("Perde1", "objects/spirit/spirit_veil", 199, 22); add("Perde2", "objects/spirit/spirit_veil", 206, 22);
add("Dugum1", "objects/spirit/spirit_seal", 202, 20, 'seal_id="giris_perde1"', "bound=@Perde1");
add("Dugum2", "objects/spirit/spirit_seal", 211.5, 20, 'seal_id="giris_perde2"', "bound=@Perde2");
add("KaraGolge3", "enemies/kara_golge/kara_golge", 209, 22);
add("YalnizAgac", "objects/sacred_tree", 223, 22, 'tree_id="giris_agac"', 'guide_lines=PackedStringArray("Unutmayan ağaca dokun.")');
o(`add CokenYol res://scenes/objects/traps/false_ground.tscn ${240 * 16} ${22 * 16} columns=8`);
// Yılkı düzü ve Oba'nın kapısı
o(`move BozAt ${272 * 16} ${33 * 16}`); o(`move HorseZone ${319.5 * 16} ${29 * 16}`); o(`set HorseZone size=Vector2(${123 * 16},384)`);
add("KaraGolge4", "enemies/kara_golge/kara_golge", 344, 33); add("KaraGolge5", "enemies/kara_golge/kara_golge", 354, 33);
deco("YanikCadir1", "burnt_yurt", 382, 33); deco("ObaAtesi1", "campfire", 377.5, 33); deco("ObaAtesi2", "campfire", 387, 33); deco("YanikCadir2", "burnt_yurt", 393, 33); deco("ObaSuru", "palisade", 372, 33);
deco("Balbal3", "balbal", 290, 33); deco("Tug3", "tug", 313, 33);
o(`move Birds1 ${74 * 16} ${22 * 16}`); o("set Birds1 span=260.0 spots=3");
o(`move SpawnPoint ${10 * 16} ${20 * 16}`); o(`move Player ${10 * 16} ${20 * 16}`);
fs.writeFileSync(__dirname + "/giris_ot78.txt", out.join("\n") + "\n");
