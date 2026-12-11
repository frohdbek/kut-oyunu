extends "res://tools/environment/prop.gd"
## Kurganın kapı taşı: dromosu kapatan yassı taş. İçeriden sürgülenir; yüzünde kurt tamgası, yarısı kazınmış.
## Kapı taşı ölüyü içeride tutar [YORUM].


func _init() -> void:
	super()
	frame_size = Vector2i(32, 74)
	foot = Vector2(16, 71)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Taş söve: iki yanda dikili taşlar, üstte lento
	for side: float in [-1.0, 1.0]:
		canvas.cloth(PackedVector2Array([Vector2(side * 9, 0), Vector2(side * 14, 0), Vector2(side * 13.5, -62), Vector2(side * 9, -62)]), STONE)
	canvas.cloth(PackedVector2Array([Vector2(-15, -61), Vector2(15, -61), Vector2(14, -67), Vector2(-14, -67)]), STONE)
	# Kapı taşı: yassı, kaba yontulmuş
	canvas.cloth(PackedVector2Array([Vector2(-9, 0), Vector2(9, 0), Vector2(8.5, -58), Vector2(-8.5, -59)]), STONE, 2)
	for crack: Array in [[-6, -50, -2, -42], [4, -20, 7, -12], [-7, -10, -4, -4]]:
		canvas.line(Vector2(crack[0], crack[1]), Vector2(crack[2], crack[3]), STONE[0], true)
	# Kurt tamgası: yarısı kazınmış
	canvas.line(Vector2(-3, -40), Vector2(0, -34), STONE[0], true)
	canvas.line(Vector2(0, -34), Vector2(3, -40), STONE[0], true)
	canvas.line(Vector2(0, -34), Vector2(0, -26), STONE[0], true)
	for i in 6:
		canvas.dot(Vector2(-3.0 + noise(i, 3.0) * 6.0, -30.0 + noise(i, 5.0) * 8.0), STONE[3], true)
	# Lentodaki likenler ve dipte toprak
	for i in 10:
		canvas.dot(Vector2(-13.0 + noise(i, 7.0) * 26.0, -66.0 + noise(i, 8.0) * 4.0), LICHEN[2 + i % 2], true)
	canvas.ellipse(Vector2(0, -1), Vector2(15, 2.2), TIMBER)
