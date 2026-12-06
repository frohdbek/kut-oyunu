extends "res://tools/environment/prop.gd"
## Çürük köprü: aralıklı, çatlak tahtalar ve yosunlu halat.


func _init() -> void:
	super()
	frame_size = Vector2i(52, 14)
	foot = Vector2(26, 13)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for i in 6:
		var x := -23.0 + i * 8.0
		var drop := noise(i, 1.0) * 1.4
		var ramp: Array[Color] = [TIMBER[0], TIMBER[1], TIMBER[2], ROPE[2]]
		canvas.cloth(PackedVector2Array([Vector2(x, -10 + drop), Vector2(x + 6.6, -10), Vector2(x + 6.2, -6), Vector2(x + 0.4, -5.6 + drop)]), ramp)
		canvas.line(Vector2(x + 3, -10), Vector2(x + 2 + noise(i, 4.0) * 3.0, -6), TIMBER[0], true)
		for y in int(2 + noise(i, 7.0) * 4.0):
			canvas.dot(Vector2(x + 4, -5 + y), LICHEN[2])
	for x in range(-24, 25):
		canvas.dot(Vector2(x, -7 + int(x % 5 == 0)), ROPE[1 + posmod(x, 2)])
