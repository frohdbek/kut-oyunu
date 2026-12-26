// OT-139 (ikinci tur): diken duvarı ile Yelbegen'in arası → orman_ot139b.txt. Taş geçidin ardı 102 karo açılır:
// ay gölü (iki dallı kol, sonra yansısı görünen iki düğümle uzanan kök köprüler) ve avcının kabuk evi (düşmansız, ağaçlı). Bir kez uygulanır.
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);
const D = "objects/decor/", R = "objects/orman/";
const lore = (...lines) => `lines=PackedStringArray(${lines.map((l) => `"${l}"`).join(", ")})`;
o("# OT-139: bu dosyayı orman_ot139b.js üretir");
o("stretch 217 102");
fill(204, 24, 204, 24, "="); // Galeri kuyusunun son zıplayışına pay
// Yeni yer x217–318. Zemin 24, altı dolu
fill(217, 0, 318, 23, "_"); fill(217, 0, 318, 23, ","); fill(217, 0, 217, 18, "#"); fill(217, 19, 217, 23, "w"); fill(319, 0, 319, 23, "_"); fill(319, 0, 319, 23, ","); fill(217, 24, 318, 31, "#"); fill(217, 32, 318, 57, "S");
const lake = (n, x0, x1, boughs, phase, ...more) => {
	fill(x0, 24, x1, 32, "_"); fill(x0, 24, x1, 32, ",");
	const at = (x0 + x1) / 2, wide = (x1 - x0 + 1) * 16;
	add("GolSuyu" + n, "objects/traps/black_water", at, 24, `size=Vector2(${wide},144)`, "attack=Resource(\"res://data/attacks/trap_gol.tres\")", "deep=Color(0.016,0.04,0.062,1)", "face=Color(0.07,0.15,0.19,1)", "shine=Color(0.42,0.62,0.64,1)");
	add("AyGolu" + n, R + "ay_golu", at, 24, `size=Vector2(${wide},140)`, `phase=${phase}`, "arena=@YelbegenArena", ...more);
	boughs.forEach(([x, y, plain], i) => add(`GolDali${n}_${i + 1}`, R + "gol_dali", x, y, ...(plain ? ["is_plain=true"] : [])));
};
lake(1, 223, 244, [[226, 22.4, true], [230.2, 21], [234.6, 22.2], [238, 20.2], [242, 21.8]], "0.0");
lake(2, 250, 273, [[252.6, 22.2], [257, 20.6], [260.4, 18.8], [265, 21.4], [269.6, 22.4], [272.4, 20.6]], "0.0");
lake(3, 280, 289, [], "0.0"); lake(4, 293, 302, [], "0.0");
add("GolKopru1", "objects/spirit/root_bridge", 284.5, 24, "rest_length=0.12"); add("GolKopru2", "objects/spirit/root_bridge", 297.5, 24, "rest_length=0.12");
add("GolDugumu1", R + "gol_dugumu", 285.6, 20.4, 'seal_id="gol_1"', "bound=@GolKopru1"); add("GolDugumu2", R + "gol_dugumu", 299.4, 21, 'seal_id="gol_2"', "bound=@GolKopru2");
add("DugumBak", "objects/lore_spot", 276, 24, lore("Suyun içinde bir düğüm yanıyor. Suyun üstünde yok.", "Dibe inmene gerek yok: su altta ne gösterirse, üstte de odur."), 'flag="orman:gol_dugumu"');
add("GolSozu", R + "gol_sozu", 218.5, 18.6, "room=Rect2(3456,256,260,160)");
add("GolBak", "objects/lore_spot", 219, 24, lore("Dal karanlıkta yok, suda var.", "Ay ısırılınca suda da kalmıyor. Biraz bekleyince geri geliyor."), 'flag="orman:ay_golu"');
add("YankiGol", "objects/spirit/spirit_echo", 247.4, 23, 'line="Ay her ay yaralanırdı, Ülgen sarardı. Bu yarayı saran yok."');
[[218, 0], [221, 1], [246, 2], [249, 3], [275, 4], [279, 5], [305, 6], [314, 7]].forEach(([x, i]) => add("GolCam" + (i + 1), D + "dark_pine", x, 24));
[[220, 1], [245.6, 2], [248.6, 3], [274.6, 4], [278, 5], [291, 6], [304, 7]].forEach(([x, i]) => add("GolMantar" + i, D + "glow_mushrooms", x, 24));
[[222, 1], [245, 2], [249.4, 3], [274, 4], [279.4, 5], [303.4, 6]].forEach(([x, i]) => add("GolSazi" + i, D + "reeds", x, 24));
add("GolKutuk", D + "stump", 277.6, 24);
// Avcının kabuk evi: düşman yok
add("KabukEv", R + "kabuk_ev", 309.8, 24); add("AvciKayak", R + "kayak", 313.4, 24);
add("AvciAtesi", D + "campfire", 306.8, 24); add("AyDiregi", R + "centik_diregi", 305, 24);
add("AgacAvci", "objects/rest/yuvali_cam", 316.6, 24, 'tree_id="avci_evi"', 'guide_lines=PackedStringArray("Avcı ayı sayardı. Ay bitince saymaktan vazgeçti.","Yedi boyun, bir soluk. Ruhun onu görür.","Uyuyor. Sen uyanık gir.")');
add("AvciBak", "objects/lore_spot", 305.2, 24, lore("Her ay için bir çentik. Sonuncusu yarım: o ay yarım kalmış.", "Altına yedi küçük çizgi atılmış. Avcı boyunları saymış, dönüp gelmemiş."), 'flag="orman:avci"');
fs.writeFileSync(__dirname + "/orman_ot139b.txt", out.join("\n") + "\n");
