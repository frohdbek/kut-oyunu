extends "res://tools/environment/prop.gd"
## Bayterek'in katlarının nesneleri; `kind` hangisi olduğunu seçer (build_sprites.gd, _variants).

const Mace := preload("res://tools/sprites/mace.gd")

const CLOUDY: Array[Color] = [Color("5d6984"), Color("8e9bb4"), Color("bcc7d8"), Color("eaf0f6")]
const STORM: Array[Color] = [Color("2b3145"), Color("454d66"), Color("68728c"), Color("98a3b8")]
const GOOSE: Array[Color] = [Color("6b7184"), Color("a9aebb"), Color("d9dbe0"), Color("ffffff")]
const GOOSE_FAR: Array[Color] = [Color("4c5266"), Color("6b7184"), Color("8f95a5"), Color("b6bac6")]
const SILVER: Array[Color] = [Color("41507e"), Color("7489b8"), Color("b4c6e6"), Color("f2f8ff")]
const STAR: Array[Color] = [Color("232a52"), Color("3f4c84"), Color("7184c2"), Color("cfdcff")]
const IRON: Array[Color] = [Color("10131f"), Color("252b3d"), Color("434c64"), Color("8490aa")]
const BEAK: Array[Color] = [Color("7a3a12"), Color("c96a1c"), Color("f29a34"), Color("ffc96a")]
const LEAF: Array[Color] = [Color("2c3a1c"), Color("55702a"), Color("8a9e38"), Color("d8cf66")]
const BARK: Array[Color] = [Color("4a4550"), Color("8d8890"), Color("c4c0bf"), Color("f0ece4")]
const ROTTEN: Array[Color] = [Color("17120f"), Color("33281f"), Color("54432f"), Color("7d6748")]
const DOWN: Array[Color] = [Color("2b2632"), Color("4f4757"), Color("7d7281"), Color("b0a5ab")]
const SIZES := { ## kare, ayak
	kaz = [Vector2i(128, 88), Vector2(64, 48)], bulut_basamak = [Vector2i(72, 28), Vector2(36, 5)],
	yildiz_basamak = [Vector2i(52, 18), Vector2(26, 2)], ay_basamak = [Vector2i(56, 18), Vector2(28, 3)],
	demir_kazik = [Vector2i(40, 300), Vector2(20, 150)], ay_bulutu = [Vector2i(140, 64), Vector2(70, 32)],
	yaprak_tac = [Vector2i(120, 60), Vector2(60, 30)], yayuci = [Vector2i(96, 80), Vector2(48, 76)],
	kartal_sureti = [Vector2i(48, 52), Vector2(24, 48)], yavru = [Vector2i(40, 32), Vector2(20, 28)],
	bulut_kapi = [Vector2i(56, 128), Vector2(28, 122)], gurz = [Vector2i(48, 40), Vector2(24, 36)], elbise = [Vector2i(56, 64), Vector2(28, 60)],
}

var kind := "kaz":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	rest = {wave = 0.0, airborne = true} # Basılan yerden aşağısı da çizilir
	kind = "kaz"


func animations() -> Dictionary:
	match kind:
		"kaz":
			return {
				Sleep = {fps = 2.0, loop = true, frames = [pose({asleep = 1.0}), pose({asleep = 1.0, wave = 0.25}), pose({asleep = 1.0, wave = 0.5}), pose({asleep = 1.0, wave = 0.75})]},
				Idle = {fps = 9.0, loop = true, frames = range(8).map(func(i: int) -> Dictionary: return pose({asleep = 0.0, wave = i / 8.0}))},
			}
		"yavru":
			return {
				Idle = {fps = 3.0, loop = true, frames = [pose({chirp = 0.0}), pose({chirp = 0.0, wave = 0.5})]},
				Chirp = {fps = 7.0, loop = true, frames = [pose({chirp = 1.0}), pose({chirp = 0.2, wave = 0.5}), pose({chirp = 1.0, wave = 0.25}), pose({chirp = 0.0, wave = 0.75})]},
			}
		"yayuci", "bulut_kapi":
			return waves(8, 6.0)
	return super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	call("_" + kind, canvas, p)


