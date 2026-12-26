// OT-139: Sarı Albastı ile Albastı arasına "sayılanların salonları" → mezar_ot139.txt (mezar_ot17'den sonra uygulanır)
// Kuyunun ortasını taş kapak tutar; yol batıya döner: taşlı salon → kök köprülü yarık → ağacın oyuğu. Dipteki kol kapağı düşürür (kısa yol).
const fs = require("fs"); let out = []; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const carve = (x0, y0, x1, y1) => { fill(x0, y0, x1, y1, "_"); fill(x0, y0, x1, y1, "w"); };
const step = (x0, x1, y) => fill(x0, y, x1, y, "=");
const esc = (s) => s.replace(/ /g, "\\s");
const add = (name, scene, x, y, ...props) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16 + 8)} ${Math.round(y * 16)} ${props.map(esc).join(" ")}`);
o("# OT-139: bu dosyayı mezar_ot139.js üretir");
// Kuyunun kapağı
step(40, 41, 37); // Kapağın altındaki basamak, kapak düşünce kalır
o(`add TasKapak res://scenes/objects/traps/false_ground.tscn ${40 * 16} ${37 * 16} by_foot=false one_way=false`);
add("KapakKolu", "objects/lever", 42, 64, 'lever_id="mezar_kapak"', "bound=@TasKapak");
// Taşlı salon, batı kuyusu, yarıklı geçit, ağaca inen kuyu
carve(8, 32, 37, 36); fill(16, 34, 24, 34, "r"); carve(4, 32, 7, 46);
carve(4, 41, 31, 46); [[4, 5, 39], [6, 7, 42], [4, 5, 45]].forEach((s) => step(...s)); fill(25, 43, 29, 43, "r");
carve(14, 47, 23, 52); step(15, 16, 50); carve(5, 50, 13, 52);
carve(28, 47, 31, 53); step(30, 31, 49); step(28, 29, 52);
// Dizinin bittiği salon, altında boş çukurlar; ağacın soluna çıkılır
carve(25, 51, 27, 61); step(25, 26, 56); step(27, 27, 59);
carve(3, 56, 24, 61); fill(10, 58, 18, 58, "r"); fill(6, 57, 6, 61, "|"); fill(21, 57, 21, 61, "|");
carve(3, 62, 6, 72); [[3, 4, 64], [5, 6, 67], [3, 4, 70]].forEach((s) => step(...s));
carve(7, 67, 30, 72); fill(12, 69, 20, 69, "r");
carve(28, 64, 30, 66); [[30, 30, 71], [28, 28, 69], [30, 30, 67], [30, 30, 64]].forEach((s) => step(...s));
fill(28, 58, 28, 63, "_"); fill(28, 58, 28, 63, "S"); // Üst salon ağacın odasına doğrudan açılmaz
[11, 17, 23].forEach((x) => { carve(x, 73, x + 1, 73); });
[24, 19, 14, 9].forEach((x, i) => add("SonTas" + (i + 1), "objects/decor/balbal", x, 62, `scale=Vector2(${i % 2 ? -1 : 1},1)`));
add("BosCukur", "objects/lore_spot", 21, 73, 'lines=PackedStringArray("Dizi burada bitmiş. Çukurlar bitmemiş.", "Toprağı taze, taşı yok. Kimin için kazıldığı yazmıyor.")', 'flag="mezar:bos_cukur"');
add("YankiCukur", "objects/spirit/spirit_echo", 9, 71, 'line="Taşlar tükendi. Kazma sesi durmadı."');
add("KalkanliGolge3", "enemies/kalkanli_golge/kalkanli_golge", 18, 62); add("Kormos2", "enemies/kormos/kormos", 11, 60);
add("KaraGolge5", "enemies/kara_golge/kara_golge", 14, 73); add("KaraGolge6", "enemies/kara_golge/kara_golge", 20, 73); add("Uzut3", "enemies/uzut/uzut", 25, 72);
add("Kapan2", "objects/traps/jaw_trap", 9, 73); add("Sarkit4", "objects/traps/stalactite", 15, 56);
[["Mangal12", 22, 62], ["Mangal13", 8, 62], ["Mangal14", 15.5, 73], ["Mangal15", 26, 73]].forEach((m) => add(m[0], "objects/decor/brazier", m[1], m[2]));
[["KokSayilan5", 26, 56], ["KokSayilan6", 13, 67], ["KokSayilan7", 23, 67]].forEach((k) => add(k[0], "objects/decor/sarkan_kok", k[1], k[2]));
[["Kemik9", 12, 62], ["Kemik10", 22, 73]].forEach((k) => add(k[0], "objects/decor/bone_pile", k[1], k[2]));
// Sayılan taşlar
[34, 31, 28, 25, 22, 19, 16, 13, 10].forEach((x, i) => add("Sayilan" + (i + 1), "objects/decor/balbal", x, 37, `scale=Vector2(${i % 2 ? -1 : 1},1)`));
add("SayilanLore", "objects/lore_spot", 10, 37, 'lines=PackedStringArray("Her taşın dibinde bir çentik var. Son çentik taze.", "Burada yatanlar çoktan ölmüş. Sayan ölmemiş.")', 'flag="mezar:sayilanlar"');
add("YankiSayilan", "objects/spirit/spirit_echo", 26, 45, 'line="Bizi bir kez gömdüler, iki kez saydılar."');
// Yarık: kök köprü ruhla açılır; düşen batı basamağından çıkar, dibinde saklı hücre
o(`add SayilanKopru res://scenes/objects/spirit/root_bridge.tscn ${19 * 16} ${47 * 16}`);
add("SayilanDugum", "objects/spirit/spirit_seal", 24.5, 45, 'seal_id="mezar_sayilan"', "bound=@SayilanKopru");
add("SakliDuvar", "objects/walls/breakable_wall", 13, 53, 'wall_id="mezar_sakli"', "size=Vector2(16,48)", "stone=Color(0.2,0.17,0.23,1)", "mortar=Color(0.09,0.07,0.11,1)");
add("SakliTas", "objects/decor/balbal", 7, 53, "scale=Vector2(0.6,0.6)");
add("SakliLore", "objects/lore_spot", 7, 53, 'lines=PackedStringArray("Küçük bir taş. Çentiği parmakla silinmiş.", "Biri onu sayıdan saklamış.")', 'flag="mezar:sakli_tas"');
add("SakliArdic", "objects/goods_pickup", 9, 53, 'goods=Resource("res://data/items/ardic.tres")', "amount=1", 'pickup_flag="ardic:mezar"');
// Düşmanlar
add("KaraGolge3", "enemies/kara_golge/kara_golge", 27, 37); add("KaraGolge4", "enemies/kara_golge/kara_golge", 20, 37);
add("KalkanliGolge2", "enemies/kalkanli_golge/kalkanli_golge", 13, 37, "start_facing=1");
add("Uzut2", "enemies/uzut/uzut", 8, 46); add("Sigitci2", "enemies/sigitci/sigitci", 29, 46.4);
// Işık ve döküntü
[["Mangal8", 36, 37], ["Mangal9", 17, 37], ["Mangal10", 10, 47], ["Mangal11", 25, 47]].forEach((m) => add(m[0], "objects/decor/brazier", m[1], m[2]));
[["Kemik6", 23, 37], ["Kemik7", 19, 53], ["Kemik8", 9, 53]].forEach((k) => add(k[0], "objects/decor/bone_pile", k[1], k[2]));
[["Mantar6", 21, 53], ["Mantar7", 6, 47], ["Mantar8", 29, 64]].forEach((k) => add(k[0], "objects/decor/glow_mushrooms", k[1], k[2]));
[["KokSayilan1", 30, 32], ["KokSayilan2", 14, 32], ["KokSayilan3", 12, 41], ["KokSayilan4", 27, 41]].forEach((k) => add(k[0], "objects/decor/sarkan_kok", k[1], k[2]));
add("Sarkit3", "objects/traps/stalactite", 23, 32);
fs.writeFileSync(__dirname + "/mezar_ot139.txt", out.join("\n") + "\n");
