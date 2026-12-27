extends "res://tools/environment/prop.gd"
## Yatağın ağzındaki aşı boyası resim (OT-23): nasıl yenileceğini gösterir. Soldan sağa üç kare:
## ocaktaki şişi alan adam; suya eğilmiş devin gözüne saplayan adam; kayasından inen kılıçla kesilen baş.

const PAINT: Array[Color] = [Color("5e2413"), Color("93391c"), Color("c25a28")]
const COAL := Color("1a100c")
const CHALK := Color("cdb58a")


func _init() -> void:
	super()
	frame_size = Vector2i(168, 64)
	foot = Vector2(84, 60)
	is_lit = false


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# 1. Ocak ve şişi çeken adam
	_fire(canvas, Vector2(-62, -8))
	_stroke(canvas, Vector2(-74, -17), Vector2(-44, -23), CHALK)
	_man(canvas, Vector2(-42, -8), Vector2(-46, -22))
	# 2. Suya eğilmiş tek gözlü dev, gözüne giren şiş
	_giant(canvas, Vector2(6, -8), true)
	_stroke(canvas, Vector2(-22, -20), Vector2(-3, -14), CHALK)
	_man(canvas, Vector2(-24, -8), Vector2(-18, -19))
	for i in 5:
		canvas.line(Vector2(-12 + i * 5, -4 + i % 2), Vector2(-9 + i * 5, -5 + i % 2), COAL)
	# 3. Kayadaki kılıç iner, baş gövdeden ayrılır; bağlarının üç düğümü çözük
	_giant(canvas, Vector2(58, -8), false)
	canvas.merged([[Vector2(43, -55), Vector2(42, -38), 4.0, 6.0]], [PAINT[0], PAINT[0], PAINT[1], PAINT[1]], PAINT[0])
	canvas.line(Vector2(43, -52), Vector2(43, -35), COAL) # Kılıcın kayada bıraktığı yarık
	for i in 3:
		canvas.line(Vector2(37, -50 + i * 6), Vector2(40, -49 + i * 6), CHALK)
		canvas.line(Vector2(46, -49 + i * 6), Vector2(49, -50 + i * 6), CHALK)
	_stroke(canvas, Vector2(43, -30), Vector2(43, -12), CHALK)
	canvas.line(Vector2(40, -29), Vector2(46, -29), CHALK)
	canvas.ellipse(Vector2(33, -11), Vector2(5, 5), [PAINT[1], PAINT[1], PAINT[2], PAINT[2]])
	canvas.dot(Vector2(32, -12), CHALK)
	# Kareleri ayıran çizikler
	for x: float in [-32.0, 24.0]:
		for i in 11:
			canvas.dot(Vector2(x + i % 2, -52 + i * 4), PAINT[0])


func _stroke(canvas: Canvas, from: Vector2, to: Vector2, color: Color) -> void:
	canvas.line(from, to, color)
	canvas.line(from + Vector2(0, 1), to + Vector2(0, 1), color)


func _man(canvas: Canvas, at: Vector2, hand: Vector2) -> void:
	canvas.ellipse(at + Vector2(0, -19), Vector2(2.4, 2.4), [PAINT[1], PAINT[2], PAINT[2], PAINT[2]])
	_stroke(canvas, at + Vector2(0, -16), at + Vector2(0, -7), PAINT[2])
	canvas.line(at + Vector2(0, -14), hand, PAINT[2])
	canvas.line(at + Vector2(0, -7), at + Vector2(-3, 0), PAINT[2])
	canvas.line(at + Vector2(0, -7), at + Vector2(3, 0), PAINT[2])


func _giant(canvas: Canvas, at: Vector2, has_head: bool) -> void:
	canvas.merged([[at + Vector2(12, -10), at + Vector2(2, -18), 8.0, 7.0], [at + Vector2(12, -8), at + Vector2(16, 0), 4.0, 3.0], [at + Vector2(2, -16), at + Vector2(-4, 0), 3.0, 2.0]],
			[PAINT[0], PAINT[1], PAINT[1], PAINT[2]], PAINT[0])
	if has_head:
		canvas.ellipse(at + Vector2(-6, -9), Vector2(6, 6), [PAINT[0], PAINT[1], PAINT[2], PAINT[2]])
		canvas.ellipse(at + Vector2(-9, -7), Vector2(2.6, 2.4), [CHALK, CHALK, CHALK, CHALK])


func _fire(canvas: Canvas, at: Vector2) -> void:
	for i in 5:
		canvas.line(at + Vector2(-6 + i * 3, 0), at + Vector2(-5 + i * 3 + (i % 2) * 2, -5 - (i * 3) % 5), PAINT[2])
	canvas.line(at + Vector2(-8, 1), at + Vector2(8, 1), COAL)
