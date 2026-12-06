extends "res://tools/environment/prop.gd"
## Karanlıkta parlayan mantarlar.

const CAP: Array[Color] = [Color("123642"), Color("24707a"), Color("4fb3a8"), Color("b4f2d4")]
const STEM: Array[Color] = [Color("2a3440"), Color("5c6e70"), Color("94a89c"), Color("cfdcc4")]


func _init() -> void:
	super()
	frame_size = Vector2i(32, 24)
	foot = Vector2(16, 22)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for cap: Array in [[-9, 8, 3.2], [-3, 14, 4.6], [4, 9, 3.6], [10, 6, 2.6]]:
		var top := Vector2(cap[0], -cap[1])
		canvas.capsule(Vector2(cap[0] + 1, 0), top, 1.2, 1.0, STEM)
		canvas.cloth(PackedVector2Array([top + Vector2(-cap[2], 1), top + Vector2(-cap[2] * 0.6, -cap[2] * 0.7), top + Vector2(cap[2] * 0.5, -cap[2] * 0.8), top + Vector2(cap[2], 1)]), CAP)
		canvas.dot(top + Vector2(-1, -1), CAP[3])
