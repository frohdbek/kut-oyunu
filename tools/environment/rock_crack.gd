extends "res://tools/environment/prop.gd"
## Dar yarık: iki kaya kütlesinin arasındaki ince aralık. Beden sığmaz, ruh geçer.

const ROCK: Array[Color] = [Color("120f14"), Color("252127"), Color("3b3539"), Color("5a5254")]


func _init() -> void:
	super()
	frame_size = Vector2i(56, 100)
	foot = Vector2(28, 98)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		var points := PackedVector2Array()
		for i in 12:
			var y := 2.0 - i * 8.8
			points.append(Vector2(side * (13.0 + noise(i, side + 4.0) * 7.0 - absf(i - 6.0) * 0.4), y + noise(i, side + 9.0) * 4.0))
		canvas.merged(chain_capsules(points, 13.0, 9.0), ROCK, ROCK[0])
	# Aralığın içi: dipsiz karanlık, ucunda soluk bir esinti
	for y in range(-94, 1):
		var gap := 1.5 + sin(y * 0.13) * 0.8
		for x in range(-int(gap), int(gap) + 1):
			canvas.dot(Vector2(x + sin(y * 0.07) * 1.5, y), Palette.OUTLINE)
		if y % 7 == 0:
			canvas.dot(Vector2(sin(y * 0.07) * 1.5, y), Palette.SKY[0])
