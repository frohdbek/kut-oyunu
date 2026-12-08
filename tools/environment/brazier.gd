extends "res://tools/environment/prop.gd"
## Mezar odasındaki ayaklı ateş kâsesi; kulpları koçboynuzu.


func _init() -> void:
	super()
	frame_size = Vector2i(48, 72)
	foot = Vector2(24, 70)


func animations() -> Dictionary:
	return waves(12, 13.0)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for side: float in [-1.0, 1.0]:
		canvas.merged([[Vector2(side * 2, -20), Vector2(side * 5, -9), 1.4, 1.1], [Vector2(side * 5, -9), Vector2(side * 9, -1), 1.1, 1.4]], METAL, METAL[0])
		canvas.merged([[Vector2(side * 10, -24), Vector2(side * 15, -28), 1.4, 1.2], [Vector2(side * 15, -28), Vector2(side * 16, -23), 1.2, 1.0],
				[Vector2(side * 16, -23), Vector2(side * 13, -22), 1.0, 0.8]], BRASS, BRASS[0])
	canvas.merged([[Vector2(0, -21), Vector2(0, -2), 1.8, 1.6]], METAL, METAL[0])
	canvas.cloth(PackedVector2Array([Vector2(-12, -28), Vector2(12, -28), Vector2(9, -22), Vector2(4, -18), Vector2(-4, -18), Vector2(-9, -22)]), METAL)
	canvas.merged([[Vector2(-12, -28), Vector2(12, -28), 1.5, 1.5]], BRASS, BRASS[0])
	for x in range(-8, 9, 4):
		canvas.dot(Vector2(x, -24), BRASS[2], true)


func draw_light(canvas: Canvas, p: Dictionary) -> void:
	flame(canvas, Vector2(0, -28), Vector2(17, 27), p.wave)
