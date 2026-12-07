extends "res://tools/environment/prop.gd"
## Toprağa saplı alp baltası; sapına kızıl bir bez bağlanmış. Alınabilir olduğu için renkleri canlıdır.

const Axe := preload("res://tools/sprites/axe.gd")


func _init() -> void:
	super()
	frame_size = Vector2i(48, 40)
	foot = Vector2(24, 36)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var hand := Vector2(9, -18)
	var direction := Vector2(-11, 17).normalized()
	canvas.ellipse(Vector2(-3, 0), Vector2(10, 3), TIMBER)
	Axe.draw(canvas, hand, direction)
	for tail: Array in [[0.0, 9.0], [0.35, 7.0]]:
		var cloth := strand(hand - direction * 2.0, Vector2(0.45, 0.9), tail[1], 5, p.wave + tail[0], 2.0)
		for i in cloth.size() - 1:
			canvas.line(cloth[i], cloth[i + 1], Palette.CRIMSON[3 if tail[0] == 0.0 else 2])


func animations() -> Dictionary:
	return waves(6, 6.0)
