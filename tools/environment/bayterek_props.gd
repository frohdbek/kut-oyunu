extends "res://tools/environment/prop.gd"
## Bayterek'in katlarının nesneleri; `kind` hangisi olduğunu seçer (build_sprites.gd, _variants).

const Mace := preload("res://tools/sprites/mace.gd")

const CLOUDY: Array[Color] = [Color("5d6984"), Color("8e9bb4"), Color("bcc7d8"), Color("eaf0f6")]
const STORM: Array[Color] = [Color("2b3145"), Color("454d66"), Color("68728c"), Color("98a3b8")]
const SILVER: Array[Color] = [Color("41507e"), Color("7489b8"), Color("b4c6e6"), Color("f2f8ff")]
const GOWN: Array[Color] = [Color("5b6488"), Color("98a2c4"), Color("cdd5ec"), Color("f6f8ff")] ## Yayuçı'nın ak eteği
const GOWN_FAR: Array[Color] = [Color("3a4166"), Color("5b6488"), Color("8490b6"), Color("aab5d6")]
const PALE_SKIN: Array[Color] = [Color("8a5a48"), Color("c08a68"), Color("e3b48c"), Color("f7d8b4")]
const SKY_ROBE: Array[Color] = [Color("173a5e"), Color("24618c"), Color("3d93bb"), Color("86cfe4")]
const STAR: Array[Color] = [Color("232a52"), Color("3f4c84"), Color("7184c2"), Color("cfdcff")]
const IRON: Array[Color] = [Color("10131f"), Color("252b3d"), Color("434c64"), Color("8490aa")]
const LEAF: Array[Color] = [Color("2c3a1c"), Color("55702a"), Color("8a9e38"), Color("d8cf66")]
const BARK: Array[Color] = [Color("4a4550"), Color("8d8890"), Color("c4c0bf"), Color("f0ece4")]
const KUT_LEAF: Array[Color] = [Color("17506e"), Color("2b8db0"), Color("63cfe4"), Color("d2f8ff")]
const ROTTEN: Array[Color] = [Color("17120f"), Color("33281f"), Color("54432f"), Color("7d6748")]
const CHICK: Array[Color] = [Color("0c0918"), Color("231c40"), Color("443a6e"), Color("8a7bb8")] ## Anasının tüyü, daha yumuşak
const CHICK_DOWN: Array[Color] = [Color("352c50"), Color("61557c"), Color("9387a0"), Color("cfc3c8")]
const KNOT := Color("08050c")
const TWIG: Array[Color] = [Color("3b3230"), Color("6f6156"), Color("a5957f"), Color("d6c8aa")]
const SIZES := { ## kare, ayak
	asili = [Vector2i(96, 88), Vector2(48, 64)], bulut_basamak = [Vector2i(72, 28), Vector2(36, 5)],
	yildiz_basamak = [Vector2i(52, 18), Vector2(26, 2)], ay_basamak = [Vector2i(56, 18), Vector2(28, 3)],
	demir_kazik = [Vector2i(40, 300), Vector2(20, 150)], ay_bulutu = [Vector2i(140, 64), Vector2(70, 32)],
	yaprak_tac = [Vector2i(120, 60), Vector2(60, 30)], yayuci = [Vector2i(160, 128), Vector2(66, 122)],
	yavru = [Vector2i(100, 76), Vector2(47, 69)],
	yuva_orgu = [Vector2i(288, 64), Vector2(136, 60)], yuva_tuy = [Vector2i(56, 96), Vector2(18, 90)],
	kut_dali = [Vector2i(112, 44), Vector2(56, 20)],
	bulut_kapi = [Vector2i(56, 128), Vector2(28, 122)], gurz = [Vector2i(48, 40), Vector2(24, 36)], elbise = [Vector2i(56, 64), Vector2(28, 60)],
}

var kind := "asili":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]
		zoom = 1.35 if value == "yavru" else 1.0


func _init() -> void:
	super()
	rest = {wave = 0.0, up = 0.0, chirp = 0.0, knot = 1.0, airborne = true} # Basılan yerden aşağısı da çizilir
	kind = "asili"


