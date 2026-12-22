extends "res://tools/environment/prop.gd"
## Çalınan Can: Albastı'nın kopuk avucunda atan iki dilimli can (ciğer). Kemikli ak parmaklar onu hâlâ bırakmamış,
## kesik bilekten saç sarkar. Dilimlerin arasında kor yanar, attıkça büyür; altından ağır ağır kan damlar.

const FLESH: Array[Color] = [Color("3d0710"), Color("7d101d"), Color("bb2430"), Color("ea5a4e")]
const HAND: Array[Color] = [Color("4b4f60"), Color("858a9c"), Color("bdc1cb"), Color("eceeee")]
const HAIR: Array[Color] = [Color("0b0a12"), Color("1d1a28"), Color("322d40"), Color("4d465c")]
const HEAT: Array[Color] = [Color("ff8a4a"), Color("ffe3a6")]


func _init() -> void:
	super()
	frame_size = Vector2i(48, 56)
	foot = Vector2(24, 28)
	glow_colors = HEAT.duplicate()
	rest = {beat = 0.0, drip = 0.0, airborne = true}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var swell: float = p.beat * 1.3
	# Bilek ve ondan sarkan saç
	for i in 5:
		var x := -4.0 + i * 2.0
		canvas.merged([[Vector2(x, 13), Vector2(x * 1.5 - 1.0, 20.0 + (i % 3) * 2.0), 1.4, 0.4]], HAIR, HAIR[0])
	canvas.merged([[Vector2(0, 9), Vector2(-1, 15), 3.6, 3.0]], HAND, HAND[0])
	canvas.line(Vector2(-3, 16), Vector2(2, 16), FLESH[2])
	# Arkadaki parmaklar
	for x: float in [-9.0, 9.0]:
		canvas.merged([[Vector2(x * 0.4, 8), Vector2(x, 1), 2.0, 1.6], [Vector2(x, 1), Vector2(x * 0.75, -7), 1.6, 0.8]], HAND, HAND[0])
	# Can: soluk borusu ve iki dilim
	canvas.merged([[Vector2(0, -6), Vector2(1, -14), 1.8, 1.5]], HAND, HAND[0])
	for i in 3:
		canvas.line(Vector2(-1, -8 - i * 2), Vector2(2, -8 - i * 2), HAND[1])
	canvas.merged([[Vector2(-3, -6), Vector2(-5.5, 3), 3.4 + swell, 5.0 + swell]], FLESH, FLESH[0])
	canvas.merged([[Vector2(4, -6), Vector2(5.5, 2), 3.0 + swell, 4.2 + swell]], FLESH, FLESH[0])
	canvas.line(Vector2(0, -6), Vector2(0, 5), HEAT[0])
	canvas.line(Vector2(0, -3), Vector2(0, 2), HEAT[1])
	for vein: Array in [[Vector2(-1, -2), Vector2(-6, 0)], [Vector2(-1, 1), Vector2(-7, 5)], [Vector2(1, -2), Vector2(6, -3)], [Vector2(1, 1), Vector2(7, 3)]]:
		canvas.line(vein[0], vein[1], HEAT[0] if p.beat > 0.5 else FLESH[3])
	canvas.dot(Vector2(-5, -5), FLESH[3])
	canvas.dot(Vector2(-6, -4), Color("ffd0b8"))
	# Öndeki parmaklar dilimlere gömülür
	for x: float in [-4.5, 0.5, 5.5]:
		canvas.merged([[Vector2(x * 0.4, 10), Vector2(x * 1.2, 5), 2.0, 1.5], [Vector2(x * 1.2, 5), Vector2(x * 1.1, 0), 1.4, 0.7]], HAND, HAND[0])
		canvas.dot(Vector2(x * 1.1, -1), HAIR[1])
	if p.drip > 0.0:
		var y: float = lerpf(9.0, 24.0, p.drip)
		canvas.line(Vector2(6, y - 2.0), Vector2(6, y), FLESH[2])
		canvas.dot(Vector2(6, y + 1.0), FLESH[3])
	canvas.outline()


func animations() -> Dictionary:
	var frames := []
	for step: Array in [[0.0, 0.0], [1.0, 0.0], [0.4, 0.1], [0.9, 0.25], [0.3, 0.5], [0.0, 0.8], [0.0, 1.0], [0.0, 0.0]]:
		frames.append(pose({beat = step[0], drip = step[1]}))
	return {Idle = {fps = 8.0, loop = true, frames = frames}}
