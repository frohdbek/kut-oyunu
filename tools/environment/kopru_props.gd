extends "res://tools/environment/prop.gd"
## Gözcü Sırtı'nın asma köprüsü; `kind` hangi parça olduğunu seçer (build_sprites.gd, _variants).
## halat, kalin_halat: uç uca eklenen bükülü ip parçası. dugum, kalin_dugum: okun kestiği düğüm ve al bezi.
## halat_ucu: kopan ipin saçağı. askı: ipin kayaya bağlandığı kazık. govde: köprünün tahtaları.

const PLANKS := 17
const SIZES := { ## kare, düğüm noktası; ayak çizgisinin altı kırpıldığı için ayak karenin dibindedir
	halat = [Vector2i(24, 8), Vector2(0, 4)], kalin_halat = [Vector2i(24, 8), Vector2(0, 4)],
	dugum = [Vector2i(32, 40), Vector2(16, 12)], kalin_dugum = [Vector2i(32, 40), Vector2(16, 12)],
	halat_ucu = [Vector2i(16, 16), Vector2(8, 2)], aski = [Vector2i(20, 20), Vector2(10, 10)],
	govde = [Vector2i(208, 36), Vector2(104, 20)],
}

var kind := "halat":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = Vector2(SIZES[value][1].x, frame_size.y)


func _init() -> void:
	super()
	kind = "halat"


func animations() -> Dictionary:
	return waves(8, 7.0) if kind.ends_with("dugum") else super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	canvas.origin = SIZES[kind][1]
	match kind:
		"halat":
			_strand(canvas, 0, 24, 1)
		"kalin_halat":
			_strand(canvas, 0, 24, 2)
		"dugum":
			_knot(canvas, p.wave, 1.0)
		"kalin_dugum":
			_knot(canvas, p.wave, 1.35)
		"halat_ucu":
			_frayed(canvas)
		"aski":
			_peg(canvas)
		"govde":
			_deck(canvas)
	canvas.origin = foot


## Bükülü ip: çapraz kollar altı pikselde bir yinelenir ki parçalar eksiz birleşsin.
func _strand(canvas: Canvas, from: int, to: int, half: int) -> void:
	for x in range(from, to):
		for y in range(-half, half + 1):
			var twist := posmod(x + y * 2, 6)
			var tone := 0 if twist == 0 else 1 if twist < 3 else 2 if twist < 5 else 3
			canvas.dot(Vector2(x, y), ROPE[clampi(tone - int(y == half), 0, 3)])
		canvas.dot(Vector2(x, -half - 1), OUTLINE_DARK)
		canvas.dot(Vector2(x, half + 1), OUTLINE_DARK)


func _knot(canvas: Canvas, wave: float, size: float) -> void:
	for strip in 2: # Al bezin iki ucu, rüzgârda
		var last := Vector2(-2 + strip * 4, 3)
		for i in range(1, 10):
			var t := i / 9.0
			var at := Vector2(-2 + strip * 4 + sin((wave - t * 0.6 + strip * 0.3) * TAU) * t * 3.6 + t * (4.0 - strip * 6.0), 3 + t * (19.0 - strip * 5.0))
			canvas.capsule(last, at, 2.5 - t * 0.6, 2.4 - t * 0.7, RED)
			last = at
	canvas.ellipse(Vector2.ZERO, Vector2(5, 5.6) * size, ROPE)
	for i in 3: # Düğümün üst üste dolanan kolları
		var y := (i - 1) * 3.2 * size
		canvas.capsule(Vector2(-4.4 * size, y + 1.6), Vector2(4.4 * size, y - 1.6), 1.5 * size, 1.5 * size, ROPE)
		canvas.line(Vector2(-4.0 * size, y + 3.0), Vector2(4.0 * size, y), ROPE[0], true)
	canvas.capsule(Vector2(-3, 4 * size), Vector2(4, 4 * size), 1.6, 1.6, RED)
	canvas.outline()


func _frayed(canvas: Canvas) -> void:
	for i in 6:
		var end := Vector2((i - 2.5) * 2.0 + noise(i, 2.0) * 2.0 - 1.0, 7 + noise(i, 4.0) * 5.0)
		canvas.line(Vector2((i - 2.5) * 0.5, 0), end, ROPE[1 + i % 3])
	canvas.capsule(Vector2(0, -1), Vector2(0, 2), 2.0, 2.0, ROPE)
	canvas.line(Vector2(-2, 2), Vector2(2, 1), ROPE[0], true)


func _peg(canvas: Canvas) -> void:
	canvas.capsule(Vector2(-6, 5), Vector2(6, -6), 2.4, 2.0, TIMBER)
	for i in 3:
		canvas.capsule(Vector2(-4 + i * 2.6, -2.5 - i * 1.5), Vector2(-1 + i * 2.6, 4 - i * 1.5), 1.1, 1.1, ROPE)
	canvas.outline()


## Baltayla yarılmış eğri tahtalar: altta iki uzun ip, her tahtanın iki yanında sargı, uçlarda kısa babalar.
func _deck(canvas: Canvas) -> void:
	_strand_line(canvas, Vector2(-98, 8), Vector2(98, 8), 5.0)
	for i in PLANKS:
		var x := -96.0 + i * 11.3
		var shift := int(noise(i, 3.0) * 2.4) - 1
		var length := 6 + int(noise(i, 7.0) * 3.0)
		var tone := int(noise(i, 5.0) > 0.45)
		for px in 11:
			for py in range(0, length):
				var grain_line := noise(floorf(px / 2.0) + i * 5, 9.0)
				var ramp := TIMBER[1 + tone]
				if py == 0:
					ramp = TIMBER[3]
				elif px == 0 or px == 10 or py == length - 1:
					ramp = TIMBER[0]
				elif grain_line > 0.62:
					ramp = TIMBER[tone]
				elif grain_line < 0.12 and py < 4:
					ramp = LICHEN[2]
				canvas.dot(Vector2(x + px, py + maxi(shift, 0) * int(py > 0)), ramp)
		if i % 2 == 0:
			for py in 5:
				canvas.dot(Vector2(x + 5, py), ROPE[1 + py % 3])
				canvas.dot(Vector2(x + 6, py), ROPE[1 + (py + 1) % 3])
	for side: float in [-1.0, 1.0]:
		beam(canvas, Vector2(side * 96, 6), Vector2(side * 97, -13), 2.6, TIMBER)
		rope_tie(canvas, Vector2(side * 97, -8), 3.0, 4)
		rope_tie(canvas, Vector2(side * 96, 2), 3.0, 3)
	canvas.outline()


## Hafif sarkan ince ip.
func _strand_line(canvas: Canvas, from: Vector2, to: Vector2, sag: float) -> void:
	for x in range(int(from.x), int(to.x)):
		var t := (x - from.x) / (to.x - from.x)
		var y := roundf(lerpf(from.y, to.y, t) + sin(t * PI) * sag)
		for dy in 2:
			canvas.dot(Vector2(x, y + dy), ROPE[clampi(posmod(x + dy, 4), 0, 2)])


const OUTLINE_DARK := Color("120d0e")