func animations() -> Dictionary:
	match kind:
		"asili":
			return {
				Sleep = {fps = 1.0, loop = true, frames = [pose({leaf = 0.0})]},
				Idle = {fps = 5.0, loop = true, frames = range(6).map(func(i: int) -> Dictionary: return pose({leaf = 1.0, wave = i / 6.0}))},
			}
		"yavru":
			return {
				Idle = {fps = 4.0, loop = true, frames = range(6).map(func(i: int) -> Dictionary: return pose({chirp = 0.0, wave = i / 6.0}))},
				Free = {fps = 5.0, loop = true, frames = range(6).map(func(i: int) -> Dictionary: return pose({knot = 0.0, up = 1.0, chirp = [0.0, 0.0, 0.0, 0.5, 1.0, 0.6][i], wave = i / 6.0}))},
				Chirp = {fps = 7.0, loop = true, frames = [pose({chirp = 1.0}), pose({chirp = 0.2, wave = 0.5}), pose({chirp = 1.0, wave = 0.25}), pose({chirp = 0.0, wave = 0.75})]},
			}
		"kut_dali":
			return {
				Bud = {fps = 1.0, loop = true, frames = [pose({grow = 1.0})]},
				Grow = {fps = 16.0, loop = false, frames = [0.2, 0.45, 0.7, 0.9, 1.06, 1.0].map(func(g: float) -> Dictionary: return pose({grow = g}))},
				Idle = {fps = 5.0, loop = true, frames = range(6).map(func(i: int) -> Dictionary: return pose({grow = 1.0, wave = i / 6.0}))},
			}
		"yuva_tuy":
			return waves(6, 5.0)
		"yayuci", "bulut_kapi":
			return waves(8, 6.0)
	return super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	call("_" + kind, canvas, p)


## Asılı kütük: iki ucundan kökle tutulmuş ak kayın kütüğü. Düğümlüyken kuru, çözülünce yapraklanır. Basılan yer üstüdür (y 0).
func _asili(canvas: Canvas, p: Dictionary) -> void:
	var awake: float = p.get("leaf", 0.0)
	for side: float in [-1.0, 1.0]: # Kökler tepede birleşir
		var last := Vector2(24 * side, 8)
		for i in range(1, 12):
			var t := i / 11.0
			var at := Vector2(lerpf(24.0, 0.0, t * t) * side + sin(t * 9.0 + side) * 1.6, lerpf(4.0, -56.0, t))
			canvas.capsule(last, at, lerpf(2.4, 1.6, t), lerpf(2.4, 1.6, t), BARK)
			last = at
	canvas.capsule(Vector2(-21, 6), Vector2(21, 6), 6.0, 6.0, Palette.BONE)
	canvas.cloth(PackedVector2Array([Vector2(-26, 0), Vector2(26, 0), Vector2(26, 3), Vector2(-26, 3)]), Palette.BONE)
	for i in 9: # Kayın kabuğunun kara çentikleri
		var x := -20.0 + i * 5.0
		canvas.line(Vector2(x, 4 + noise(i, 2.0) * 5.0), Vector2(x + 2.0 + noise(i, 5.0) * 2.0, 4 + noise(i, 2.0) * 5.0), BARK[0], true)
	for side: float in [-1.0, 1.0]: # Kesik uçlar: yıl halkaları
		canvas.ellipse(Vector2(23 * side, 6), Vector2(3.0, 5.4), TIMBER)
		canvas.dot(Vector2(23 * side, 6), TIMBER[3])
		for i in 3: # Kütüğü saran kök
			canvas.line(Vector2((15 + i * 2) * side, 0), Vector2((16 + i * 2) * side, 11), BARK[1 + i % 2], true)
	if awake > 0.0:
		for i in 12:
			var side := -1.0 if i % 2 == 0 else 1.0
			var t := (i + 1) / 13.0
			var at := Vector2(lerpf(24.0, 0.0, t * t) * side + 3.0 * side, lerpf(2.0, -54.0, t) + sin(p.wave * TAU + i) * 0.8)
			canvas.ellipse(at, Vector2(2.8, 1.8), LEAF)
		for i in 5:
			var x := -16.0 + i * 8.0
			canvas.line(Vector2(x, 11), Vector2(x + sin(p.wave * TAU + i), 15 + noise(i, 8.0) * 5.0), LEAF[2])
	canvas.outline(Color("2c3146"))


func _puffs(canvas: Canvas, spots: Array, ramp: Array[Color]) -> void:
	canvas.merged(spots.map(func(s: Array) -> Array: return [Vector2(s[0], s[1]), Vector2(s[0] + s[3], s[1]), s[2], s[2]]), ramp, ramp[0])


func _bulut_basamak(canvas: Canvas, _p: Dictionary) -> void:
	_puffs(canvas, [[-22, 6, 6.0, 8], [-10, 7, 8.0, 14], [10, 6, 7.0, 10], [-14, 12, 5.0, 24]], CLOUDY)
	for x in range(-25, 26):
		if noise(x, 2.0) > 0.12:
			canvas.dot(Vector2(x, 0), CLOUDY[3])


## Demir Kazık'ın çevresinde dönen basamak: yıldız tozu tutmuş demir levha.
func _yildiz_basamak(canvas: Canvas, _p: Dictionary) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-22, 0), Vector2(22, 0), Vector2(17, 6), Vector2(0, 8), Vector2(-17, 6)]), STAR, 2)
	for x in range(-22, 23):
		canvas.dot(Vector2(x, 0), STAR[3] if noise(x, 1.0) > 0.35 else STAR[2])
	for i in 9:
		canvas.dot(Vector2(-16 + i * 4, 2 + noise(i, 7.0) * 4.0), Color.WHITE if i % 3 == 0 else STAR[3], true)
	for x: float in [-12.0, 12.0]:
		canvas.line(Vector2(x, 7), Vector2(x, 12), STAR[2])
		canvas.dot(Vector2(x, 13), STAR[3])


