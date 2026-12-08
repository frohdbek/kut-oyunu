extends "res://tools/environment/prop.gd"
## Taşla çevrili ocak ateşi.


func _init() -> void:
	super()
	frame_size = Vector2i(40, 44)
	foot = Vector2(20, 42)


func animations() -> Dictionary:
	return waves(12, 13.0)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	beam(canvas, Vector2(-10, -2), Vector2(5, -7), 1.8, CHAR)
	beam(canvas, Vector2(10, -2), Vector2(-5, -7), 1.8, TIMBER)
	for stone: Array in [[-12.0, 3.2, 2.4], [-6.0, 2.6, 2.0], [0.0, 3.0, 2.2], [6.5, 2.8, 2.2], [12.5, 3.0, 2.6]]:
		canvas.ellipse(Vector2(stone[0], -1.4), Vector2(stone[1], stone[2]), STONE)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	flame(canvas, Vector2(0, -3), Vector2(13, 21), p.wave)
	for i in 5:
		canvas.dot(Vector2(-7 + i * 3.5, -3), EMBER[1 + i % 2], true)
