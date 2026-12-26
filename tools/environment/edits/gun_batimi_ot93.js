// OT-93: Gün batımı → gun_batimi.tscn (iskelet) ve gun_batimi_ot93.txt. Uzaklıklar (s, karo) sağ kenardandır: alp batıya, sola gider.
// gun_batimi.gd içindeki AT ile aynıdır. Uygula: level_map.gd -- apply, sonra paint_level.gd.
// OT-123: ürken yılkı ile domuzun arasına D karoluk sessiz yol girdi. OT-127: son 48 karo Gözcü Sırtı'nın başıyla karosu karosuna aynıdır.
const fs = require("fs"); const out = ["# OT-93: bu dosyayı gun_batimi_ot93.js üretir"]; const o = (s) => out.push(s);
const ROOT = __dirname + "/../../../", D = 170, W = 1749, H = 39;
const col = (s) => W - s, px = (s) => Math.round(col(s) * 16);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, s, row, ...p) => o(`add ${name} res://scenes/${scene}.tscn ${px(s)} ${Math.round(row * 16)} ${p.map(esc).join(" ")}`);

// Zemin: [başladığı uzaklık, üst satır]
const GROUND = [[0, 26], [186, 25], [203, 24], [219, 25], [236, 26], [330, 28], [336, 26], [362, 25], [388, 26], [430, 27], [433, 28], [449, 27], [452, 26],
	[500, 25], [514, 24], [528, 23], [542, 22], [556, 21], [570, 20], [640, 21], [650, 22], [660, 23], [670, 24], [682, 25], [694, 26],
	[858, 28], [864, 26], [884, 25], [904, 26], [925, 28], [931, 26], [941, 28], [947, 26], [1052, 25], [1078, 24], [1112, 25], [1150, 26], [1166 + D, 25], [1192 + D, 24], [1240 + D, 23], [1272 + D, 22], [1360 + D, 23], [1420 + D, 22], [1452 + D, 21], [1482 + D, 20], [W, 20]];
const top = (s) => GROUND.filter(([a]) => a <= s).pop()[1];
for (let i = 0; i < GROUND.length - 1; i++) fill(col(GROUND[i + 1][0]), GROUND[i][1], col(GROUND[i][0]) - 1, H, "#");
fill(0, 4, 2, 19, "S"); // Gözcü ateşinin ardındaki kaya
fill(50, 4, 84, 14, "S"); fill(50, 15, 84, 19, "w"); // Kaya geçidi: gece buradan yaya geçilir
fill(43, 15, 49, 15, "="); // Nöbetçinin iskelesi, atla altından geçilir