func _ay_basamak(canvas: Canvas, _p: Dictionary) -> void:
	for x in range(-23, 24): # Ayça: ince, iki ucu kalkık
		var t := absf(x) / 23.0
		var thick := 6.0 * (1.0 - t * t) + 1.0
		for y in int(thick) + 1:
			canvas.dot(Vector2(x, y), SILVER[3 if y == 0 else 2 if y < thick * 0.4 else 1 if y < thick * 0.8 else 0])
	for side: float in [-1.0, 1.0]:
		canvas.line(Vector2(side * 23, 0), Vector2(side * 27, -3), SILVER[3])
	for i in 5:
		canvas.dot(Vector2(-14 + i * 7, 10 + noise(i, 3.0) * 4.0), SILVER[2])


## Demir Kazık: göğün ortasına çakılı demir direk; Altın Kazık, Kutup Yıldızı. Tepesinde yıldız yanar.
func _demir_kazik(canvas: Canvas, _p: Dictionary) -> void:
	canvas.capsule(Vector2(0, -126), Vector2(0, 146), 5.0, 6.5, IRON)
	for i in 14: # Demirin yiv ve halkaları
		var y := -112.0 + i * 19.0
		canvas.line(Vector2(-6, y), Vector2(6, y + 2), IRON[0], true)
		canvas.line(Vector2(-6, y + 1), Vector2(6, y + 3), IRON[3], true)
	for y: float in [-60.0, 0.0, 60.0]:
		canvas.ellipse(Vector2(0, y), Vector2(10, 4.5), Palette.GOLD)
		canvas.ellipse(Vector2(0, y - 1), Vector2(6.5, 2.2), IRON)
	for i in 8:
		var ray := Vector2.from_angle(i * TAU / 8.0) * (16.0 if i % 2 == 0 else 8.0)
		canvas.line(Vector2(0, -132), Vector2(0, -132) + ray, Color("fff6d0") if i % 2 == 0 else Palette.GOLD[3])
	canvas.ellipse(Vector2(0, -132), Vector2(4, 4), [Palette.GOLD[2], Palette.GOLD[3], Color("fff6d0"), Color.WHITE] as Array[Color])


func _ay_bulutu(canvas: Canvas, _p: Dictionary) -> void:
	_puffs(canvas, [[-50, 8, 11.0, 24], [-30, -2, 15.0, 30], [6, -5, 17.0, 14], [22, 5, 13.0, 26], [-34, 13, 9.0, 62]], STORM)


## Güneş dalının gölge tacı: sarkık yaprak kümesi; üstü yanık altın, altı serin.
func _yaprak_tac(canvas: Canvas, _p: Dictionary) -> void:
	beam(canvas, Vector2(-50, 6), Vector2(48, 1), 2.6, BARK)
	for i in 46:
		var x := -48.0 + i * 2.1
		var arch := 1.0 - pow(absf(x) / 54.0, 2.0)
		var y := -18.0 * arch + noise(i, 3.0) * 22.0 * arch + 2.0
		canvas.ellipse(Vector2(x, y), Vector2(5.0 + noise(i, 1.0) * 2.0, 3.4), LEAF)
	for i in 15:
		var root := Vector2(-44 + i * 6.3, 8)
		for j in int(4 + noise(i, 9.0) * 8.0):
			canvas.dot(root + Vector2(sin(j * 0.8 + i), j * 1.4), LEAF[1 + j % 2])


