extends "res://tools/environment/prop.gd"
## Uçları yontulmuş, kazık çakılmış koçbaşı kütük. Sahnede ortasından asılır.


func _init() -> void:
	super()
	frame_size = Vector2i(72, 28)
	foot = Vector2(36, 28)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		for spike: float in [-5.0, 0.0, 5.0]:
			canvas.cloth(PackedVector2Array([Vector2(side * 24, -16 + spike), Vector2(side * 33, -14 + spike), Vector2(side * 24, -12 + spike)]), [METAL[0], METAL[1], METAL[2], METAL[3]])
	beam(canvas, Vector2(-20, -14), Vector2(20, -14), 8.0, TIMBER)
	for i in 5:
		canvas.line(Vector2(-18, -19 + i * 2.4), Vector2(18, -19 + i * 2.4), TIMBER[1 if i % 2 else 0], true)
	for x: float in [-14.0, 14.0]:
		for y in 17:
			canvas.dot(Vector2(x, -22 + y), ROPE[1 + y % 3], true)
			canvas.dot(Vector2(x + 1, -22 + y), ROPE[2 + y % 2], true)
	for i in 9:
		canvas.dot(Vector2(-6 + i, -21 + int(noise(i, 2.0) * 3.0)), LICHEN[2 + i % 2], true)
	for i in 6:
		canvas.dot(Vector2(28 - i, -15 + int(noise(i, 5.0) * 4.0)), RED[2], true)
