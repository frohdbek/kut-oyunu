extends SceneTree
## Arayüz çizimlerini üretir: assets/ui/frames/<ad>.png. Çerçeveler dokuz dilimlidir (StyleBoxTexture);
## kenar payları ui_theme.tres içindeki texture_margin değerleriyle aynı kalmalı (MARGINS).
## Çalıştırma: godot --headless --path . -s res://tools/ui/build_ui.gd, ardından --import.
## Yalnızca bazıları için sona adlarını ekle: ... -- panel logo
##
## Motifler: keçe dokusu (Pazırık keçeleri), köşelerde geometrik koçboynuzu kancası (kilim),
## kemer tokası gibi altın çerçeve, kilim şeridi, kurt başı madalyonu, Göktürk harfleri.

const Palette := preload("res://tools/sprites/palette.gd")
const Tiles := preload("res://tools/environment/ground_tiles.gd")
const OUTPUT := "res://assets/ui/frames/"

## Çizim → dokuz dilim kenar payı (sol, üst, sağ, alt). Tema bunlarla kurulur; testler de denetler.
const MARGINS := {
	panel = [10, 10, 10, 10],
	inset = [4, 4, 4, 4],
	button = [6, 7, 6, 7],
	button_focus = [10, 7, 10, 7],
	button_disabled = [6, 7, 6, 7],
	tab = [5, 5, 5, 4],
	tab_focus = [5, 5, 5, 4],
	bar = [2, 2, 2, 2],
	bar_boss = [13, 5, 13, 3],
	bar_life = [3, 3, 13, 3],
	bar_stamina = [3, 2, 10, 2],
	bar_tin = [3, 2, 10, 2],
	strip = [14, 3, 14, 3],
	slider = [2, 2, 2, 2],
	slider_fill = [1, 2, 1, 2],
	slider_fill_focus = [1, 2, 1, 2],
}

const X := Palette.OUTLINE
const FELT: Array[Color] = [Color("080a17"), Color("0d1022"), Color("131731"), Color("1b2142")]

var _art := {
	panel = _panel,
	inset = _inset,
	button = _button,
	button_focus = _button_focus,
	button_disabled = _button_disabled,
	tab = _tab,
	tab_focus = _tab_focus,
	divider = _divider,
	bar = _bar,
	bar_boss = _bar_boss,
	bar_life = _vital.bind(13, Palette.CRIMSON),
	bar_stamina = _vital.bind(9, Palette.FOREST),
	bar_tin = _vital.bind(9, Palette.SKY),
	slot = _slot,
	yarmak = _tab_icon.bind(COIN),
	durum_zehir = _tab_icon.bind(STATUS.zehir),
	durum_agir = _tab_icon.bind(STATUS.agir),
	durum_kor = _tab_icon.bind(STATUS.kor),
	durum_ayi = _tab_icon.bind(STATUS.ayi),
	durum_can = _tab_icon.bind(STATUS.can),
	durum_soluk = _tab_icon.bind(STATUS.soluk),
	durum_guc = _tab_icon.bind(STATUS.guc),
	davul_yuva = _drum_slot.bind(22, false),
	davul_yuva_secili = _drum_slot.bind(28, true),
	davul_cember = _drum_wheel,
	strip = _strip,
	slider = _slider,
	slider_fill = _slider_fill.bind(false),
	slider_fill_focus = _slider_fill.bind(true),
	grabber = _grabber.bind(false),
	grabber_focus = _grabber.bind(true),
	medallion = _medallion,
	kut = _kut,
	kimiz = _kimiz,
	equipped = _equipped,
	tab_weapons = _tab_icon.bind(TAB_WEAPONS),
	tab_armors = _tab_icon.bind(TAB_ARMORS),
	tab_talismans = _tab_icon.bind(TAB_TALISMANS),
	tab_goods = _tab_icon.bind(TAB_GOODS),
	tab_kam = _tab_icon.bind(TAB_KAM),
	logo = _logo,
	map_alp = _map_mark.bind(MAP_ALP),
	map_tree = _map_mark.bind(MAP_TREE),
	map_post = _map_mark.bind(MAP_POST),
	map_boss = _map_mark.bind(MAP_BOSS),
	map_kut = _map_mark.bind(MAP_KUT),
}


func _initialize() -> void:
	quit.call_deferred()
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var wanted := OS.get_cmdline_user_args()
	for id: String in _art:
		if wanted.is_empty() or id in wanted:
			var image: Image = (_art[id] as Callable).call()
			image.save_png(OUTPUT + id + ".png")
			print("%s: %d×%d" % [id, image.get_width(), image.get_height()])


