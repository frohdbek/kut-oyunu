extends "res://tools/environment/prop.gd"
## Çukur dibindeki sivri kazıklar; aralarında kemik.


func _init() -> void:
	super()
	frame_size = Vector2i(36, 22)
	foot = Vector2(18, 20)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for stake: Array in [[-13, 12, -2], [-8, 17, 1], [-2, 13, -1], [3, 18, 1], [9, 14, 2], [14, 11, 1]]:
		var x: float = stake[0]
		var tip := Vector2(x + stake[2], -stake[1])
		canvas.cloth(PackedVector2Array([Vector2(x - 2.4, 1), tip, Vector2(x + 2.4, 1)]), [TIMBER[0], TIMBER[1], TIMBER[3], ROPE[3]])
		canvas.line(tip, tip + Vector2(0, 3), RED[2] if int(x) % 2 else ROPE[3], true)
	canvas.ellipse(Vector2(-4, -2), Vector2(3.0, 2.4), Palette.BONE)
	canvas.dot(Vector2(-3, -2), Palette.OUTLINE)