const deco = (n, k, s, ...p) => add(n, "objects/decor/" + k, s, top(s), ...p);
const kir = (n, k, s) => add(n, "objects/breakables/breakable", s, top(s), `data=Resource("res://data/breakables/${k}.tres")`);
const water = (n, s, w) => add(n, "objects/world/water", s, top(s), `size=Vector2(${w * 16},12)`, "is_puddle=true", "deep=Color(0.16,0.1,0.12,1)", "tint=Color(1,0.8,0.62,1)", "shine=Color(1,0.72,0.42,1)");
let n = 0; const list = (k, ...ss) => ss.forEach((s) => deco(`${k}${++n}`, k, s));
// Obanın ağılı: alp buradan çıkar
deco("AkCadir1", "ulu_yurt", 5); deco("AgilTugu", "tug", 13); kir("AgilYayik", "yayik", 17.5); kir("AgilKova", "kabuk_kova", 19.5); deco("AkCadir2", "ulu_yurt", 37);
water("Golcuk1", 249, 11); list("reeds", 242, 256);
water("Dere", 441, 16); list("reeds", 431.5, 435, 448, 451);
deco("SirtCami1", "dark_pine", 604); deco("SirtTugu", "tug", 622);
water("Golcuk2", 972, 13); list("reeds", 964, 981);
water("Golcuk3", 1214 + D, 14); list("reeds", 1205 + D, 1223 + D);
water("Golcuk4", 1404 + D, 14); list("reeds", 1395 + D, 1413 + D);
list("dark_pine", 300, 690, 1158 + D, 1444 + D);
// Sessiz yol: yarılmış toprak, göğsünden koparılmış çamlar, eski kemikler
deco("Yarik1", "yarik_toprak", 1040); deco("KirikCam1", "kirik_cam", 1070); deco("Yarik2", "yarik_toprak", 1096); deco("Yarik3", "yarik_toprak", 1104);
deco("SessizKemik", "at_iskeleti", 1128); deco("KirikCam2", "kirik_cam", 1164); deco("Yarik4", "yarik_toprak", 1178); deco("Yarik5", "yarik_toprak", 1187); deco("KirikCam3", "kirik_cam", 1204);
[166, 222, 312, 402, 470, 520, 654, 838, 900, 992, 1176 + D, 1256 + D, 1312 + D, 1388 + D, 1470 + D].forEach((s, i) => kir(`Cali${i + 1}`, "yel_calisi", s));
[712, 736, 760, 784, 806].forEach((s, i) => { add(`Talim${i + 1}`, "objects/giris/talim_kazigi", s, top(s)); });
// Gözcü ateşi: Gözcü Sırtı'nın başındakinin aynısı
deco("GozcuAtesi", "campfire", W - 7.5); deco("GozcuTugu", "tug", W - 4.5); deco("AtKazigi", "at_kazigi", W - 16);
o(`add Domuz res://scenes/bosses/yaban_domuzu/domuz_arenasi.tscn ${px(1140 + D)} ${26 * 16}`);
// Yılkı, at, kuşlar
o(`move BozAt ${px(66)} ${26 * 16}`); o(`move HorseZone ${W * 8} ${20 * 16}`); o(`set HorseZone size=Vector2(${W * 16},${36 * 16})`);
o(`move Yilki ${px(92)} ${26 * 16}`); o(`move Sinir ${px(131)} ${26 * 16}`);
[["Birds1", 300, 200, 2], ["Birds2", 476, 340, 3], ["Birds3", 700, 200, 2], ["Birds4", 976, 260, 3], ["Birds5", 1330 + D, 200, 2]].forEach(([id, s, span, spots]) => {
	if (id !== "Birds1") o(`add ${id} res://scenes/objects/world/bozkir_kuslari.tscn ${px(s)} ${top(s) * 16}`); else o(`move Birds1 ${px(s)} ${top(s) * 16}`);
	o(`set ${id} span=${span}.0 spots=${spots}`);
});
o(`move SpawnPoint ${px(24)} ${26 * 16}`); o(`move Player ${px(24)} ${26 * 16}`);
module.exports = { W, H, px, top, add, o, out };
fs.writeFileSync(__dirname + "/gun_batimi_ot93.txt", out.join("\n") + "\n");

