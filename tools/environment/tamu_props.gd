extends "res://tools/environment/prop.gd"
## Tamu'nun nesneleri; `kind` hangisi olduğunu seçer (build_sprites.gd, _variants).

const BASALT: Array[Color] = [Color("0e090c"), Color("21161a"), Color("38262a"), Color("5c4140")]
const IRON: Array[Color] = [Color("0b0a0f"), Color("18171e"), Color("282730"), Color("444350")]
const SIZES := { ## kare, ayak
	ocak = [Vector2i(96, 88), Vector2(48, 84)], ocak_tas = [Vector2i(60, 30), Vector2(30, 26)], ocak_alev = [Vector2i(48, 56), Vector2(24, 54)],
	batan_tas = [Vector2i(52, 26), Vector2(26, 1)], cekic = [Vector2i(48, 50), Vector2(24, 46)], ors = [Vector2i(80, 56), Vector2(40, 52)],
	koruk = [Vector2i(84, 56), Vector2(42, 52)], taht = [Vector2i(120, 128), Vector2(60, 124)], direk = [Vector2i(48, 176), Vector2(24, 172)],
	kam = [Vector2i(52, 44), Vector2(26, 40)],
}

var kind := "ocak":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]
		rest.airborne = value == "batan_tas" # Basılan yerden aşağısı çizilir


func _init() -> void:
	super()
	kind = "ocak"


func animations() -> Dictionary:
	return waves(12, 13.0) if kind in ["ocak", "ocak_alev"] else super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	if has_method("_" + kind):
		call("_" + kind, canvas)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	match kind:
		"ocak":
			flame(canvas, Vector2(0, -10), Vector2(27, 46), p.wave)
			flame(canvas, Vector2(-15, -8), Vector2(11, 20), fposmod(p.wave + 0.4, 1.0))
			flame(canvas, Vector2(16, -8), Vector2(12, 23), fposmod(p.wave + 0.7, 1.0))
		"ocak_alev":
			flame(canvas, Vector2(0, -6), Vector2(17, 30), p.wave)


## Erlik'in ocağı: boynuzlu üç dikili taş, çevresinde kül halkası.
func _ocak(canvas: Canvas) -> void:
	for x in range(-34, 35):
		for y in 4:
			if absf(x) < 34 - y * 2 and noise(x, y) > 0.2:
				canvas.dot(Vector2(x, -y), CHAR[1 + int(noise(x, y + 5.0) * 2.4)])
	for stone: Array in [[-27.0, 26.0, -0.25], [27.0, 26.0, 0.25], [0.0, 12.0, 0.0]]:
		var foot_at := Vector2(stone[0], -1)
		var top := foot_at + Vector2(stone[2] * stone[1], -stone[1])
		canvas.capsule(foot_at, top, 6.0, 4.0, BASALT)
		for i in 5:
			canvas.dot(foot_at.lerp(top, 0.2 + i * 0.15) + Vector2(-signf(stone[0]) * 3.0, 0), EMBER[1 + i % 2], true)
	for side: float in [-1.0, 1.0]:
		var root := Vector2(side * 33.0, -26)
		canvas.merged([[root, root + Vector2(side * 5, -8), 2.2, 1.7], [root + Vector2(side * 5, -8), root + Vector2(side * 2, -17), 1.7, 0.9]], Palette.BONE, Palette.BONE[0])
	for i in 8:
		canvas.ellipse(Vector2(-18 + i * 5.2, -4 - noise(i, 3.0) * 4.0), Vector2(3.6, 2.4), [EMBER[0], CHAR[1], CHAR[2], EMBER[1]])


func _ocak_tas(canvas: Canvas) -> void:
	for x in range(-22, 23):
		for y in 3:
			if absf(x) < 22 - y * 3 and noise(x, y) > 0.25:
				canvas.dot(Vector2(x, -y), CHAR[2 + int(noise(x, y + 3.0) * 1.8)])
	for stone: Array in [[-17.0, 13.0], [17.0, 12.0], [-8.0, 6.0], [8.0, 7.0]]:
		canvas.capsule(Vector2(stone[0], -2), Vector2(stone[0] * 1.06, -stone[1]), 4.6, 3.6, BASALT)
	beam(canvas, Vector2(-9, -4), Vector2(7, -9), 1.7, CHAR)
	beam(canvas, Vector2(10, -4), Vector2(-6, -8), 1.7, CHAR)