# --- Yardımcılar

static func _blank(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


static func _dot(image: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, color)


static func _rect(image: Image, at: Rect2i, color: Color) -> void:
	for y in range(at.position.y, at.end.y):
		for x in range(at.position.x, at.end.x):
			_dot(image, x, y, color)


## Dikdörtgenin kenarı: üstü ve solu açık (ışık), altı ve sağı koyu.
static func _frame(image: Image, at: Rect2i, light: Color, dark: Color) -> void:
	for x in range(at.position.x, at.end.x):
		_dot(image, x, at.position.y, light)
		_dot(image, x, at.end.y - 1, dark)
	for y in range(at.position.y, at.end.y):
		_dot(image, at.position.x, y, light)
		_dot(image, at.end.x - 1, y, dark)


## Keçe: dövülmüş yünün düzensiz lifleri. Tohum sabit, çizim her üretimde aynı çıkar.
static func _felt(image: Image, at: Rect2i, ramp: Array[Color], alpha := 1.0, seed_value := 7) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in range(at.position.y, at.end.y):
		for x in range(at.position.x, at.end.x):
			var roll := rng.randf()
			var tone := 1 if roll < 0.62 else 2 if roll < 0.86 else 0 if roll < 0.97 else 3
			var color: Color = ramp[tone]
			color.a = alpha
			_dot(image, x, y, color)


## Karakter haritası: her harf bir renk, nokta boş. Yazılan yerin sol üstü at.
static func _stamp(image: Image, rows: Array, colors: Dictionary, at: Vector2i, flip_x := false, flip_y := false) -> void:
	var h := rows.size()
	for row in h:
		var line: String = rows[row]
		for col in line.length():
			var key := line[col]
			if key == "." or not colors.has(key):
				continue
			var x := line.length() - 1 - col if flip_x else col
			var y := h - 1 - row if flip_y else row
			_dot(image, at.x + x, at.y + y, colors[key])


## Dört köşeye aynı motif, aynalanarak.
static func _corners(image: Image, rows: Array, colors: Dictionary, inset := 0) -> void:
	var w := (rows[0] as String).length()
	var h := rows.size()
	var right := image.get_width() - w - inset
	var bottom := image.get_height() - h - inset
	_stamp(image, rows, colors, Vector2i(inset, inset))
	_stamp(image, rows, colors, Vector2i(right, inset), true)
	_stamp(image, rows, colors, Vector2i(inset, bottom), false, true)
	_stamp(image, rows, colors, Vector2i(right, bottom), true, true)


## Tamgalı yarmak: ortası dört köşe delikli bakır, yanında boy tamgası
const COIN := ["..xxxx..", ".xLLLkx.", "xLrLLrkx", "xLLxxLkx", "xLLxxkkx", "xLrLkrkx", ".xkkkkx.", "..xxxx.."]
## Alp'in geçici hallerinin simgeleri (StatusRow)
const STATUS := {
	zehir = ["...x...", "..xgx..", "..xgx..", ".xgGgx.", "xggGggx", "xgggggx", ".xgggx.", "..xxx.."],
	agir = [".xxxxx.", ".xbBbx.", "..xbx..", ".xxbxx.", "xbbbbbx", "xbBBbbx", "xbbbbbx", ".xxxxx."],
	kor = [".......", ".xxxxx.", "xbbbbbx", "xbrRrbx", "xbbbbbx", ".xxxxx.", "..R.R..", "..R...."],
	ayi = [".xx.xx.", "xLlxlLx", "xlllllx", "xlxlxlx", "xllLllx", ".xlxlx.", "..xxx..", "......."],
	can = [".xx.xx.", "xRRxRRx", "xRrrrRx", "xrrrrrx", ".xrrrx.", "..xrx..", "...x...", "......."],
	soluk = [".......", "xSSSx..", "....Sx.", "xssssx.", ".......", "xSSSSx.", ".....Sx", "...xSx."],
	guc = ["...x...", "..xBx..", "..xBx..", "..xbx..", "..xbx..", ".x222x.", "..xlx..", "...x..."],
}
const GOLD_KEYS := {
	"g": Color("4f8f33"), "G": Color("a6e06a"),
	"x": X, "0": Palette.GOLD[0], "1": Palette.GOLD[1], "2": Palette.GOLD[2], "3": Palette.GOLD[3],
	"r": Palette.CRIMSON[2], "R": Palette.CRIMSON[3], "d": Palette.CRIMSON[1],
	"b": Palette.BONE[2], "B": Palette.BONE[3], "s": Palette.SKY[2], "S": Palette.SKY[3],
	"n": Palette.NAVY[1], "N": Palette.NAVY[2], "l": Palette.LEATHER[2], "L": Palette.LEATHER[3],
	"k": Palette.LEATHER[1],
}

## Köşedeki koçboynuzu: iki kanca köşeden çıkıp içe kıvrılır; ortalarında kızıl göz.
const HORN_CORNER := [
	"xxxxxxxxxx",
	"x33333332x",
	"x3xxxxx21x",
	"x3x222x1x.",
	"x3x2rx21x.",
	"x3x2x21x..",
	"x3x221x...",
	"x2111x....",
	"x21xx.....",
	"xxx.......",
]


# --- Paneller

## Ana çerçeve: keçe zemin, dikişli deri kenar, altın çizgi, köşelerde koçboynuzu.
func _panel() -> Image:
	var image := _blank(32, 32)
	var size := Rect2i(0, 0, 32, 32)
	_felt(image, size.grow(-3), FELT, 0.95)
	_frame(image, size, X, X)
	_frame(image, size.grow(-1), Palette.GOLD[2], Palette.GOLD[1])
	_frame(image, size.grow(-2), Palette.LEATHER[2], Palette.LEATHER[1])
	_frame(image, size.grow(-3), Palette.LEATHER[1], Palette.LEATHER[0])
	_frame(image, size.grow(-4), Palette.GOLD[0], Color(Palette.GOLD[0], 0.6))
	for i in range(10, 22, 3): # Deri kenardaki dikiş
		for p: Vector2i in [Vector2i(i, 2), Vector2i(i, 29), Vector2i(2, i), Vector2i(29, i)]:
			_dot(image, p.x, p.y, Palette.BONE[1])
	_corners(image, HORN_CORNER, GOLD_KEYS)
	return image


## İç kutu: açıklama ve lore yazıları. Koyu keçe, ince deri kenar, üstte gölge.
func _inset() -> Image:
	var image := _blank(16, 16)
	var size := Rect2i(0, 0, 16, 16)
	_felt(image, size.grow(-1), [Color("05060f"), Color("0a0c1b"), Color("0f1226"), Color("161b36")], 0.9, 3)
	_frame(image, size, Palette.LEATHER[1], Palette.LEATHER[2])
	for x in range(1, 15):
		_dot(image, x, 1, Color(X, 0.8))
	for corner: Vector2i in [Vector2i(0, 0), Vector2i(15, 0), Vector2i(0, 15), Vector2i(15, 15)]:
		_dot(image, corner.x, corner.y, Palette.GOLD[1])
	return image


# --- Düğmeler

## Seçili olmayan düğme: sade deri şerit, belli belirsiz.
func _button() -> Image:
	var image := _blank(24, 16)
	var size := Rect2i(0, 0, 24, 16)
	_rect(image, size.grow(-1), Color(Palette.NAVY[0], 0.7))
	_frame(image, size, Color(Palette.LEATHER[2], 0.9), Color(Palette.LEATHER[1], 0.9))
	for x in range(2, 22, 2):
		_dot(image, x, 14, Color(Palette.LEATHER[2], 0.5))
	return image


func _button_disabled() -> Image:
	var image := _blank(24, 16)
	var size := Rect2i(0, 0, 24, 16)
	_rect(image, size.grow(-1), Color(Palette.NAVY[0], 0.45))
	_frame(image, size, Color(Palette.FUR[1], 0.6), Color(Palette.FUR[0], 0.6))
	return image


## Seçili düğme: altın kemer tokası. Solda tokanın dili (kurt dişi), sağda perçin; zemin koyu kızıl keçe.
func _button_focus() -> Image:
	var image := _blank(24, 16)
	var size := Rect2i(0, 0, 24, 16)
	_felt(image, size.grow(-2), [Color("1e0710"), Palette.CRIMSON[0], Color("3a0d18"), Palette.CRIMSON[1]], 1.0, 11)
	_frame(image, size, X, X)
	_frame(image, size.grow(-1), Palette.GOLD[3], Palette.GOLD[1])
	# Tokanın dili: sola bakan kurt dişi, ortası boydan boya uzayabilir.
	var tongue := [
		"..........",
		"..........",
		"....x.....",
		"...x2x....",
		"..x23x....",
		".x2332x...",
		".x3332x...",
		".x3332x...",
		".x2321x...",
		"..x21x....",
		"..x21x....",
		"...xx.....",
	]
	_stamp(image, tongue, GOLD_KEYS, Vector2i(1, 2))
	for y: int in [5, 10]: # Sağdaki perçinler
		_stamp(image, ["x3", "21"], GOLD_KEYS, Vector2i(20, y))
	return image


## Sekme: deri dil; seçili olanı altın kenarlı, kızıl.
func _tab() -> Image:
	var image := _blank(16, 14)
	_rect(image, Rect2i(1, 1, 14, 13), Color(Palette.LEATHER[1], 0.85))
	_frame(image, Rect2i(0, 0, 16, 15), Palette.LEATHER[2], Palette.LEATHER[0])
	_dot(image, 0, 0, Color.TRANSPARENT)
	_dot(image, 15, 0, Color.TRANSPARENT)
	for x in 16:
		_dot(image, x, 13, Palette.GOLD[0])
	return image


func _tab_focus() -> Image:
	var image := _blank(16, 14)
	_felt(image, Rect2i(1, 1, 14, 13), [Color("1e0710"), Palette.CRIMSON[0], Color("3a0d18"), Palette.CRIMSON[1]], 1.0, 5)
	_frame(image, Rect2i(0, 0, 16, 15), Palette.GOLD[3], Palette.GOLD[1])
	_dot(image, 0, 0, Color.TRANSPARENT)
	_dot(image, 15, 0, Color.TRANSPARENT)
	_stamp(image, [".2.", "2r2", ".2."], GOLD_KEYS, Vector2i(6, 1)) # Üstte küçük kilim gözü
	for x in range(1, 15):
		_dot(image, x, 13, Palette.GOLD[2])
	return image


## Kilim şeridi: yan yana baklavalar, içinde göz. Yatay döşenir (12 px'te bir yinelenir).
func _divider() -> Image:
	var image := _blank(12, 7)
	_stamp(image, [
		"111111111111",
		"..r.....2...",
		".r2r...2r2..",
		"r2B2r.2rBr2.",
		".r2r...2r2..",
		"..r.....2...",
		"111111111111",
	], GOLD_KEYS, Vector2i.ZERO)
	return image


# --- Barlar

## HUD barlarının çerçevesi: ince altın kenar, iç kısmı boş (StatBar doldurur).
func _bar() -> Image:
	var image := _blank(8, 8)
	var size := Rect2i(0, 0, 8, 8)
	_frame(image, size, X, X)
	_frame(image, size.grow(-1), Palette.GOLD[1], Palette.GOLD[0])
	return image


## Alp'in barı: altın kenar, sağ ucunda taşlı toka. Taş barın renginden; boyu sabittir.
func _vital(h: int, gem: Array[Color]) -> Image:
	var r := h / 2
	var w := h * 2 + 8
	var image := _blank(w, h)
	var body := Rect2i(0, 1, w - r, h - 2)
	_frame(image, body, X, X)
	_frame(image, Rect2i(1, 2, w - r - 2, h - 4), Palette.GOLD[2], Palette.GOLD[0])
	_rect(image, Rect2i(2, 3, w - 2 * r - 4, h - 6), Color.TRANSPARENT)
	for y in h: # Baklava toka
		for x in h:
			var d := absi(x - r) + absi(y - r)
			if d > r:
				continue
			var light := x + y < h - 1
			var color: Color = X if d == r else Palette.GOLD[3 if light else 1] if d == r - 1 else gem[3 if x + y < r + 1 else 2 if light else 1]
			_dot(image, w - h + x, y, color)
	_dot(image, w - 1 - r, r, gem[3].lightened(0.4))
	return image


## Kemer yuvası: dikişli deri göz, köşelerinde altın perçin.
func _slot() -> Image:
	var image := _blank(20, 20)
	var size := Rect2i(0, 0, 20, 20)
	_felt(image, size.grow(-2), [Color("05060f"), Color("0a0c1b"), Color("0f1226"), Color("161b36")], 0.85, 9)
	_frame(image, size, X, X)
	_frame(image, size.grow(-1), Palette.LEATHER[3], Palette.LEATHER[1])
	for i in range(5, 16, 3):
		for p: Vector2i in [Vector2i(i, 1), Vector2i(i, 18), Vector2i(1, i), Vector2i(18, i)]:
			_dot(image, p.x, p.y, Palette.BONE[1])
	for corner: Vector2i in [Vector2i(1, 1), Vector2i(17, 1), Vector2i(1, 17), Vector2i(17, 17)]:
		_stamp(image, ["32", "21"], GOLD_KEYS, corner)
	return image


## Büyü yuvası: kemerin yuvasıyla aynı keçe ve dikişli deri, ama yuvarlak: küçük bir davul.
func _drum_slot(across: int, is_chosen: bool) -> Image:
	var image := _blank(across, across)
	_felt(image, Rect2i(0, 0, across, across), [Color("05060f"), Color("0a0c1b"), Color("0f1226"), Color("161b36")], 0.85, 9)
	var center := Vector2(across - 1, across - 1) * 0.5
	var edge := across * 0.5
	var rim: Array[Color] = Palette.GOLD if is_chosen else Palette.LEATHER
	for y in across:
		for x in across:
			var d := Vector2(x, y).distance_to(center)
			var lit := 3 if x + y < across else 1
			if d > edge:
				_dot(image, x, y, Color.TRANSPARENT)
			elif d > edge - 1.0:
				_dot(image, x, y, X)
			elif d > edge - (3.0 if is_chosen else 2.0):
				_dot(image, x, y, rim[lit])
			elif is_chosen and d > edge - 4.0:
				_dot(image, x, y, X)
	for i in 12 if is_chosen else 10: # Derinin dikişi
		var at := center + Vector2.from_angle(TAU * (i + 0.5) / (12 if is_chosen else 10)) * (edge - 1.6)
		_dot(image, roundi(at.x), roundi(at.y), Palette.GOLD[0] if is_chosen else Palette.BONE[1])
	return image


## Büyü çemberi: kamın davulunun yüzü. Gerili deri, kızıl gök ve yer çizgisi, kasnakta perçin ve çıngırak.
func _drum_wheel() -> Image:
	var across := 158
	var image := _blank(across, across)
	var hide: Array[Color] = [Color("24171b"), Color("2f1f20"), Color("3a2826"), Color("48342d")]
	_felt(image, Rect2i(0, 0, across, across), hide, 0.96, 21)
	var center := Vector2(across - 1, across - 1) * 0.5
	var edge := across * 0.5
	for y in across:
		for x in across:
			var offset := Vector2(x, y) - center
			var d := offset.length()
			var lit := 3 if x + y < across * 0.8 else 2 if x + y < across * 1.2 else 1
			if d > edge:
				_dot(image, x, y, Color.TRANSPARENT)
			elif d > edge - 1.0 or absf(d - (edge - 7.0)) < 0.7:
				_dot(image, x, y, X)
			elif d > edge - 7.0:
				_dot(image, x, y, Palette.LEATHER[lit])
			elif d > edge - 8.5:
				_dot(image, x, y, Palette.GOLD[lit])
			elif absf(d - 32.0) < 0.6 or (d < 32.0 and d > 29.0 and (int(rad_to_deg(offset.angle()) + 360.0) / 9) % 2 == 0):
				_dot(image, x, y, Palette.CRIMSON[1])
	for i in 24:
		var at := center + Vector2.from_angle(TAU * i / 24.0) * (edge - 4.0)
		_stamp(image, ["32", "21"], GOLD_KEYS, Vector2i(at.round()) - Vector2i.ONE)
	return image


## Boss barı: iki ucunda içe kıvrılan koçboynuzu, ortası altın çerçeve. Boyu sabittir (14 px):
## boynuzlar dikey dilime taşar, bar bu boydan başka boyda çizilmemeli.
func _bar_boss() -> Image:
	var image := _blank(32, 14)
	var horn := [
		"...xxxxx.....",
		"..x23332x....",
		".x2xxxxx3x...",
		"x2x.....x3xxx",
		"x3x.xxx..x322",
		"x3x.x23x.x3x.",
		"x3x.x3rx.x3x.",
		"x3x.x2xx.x2x.",
		"x2x..x..x21x.",
		".x21xxxx21xx.",
		"..x11111xx2x.",
		"...xxxxx.x111",
		".........xxxx",
		".............",
	]
	_stamp(image, horn, GOLD_KEYS, Vector2i(0, 0))
	_stamp(image, horn, GOLD_KEYS, Vector2i(19, 0), true)
	for x in range(13, 19):
		_dot(image, x, 3, X)
		_dot(image, x, 4, Palette.GOLD[2])
		_dot(image, x, 11, Palette.GOLD[1])
		_dot(image, x, 12, X)
	return image


## Ekranın altındaki söz şeridi: iki yana doğru solan keçe, üstte ve altta ince altın çizgi.
func _strip() -> Image:
	var image := _blank(32, 12)
	for x in 32:
		var edge := minf(minf(x, 31 - x) / 13.0, 1.0)
		for y in 12:
			var color: Color = FELT[1] if (x * 7 + y * 3) % 5 else FELT[2]
			color.a = 0.82 * edge
			_dot(image, x, y, color)
		_dot(image, x, 0, Color(Palette.GOLD[1], edge * 0.8))
		_dot(image, x, 11, Color(Palette.GOLD[0], edge * 0.8))
	return image


# --- Kaydırıcı

func _slider() -> Image:
	var image := _blank(8, 6)
	_rect(image, Rect2i(0, 0, 8, 6), X)
	_rect(image, Rect2i(1, 1, 6, 4), Palette.LEATHER[0])
	_rect(image, Rect2i(1, 1, 6, 1), Color("000000"))
	return image


func _slider_fill(focused: bool) -> Image:
	var image := _blank(4, 6)
	var ramp := Palette.GOLD if focused else Palette.BRASS
	_rect(image, Rect2i(0, 1, 4, 4), ramp[2])
	_rect(image, Rect2i(0, 1, 4, 1), ramp[3])
	_rect(image, Rect2i(0, 4, 4, 1), ramp[1])
	return image


## Kaydırıcının tutamağı: dikey kemer tokası.
func _grabber(focused: bool) -> Image:
	var image := _blank(5, 11)
	var keys := GOLD_KEYS.duplicate()
	if not focused:
		keys["3"] = Palette.BONE[2]
		keys["2"] = Palette.BONE[1]
		keys["1"] = Palette.BONE[0]
	_stamp(image, [
		".xxx.",
		"x323x",
		"x2x1x",
		"x2x1x",
		"x3r1x",
		"x3r1x",
		"x2x1x",
		"x2x1x",
		"x211x",
		".xxx.",
		".....",
	], keys, Vector2i.ZERO)
	return image


# --- HUD simgeleri

## Kurt başı madalyonu: perçinli altın halka içinde bozkurt başı (Göktürk tuğundaki kurt), iki yanda koçboynuzu.
func _medallion() -> Image:
	var image := _blank(36, 36)
	var center := Vector2(17.5, 17.5)
	for y in 36:
		for x in 36:
			var d := Vector2(x, y).distance_to(center)
			if d > 17.4:
				continue
			var tone := 3 if x + y < 26 else 2 if x + y < 42 else 1
			var sky := Palette.NAVY[1].lerp(Palette.SKY[1], clampf((y - 8) / 34.0, 0.0, 1.0) * 0.7)
			_dot(image, x, y, X if d > 16.4 else Palette.GOLD[tone] if d > 14.4 else Palette.GOLD[0] if d > 13.4 else X if d > 12.6 else sky)
	for i in 8: # Perçinler
		var p := center + Vector2.from_angle(i * TAU / 8.0 + PI / 8.0) * 15.4
		_stamp(image, ["rd", "dx"], GOLD_KEYS, Vector2i(p.round()) - Vector2i.ONE)
	_stamp(image, [
		"....x...x...........",
		"...xSx.xSx..........",
		"...xSsxSssx.........",
		"..xSsssSsssx........",
		"..xSssssssssxx......",
		".xSssssssss3xsxx....",
		".xSsssssssxxssssxx..",
		"xSssssssssssssssssx.",
		"xSsssssssssssssssxx.",
		"xSssssssssBBBBBxx...",
		"xSsssssssBxBxBx.....",
		"xSssssssssxxxx......",
		"xnsssssssBBBx.......",
		"xnnssssssssx........",
		".xnnsssssxx.........",
		".xnnnssssx..........",
		"..xnnnsssx..........",
		"...xxxxxx...........",
	], GOLD_KEYS, Vector2i(9, 9))
	return image


## Kut tanesi: gök renkli kor, altın hale.
func _kut() -> Image:
	var image := _blank(9, 9)
	_stamp(image, [
		"....1....",
		"...x2x...",
		"..xsSsx..",
		".xsSSSsx.",
		"12SSSSS21",
		".xsSSSsx.",
		"..xsSsx..",
		"...x2x...",
		"....1....",
	], GOLD_KEYS, Vector2i.ZERO)
	return image


## Kımız tulumu, küçük: deri tulum, altın bağ.
func _kimiz() -> Image:
	var image := _blank(9, 10)
	_stamp(image, [
		"...xxx...",
		"...xbx...",
		"..x323x..",
		".xxLlkxx.",
		"xLLllllkx",
		"xLlllllkx",
		"xLlllllkx",
		"xllllllkx",
		".xkkkkkx.",
		"..xxxxx..",
	], GOLD_KEYS, Vector2i.ZERO)
	return image


## Kuşanılan eşyanın rozeti: küçük altın toka.
func _equipped() -> Image:
	var image := _blank(9, 9)
	_stamp(image, [
		"..xxxxx..",
		".x33332x.",
		"x3xxxxx1x",
		"x3x.x.x1x",
		"x3xxrxx1x",
		"x3x.x.x1x",
		"x2xxxxx1x",
		".x21111x.",
		"..xxxxx..",
	], GOLD_KEYS, Vector2i.ZERO)
	return image


const TAB_WEAPONS := [ # Kılıç ve balçak
	"........xx",
	".......x3x",
	"......x3x.",
	".....x3x..",
	"....x3x...",
	".x.x3x....",
	"..x2x.....",
	".x2x2x....",
	"x1x.x.....",
	"xx........",
]
const TAB_ARMORS := [ # Kaftan
	".xx..xx.",
	"x22xx22x",
	"x2r22r2x",
	"xxr22rxx",
	".xr22rx.",
	".x3333x.",
	".xr22rx.",
	".xrr2rx.",
	".xxxxxx.",
]
const TAB_TALISMANS := [ # Yüzük ve taş
	"...xx...",
	"..xSsx..",
	"..xssx..",
	".x3xx3x.",
	"x3x..x1x",
	"x2x..x1x",
	".x2xx1x.",
	"..xxxx..",
]
const TAB_GOODS := [ # Heybe: iki gözlü torba
	".xxxxxxxx.",
	"x23333332x",
	"xlrlllrlkx",
	"xllllllllx",
	"xlLlxxlLlx",
	"xllx..xllx",
	"xlkx..xlkx",
	".xx....xx.",
]
const TAB_KAM := [ # Kam davulu: kasnak, ortada kızıl çapraz
	"..xxxxx..",
	".x32223x.",
	"x3BBrBB3x",
	"x2BBrBB2x",
	"x2rrrrr2x",
	"x2BBrBB2x",
	"x1BBrBB1x",
	".x11111x.",
	"..xxxxx..",
]


func _tab_icon(rows: Array) -> Image:
	var image := _blank(10, 10)
	var h := rows.size()
	var w := (rows[0] as String).length()
	_stamp(image, rows, GOLD_KEYS, Vector2i((10 - w) / 2, (10 - h) / 2))
	return image


# --- Harita işaretleri

const MAP_ALP := [ # Çözülmüş kara saç, ak yüz, kızıl göz
	"..xxxxx..",
	".xaaAaax.",
	"xaaAaaaax",
	"xaaeeeeax",
	"xaarerrax",
	"xaaeeeeax",
	"xaxeeexax",
	"xax.x.xax",
	".x.....x.",
]
const MAP_TREE := [ # Bez bağlı dilek ağacı
	"..xxxxx..",
	".xgggggx.",
	"xgghggggx",
	"xggggrhgx",
	"xgrgggggx",
	".xxgbgxx.",
	"...xbx...",
	"...xbx...",
	"..xbbbx..",
]
const MAP_POST := [ # Yuları bağlı at kazığı
	"...xxx...",
	"..x343x..",
	"...x3x...",
	"..x444x..",
	"...xbx4x.",
	"...xbxx4x",
	"...xbx.x.",
	"...xbx...",
	"...xbx...",
]
const MAP_BOSS := [ # Boynuzlu baş
	"x.......x",
	"4x.....x4",
	"44xxxxx44",
	"x4rrrrr4x",
	".xrrrrrx.",
	".x3xrx3x.",
	".xrrrrrx.",
	"..xrxrx..",
	"...xxx...",
]
const MAP_KUT := [ # Düşen Kut
	"....x....",
	"...xkx...",
	"..xkwkx..",
	".xkwwwkx.",
	"xkwwwwwkx",
	".xkwwwkx.",
	"..xkwkx..",
	"...xkx...",
	"....x....",
]
const MAP_KEYS := {
	"x": X, "r": Palette.CRIMSON[3], "s": Palette.SKIN[3], "g": Palette.FOREST[3], "h": Palette.BONE[3],
	"b": Palette.LEATHER[3], "3": Palette.GOLD[2], "4": Palette.BONE[3], "k": Palette.SKY[2], "w": Palette.SKY[3],
	"a": Color("373142"), "A": Color("646f91"), "e": Palette.ASHEN[3],
}


func _map_mark(rows: Array) -> Image:
	var image := _blank(9, 9)
	_stamp(image, rows, MAP_KEYS, Vector2i.ZERO)
	return image


# --- Logo

## Bloklu Latin harfleri, 5×7.
const LATIN := {
	K = ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
	U = ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
	T = ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
}
const LOGO_SCALE := 6
const RUNE_SCALE := 2


## KUT: altın, oyulmuş harfler; üstünde sağdan sola Göktürk harfleriyle "kut", iki yanında koçboynuzu.
func _logo() -> Image:
	var gap := 2 * LOGO_SCALE
	var letter := Vector2i(5, 7) * LOGO_SCALE
	var word_w := letter.x * 3 + gap * 2
	var horn_w := 28
	var width := word_w + horn_w * 2 + 8
	var runes_h := 8 * RUNE_SCALE
	var height := runes_h + 6 + letter.y + 4
	var image := _blank(width, height)
	var left := horn_w + 4
	var top := runes_h + 6
	for i in 3:
		_carve(image, LATIN["KUT"[i]], Vector2i(left + i * (letter.x + gap), top), LOGO_SCALE)
	# Göktürk "kut" (t-u-q, ekranda soldan sağa), harfler arası boşlukla ortalanır.
	var word: Array = Tiles.WORDS[0]
	var runes_w := 0
	for id: String in word:
		runes_w += (Tiles.LETTERS[id][0] as String).length() * RUNE_SCALE + 3 * RUNE_SCALE
	var x := (width - runes_w + 3 * RUNE_SCALE) / 2
	for id: String in word:
		var rows: Array = Tiles.LETTERS[id]
		_carve(image, rows, Vector2i(x, 1), RUNE_SCALE, Palette.CRIMSON)
		x += (rows[0] as String).length() * RUNE_SCALE + 3 * RUNE_SCALE
	var horn := [
		"....xxxxxx....",
		"..xx233332xx..",
		".x23xxxxxx31x.",
		"x23x......x1x.",
		"x3x..xxxx..x1x",
		"x3x.x2332x.x1x",
		"x3x.x3xx1x.x1x",
		"x2x.x3x.xx.x1x",
		"x2x.x21x...x1x",
		".x21xx.....x1x",
		"..x1x.....x21x",
		"...x....xx21x.",
		"........x11x..",
		".........xx...",
	]
	var small := _blank(14, 14)
	_stamp(small, horn, GOLD_KEYS, Vector2i.ZERO)
	small.resize(28, 28, Image.INTERPOLATE_NEAREST)
	var horn_y := top + (letter.y - 28) / 2
	image.blend_rect(small, Rect2i(0, 0, 28, 28), Vector2i(0, horn_y))
	small.flip_x()
	image.blend_rect(small, Rect2i(0, 0, 28, 28), Vector2i(width - 28, horn_y))
	_outline(image)
	return image


## Harfi ölçekleyip oyar: üst ve sol kenar ışık, alt ve sağ gölge.
static func _carve(image: Image, rows: Array, at: Vector2i, scale: int, ramp: Array[Color] = Palette.GOLD) -> void:
	for row in rows.size():
		var line: String = rows[row]
		for col in line.length():
			if line[col] != "#":
				continue
			for sy in scale:
				for sx in scale:
					var tone := 2
					if sy == 0 and (row == 0 or (rows[row - 1] as String)[col] != "#"):
						tone = 3
					elif sx == 0 and (col == 0 or line[col - 1] != "#"):
						tone = 3
					elif sy == scale - 1 and (row == rows.size() - 1 or (rows[row + 1] as String)[col] != "#"):
						tone = 1
					elif sx == scale - 1 and (col == line.length() - 1 or line[col + 1] != "#"):
						tone = 1
					_dot(image, at.x + col * scale + sx, at.y + row * scale + sy, ramp[tone])


## Dolu piksellerin çevresine koyu kontur.
static func _outline(image: Image) -> void:
	var source := image.duplicate() as Image
	for y in image.get_height():
		for x in image.get_width():
			if source.get_pixel(x, y).a > 0.0:
				continue
			for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var p := Vector2i(x, y) + offset
				if p.x >= 0 and p.y >= 0 and p.x < image.get_width() and p.y < image.get_height() \
						and source.get_pixel(p.x, p.y).a > 0.5:
					image.set_pixel(x, y, X)
					break
