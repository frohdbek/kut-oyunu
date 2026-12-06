extends "res://tools/environment/prop.gd"
## Kara çam: tepesi ekranın dışında kalan kalın, dalları kırık gövde.

const BARK: Array[Color] = [Color("0a0a10"), Color("171820"), Color("24262c"), Color("383a3c")]
const NEEDLE: Array[Color] = [Color("070d10"), Color("0f1c1c"), Color("182c28"), Color("294239")]


func _init() -> void:
	super()
	frame_size = Vector2i(112, 208)
	foot = Vector2(56, 205)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	canvas.merged([
		[Vector2(0, -6), Vector2(2, -110), 11.0, 8.0], [Vector2(2, -110), Vector2(0, -202), 8.0, 5.5],
		[Vector2(-5, -7), Vector2(-18, 0), 6.0, 2.0], [Vector2(5, -7), Vector2(19, 0), 6.0, 2.0], [Vector2(0, -5), Vector2(6, 1), 6.0, 3.0],
		[Vector2(-5, -64), Vector2(-19, -72), 2.6, 1.0], [Vector2(6, -92), Vector2(22, -101), 2.8, 1.0],
	], BARK, BARK[0])
	for i in 60:
		var y := -6.0 - noise(i, 1.0) * 190.0
		var x := (noise(i, 2.0) - 0.5) * 16.0 * (1.0 + y / 420.0)
		canvas.line(Vector2(x, y), Vector2(x + 0.6, y - 5 - noise(i, 3.0) * 8.0), BARK[0 if i % 3 else 3], true)
	for bough: Array in [[-1, -124, 34], [1, -138, 38], [-1, -154, 40], [1, -168, 40], [-1, -184, 38], [1, -194, 34]]:
		_bough(canvas, bough[0], bough[1], bough[2])
	for i in 24:
		canvas.dot(Vector2(-9 + noise(i, 8.0) * 6.0, -4 - noise(i, 9.0) * 46.0), LICHEN[1 + i % 2], true)


func _bough(canvas: Canvas, side: int, y: int, length: int) -> void:
	var root := Vector2(side * 4, y)
	canvas.capsule(root, root + Vector2(side * length, 12), 2.0, 0.8, BARK)
	for i in length:
		var at := root + Vector2(side * i, 12.0 * i / length)
		var fall := int(4 + noise(i, y) * 9.0)
		for j in fall:
			canvas.dot(at + Vector2(side * j * 0.3, j - 2), NEEDLE[3 if j == 0 and i % 3 == 0 else 2 if j < 3 else 1])