## Suya batan yassı taş; üstünde yarısı silinmiş tamga.
func _batan_tas(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-24, 1), Vector2(24, 1), Vector2(20, 9), Vector2(8, 15), Vector2(-6, 13), Vector2(-19, 8)]), BASALT)
	for x in range(-23, 24):
		canvas.dot(Vector2(x, 1), BASALT[3])
		if noise(x, 2.0) > 0.45:
			canvas.dot(Vector2(x, 2), BASALT[2])
	for i in 9:
		canvas.dot(Vector2(-6 + i, 5 + absf(i - 4) * 0.6), EMBER[1], true)


func _cekic(canvas: Canvas) -> void:
	canvas.merged([[Vector2(0, -44), Vector2(0, -34), 3.0, 3.0]], IRON, IRON[0])
	for y in range(-36, 0):
		var half := 14 if y > -8 or y < -30 else 12
		for x in range(-half, half + 1):
			var tone := 3 if x < -half + 2 or y == -36 else 1 if x > half - 4 else 2
			canvas.dot(Vector2(x, y), IRON[0 if y == -8 or y == -30 else tone])
	for x in range(-13, 14):
		canvas.dot(Vector2(x, -1), EMBER[2 if noise(x, 1.0) > 0.4 else 1])
		canvas.dot(Vector2(x, -2), EMBER[1 if noise(x, 2.0) > 0.4 else 0])
	for side: float in [-1.0, 1.0]: # Koçboynuzu
		canvas.line(Vector2(0, -14), Vector2(side * 6, -21), BRASS[2])
		canvas.line(Vector2(side * 6, -21), Vector2(side * 8, -17), BRASS[2])
		canvas.dot(Vector2(side * 6, -16), BRASS[3])


## Erlik'in örsü: yarı bitmiş bir kurbağa üstünde soğuyor.
func _ors(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-18, 0), Vector2(18, 0), Vector2(10, -12), Vector2(-10, -12)]), IRON)
	canvas.cloth(PackedVector2Array([Vector2(-10, -11), Vector2(10, -11), Vector2(12, -20), Vector2(-12, -20)]), IRON)
	canvas.cloth(PackedVector2Array([Vector2(-34, -30), Vector2(26, -30), Vector2(26, -20), Vector2(-14, -20), Vector2(-24, -24)]), IRON)
	for x in range(-32, 26):
		canvas.dot(Vector2(x, -30), IRON[3])
	canvas.ellipse(Vector2(4, -35), Vector2(10, 5), [EMBER[0], EMBER[1], EMBER[2], EMBER[3]])
	canvas.ellipse(Vector2(13, -39), Vector2(4, 3), [EMBER[0], EMBER[1], EMBER[2], EMBER[3]])
	canvas.capsule(Vector2(-4, -33), Vector2(-9, -31), 1.6, 1.2, [EMBER[0], EMBER[1], EMBER[2], EMBER[3]])


func _koruk(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-30, -8), Vector2(12, -10), Vector2(18, -18), Vector2(12, -26), Vector2(-30, -40)]), Palette.LEATHER, 4)
	for i in 6:
		canvas.line(Vector2(-26 + i * 7, -9), Vector2(-26 + i * 7, -37 + i * 2.0), Palette.LEATHER[0], true)
	beam(canvas, Vector2(-32, -42), Vector2(14, -27), 1.8, TIMBER)
	beam(canvas, Vector2(-32, -7), Vector2(14, -9), 1.8, TIMBER)
	canvas.merged([[Vector2(14, -18), Vector2(36, -12), 3.4, 1.8]], IRON, IRON[0])
	beam(canvas, Vector2(-20, -6), Vector2(-24, 0), 2.0, TIMBER)
	beam(canvas, Vector2(8, -8), Vector2(12, 0), 2.0, TIMBER)
	canvas.ellipse(Vector2(37, -11), Vector2(2, 1.6), [EMBER[1], EMBER[2], EMBER[3], EMBER[3]])


