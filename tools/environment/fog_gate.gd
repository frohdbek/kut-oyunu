extends "res://tools/environment/prop.gd"
## Savaş boyunca arenanın girişini kapatan sis perdesi.

const MIST: Array[Color] = [Color("2c2446"), Color("4a3d70"), Color("7565a0"), Color("b3a4d6")]


func _init() -> void:
	super()
	is_lit = false
	frame_size = Vector2i(32, 88)
	foot = Vector2(16, 84)


func animations() -> Dictionary:
	return waves(8, 9.0)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	for y in 82:
		var drift := sin((p.wave + y / 41.0) * TAU) * 1.6
		for x in range(-11, 12):
			var edge := 1.0 - absf(x - drift) / 10.5
			if edge <= 0.0:
				continue
			# Aşağı süzülen iki sis katmanı; desen 82 pikselde ve bir dalgada başa döner.
			var swirl := sin((y / 20.5 - p.wave * 1.0 + x * 0.06) * TAU) * 0.5 + sin((y / 41.0 - p.wave * 1.0 - x * 0.09) * TAU) * 0.5
			var value := edge * 1.5 + swirl * 0.75
			if value < 0.25:
				continue
			var tone := 0 if value < 0.7 else 1 if value < 1.25 else 2 if value < 1.8 else 3
			canvas.dot(Vector2(x, -y - 1), Color(MIST[tone], 0.45 + tone * 0.15))