## Yayuçı: beşinci göğün yaratıcı hatunu (İnan s. 106); ak örgülü, yüksek başlıklı. Önünde tezgâh, parmaklarında soy iplikleri.
func _yayuci(canvas: Canvas, p: Dictionary) -> void:
	var breath := sin(p.wave * TAU) * 0.8
	var weave := sin(p.wave * TAU)
	var up := Vector2(0, breath)
	# Uzak kol tezgâhın üst kirişinde
	canvas.capsule(Vector2(0, -50) + up, Vector2(20, -44) + up * 0.6, 5.0, 4.2, GOWN_FAR)
	canvas.capsule(Vector2(20, -44) + up * 0.6, Vector2(39, -57), 4.2, 3.0, GOWN_FAR)
	canvas.ellipse(Vector2(41, -58), Vector2(3, 3), PALE_SKIN)
	# Tezgâh: boynuz başlı iki direk, kirişten inen soy iplikleri, dibinde dokunan kumaş
	for x: float in [38.0, 80.0]:
		canvas.capsule(Vector2(x, 0), Vector2(x, -62), 2.2, 2.0, TIMBER)
		canvas.line(Vector2(x - 1, -2), Vector2(x - 1, -60), TIMBER[3], true)
		for side: float in [-1.0, 1.0]:
			canvas.line(Vector2(x, -64), Vector2(x + 3 * side, -67), BRASS[3])
			canvas.line(Vector2(x + 3 * side, -67), Vector2(x + 4 * side, -64), BRASS[2])
	canvas.capsule(Vector2(35, -60), Vector2(83, -60), 2.0, 2.0, BRASS)
	for i in 12:
		var x := 42.0 + i * 3.1
		var cut := i == 8
		var tone: Color = [Palette.CRIMSON[3], Palette.GOLD[3], STAR[3], Palette.BONE[3]][i % 4]
		canvas.line(Vector2(x, -58), Vector2(x, -40 if cut else -4), Color("17131c") if cut else tone)
		if cut: # Kesik soy: ucu kıvrılır
			canvas.line(Vector2(x, -40), Vector2(x + 2, -37), Color("17131c"))
	for y in range(-22, -2):
		for x in range(41, 78):
			var knot := (absi(x - 59) + absi(y + 12)) % 8
			canvas.dot(Vector2(x, y), Palette.CRIMSON[2] if knot < 3 else Palette.GOLD[2] if knot == 3 else Palette.CRIMSON[1])
	for x in range(41, 78):
		canvas.dot(Vector2(x, -22), Palette.GOLD[3])
	# Bağdaş kurmuş dizler, yere yayılan ak etek
	canvas.cloth(PackedVector2Array([Vector2(-58, 0), Vector2(-52, -12), Vector2(-34, -24), Vector2(-14, -28), Vector2(6, -24), Vector2(22, -12), Vector2(28, 0)]), GOWN, 6)
	canvas.merged([[Vector2(-44, -10), Vector2(-18, -16), 9.0, 10.0], [Vector2(-14, -16), Vector2(12, -10), 10.0, 9.0]], GOWN, GOWN[1])
	for i in 28: # Etek ucu: altın işleme
		var x := -56.0 + i * 3.0
		canvas.line(Vector2(x, -3), Vector2(x + 1.5, -5 if i % 2 == 0 else -1), Palette.GOLD[3 if i % 2 == 0 else 2], true)
	# Gövde: gök kaftan, önü kızıl, omuzları işli
	canvas.cloth(PackedVector2Array([Vector2(-40, -16), Vector2(-34, -30), Vector2(-35, -46) + up, Vector2(-27, -57) + up, Vector2(-3, -57) + up, Vector2(5, -46) + up, Vector2(5, -30), Vector2(12, -16)]), SKY_ROBE, 4)
	canvas.cloth(PackedVector2Array([Vector2(-18, -16), Vector2(-18, -54) + up, Vector2(-9, -54) + up, Vector2(-5, -16)]), Palette.CRIMSON, 1)
	for y in range(-52, -20, 5):
		canvas.line(Vector2(-18, y) + up, Vector2(-8, y) + up, Palette.GOLD[2], true)
	canvas.line(Vector2(-34, -27) + up * 0.5, Vector2(6, -27) + up * 0.5, Palette.GOLD[3], true)
	canvas.line(Vector2(-34, -26) + up * 0.5, Vector2(6, -26) + up * 0.5, Palette.GOLD[2], true)
	canvas.line(Vector2(-34, -25) + up * 0.5, Vector2(6, -25) + up * 0.5, Palette.GOLD[1], true)
	# Omuzlara inen ak örtü, yüz
	canvas.cloth(PackedVector2Array([Vector2(-32, -44) + up, Vector2(-26, -68) + up, Vector2(-20, -80) + up, Vector2(-6, -80) + up, Vector2(-3, -66) + up, Vector2(-1, -46) + up, Vector2(-14, -50) + up]), Palette.BONE, 4)
	canvas.cloth(PackedVector2Array([Vector2(-19, -76) + up, Vector2(-19, -66) + up, Vector2(-15, -59) + up, Vector2(-11, -56) + up, Vector2(-8, -57) + up, Vector2(-5, -62) + up, Vector2(-4, -68) + up, Vector2(-4, -76) + up]), PALE_SKIN)
	for cheek: float in [-15.0, -6.0]:
		canvas.dot(Vector2(cheek, -64) + up, Color("d98c74"), true)
		canvas.dot(Vector2(cheek + 1, -64) + up, Color("d98c74"), true)
	for eye: float in [-13.0, -7.0]: # Yumuk gözler: görmeden dokur
		canvas.line(Vector2(eye - 1.5, -68) + up, Vector2(eye + 1.5, -67) + up, Palette.OUTLINE)
		canvas.line(Vector2(eye - 1.5, -71) + up, Vector2(eye + 1.5, -72) + up, Palette.BONE[2])
	canvas.line(Vector2(-9, -67) + up, Vector2(-9, -64) + up, PALE_SKIN[1])
	canvas.line(Vector2(-11, -61) + up, Vector2(-8, -61) + up, Palette.CRIMSON[2])
	canvas.dot(Vector2(-10, -58) + up, Palette.GOLD[3]) # Çenede ongun damgası
	# Yüksek başlık: kızıl, altın kuşaklı, alnında gümüş pullar, tepesinde kuğu tüyü
	canvas.cloth(PackedVector2Array([Vector2(-22, -74) + up, Vector2(-19, -98) + up, Vector2(-16, -106) + up, Vector2(-8, -106) + up, Vector2(-5, -98) + up, Vector2(-2, -74) + up]), Palette.CRIMSON, 2)
	for y: float in [-75.0, -87.0, -99.0]:
		canvas.line(Vector2(-21, y) + up, Vector2(-3, y) + up, Palette.GOLD[3], true)
		canvas.line(Vector2(-21, y + 1) + up, Vector2(-3, y + 1) + up, Palette.GOLD[1], true)
	for i in 4:
		canvas.line(Vector2(-19 + i * 4.4, -83) + up, Vector2(-17 + i * 4.4, -79) + up, Palette.GOLD[2], true)
	for i in 6:
		canvas.line(Vector2(-19 + i * 3.0, -73) + up, Vector2(-19 + i * 3.0, -72 + i % 2) + up, STAR[3])
	for i in 3:
		for j in 4: # Arkaya kıvrılan üç kuğu tüyü
			var bend := j / 4.0
			var next := (j + 1) / 4.0
			canvas.capsule(Vector2(-12 - i * 1.5 - bend * bend * (5.0 + i * 5.0), -105 - bend * (13.0 - i * 3.0)) + up,
					Vector2(-12 - i * 1.5 - next * next * (5.0 + i * 5.0), -105 - next * (13.0 - i * 3.0)) + up, 1.9 - bend * 0.6, 1.7 - next * 0.6, GOWN)
	# Göğse inen iki ak örgü, uçlarında altın toka
	for side: float in [-22.0, -3.0]:
		for i in 15:
			canvas.ellipse(Vector2(side + (1.2 if i % 2 == 0 else -1.2), -66 + i * 2.5) + up, Vector2(2.5, 2.0), Palette.BONE)
		canvas.line(Vector2(side - 2, -28) + up, Vector2(side + 2, -28) + up, Palette.GOLD[3])
		canvas.line(Vector2(side, -27) + up, Vector2(side, -23) + up, Palette.CRIMSON[3])
	# Yakın kol: mekiği iplerin arasından geçirir
	var hand := Vector2(56 + weave * 13.0, -27 + absf(weave) * -2.0)
	var elbow := Vector2(4 + weave * 6.0, -27) + up * 0.5
	canvas.capsule(Vector2(-27, -49) + up, elbow, 6.4, 5.0, SKY_ROBE)
	canvas.cloth(PackedVector2Array([elbow + Vector2(-4, -5), elbow + Vector2(5, -5), hand + Vector2(-17, -3), hand + Vector2(-15, 3), elbow + Vector2(16, 13), elbow + Vector2(9, 17), elbow + Vector2(0, 6)]), GOWN, 2)
	canvas.line(hand + Vector2(-17, -3), hand + Vector2(-15, 3), Palette.GOLD[3], true)
	canvas.capsule(hand + Vector2(-16, 0), hand, 2.4, 2.0, PALE_SKIN)
	canvas.cloth(PackedVector2Array([hand + Vector2(-2, 0), hand + Vector2(4, -3), hand + Vector2(11, 0), hand + Vector2(4, 3)]), BRASS)
	canvas.outline()


