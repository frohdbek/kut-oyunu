extends "res://tools/environment/prop.gd"
## Köke asılı, derisi yırtılmış kam davulu (İnan, s. 95). Ayak noktası asıldığı yerdir.


func _init() -> void:
	super()
	frame_size = Vector2i(40, 48)
	foot = Vector2(20, 2)
	rest = {wave = 0.0, airborne = true}


func draw(canvas: Canvas, _p: Dictionary) -> void:
	canvas.line(Vector2(0, -2), Vector2(0, 14), ROPE[2])
	var center := Vector2(0, 28)
	for y in range(-13, 14):
		for x in range(-13, 14):
			var away := Vector2(x, y).length()
			var rift := absf(x - sin(y * 0.7) * 2.0 - y * 0.3) < 2.6 + y * 0.12
			if away <= 13.0 and away > 10.6:
				canvas.dot(center + Vector2(x, y), TIMBER[3 if x + y < -8 else 2 if x < 5 else 1])
			elif away <= 10.6:
				canvas.dot(center + Vector2(x, y), CHAR[0] if rift else FELT[3 if x + y < 0 else 2])
	for side: float in [-6.0, 6.5]: # Deride kalan resim: gök ve yer
		canvas.line(center + Vector2(side - 2, -3), center + Vector2(side + 2, -3), RED[3], true)
		canvas.line(center + Vector2(side, -5), center + Vector2(side, 3), RED[3], true)
	for i in 3: # Yırtıktan sarkan deri
		canvas.line(center + Vector2(-1 + i * 2, 5), center + Vector2(-2 + i * 2, 14 + i), FELT[2])