// Sahnenin iskeleti Gözcü Sırtı'nınkinden: katmanlar, oyuncu, arayüz ve ipucu katmanı; karosuz
const KEEP = ["GozcuSirti", "Background", "BackTiles", "Tiles", "Rocks", "Shade", "Lips", "Tops", "Bank", "Weeds", "Grass", "Air", "Tip", "Top", "Bottom", "Center", "Box", "Label", "Line", "SpawnPoint", "Player", "HUD", "RestMenu", "DeathScreen", "PauseMenu", "HorseZone", "BozAt", "AtAlistirma", "Birds1"];
const blocks = fs.readFileSync(ROOT + "scenes/levels/giris/gozcu_sirti.tscn", "utf8").replace(/\r\n/g, "\n").split(/\n(?=\[)/);
let nodes = blocks.filter((b) => b.startsWith("[node") && KEEP.includes(b.match(/name="([^"]+)"/)[1])).map((b) => b.replace(/tile_map_data = .*\n?/, "").replace(/ unique_id=\d+/g, "").trimEnd() + "\n");
nodes[0] = `[node name="GunBatimi" type="Node2D"]
script = ExtResource("bolum")
sky_top = 0
ambience = ExtResource("ortam")
music = ExtResource("muzik")
gallop_layer = ExtResource("dortnal")
looks = Array[ExtResource("bakis")]([ExtResource("l1"), ExtResource("l2"), ExtResource("l3"), ExtResource("l4")])
`;
nodes = nodes.map((b) => b.includes('name="Background"') ? '[node name="Background" parent="." instance=ExtResource("arka")]\n'
	: b.includes('name="AtAlistirma"') ? b.replace(/\n[\s\S]*/, `\nscript = ExtResource("alistirma")\nhorse = NodePath("../BozAt")\nwith_knot = false\ntamed_flag = "giris:gb:alisti"\nbuck_facing = -1\nrange_from = ${px(116)}.0\nrange_to = ${px(44)}.0\n`)
	: b.includes('name="BozAt"') ? b.trimEnd() + '\nflag = "giris:gb:boz_at"\nwild_tint = Color(1, 1, 1, 1)\nstart_facing = 1\n' : b);
const saatRes = [["Script", "scenes/levels/giris/bozkir_saati.gd", "saat"], ["SpriteFrames", "assets/sprites/sag_oba_frames.tres", "oba"], ["Script", "scenes/objects/animated_prop.gd", "canli"], ["SpriteFrames", "assets/sprites/ak_kayin_frames.tres", "kayin"], ["Texture2D", "assets/sprites/light.png", "isik"]];
const used = new Set([...nodes.join("\n").matchAll(/ExtResource\("([^"]+)"\)/g)].map((m) => m[1]));
const head = blocks.filter((b) => b.startsWith("[ext_resource") && used.has(b.match(/ id="([^"]+)"/)[1])).map((b) => b.replace(/ uid="[^"]+"/, "").trimEnd());
const have = new Set(head.map((b) => b.match(/ id="([^"]+)"/)[1]));
const res = (type, path, id) => { if (!have.has(id)) head.push(`[ext_resource type="${type}" path="res://${path}" id="${id}"]`); };
res("Script", "scenes/levels/giris/gun_batimi.gd", "bolum"); res("PackedScene", "scenes/levels/giris/gun_batimi_background.tscn", "arka"); res("PackedScene", "scenes/levels/giris/bozkir_saati.tscn", "saat_sahne");
res("Script", "scenes/objects/giris/yilki_surusu.gd", "suru"); res("Script", "scenes/objects/giris/at_alistirma.gd", "alistirma"); res("Script", "scenes/levels/floor_look.gd", "bakis");
["gb_ikindi", "gb_kizil", "gb_aksam", "gece"].forEach((f, i) => res("Resource", `scenes/levels/giris/${f}.tres`, "l" + (i + 1)));
res("AudioStream", "assets/audio/ambience/gun_batimi.wav", "ortam"); res("AudioStream", "assets/audio/music/gun_batimi.wav", "muzik"); res("AudioStream", "assets/audio/music/gun_batimi_dortnal.wav", "dortnal");
res("Script", "scenes/levels/giris/bozkir_kamerasi.gd", "kamera"); res("SpriteFrames", "assets/sprites/yilki_frames.tres", "doru"); res("SpriteFrames", "assets/sprites/yilki_kara_frames.tres", "kara");
const grad = (id, ...stops) => `[sub_resource type="Gradient" id="${id}"]\noffsets = PackedFloat32Array(${stops.map((s) => s[0]).join(", ")})\ncolors = PackedColorArray(${stops.map((s) => s.slice(1).join(", ") + ", 1").join(", ")})\n`;
const subs = ['[sub_resource type="CanvasItemMaterial" id="add"]\nblend_mode = 1\nlight_mode = 1\n', '[sub_resource type="RectangleShape2D" id="duvar"]\nsize = Vector2(16, 700)\n',
	grad("uzak", [0, 1.12, 1.0, 0.94], [0.45, 1.0, 0.66, 0.62], [0.7, 0.52, 0.38, 0.52], [1, 0.17, 0.2, 0.36]), grad("yakin", [0, 1.35, 1.1, 0.82], [0.45, 1.0, 0.66, 0.6], [0.7, 0.55, 0.42, 0.56], [1, 0.16, 0.18, 0.32]), grad("obarengi", [0, 1, 0.97, 0.92], [0.45, 0.92, 0.66, 0.6], [0.7, 0.46, 0.36, 0.48], [1, 0.16, 0.18, 0.3]),
	grad("kayinrengi", [0, 1.12, 1.0, 0.8], [0.45, 1.0, 0.72, 0.6], [0.7, 0.55, 0.42, 0.55], [1, 0.34, 0.32, 0.5])]; // Gecesi Gözcü Sırtı'ndaki kayının rengidir
const clock = [
	'[node name="Saat" type="Node2D"]\nz_index = -20\nscript = ExtResource("saat")\nfar_tints = SubResource("uzak")\nnear_tints = SubResource("yakin")\noba_tints = SubResource("obarengi")\nkayin_tints = SubResource("kayinrengi")\n',
];
const lamps = [-118, -90, -58, -26, 54, 86, 120].map((x, i) => `[node name="Ocak${i + 1}" type="Sprite2D" parent="Oba/Lamps"]\nmaterial = SubResource("add")\nposition = Vector2(${x}, -4)\nscale = Vector2(${i === 3 ? 0.22 : 0.16}, ${i === 3 ? 0.18 : 0.13})\ntexture = ExtResource("isik")\n`);
clock.push(
	'[node name="Oba" type="Node2D" parent="."]\n', '[node name="Kayin" type="AnimatedSprite2D" parent="Oba"]\ntexture_filter = 2\nposition = Vector2(15, 2)\nscale = Vector2(0.62, 0.62)\nsprite_frames = ExtResource("kayin")\nanimation = &"Idle"\nautoplay = "Idle"\ncentered = false\noffset = Vector2(-76, -137)\n', '[node name="Sprite" type="AnimatedSprite2D" parent="Oba"]\nsprite_frames = ExtResource("oba")\nanimation = &"Idle"\ncentered = false\noffset = Vector2(-160, -118)\nscript = ExtResource("canli")\n', '[node name="Lamps" type="Node2D" parent="Oba"]\n', ...lamps
);
const extra = [
	'[node name="Saat" parent="." instance=ExtResource("saat_sahne")]\n',
	'[node name="Kamera" type="Node" parent="."]\nscript = ExtResource("kamera")\n',
	'[node name="Yilki" type="Node2D" parent="."]\nscript = ExtResource("suru")\nsheets = Array[SpriteFrames]([ExtResource("doru"), ExtResource("kara"), ExtResource("doru")])\n',
	'[node name="Sinir" type="StaticBody2D" parent="."]\ncollision_mask = 0\n', '[node name="CollisionShape2D" type="CollisionShape2D" parent="Sinir"]\nposition = Vector2(0, -340)\nshape = SubResource("duvar")\n',
];
nodes.splice(nodes.findIndex((b) => b.includes('name="SpawnPoint"')), 0, ...extra);
const tipEnd = nodes.findIndex((b) => b.includes('name="Line"'));
nodes.splice(tipEnd + 1, 0, '[node name="Fade" type="ColorRect" parent="Tip"]\noffset_right = 480.0\noffset_bottom = 270.0\nmouse_filter = 2\ncolor = Color(0.01, 0.01, 0.03, 0)\n');
fs.writeFileSync(ROOT + "scenes/levels/giris/bozkir_saati.tscn", ["[gd_scene format=3]\n", ...saatRes.map(([type, path, id]) => `[ext_resource type="${type}" path="res://${path}" id="${id}"]`), "", ...subs.filter((s) => !s.includes('id="duvar"')), ...clock].join("\n"));
fs.writeFileSync(ROOT + "scenes/levels/giris/gun_batimi.tscn", ["[gd_scene format=4]\n", ...head, "", subs.find((s) => s.includes('id="duvar"')), ...nodes].join("\n"));