## Yuvanın kut dalı: tomurcuktan iki yana uzayan ak kayın dalı, ucunda gök yaprak. Basılan yer üstüdür (y 0).
func _kut_dali(canvas: Canvas, p: Dictionary) -> void:
	var grow: float = p.get("grow", 1.0)
	if grow > 0.0:
		for side: float in [-1.0, 1.0]:
			var last := Vector2(0, 4)
			for i in range(1, 13):
				var t := i / 12.0
				if t > grow:
					break
				var at := Vector2(46.0 * t * side, 4.0 - t * 1.0)
				canvas.capsule(last, at + Vector2(0, noise(i, 5.0) * 1.2), lerpf(4.6, 2.2, t), lerpf(4.6, 2.2, t), BARK)
				last = at
			for i in 5: # Dalın altından sarkan ince sürgünler
				var t := 0.18 + i * 0.18
				if t < grow:
					var from := Vector2(46.0 * t * side, 6)
					var to := from + Vector2(5.0 * side + sin(p.wave * TAU + i) * 1.0, 6.0 + noise(i, 3.0) * 5.0) * minf((grow - t) * 5.0, 1.0)
					canvas.line(from, to, BARK[1])
					canvas.capsule(to, to + Vector2(2.5 * side, 4.5), 1.9, 0.6, KUT_LEAF)
			for i in 7:
				var t := 0.12 + i * 0.14
				if t < grow:
					var at := Vector2(46.0 * t * side, 0.0)
					canvas.line(at + Vector2(0, 1 + i % 3), at + Vector2((2.0 + i % 2) * side, 1 + i % 3), TIMBER[1], true)
			if grow > 0.8: # Ucu göğe kıvrılır
				canvas.capsule(last, last + Vector2(5 * side, -5), 2.0, 1.0, BARK)
				for i in 3:
					var tip := last + Vector2((5 + i * 1.5) * side, -5 - i * 3.0 + sin(p.wave * TAU + i) * 0.8)
					canvas.capsule(tip, tip + Vector2((4.5 if i % 2 == 0 else -4.0) * side, -2.5), 1.9, 0.6, KUT_LEAF)
	canvas.ellipse(Vector2(0, 2), Vector2(5.0, 4.4), KUT_LEAF)
	canvas.line(Vector2(0, -3), Vector2(0, 5), KUT_LEAF[3], true)
	canvas.outline(Color("1d2a45"))


