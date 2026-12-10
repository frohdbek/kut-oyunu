extends "res://tools/environment/prop.gd"
## Çobanın mezarına saplı çomak; sapına ak yün bağlanmış.

const Club := preload("res://tools/sprites/club.gd")


func _init() -> void:
	super()
	frame_size = Vector2i(48, 40)
	foot = Vector2(24, 36)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var hand := Vector2(-2, -6)
	var direction := Vector2(0.15, -1).normalized()
	canvas.ellipse(Vector2(0, 0), Vector2(9, 3), STONE)
	Club.draw(canvas, hand, direction)
	var wool := strand(hand + direction * 9.0, Vector2(0.6, 0.8), 7.0, 5, p.wave, 2.0)
	for i in wool.size() - 1:
		canvas.line(wool[i], wool[i + 1], Palette.BONE[2])


func animations() -> Dictionary:
	return waves(6, 6.0)
