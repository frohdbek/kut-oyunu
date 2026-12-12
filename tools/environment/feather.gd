extends "res://tools/environment/prop.gd"
## Kuşların fırlattığı tüy: ucu demir gibi sivri, sağa uçar.

const VANE: Array[Color] = [Color("2a2440"), Color("4c4569"), Color("7a7198"), Color("a9a1c4")]


func _init() -> void:
	super()
	frame_size = Vector2i(32, 12)
	foot = Vector2(17, 11)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var mid := Vector2(0, -5)
	canvas.cloth(PackedVector2Array([mid + Vector2(-13, -1), mid + Vector2(-4, -3), mid + Vector2(6, -2), mid + Vector2(11, 0), mid + Vector2(5, 2), mid + Vector2(-5, 3), mid + Vector2(-13, 2)]), VANE, 0)
	for x: float in [-9.0, -4.0]:
		canvas.line(mid + Vector2(x, -3), mid + Vector2(x + 2, -1), Palette.OUTLINE, true)
		canvas.line(mid + Vector2(x - 1, 3), mid + Vector2(x + 1, 1), Palette.OUTLINE, true)
	canvas.line(mid + Vector2(-13, 0), mid + Vector2(9, 0), Palette.BONE[3])
	canvas.line(mid + Vector2(9, 0), mid + Vector2(13, 0), Palette.STEEL[3])
	canvas.outline()