## Kara Kuş'un yavrusu: anasının çengel gagası, çatık kaşı ve altın gözü; kirli havın arasından yeni teleği çıkmış, bitkin.
## Boynundaki koca kara düğümün ağırlığıyla başı öne düşer (`knot`); öterken doğrulur (`chirp`), çözülünce boynu açılır.
func _yavru(canvas: Canvas, p: Dictionary) -> void:
	var chirp: float = p.get("chirp", 0.0)
	var up: float = p.get("up", 0.0)
	var breath := sin(p.wave * TAU)
	for i in 26: # Yuvanın arka çeperi
		var x := -25.0 + i * 2.0
		canvas.line(Vector2(x, -4), Vector2(x + 7.0 * (noise(i, 2.0) - 0.5) * 2.0, -10 - noise(i, 4.0) * 4.0), ROTTEN[1 + i % 2])
	var shoulder := Vector2(-2, -19 - breath * 0.7 - up * 2.0)
	_quills(canvas, shoulder + Vector2(5, 1), Vector2(16, -13 - up * 6.0), Vector2(19, -6 - up * 5.0), 4, CHICK, p.wave) # Uzak kanat
	for i in 4: # Kuyruğun yeni çıkan telekleri
		var root := Vector2(-15, -12)
		canvas.capsule(root, root + Vector2(-9 - i % 2 * 2.0, -5 + i * 3.0), 1.5, 0.7, CHICK)
	canvas.merged([[Vector2(-12, -11), shoulder, 8.5, 8.0 + breath * 0.5], [shoulder, Vector2(3, -9), 8.0, 6.5]], CHICK_DOWN, CHICK_DOWN[0])
	for i in 34: # Hav tutam tutam, dökülmüş
		var at := Vector2(-18 + noise(i, 31.0) * 25.0, -24 + noise(i, 33.0) * 17.0)
		canvas.line(at, at + Vector2(-2, 2), [CHICK_DOWN[3], CHICK_DOWN[1], CHICK[2]][i % 3], true)
	for i in 9: # Sırtta teleklenen koyu yamalar
		var at := Vector2(-17 + i * 2.1, -17 - sin(i / 8.0 * PI) * 7.0 - breath * 0.5)
		canvas.capsule(at, at + Vector2(-5, 3.5), 2.0, 0.7, CHICK)
	var head: Vector2 = Vector2(17, -26 + breath * 0.8).lerp(Vector2(11, -38 + breath * 0.4), maxf(up, chirp * 0.75))
	var look := Vector2.from_angle(deg_to_rad(lerpf(24.0, -14.0, maxf(up, chirp))))
	var top := Vector2(look.y, -look.x)
	var throat: Vector2 = Vector2(5, -24).lerp(Vector2(5, -27), up)
	canvas.merged([[shoulder + Vector2(1, 1), throat, 5.0, 3.0], [throat, head - look * 2.0, 3.0, 3.2]], CHICK_DOWN, CHICK_DOWN[0])
	for i in 3: # Anasının sorgucu, daha seyrek; bitkinken yana yatar
		var root := head + top * (4.0 - i) - look * (1.0 + i * 1.6)
		canvas.capsule(root, root + (top * (0.15 + 0.7 * up - i * 0.15) - look).normalized() * (10.0 - i * 1.6), 1.3, 0.5, CHICK)
	canvas.ellipse(head, Vector2(6.8, 5.8), CHICK)
	canvas.ellipse(head - top * 3.0 - look * 1.0, Vector2(3.6, 2.4), CHICK_DOWN)
	if chirp > 0.1:
		var jaw := look.rotated(deg_to_rad(36.0 * chirp))
		canvas.capsule(head + look * 3.5 - top * 2.0, head + look * 3.5 - top * 2.0 + jaw * 8.0, 1.8, 0.7, Palette.GOLD)
		canvas.line(head + look * 6.0 - top * 1.8, head + look * 9.0 - top * (1.8 + chirp), Palette.CRIMSON[2])
	canvas.merged([[head + look * 4.6 + top * 0.6, head + look * 10.0 + top * 0.6, 3.0, 2.4], [head + look * 10.0 + top * 0.6, head + look * 12.8 - top * 1.8, 2.4, 1.4],
			[head + look * 12.8 - top * 1.8, head + look * 12.4 - top * 5.4, 1.4, 0.5]], Palette.GOLD, Palette.GOLD[0])
	var eye := head + look * 2.0 + top * 0.6
	canvas.ellipse(eye - top * 0.6, Vector2(2.3, 1.7 if up > 0.0 or chirp > 0.1 else 1.2), [Color("cf9836"), Color("ffd24a"), Color("ffd24a"), Color("ffd24a")] as Array[Color])
	canvas.dot(eye + look * 0.8 - top * 0.6, Color("120a18"))
	canvas.capsule(head - look * 1.5 + top * 3.8, head + look * 5.6 + top * 2.4, 1.3, 0.8, CHICK) # Çatık kaş
	if p.get("knot", 1.0) > 0.0:
		_kara_dugum(canvas, throat + Vector2(0, 1), breath)
	for i in 44: # Yuvanın ön çeperi: örülmüş çalı
		var x := -29.0 + i * 1.32
		var dip := 1.0 - pow(absf(x) / 30.0, 2.0)
		var from := Vector2(x, -2.0 - noise(i, 6.0) * 6.0 + dip * 1.5)
		canvas.capsule(from, from + Vector2(8.0 * (1.0 if i % 2 == 0 else -1.0), noise(i, 8.0) * 4.0 - 2.5), 1.0, 0.7, ROTTEN if i % 3 else TIMBER)
	_quills(canvas, shoulder + Vector2(-3, 2), Vector2(-15, -13 - up * 4.0 - chirp * 3.0), Vector2(-22, -6 - up * 6.0 - chirp * 5.0), 7, CHICK, p.wave) # Yakın kanat, yuvadan sarkar
	canvas.outline()


