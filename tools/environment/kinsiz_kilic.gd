extends "res://tools/environment/prop.gd"
## Kınsız kılıç: zincirde kendi kendine iner kalkar, Tepegöz'ün başını yalnızca o keser (Ergin s. 109).
## Kabza yukarıda, ağız aşağıda. Idle: sönük. Ready: namludaki Göktürk harfleri ve ağzı yanar.

const STEEL: Array[Color] = [Color("12141c"), Color("5b6472"), Color("a9b4bf"), Color("eef3f2")]
const GRIP := Vector2(0, -66) ## Kabzanın kare içindeki yeri, ayağa göre
const RUNES := [Vector2(0, 19), Vector2(-1, 20), Vector2(1, 20), Vector2(0, 21), Vector2(0, 25), Vector2(1, 26), Vector2(-1, 27), Vector2(0, 28), Vector2(-1, 32), Vector2(0, 33), Vector2(1, 32), Vector2(0, 35)]


func _init() -> void:
	super()
	frame_size = Vector2i(40, 80)
	foot = Vector2(20, 76)
	rest = {wave = 0.0, lit = 0.0}
	glow_colors = [Color("9fe8ff"), Color("e8fbff")]


func animations() -> Dictionary:
	var ready := []
	for i in 6:
		ready.append(pose({lit = 1.0, wave = i / 6.0}))
	return {Idle = {fps = 1.0, loop = true, frames = [pose({})]}, Ready = {fps = 8.0, loop = true, frames = ready}}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var at := func(x: float, y: float) -> Vector2: return GRIP + Vector2(x, y)
	canvas.ellipse(at.call(0, -3), Vector2(3.4, 3.2), BRASS)
	canvas.capsule(at.call(0, 0), at.call(0, 9), 2.4, 2.2, Palette.LEATHER)
	for i in 3:
		canvas.line(at.call(-2, 1 + i * 3), at.call(2, 2 + i * 3), BRASS[3])
	# Uçları koçboynuzu gibi kıvrık balçak
	canvas.capsule(at.call(-9, 11), at.call(9, 11), 2.2, 2.2, BRASS)
	canvas.capsule(at.call(-9, 11), at.call(-11, 15), 1.8, 1.0, BRASS)
	canvas.capsule(at.call(9, 11), at.call(11, 15), 1.8, 1.0, BRASS)
	canvas.merged([[at.call(0, 14), at.call(0, 50), 4.2, 3.6], [at.call(0, 50), at.call(1, 62), 3.4, 0.6]], STEEL, STEEL[0])
	canvas.line(at.call(-3, 15), at.call(-3, 50), STEEL[3])
	canvas.line(at.call(0, 14), at.call(0, 48), STEEL[1])
	for rune: Vector2 in RUNES:
		canvas.dot(GRIP + rune, Color("e8fbff") if p.lit > 0.0 else STEEL[0])


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	if p.lit <= 0.0:
		return
	var run: float = 14.0 + p.wave * 46.0
	for y in range(13, 62, 2):
		canvas.dot(GRIP + Vector2(-6, y), Color("9fe8ff") if absf(y - run) < 9.0 else Color(0.5, 0.85, 1.0, 0.35))
		canvas.dot(GRIP + Vector2(6, y), Color("9fe8ff") if absf(y - run) < 9.0 else Color(0.5, 0.85, 1.0, 0.35))
