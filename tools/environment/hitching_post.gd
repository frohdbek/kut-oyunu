extends "res://tools/environment/prop.gd"
## Bağlama kazığı: toprağa çakılı kazık, tepesinde at kılı ve kızıl bez düğümü. Boz At yanında bekler.


func _init() -> void:
	super()
	frame_size = Vector2i(24, 48)
	foot = Vector2(12, 46)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	canvas.capsule(Vector2(0, 0), Vector2(0.5, -30), 2.2, 1.8, TIMBER)
	canvas.line(Vector2(-1, -4), Vector2(-1, -26), TIMBER[3], true)
	# Çatal uç ve bağlı dizgin halkası
	canvas.capsule(Vector2(0.5, -30), Vector2(-3, -36), 1.2, 0.9, TIMBER)
	canvas.capsule(Vector2(0.5, -30), Vector2(3.5, -35), 1.2, 0.9, TIMBER)
	rope_tie(canvas, Vector2(0.4, -24), 2.6, 2)
	# Kazığa bağlanmış kızıl bez ve at kılı
	canvas.cloth(PackedVector2Array([Vector2(2, -27), Vector2(5, -26), Vector2(8, -19), Vector2(5, -18)]), RED)
	for i in 3:
		canvas.line(Vector2(-1.5, -26), Vector2(-4.0 - i, -17.0 + i), CHAR[2 + i % 2])
	# Dibe yığılmış toprak
	canvas.ellipse(Vector2(0, -0.5), Vector2(5, 1.6), STONE)