## Erlik'in tahtı: kara taştan, kolları öküz başı, arkalığı boynuz.
func _taht(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-44, 0), Vector2(44, 0), Vector2(38, -12), Vector2(-38, -12)]), BASALT)
	canvas.cloth(PackedVector2Array([Vector2(-27, -12), Vector2(27, -12), Vector2(24, -86), Vector2(0, -98), Vector2(-24, -86)]), BASALT)
	canvas.cloth(PackedVector2Array([Vector2(-18, -36), Vector2(18, -36), Vector2(15, -80), Vector2(0, -88), Vector2(-15, -80)]), RED)
	canvas.cloth(PackedVector2Array([Vector2(-30, -34), Vector2(30, -34), Vector2(33, -12), Vector2(-33, -12)]), BASALT)
	canvas.cloth(PackedVector2Array([Vector2(-21, -38), Vector2(21, -38), Vector2(24, -31), Vector2(-24, -31)]), RED)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 31, -14), Vector2(side * 31, -42), 5.0, 5.0, BASALT)
		canvas.ellipse(Vector2(side * 33, -46), Vector2(7, 6), BASALT)
		canvas.merged([[Vector2(side * 36, -51), Vector2(side * 43, -56), 1.8, 1.4], [Vector2(side * 43, -56), Vector2(side * 42, -63), 1.4, 0.8]], Palette.BONE, Palette.BONE[0])
		canvas.dot(Vector2(side * 35, -47), EMBER[2])
		# Arkalığın kök gibi boynuzları
		var last := Vector2(side * 16, -90)
		for step: Vector2 in [Vector2(12, -9), Vector2(10, -8), Vector2(-2, -12)]:
			var next := last + Vector2(step.x * side, step.y)
			canvas.merged([[last, next, 3.0, 2.0]], Palette.BONE, Palette.BONE[0])
			last = next
	for i in 12:
		var x := -11.0 + i * 2.0
		canvas.line(Vector2(x, -70 + noise(i, 2.0) * 8.0), Vector2(x, -62 + noise(i, 6.0) * 10.0), BRASS[2], true)


## Otağ direği: demir halkalı, tepesinde kıl tuğ, yarısına dek kızıl örtü.
func _direk(canvas: Canvas) -> void:
	canvas.capsule(Vector2(0, 0), Vector2(0, -150), 4.6, 3.6, TIMBER)
	canvas.cloth(PackedVector2Array([Vector2(-10, 0), Vector2(10, 0), Vector2(6, -9), Vector2(-6, -9)]), BASALT)
	for y: float in [-34.0, -88.0, -140.0]:
		canvas.capsule(Vector2(-5, y), Vector2(5, y), 2.0, 2.0, BRASS)
	canvas.cloth(PackedVector2Array([Vector2(2, -138), Vector2(18, -134), Vector2(14, -108), Vector2(19, -84), Vector2(10, -70), Vector2(3, -78)]), RED, 3)
	canvas.ellipse(Vector2(0, -154), Vector2(5, 4), BRASS)
	for i in 14:
		var x := -7.0 + i
		canvas.line(Vector2(x * 0.5, -152), Vector2(x, -138 + noise(i, 3.0) * 8.0), CHAR[1 + i % 2])
	canvas.merged([[Vector2(0, -156), Vector2(0, -168), 1.4, 0.8]], IRON, IRON[0])


## Köprüyü geçemeyen günahlı kam: bağdaş kurmuş iskelet, kucağında yırtık davul.
func _kam(canvas: Canvas) -> void:
	var bone: Array[Color] = [Palette.BONE[0], Palette.BONE[1], Palette.BONE[1], Palette.BONE[2]]
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 3, -6), Vector2(side * 14, -3), 1.8, 1.6, bone)
		canvas.capsule(Vector2(side * 14, -3), Vector2(side * 2, -1), 1.6, 1.4, bone)
	canvas.capsule(Vector2(0, -6), Vector2(-2, -22), 1.6, 1.4, bone)
	for i in 5:
		canvas.line(Vector2(-7, -12 - i * 2.2), Vector2(4, -13 - i * 2.2), Palette.BONE[1 + i % 2])
	canvas.cloth(PackedVector2Array([Vector2(-10, -20), Vector2(-3, -25), Vector2(6, -21), Vector2(9, -8), Vector2(5, -10), Vector2(2, -17), Vector2(-7, -14), Vector2(-12, -5)]), CHAR, 2)
	canvas.ellipse(Vector2(-3, -29), Vector2(5, 5), Palette.BONE)
	canvas.dot(Vector2(-5, -29), Palette.OUTLINE)
	canvas.dot(Vector2(-1, -29), Palette.OUTLINE)
	canvas.ellipse(Vector2(13, -9), Vector2(8, 9), Palette.LEATHER)
	canvas.ellipse(Vector2(13, -9), Vector2(6, 7), [ROPE[1], ROPE[2], ROPE[2], ROPE[3]])
	canvas.line(Vector2(11, -15), Vector2(16, -4), Palette.OUTLINE, true)
	canvas.line(Vector2(10, -9), Vector2(16, -9), RED[3], true)
	for i in 4:
		canvas.dot(Vector2(-11 + i * 2, -6 + i % 2), BRASS[3])
