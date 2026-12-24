// OT-82: Gözcü Sırtı'nın doğu yarısı: ova hendeğin ardında basamak basamak sırta çıkar, sırttan yanan oba görünür. → giris_ot82.txt
const fs = require("fs"); const out = ["# OT-82: bu dosyayı giris_ot82.js üretir; giris_ot78.txt uygulanmış bölümün üstüne uygulanır"]; const o = (s) => out.push(s);
const fill = (x0, y0, x1, y1, c) => o(`fill ${x0} ${y0} ${x1} ${y1} ${c}`);
const add = (name, scene, x, y, ...p) => o(`add ${name} res://scenes/${scene}.tscn ${Math.round(x * 16)} ${y * 16} ${p.map((s) => s.replace(/ /g, "\\s")).join(" ")}`);
const deco = (name, scene, x, y, ...p) => add(name, "objects/decor/" + scene, x, y, ...p);
const kir = (name, kind, x, y) => add(name, "objects/breakables/breakable", x, y, `data=Resource("res://data/breakables/${kind}.tres")`);

// Zemin: [ilk sütun, son sütun, üst satır]. Basamaklar tek karodur ve seyrektir: at hızını kesmeden, tuşsuz aşar (`ride_step`).
const STEPS = [[303, 319, 32], [328, 335, 32], [336, 340, 31], [341, 346, 30], [347, 351, 29], [352, 356, 28], [357, 361, 27], [362, 370, 26], [371, 373, 27], [374, 376, 28], [377, 380, 29], [381, 419, 30]];
STEPS.forEach(([a, b, y]) => fill(a, y, b, 33, "#"));
const top = (x) => (STEPS.find(([a, b]) => x >= a && x <= b + 0.99) || [0, 0, 33])[2];
const on = (fn) => (name, kind, x, ...p) => fn(name, kind, x, top(x), ...p);
const put = on(deco), brk = on(kir);

// Ova: sazlı gölcük, eski taşlar
add("OvaGolcugu", "objects/world/water", 294, 33, "size=Vector2(112,12)", "is_puddle=true");
put("Saz1", "reeds", 290); put("Saz2", "reeds", 298.5);
put("OvaCami", "dark_pine", 264.5); brk("GirisKirik1", "yel_calisi", 281);
o("set AtAlistirma range_to=4820.0"); // At ovada kalır, yokuşa çıkmaz
o(`move Balbal3 ${287 * 16} ${33 * 16}`); put("Balbal4", "balbal", 301);
o(`move Tug3 ${314 * 16} ${32 * 16}`); brk("GirisKirik2", "tekerlek", 307);
// Hendeğin dibinde atlayamayan at
deco("HendekAti", "at_iskeleti", 324.5, 38);
// Yokuş: kaçanların arabası, sonra sıra sıra taşlar
put("Kagni1", "kagni", 332); brk("GirisKirik3", "sandik", 335);
[338, 343, 349, 353.5, 357.6].forEach((x, i) => put(`SiraTas${i + 1}`, "balbal", x));
o(`move KaraGolge4 ${345 * 16} ${30 * 16}`); o(`move KaraGolge5 ${355 * 16} ${28 * 16}`);
// Sırt: yalnız çam, tuğ ve aşağıda yanan oba
put("SirtTasi", "balbal", 361); put("SirtCami", "dark_pine", 369); put("SirtTugu", "tug", 364.5);
add("YananOba", "objects/giris/yanan_oba", 364, 26); add("YananTepe", "objects/giris/yanan_tepe", 364, 26); o("set UzakVadi near=@YananOba near_hill=@YananTepe");
// Oba'nın kapısı
o(`move ObaSuru ${382 * 16} ${30 * 16}`); o(`move ObaAtesi1 ${386.3 * 16} ${30 * 16}`); o(`move YanikCadir1 ${390 * 16} ${30 * 16}`); o(`move ObaAtesi2 ${394.5 * 16} ${30 * 16}`); o(`move YanikCadir2 ${400 * 16} ${30 * 16}`);
put("ObaTugu", "tug", 384.5); brk("GirisKirik4", "besik", 388); brk("GirisKirik5", "yayik", 392.5); brk("GirisKirik6", "tekerlek", 396.5);
put("ObaSuru2", "palisade", 407);
add("Birds2", "objects/world/ground_birds", 0, 0);
out.pop();
fs.writeFileSync(__dirname + "/giris_ot82.txt", out.join("\n") + "\n");
