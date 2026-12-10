extends "res://tools/environment/prop.gd"
## Bezirgan: kervandan kalmış tüccar. Keçe yaygının üstünde bağdaş kurmuş, yanında yük denkleri ve
## heybesi; başında sarık gibi sarılmış börk. Konuştuğu için karakter renkleri canlıdır.


func _init() -> void:
	super()
	frame_size = Vector2i(72, 56)
	foot = Vector2(36, 52)


func animations() -> Dictionary:
	return waves(4, 3.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var breath := sin(p.wave * TAU) * 0.5
	# Yük denkleri ve ip
	canvas.cloth(PackedVector2Array([Vector2(12, -1), Vector2(13, -15), Vector2(27, -16), Vector2(28, -1)]), FELT, 2)
	canvas.cloth(PackedVector2Array([Vector2(16, -15), Vector2(18, -25), Vector2(28, -25), Vector2(27, -15)]), RED, 1)
	canvas.line(Vector2(12, -9), Vector2(28, -9), ROPE[2], true)
	canvas.line(Vector2(20, -25), Vector2(20, -1), ROPE[1], true)
	# Keçe yaygı
	canvas.cloth(PackedVector2Array([Vector2(-22, 0), Vector2(-20, -3), Vector2(14, -3), Vector2(16, 0)]), Palette.CRIMSON)
	for i in 6:
		canvas.dot(Vector2(-17 + i * 6, -1), Palette.GOLD[2], true)
	# Bağdaş kurmuş beden: kaftan, kuşak
	canvas.cloth(PackedVector2Array([Vector2(-14, -2), Vector2(-9, -20 + breath), Vector2(3, -20 + breath), Vector2(8, -2)]), Palette.LEATHER, 2)
	canvas.capsule(Vector2(-14, -4), Vector2(9, -4), 3.0, 3.0, Palette.LEATHER)
	canvas.line(Vector2(-8, -11 + breath), Vector2(3, -11 + breath), Palette.GOLD[2], true)
	# Kollar: biri dizinde, biri terazi tutar
	canvas.capsule(Vector2(-8, -17 + breath), Vector2(-11, -8), 1.8, 1.5, Palette.LEATHER)
	canvas.capsule(Vector2(2, -17 + breath), Vector2(9, -12), 1.8, 1.5, Palette.LEATHER)
	canvas.line(Vector2(9, -12), Vector2(9, -18), BRASS[2])
	canvas.line(Vector2(6, -18), Vector2(12, -18), BRASS[3])
	canvas.line(Vector2(6, -18), Vector2(6, -15), BRASS[1])
	canvas.line(Vector2(12, -18), Vector2(12, -15 + breath), BRASS[1])
	# Baş: yüz, sakal, börk
	canvas.ellipse(Vector2(-3, -24 + breath), Vector2(4, 4.5), Palette.SKIN)
	canvas.ellipse(Vector2(-3, -20 + breath), Vector2(3, 2.5), Palette.FUR)
	canvas.dot(Vector2(-1, -25 + breath), Palette.OUTLINE)
	canvas.cloth(PackedVector2Array([Vector2(-8, -27 + breath), Vector2(-5, -33 + breath), Vector2(1, -33 + breath), Vector2(2, -27 + breath)]), FELT, 1)
	canvas.line(Vector2(-8, -27 + breath), Vector2(2, -27 + breath), Palette.CRIMSON[2], true)
	canvas.outline()
