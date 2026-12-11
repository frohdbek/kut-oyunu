extends "res://tools/environment/prop.gd"
## Tepegöz'e karşı çıkıp dönmeyen bir alpın mızrağı: kemiklerin arasına saplı, ucuna kızıl bez bağlı.

const Spear := preload("res://tools/sprites/spear.gd")


func _init() -> void:
	super()
	frame_size = Vector2i(48, 64)
	foot = Vector2(24, 60)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var hand := Vector2(1, -10)
	var direction := Vector2(-0.12, -1).normalized()
	canvas.ellipse(Vector2(0, 0), Vector2(10, 3), STONE)
	# Kemikler: kafatası ve kaburgalar
	canvas.ellipse(Vector2(-7, -2), Vector2(3, 2), Palette.BONE)
	canvas.line(Vector2(3, -1), Vector2(9, -3), Palette.BONE[1])
	canvas.line(Vector2(4, 0), Vector2(10, -1), Palette.BONE[1])
	Spear.draw(canvas, hand, direction)
	var cloth := strand(hand + direction * 30.0, Vector2(0.7, 0.7), 8.0, 5, p.wave, 2.0)
	for i in cloth.size() - 1:
		canvas.line(cloth[i], cloth[i + 1], Palette.CRIMSON[2])


func animations() -> Dictionary:
	return waves(6, 6.0)