## Gök kazı: sırtı düz, kamı taşıyacak kadar geniş; uykuda başı kanadının altında.
func _kaz(canvas: Canvas, p: Dictionary) -> void:
	var asleep: bool = p.get("asleep", 1.0) > 0.5
	var beat := sin(p.wave * TAU)
	if not asleep:
		_goose_wing(canvas, Vector2(-4, 6), beat, GOOSE_FAR, -1.0)
	canvas.cloth(PackedVector2Array([Vector2(-26, 3), Vector2(-42, 6), Vector2(-44, 10), Vector2(-24, 14)]), GOOSE, 1)
	canvas.ellipse(Vector2(0, 11), Vector2(31, 11), GOOSE)
	for x in range(-25, 26): # Düz sırt: basılacak yer
		canvas.dot(Vector2(x, 0), GOOSE[3])
		canvas.dot(Vector2(x, 1), GOOSE[2])
	if asleep:
		var rise := roundf(sin(p.wave * TAU) * 0.7)
		canvas.capsule(Vector2(27, 8), Vector2(22, -4 + rise), 4.2, 3.6, GOOSE)
		canvas.capsule(Vector2(22, -4 + rise), Vector2(10, 3), 3.6, 3.0, GOOSE)
		canvas.line(Vector2(14, 0), Vector2(17, -1), GOOSE[0])
		canvas.cloth(PackedVector2Array([Vector2(18, 4), Vector2(-6, 3), Vector2(-28, 10), Vector2(-10, 18), Vector2(12, 17)]), GOOSE, 3)
	else:
		canvas.capsule(Vector2(27, 7), Vector2(46, -3), 5.0, 3.2, GOOSE)
		canvas.ellipse(Vector2(49, -5), Vector2(4.4, 3.8), GOOSE)
		canvas.capsule(Vector2(52, -4), Vector2(59, -2), 1.9, 0.8, BEAK)
		canvas.dot(Vector2(50, -6), Palette.OUTLINE)
		_goose_wing(canvas, Vector2(0, 8), beat, GOOSE, 1.0)
	for i in 9: # Göğüs tüyleri
		canvas.line(Vector2(-18 + i * 4.5, 17), Vector2(-21 + i * 4.5, 19), GOOSE[1], true)
	canvas.outline(Color("3a4058"))


func _goose_wing(canvas: Canvas, shoulder: Vector2, beat: float, ramp: Array[Color], side: float) -> void:
	var tip := shoulder + Vector2(-27.0 + side * 3.0, (beat + side * 0.12) * -38.0 + 2.0)
	var bend := shoulder + Vector2(-11, 2) + Vector2(0, beat * -17.0)
	canvas.cloth(PackedVector2Array([shoulder + Vector2(13, 0), bend + Vector2(10, 0), tip, tip + Vector2(-7, 5), bend + Vector2(-12, 9), shoulder + Vector2(-8, 8)]), ramp, 3)
	for i in 4:
		var at := tip + Vector2(-4 + i * 4, 4 + i)
		canvas.line(at, at + Vector2(-3, 4), ramp[1])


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
	var breath := sin(p.wave * TAU) * 0.6
	# Bağdaş kurmuş beden: gök kaftan
	canvas.cloth(PackedVector2Array([Vector2(-30, 0), Vector2(-21, -34 + breath), Vector2(8, -34 + breath), Vector2(17, 0)]), Palette.NAVY, 4)
	canvas.capsule(Vector2(-28, -5), Vector2(14, -5), 5.0, 5.0, Palette.NAVY)
	canvas.line(Vector2(-21, -17 + breath), Vector2(9, -17 + breath), Palette.GOLD[3], true)
	canvas.line(Vector2(-21, -16 + breath), Vector2(9, -16 + breath), Palette.GOLD[1], true)
	for i in 7:
		canvas.dot(Vector2(-24 + i * 6, -3), Palette.GOLD[2], true)
		canvas.dot(Vector2(-22 + i * 5, -26 + noise(i, 4.0) * 5.0), STAR[3], true)
	# Baş: yüksek hatun başlığı, omuzlara inen ak örtü, göğse sarkan iki ak örgü
	canvas.cloth(PackedVector2Array([Vector2(-15, -24 + breath), Vector2(-14, -48 + breath), Vector2(-5, -52 + breath), Vector2(0, -44 + breath), Vector2(-8, -26 + breath)]), Palette.BONE, 2)
	canvas.ellipse(Vector2(-5, -42 + breath), Vector2(5.2, 6), Palette.SKIN)
	canvas.line(Vector2(-4, -43 + breath), Vector2(-2, -42 + breath), Palette.OUTLINE)
	canvas.line(Vector2(-9, -42 + breath), Vector2(-7, -43 + breath), Palette.OUTLINE)
	canvas.line(Vector2(-5, -38 + breath), Vector2(-3, -38 + breath), Palette.CRIMSON[2])
	for side: float in [-11.0, 1.0]:
		for i in 10:
			canvas.ellipse(Vector2(side + (0.8 if i % 2 == 0 else -0.8), -41 + i * 2.2 + breath), Vector2(1.7, 1.5), Palette.BONE)
		canvas.dot(Vector2(side, -19 + breath), Palette.GOLD[3])
		canvas.dot(Vector2(side, -18 + breath), Palette.CRIMSON[3])
	canvas.cloth(PackedVector2Array([Vector2(-12, -46 + breath), Vector2(-10, -63 + breath), Vector2(-1, -65 + breath), Vector2(1, -46 + breath)]), Palette.CRIMSON, 2)
	canvas.line(Vector2(-12, -46 + breath), Vector2(1, -46 + breath), Palette.GOLD[3])
	canvas.line(Vector2(-12, -47 + breath), Vector2(1, -47 + breath), Palette.GOLD[1])
	canvas.line(Vector2(-11, -56 + breath), Vector2(0, -56 + breath), Palette.GOLD[2])
	for i in 4: # Alından sarkan gümüş pullar
		canvas.dot(Vector2(-10 + i * 3, -45 + breath), STAR[3])
	canvas.line(Vector2(-4, -65 + breath), Vector2(-2, -71 + breath), STAR[3])
	canvas.line(Vector2(-6, -65 + breath), Vector2(-7, -70 + breath), Palette.BONE[3])
	# Tezgâh ve iplikler; biri kopuk ve kara
	canvas.line(Vector2(24, 0), Vector2(24, -36), BRASS[2])
	canvas.line(Vector2(25, 0), Vector2(25, -36), BRASS[1])
	canvas.line(Vector2(42, 0), Vector2(42, -36), BRASS[2])
	canvas.line(Vector2(22, -36), Vector2(44, -36), BRASS[3])
	for i in 6:
		var x := 27.0 + i * 2.6
		var cut := i == 4
		canvas.line(Vector2(x, -35), Vector2(x, -20 if cut else -2), Color("17131c") if cut else [Palette.CRIMSON[3], Palette.GOLD[2], STAR[3]][i % 3])
	canvas.capsule(Vector2(4, -30 + breath), Vector2(16, -22 + breath), 3.4, 2.8, Palette.NAVY)
	canvas.capsule(Vector2(16, -22 + breath), Vector2(26, -24 + sin(p.wave * TAU) * 2.0), 2.8, 2.0, Palette.NAVY)
	canvas.ellipse(Vector2(28, -24 + sin(p.wave * TAU) * 2.0), Vector2(2, 2), Palette.SKIN)
	canvas.outline()


