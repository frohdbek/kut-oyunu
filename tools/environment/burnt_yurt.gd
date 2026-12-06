extends "res://tools/environment/prop.gd"
## Yakılmış çadır: solda keçesi duran yarı, sağda açığa çıkmış kafes duvar (kerege) ve çatı çubukları.

const WALL := 46.0 ## Yarı genişlik
const EAVE := -27.0 ## Duvarın bittiği yükseklik
const CROWN := Vector2(0, -58)
## Keçenin yanık kenarı, aşağıdan yukarıya
const BURN: Array[Vector2] = [Vector2(6, 0), Vector2(3, -6), Vector2(8, -11), Vector2(2, -17), Vector2(9, -23), Vector2(14, -29),
		Vector2(6, -33), Vector2(10, -39), Vector2(2, -43), Vector2(4, -50), Vector2(-3, -56)]
const HORNS := [
	".##..##.",
	"#..##..#",
	"#.#..#.#",
	"..#..#..",
	"...##...",
]


func _init() -> void:
	super()
	frame_size = Vector2i(112, 76)
	foot = Vector2(56, 73)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	_inside(canvas)
	_frame(canvas)
	_felt(canvas)
	_ring(canvas)
	# Devrilmiş kazan ve yanık kalaslar
	beam(canvas, Vector2(16, -2), Vector2(38, -4), 1.6, CHAR)
	beam(canvas, Vector2(24, -1.5), Vector2(33, -13), 1.4, CHAR)


func _inside(canvas: Canvas) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-WALL + 2, 0), Vector2(-WALL + 2, EAVE), CROWN + Vector2(-8, 2), CROWN + Vector2(8, 2),
			Vector2(WALL - 2, EAVE), Vector2(WALL - 2, 0)]), [CHAR[0], CHAR[0], Color("100d15"), Color("151119")])


## Kafes duvar ve tepe çemberine uzanan çubuklar.
func _frame(canvas: Canvas) -> void:
	for i in 7:
		var x := 8.0 + i * 8.0
		canvas.line(Vector2(minf(x, WALL), 0), Vector2(x - 20.0, EAVE) if x - 20.0 > 0.0 else Vector2(0, EAVE * x / 20.0), TIMBER[1], true)
		var top := x + 12.0
		if top <= WALL + 14.0:
			var cut := clampf((WALL - x) / (top - x), 0.0, 1.0) if top > WALL else 1.0
			canvas.line(Vector2(x, 0), Vector2(lerpf(x, top, cut), EAVE * cut), TIMBER[2], true)
	for i in 6:
		var from := Vector2(6.0 + i * 8.0, EAVE)
		var to := CROWN + Vector2(1.0 + i * 1.4, 3)
		var middle := from.lerp(to, 0.5) + Vector2(1.5 + i * 0.5, -3.5)
		var broken := i == 2 or i == 4
		var ramp := CHAR if broken else TIMBER
		canvas.merged([[from, middle, 0.9, 0.9]] if broken else [[from, middle, 0.9, 0.9], [middle, to, 0.9, 0.8]], ramp, ramp[0])
	canvas.merged([[Vector2(0, EAVE), Vector2(WALL, EAVE), 1.2, 1.2], [Vector2(WALL, EAVE), Vector2(WALL, 0), 1.3, 1.3]], TIMBER, TIMBER[0])


func _felt(canvas: Canvas) -> void:
	var shape := PackedVector2Array([Vector2(-WALL - 1, 0), Vector2(-WALL - 2, EAVE), Vector2(-WALL * 0.72, -41), Vector2(-WALL * 0.4, -52), CROWN + Vector2(-9, 0)])
	var edge := BURN.duplicate()
	edge.reverse()
	shape.append_array(PackedVector2Array(edge))
	canvas.cloth(shape, FELT)
	# Sarkan kat izleri ve bağ ipleri
	for i in 5:
		var x := -WALL + 8.0 + i * 9.0
		var up := Vector2(x * 0.45 - 3.0, -51.0 + absf(x) * 0.08)
		canvas.line(Vector2(x, EAVE), up, FELT[1], true)
		canvas.line(Vector2(x + 1, EAVE), up + Vector2(1, 0), FELT[3] if i == 3 else FELT[2], true)
	for x in range(int(-WALL), 4, 6):
		canvas.line(Vector2(x, -1), Vector2(x + noise(x, 1.0) * 3.0, EAVE + 7), FELT[1], true)
	canvas.line(Vector2(-WALL - 1, -11), Vector2(6, -9), ROPE[1], true)
	# Duvarı dolanan nakışlı kuşak
	for y in 8:
		for x in range(int(-WALL) - 2, 12):
			var at := Vector2(x, EAVE + y - 1)
			if _is_felt(at):
				canvas.dot(at, RED[1] if y == 0 or y == 7 else RED[2], true)
	for i in 5:
		for y in HORNS.size():
			for x in str(HORNS[y]).length():
				var at := Vector2(-WALL + 1 + i * 11 + x, EAVE + 1 + y)
				if str(HORNS[y])[x] == "#" and _is_felt(at):
					canvas.dot(at, ROPE[2], true)
	_burns(canvas)


func _is_felt(at: Vector2) -> bool:
	for i in BURN.size() - 1:
		if at.y <= BURN[i].y and at.y >= BURN[i + 1].y:
			return at.x < lerpf(BURN[i].x, BURN[i + 1].x, (at.y - BURN[i].y) / (BURN[i + 1].y - BURN[i].y)) - 1.0
	return true


func _burns(canvas: Canvas) -> void:
	for i in BURN.size() - 1:
		for offset in 5:
			var tone: Color = CHAR[0] if offset < 2 else CHAR[2]
			canvas.line(BURN[i] - Vector2(offset, 0), BURN[i + 1] - Vector2(offset, 0), tone, true)
	for hole: Array in [[Vector2(-27, -16), 3.6], [Vector2(-18, -43), 3.0], [Vector2(-38, -7), 2.2]]:
		canvas.ellipse(hole[0], Vector2(hole[1] + 1.3, hole[1] * 0.8 + 1.0), [CHAR[2], CHAR[2], CHAR[2], CHAR[3]])
		canvas.ellipse(hole[0], Vector2(hole[1], hole[1] * 0.7), [CHAR[0], CHAR[0], CHAR[0], CHAR[0]])


## Tepe çemberi (tündük)
func _ring(canvas: Canvas) -> void:
	canvas.merged([[CROWN + Vector2(-10, 1), CROWN + Vector2(10, 1), 2.0, 2.0]], TIMBER, TIMBER[0])
	canvas.line(CROWN + Vector2(-7, -2), CROWN + Vector2(6, -5), TIMBER[2])
	canvas.line(CROWN + Vector2(-4, -5), CROWN + Vector2(8, -2), TIMBER[1])


## Yanık kenarda hâlâ kızaran kor
func draw_light(canvas: Canvas, _p: Dictionary) -> void:
	for i in BURN.size() - 1:
		for step in 6:
			if noise(i * 7.0 + step, 5.0) > 0.45:
				canvas.dot(BURN[i].lerp(BURN[i + 1], step / 6.0) - Vector2(1, 1), EMBER[1 + int(noise(i + step * 3.0, 8.0) > 0.6)], true)
	for x in range(14, 40):
		if noise(x, 13.0) > 0.5:
			canvas.dot(Vector2(x, -2 - int(noise(x, 15.0) * 2.0)), EMBER[int(noise(x, 17.0) * 3.0)], true)
