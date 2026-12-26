extends "res://tools/environment/prop.gd"
## Kara Orman'ın ay gölü ve avcının kabuk evi (OT-139). `kind` türü seçer.

const BARK: Array[Color] = [Color("2a2730"), Color("4c4850"), Color("77706f"), Color("a39a90")]
const BOUGH: Array[Color] = [Color("120f16"), Color("2a2329"), Color("463a39"), Color("6a5a50")]
const HIDE: Array[Color] = [Color("1d1416"), Color("3d2a24"), Color("5f4434"), Color("836248")]
const SIZES := {
	gol_dali = [Vector2i(60, 24), Vector2(30, 6)],
	kabuk_ev = [Vector2i(136, 104), Vector2(68, 100)],
	centik_diregi = [Vector2i(40, 76), Vector2(20, 73)],
	kayak = [Vector2i(56, 72), Vector2(28, 69)],
}

var kind := "gol_dali":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]
		rest = {wave = 0.0, airborne = value == "gol_dali"}


func draw(canvas: Canvas, _p: Dictionary) -> void:
	call("_" + kind, canvas)


## Göle eğilen kalın dalın sırtı: üstü düz, altı budaklı ve yosunlu.
func _gol_dali(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-25, 2), Vector2(24, 2), 2.6, 3.0, BOUGH)
	canvas.capsule(Vector2(-16, 4), Vector2(-7, 6), 2.4, 1.6, BOUGH) # Budak
	canvas.capsule(Vector2(6, 4), Vector2(13, 6), 2.2, 1.2, BOUGH)
	for x in range(-24, 25):
		if noise(x, 3.0) > 0.35:
			canvas.dot(Vector2(x, -1), LICHEN[2 if noise(x, 5.0) > 0.5 else 1])
		if noise(x, 9.0) > 0.72:
			for y in 2 + int(noise(x, 2.0) * 5.0):
				canvas.dot(Vector2(x, 5 + y), LICHEN[2 if y == 0 else 1])


## Avcının evi: sırıklara dayanmış kayın kabukları, ağzında post, içinde kor ışığı.
func _kabuk_ev(canvas: Canvas) -> void:
	for x: float in [-9.0, -3.0, 4.0, 10.0]: # Tepeden çıkan sırıklar
		beam(canvas, Vector2(-x * 3.6, -4), Vector2(x, -97 + absf(x) * 0.6), 1.5, TIMBER)
	canvas.cloth(PackedVector2Array([Vector2(-50, 0), Vector2(-34, -40), Vector2(-7, -82), Vector2(7, -82), Vector2(34, -40), Vector2(50, 0)]), BARK, 5)
	for row in 6: # Kabuk levhalarının bindirmesi
		var y := -8.0 - row * 13.0
		var half := 48.0 * (1.0 + y / 92.0)
		for x in range(int(-half), int(half) + 1):
			canvas.dot(Vector2(x, y + sin(x * 0.21 + row) * 1.6), BARK[0], true)
			canvas.dot(Vector2(x, y + 1 + sin(x * 0.21 + row) * 1.6), BARK[3], true)
	for i in 70: # Kayının kara çizgileri
		var y := -78.0 * noise(i, 1.0)
		var x := (noise(i, 2.0) * 2.0 - 1.0) * 46.0 * (1.0 + y / 92.0)
		canvas.line(Vector2(x, y), Vector2(x + 2 + noise(i, 4.0) * 4.0, y), BARK[0], true)
	for x: float in [-30.0, 27.0]: # Rüzgâr tutsun diye üstüne dayanan sırık
		canvas.line(Vector2(x * 1.55, 0), Vector2(x * 0.2, -80), TIMBER[2])
		canvas.line(Vector2(x * 1.55 + 1, 0), Vector2(x * 0.2 + 1, -80), TIMBER[1])
	canvas.cloth(PackedVector2Array([Vector2(-13, 0), Vector2(-9, -31), Vector2(0, -38), Vector2(9, -31), Vector2(13, 0)]), CHAR)
	for i in 26: # İçerideki kor
		canvas.dot(Vector2(-8 + noise(i, 6.0) * 16.0, -1 - noise(i, 7.0) * 9.0), EMBER[0 if i % 3 else 1])
	canvas.cloth(PackedVector2Array([Vector2(6, -34), Vector2(14, -30), Vector2(19, -4), Vector2(12, -1), Vector2(8, -14)]), HIDE, 3)
	rope_tie(canvas, Vector2(0, -83), 6.0, 4)


## Avcının ay direği: her ay bir çentik; en üstteki yarım kalmış. Tepesinde boynuz.
func _centik_diregi(canvas: Canvas) -> void:
	beam(canvas, Vector2(0, 0), Vector2(0, -60), 4.2, TIMBER)
	for i in 9:
		var y := -10.0 - i * 5.0
		for x in range(-3, 4 if i < 8 else 0):
			canvas.dot(Vector2(x, y), TIMBER[0], true)
			canvas.dot(Vector2(x, y + 1), BARK[3], true)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(side * 2, -61), Vector2(side * 10, -66), 1.6, 1.2, BARK)
		canvas.capsule(Vector2(side * 10, -66), Vector2(side * 13, -71), 1.2, 0.5, BARK)
	rope_tie(canvas, Vector2(0, -58), 4.0, 3)
	canvas.cloth(PackedVector2Array([Vector2(3, -57), Vector2(7, -56), Vector2(9, -44), Vector2(5, -46)]), RED, 2)


## Dayanmış iki deri kaplı kayak ve sırığı.
func _kayak(canvas: Canvas) -> void:
	for lean: Array in [[-12.0, -2.0], [-3.0, 7.0]]:
		canvas.capsule(Vector2(lean[0], 0), Vector2(lean[1], -58), 2.6, 2.2, HIDE)
		canvas.capsule(Vector2(lean[1], -58), Vector2(lean[1] + 4, -65), 2.0, 0.8, HIDE)
		rope_tie(canvas, Vector2(lerpf(lean[0], lean[1], 0.45), -26), 3.0, 4)
	canvas.line(Vector2(17, 0), Vector2(9, -62), TIMBER[3])
	canvas.line(Vector2(18, 0), Vector2(10, -62), TIMBER[1])
