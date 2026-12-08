extends "res://tools/environment/prop.gd"
## Su kıyısındaki sazlar: ince yapraklar, aralarında kahverengi başaklar, dibinde ıslak taşlar.

const REED: Array[Color] = [Color("0b1416"), Color("16282a"), Color("27433a"), Color("49654a")]
const HEAD: Array[Color] = [Color("1a1012"), Color("38231d"), Color("5a3a28"), Color("7d5638")]


func _init() -> void:
	super()
	frame_size = Vector2i(56, 56)
	foot = Vector2(28, 52)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for i in 15:
		_leaf(canvas, -15.0 + i * 2.2 + noise(i, 1.0) * 3.0, 14.0 + noise(i, 2.0) * 22.0, (noise(i, 3.0) - 0.4) * 13.0, i)
	for stalk: Array in [[-7.0, 38.0, 3.0], [1.0, 43.0, 5.0], [7.0, 32.0, 6.0]]:
		var top := Vector2(stalk[0] + stalk[2], -stalk[1])
		canvas.line(Vector2(stalk[0], 0), top, REED[2])
		canvas.line(top, top + Vector2(0.6, -4), REED[2])
		canvas.capsule(top + Vector2(-0.4, 8), top, 1.5, 1.4, HEAD)
	for stone: Array in [[-13.0, 5.0, 2.8], [-4.0, 3.4, 2.0], [6.0, 4.4, 2.6], [15.0, 3.0, 1.8]]:
		canvas.ellipse(Vector2(stone[0], -0.6), Vector2(stone[1], stone[2]), STONE)


func _leaf(canvas: Canvas, x: float, height: float, bend: float, index: int) -> void:
	for y in int(height):
		var t := y / height
		var at := Vector2(x + bend * t * t, -y)
		canvas.dot(at, REED[3 if t > 0.75 and index % 2 == 0 else 2 if index % 3 else 1])
		if t < 0.55:
			canvas.dot(at + Vector2(1, 0), REED[1])