## Kartal sureti: çürük ağaçtan, kaba yontulmuş kuş; kazığın üstünde.
func _kartal_sureti(canvas: Canvas, _p: Dictionary) -> void:
	beam(canvas, Vector2(0, 0), Vector2(0, -16), 2.6, ROTTEN)
	canvas.cloth(PackedVector2Array([Vector2(-17, -26), Vector2(-4, -22), Vector2(-5, -14), Vector2(-14, -18)]), ROTTEN, 2)
	canvas.cloth(PackedVector2Array([Vector2(17, -26), Vector2(4, -22), Vector2(5, -14), Vector2(14, -18)]), ROTTEN, 2)
	canvas.ellipse(Vector2(0, -20), Vector2(6, 8), ROTTEN)
	canvas.ellipse(Vector2(1, -31), Vector2(4.4, 4.2), ROTTEN)
	canvas.capsule(Vector2(4, -31), Vector2(9, -28), 1.6, 0.7, ROTTEN)
	canvas.dot(Vector2(2, -32), Palette.CRIMSON[2])
	canvas.line(Vector2(-5, -24), Vector2(5, -20), Palette.CRIMSON[2], true)
	canvas.line(Vector2(-5, -20), Vector2(5, -24), Palette.CRIMSON[1], true)
	canvas.outline()


## Kara Kuş'un yavrusu: tüyü yeni çıkan, koca ağızlı.
func _yavru(canvas: Canvas, p: Dictionary) -> void:
	var chirp: float = p.get("chirp", 0.0)
	var bob := sin(p.wave * TAU) * 0.8
	canvas.ellipse(Vector2(-1, -7), Vector2(8.5, 7), DOWN)
	for i in 10:
		var at := Vector2(-9 + i * 1.8, -11 + noise(i, 2.0) * 6.0)
		canvas.line(at, at + Vector2(-2, -2), DOWN[3 if i % 3 == 0 else 2])
	canvas.cloth(PackedVector2Array([Vector2(-7, -10), Vector2(-14, -6 - chirp * 5.0), Vector2(-5, -5)]), DOWN, 1)
	var head := Vector2(5, -15 + bob - chirp * 2.0)
	canvas.ellipse(head, Vector2(5, 4.6), DOWN)
	canvas.capsule(head + Vector2(4, -0.5 - chirp), head + Vector2(10, -0.5 - chirp * 3.0), 1.4, 0.6, Palette.GOLD)
	canvas.capsule(head + Vector2(4, 1.5 + chirp), head + Vector2(8.5, 1.5 + chirp * 3.0), 1.2, 0.5, Palette.GOLD)
	canvas.dot(head + Vector2(1.5, -1), Color("f8e7a0"))
	canvas.line(Vector2(-3, -1), Vector2(-4, 0), Palette.GOLD[1])
	canvas.line(Vector2(3, -1), Vector2(4, 0), Palette.GOLD[1])
	canvas.outline()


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