## Yavrunun kanadı: ince kemik, ucunda kınından yeni sıyrılan seyrek telekler.
func _quills(canvas: Canvas, root: Vector2, elbow: Vector2, wrist: Vector2, count: int, ramp: Array[Color], wave: float) -> void:
	for i in count:
		var t := i / float(count - 1)
		var from := root.lerp(elbow, 0.55 + t * 0.45).lerp(wrist, t * t)
		var way := Vector2(signf(wrist.x - root.x) * (0.25 + t * 0.7), 1.0 - t * 0.35).normalized().rotated(sin(wave * TAU + i) * 0.04)
		var long := 9.0 + t * 4.5 - (3.5 if i % 3 == 1 else 0.0)
		canvas.line(from, from + way * 3.0, TWIG[3])
		canvas.capsule(from + way * 2.5, from + way * long, 1.8, 0.7, ramp)
	canvas.merged([[root, elbow, 2.8, 1.8], [elbow, wrist, 1.8, 1.1]], CHICK_DOWN, CHICK_DOWN[0])
	for i in count: # Kolun üstüne inen kısa örtü telekleri
		var t := (i + 0.5) / count
		var from := root.lerp(elbow, t * 1.4) if t < 0.7 else elbow.lerp(wrist, (t - 0.7) * 3.0)
		canvas.capsule(from + Vector2(0, -1), from + Vector2(signf(wrist.x - root.x) * 2.5, 4.0 + i % 2 * 1.5), 1.5, 0.6, ramp)


## Boynu boğan kara düğüm: üst üste dolanmış kalın ip, iki ucu göğse sarkar; kenarında mor ışık.
func _kara_dugum(canvas: Canvas, at: Vector2, sway: float) -> void:
	var rope: Array[Color] = [KNOT, Color("0d0714"), Color("1a0f28"), Color("4b2a78")]
	for i in 2:
		var tip := at + Vector2(-3.5 + i * 6.5, 12.5 - i * 2.5) + Vector2(sway * 0.7, 0)
		canvas.merged([[at + Vector2(-1 + i * 2.0, 3), at + Vector2(-3 + i * 5.5, 8), 1.7, 1.5], [at + Vector2(-3 + i * 5.5, 8), tip, 1.5, 0.8]], rope, Color("4b2a78"))
	for ring: Array in [[Vector2(-1.5, -3.5), 0.5], [Vector2(0.5, 3.0), -0.35], [Vector2(0, 0), 0.15]]: # Boynu saran üç dolam
		var dir := Vector2.from_angle(ring[1])
		canvas.capsule(at + ring[0] - dir * 6.0, at + ring[0] + dir * 6.0, 2.1, 2.1, rope)
	canvas.ellipse(at + Vector2(1, 0.5), Vector2(4.4, 4.0), rope)
	canvas.line(at + Vector2(-2, -1), at + Vector2(3, 3), Color("7a45c0"))
	canvas.line(at + Vector2(-1, 3), at + Vector2(3, -1.5), Color("7a45c0"))


