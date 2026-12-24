// MD-40: Kökün dibi → scenes/levels/kok/kokun_dibi.tscn (iskelet) ve kok_md40.txt; otağın arka yarığı → tamu_md40.txt
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const ROOT = __dirname + "/../../../", F = 20; // F: zemin satırı
const KEEP = ["Tamu", "Background", "BackTiles", "Tiles", "Rocks", "Shade", "Lips", "Tops", "Bank", "Weeds", "Grass", "Air", "SpawnPoint", "Player", "HUD", "RestMenu", "DeathScreen", "PauseMenu"];
const blocks = fs.readFileSync(ROOT + "scenes/levels/tamu/tamu.tscn", "utf8").replace(/\r\n/g, "\n").split(/\n(?=\[)/);
const nodes = blocks.filter((b) => b.startsWith("[node") && KEEP.includes(b.match(/name="([^"]+)"/)[1])).map((b) => b.replace(/tile_map_data = .*\n/, "").replace(/ unique_id=\d+/, ""));
const used = new Set([...nodes.join("\n").matchAll(/ExtResource\("([^"]+)"\)/g)].map((m) => m[1]));
const head = blocks.filter((b) => b.startsWith("[ext_resource") && used.has(b.match(/ id="([^"]+)"/)[1]));
const ext = (type, path, id) => `[ext_resource type="${type}" path="res://${path}" id="${id}"]`;
const extra = [
	ext("Script", "scenes/levels/kok/kok_han.gd", "han"), ext("Script", "scenes/levels/kok/secim_halkasi.gd", "halka"), ext("Script", "scenes/levels/kok/gun_isigi.gd", "gun"),
	ext("Script", "scripts/components/interactable.gd", "interact"), ext("PackedScene", "scenes/npcs/asena.tscn", "asena"),
	ext("Texture2D", "assets/sprites/balbal_bos_lit.tres", "bos"), ext("Texture2D", "assets/sprites/bos_taht_lit.tres", "taht"), ext("Texture2D", "assets/sprites/dev_kok_lit.tres", "kok"),
	ext("SpriteFrames", "assets/sprites/kara_dugum_frames.tres", "dugum"), ext("PackedScene", "scenes/objects/decor/balbal_damgali.tscn", "damgali"),
];
const sub = `[sub_resource type="RectangleShape2D" id="near"]\nsize = Vector2(64, 40)\n`;
const look = (parent, y) => `[node name="Look" type="Area2D" parent="${parent}"]\ncollision_layer = 0\ncollision_mask = 2\nmonitorable = false\nscript = ExtResource("interact")\n
[node name="CollisionShape2D" type="CollisionShape2D" parent="${parent}/Look"]\nposition = Vector2(0, -20)\nshape = SubResource("near")\n
[node name="Prompt" type="Label" parent="${parent}/Look"]\nvisible = false\nz_index = 10\noffset_left = -130.0\noffset_top = ${y}.0\noffset_right = 130.0\noffset_bottom = ${y + 16}.0\ntheme_override_font_sizes/font_size = 11\ntheme_override_colors/font_color = Color(0.87, 0.83, 0.73, 1)\ntheme_override_colors/font_outline_color = Color(0.03, 0.03, 0.06, 1)\ntheme_override_constants/outline_size = 4\ntext = "{interact}"\nhorizontal_alignment = 1\n`;
const sprite = (parent, id, w, h, more = "") => `[node name="Sprite" type="Sprite2D" parent="${parent}"]\n${more}texture = ExtResource("${id}")\ncentered = false\noffset = Vector2(${-w}, ${-h})\n`;
const Y = F * 16;
const own = `[node name="GunIsigi" type="Node2D" parent="."]
z_index = -3
position = Vector2(472, 0)
script = ExtResource("gun")

[node name="DevKok" type="Node2D" parent="."]
z_index = -3
position = Vector2(560, ${Y})

${sprite("DevKok", "kok", 128, 228)}
[node name="KaraDugum" type="Node2D" parent="."]
z_index = -2
position = Vector2(560, ${Y})

[node name="Sprite" type="AnimatedSprite2D" parent="KaraDugum"]
sprite_frames = ExtResource("dugum")
animation = &"Idle"
autoplay = "Idle"
centered = false
offset = Vector2(-56, -66)

[node name="Han" type="Node2D" parent="." groups=["spirit_sight"]]
position = Vector2(312, ${Y})
script = ExtResource("han")

[node name="BosTas" type="Node2D" parent="."]
z_index = -1
position = Vector2(464, ${Y})

${sprite("BosTas", "bos", 14, 41)}
${look("BosTas", -84)}
[node name="Damga" parent="." instance=ExtResource("damgali")]
visible = false
z_index = -1

[node name="BosTaht" type="Node2D" parent="."]
z_index = -2
position = Vector2(784, ${Y})

${sprite("BosTaht", "taht", 56, 108, "modulate = Color(0.55, 0.5, 0.55, 1)\n")}
${look("BosTaht", -136)}
[node name="Asena" parent="." instance=ExtResource("asena")]
position = Vector2(184, ${Y})

[node name="Halka" type="Node2D" parent="."]
script = ExtResource("halka")

[node name="Karartma" type="CanvasLayer" parent="."]
layer = 0

[node name="Fill" type="ColorRect" parent="Karartma"]
anchors_preset = 15
anchor_right = 1.0
anchor_bottom = 1.0
mouse_filter = 2
color = Color(0.02, 0.01, 0.03, 0)
`;
const isUi = (b) => /name="(HUD|RestMenu|DeathScreen|PauseMenu|Player|SpawnPoint|Air)"/.test(b);
let scene = ["[gd_scene format=4]\n", ...head.map((b) => b.trimEnd()), ...extra, "", sub, ...nodes.filter((b) => !isUi(b)).map((b) => b.trimEnd() + "\n"), own, ...nodes.filter(isUi).map((b) => b.trimEnd() + "\n")].join("\n")
	.replace('name="Tamu"', 'name="KokunDibi"').replace('"TAMU"', '"KÖKÜN DİBİ"').replace("scenes/levels/level.gd", "scenes/levels/kok/kokun_dibi.gd").replace(/ uid="[^"]+"/g, "").replace(/moon_energy = .*/, "moon_energy = 0.0");
fs.writeFileSync(ROOT + "scenes/levels/kok/kokun_dibi.tscn", scene);

const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
o("# MD-40: bu dosyayı kok_md40.js üretir");
fill(0, 0, 58, 27, "S");
carve(0, F - 5, 58 - 3, F - 1); // Geçidin ağzından taht duvarına
carve(5, 8, 55, F - 1); carve(8, 6, 52, 7); carve(14, 5, 46, 5); carve(27, 0, 32, 5); // Kubbe ve gün ışığının deliği
fill(9, 11, 15, 11, "r"); fill(43, 11, 50, 11, "r");
o(`add ExitToTamu res://scenes/objects/level_exit.tscn 24 ${Y} target_level="res://scenes/levels/tamu/tamu.tscn" exit_id="tamu_kok" arrival_offset=Vector2(56,0) mouth_length=40.0 mouth_height=80.0`);
o(`move SpawnPoint 96 ${Y}`); o(`move Player 96 ${Y}`);
[[120, "balbal"], [232, "balbal"], [664, "balbal"], [712, "balbal"], [856, "balbal"]].forEach(([x, s], i) => o(`add Balbal${i + 1} res://scenes/objects/decor/${s}.tscn ${x} ${Y}`));
fs.writeFileSync(__dirname + "/kok_md40.txt", out.join("\n") + "\n");

out = []; o("# MD-40: bu dosyayı kok_md40.js üretir. Tahtın ardındaki yarık");
carve(172, 97, 184, 101);
o(`add ExitToKok res://scenes/objects/level_exit.tscn 2904 1632 target_level="res://scenes/levels/kok/kokun_dibi.tscn" exit_id="tamu_kok" arrival_offset=Vector2(-60,0) mouth_length=56.0 mouth_height=80.0 mouth_color=Color(0.05,0.03,0.05,1)`);
fs.writeFileSync(__dirname + "/tamu_md40.txt", out.join("\n") + "\n");