## Yuvanın örgüsü: kalın dalların arasına geçirilmiş çalı; düzlüğün gerisinde alçak duvar.
func _yuva_orgu(canvas: Canvas, _p: Dictionary) -> void:
	for layer in 3:
		for i in 74:
			var x := -132.0 + i * 3.6 + noise(i, layer) * 5.0
			var y := -2.0 - layer * 9.0 - noise(i, layer + 5.0) * 11.0
			var lean := (noise(i, layer + 9.0) - 0.5) * 15.0
			var ramp: Array[Color] = ROTTEN if (i + layer) % 4 else TWIG
			canvas.capsule(Vector2(x, y + 5), Vector2(x + 17, y + 5 + lean * 0.8), 1.4, 0.8, ramp)
	for i in 11: # Çeperin üstüne çıkan uçlar
		var x := -120.0 + i * 24.0 + noise(i, 21.0) * 12.0
		var tip := Vector2(x + (noise(i, 22.0) - 0.5) * 44.0, -30 - noise(i, 23.0) * 13.0)
		canvas.capsule(Vector2(x, -18), tip, 1.4, 0.6, ROTTEN if i % 3 else TWIG)
		if i % 4 == 1:
			canvas.capsule(tip, tip + Vector2(4, -3), 1.6, 0.7, LEAF)


## Yuvaya saplanmış koca tüy: ananın kanadından.
func _yuva_tuy(canvas: Canvas, p: Dictionary) -> void:
	_plume(canvas, Vector2(0, 2), Vector2(0.24 + sin(p.wave * TAU) * 0.02, -1).normalized(), 82.0)
	canvas.outline()


func _plume(canvas: Canvas, foot_at: Vector2, way: Vector2, length: float) -> void:
	var side := way.orthogonal()
	var vane := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		vane.append(foot_at + way * length * lerpf(0.22, 1.0, t) + side * sin(pow(t, 0.7) * PI) * length * 0.13)
	for i in range(8, -1, -1):
		var t := i / 8.0
		vane.append(foot_at + way * length * lerpf(0.22, 1.0, t) - side * sin(pow(t, 0.8) * PI) * length * 0.09)
	canvas.cloth(vane, CHICK, 3)
	canvas.line(foot_at, foot_at + way * length * 0.96, Palette.GOLD[2])
	canvas.line(foot_at + side, foot_at + side + way * length * 0.3, Palette.GOLD[1])
	for i in 7:
		var at := foot_at + way * length * (0.35 + i * 0.09)
		canvas.line(at, at + side * length * 0.1 + way * length * 0.05, CHICK[1], true)


## Yayuçı'nın bulut kapısı: yıldızlı, kapalı sütun.
func _bulut_kapi(canvas: Canvas, p: Dictionary) -> void:
	var puffs := []
	for i in 12:
		var y := -6.0 - i * 9.5
		puffs.append([sin(i * 1.9 + p.wave * TAU) * 4.0 - 5.0, y, 9.5 + sin(i * 2.7) * 2.0, 10.0])
	_puffs(canvas, puffs, STORM)
	for i in 18:
		canvas.dot(Vector2(-13 + noise(i, 1.0) * 26.0, -8 - noise(i, 2.0) * 100.0), STAR[3] if fposmod(p.wave + i * 0.17, 1.0) > 0.4 else STAR[2], true)


func _gurz(canvas: Canvas, _p: Dictionary) -> void:
	canvas.ellipse(Vector2(0, 0), Vector2(10, 3), BARK)
	Mace.draw(canvas, Vector2(6, -24), Vector2(-0.28, 1).normalized())


## Dalda asılı kam elbisesi: deri manyak, çıngıraklar, dokuz kukla, sırtında şeritler.
func _elbise(canvas: Canvas, _p: Dictionary) -> void:
	beam(canvas, Vector2(-24, -54), Vector2(24, -56), 1.8, BARK)
	canvas.cloth(PackedVector2Array([Vector2(-21, -49), Vector2(-6, -53), Vector2(6, -53), Vector2(21, -49), Vector2(20, -41), Vector2(9, -43),
			Vector2(13, -14), Vector2(-13, -14), Vector2(-9, -43), Vector2(-20, -41)]), Palette.BELLY, 4)
	for i in 13: # Etekten sarkan kızıl, gök ve deri şeritler
		var x := -12.0 + i * 2.0
		var ramp: Array[Color] = [Palette.CRIMSON, Palette.SKY, Palette.LEATHER][i % 3]
		canvas.line(Vector2(x, -14), Vector2(x + sin(i * 1.7) * 2.0, -4 - noise(i, 5.0) * 5.0), ramp[2])
	for i in 9: # Dokuz kukla
		canvas.line(Vector2(-10 + i * 2.5, -26), Vector2(-10 + i * 2.5, -22), Palette.BONE[3], true)
		canvas.dot(Vector2(-10 + i * 2.5, -27), Palette.CRIMSON[2], true)
	for at: Vector2 in [Vector2(-5, -42), Vector2(5, -42), Vector2(0, -36), Vector2(-15, -44), Vector2(15, -44)]:
		canvas.ellipse(at, Vector2(2.3, 2.3), Palette.BRASS)
	canvas.outline()
