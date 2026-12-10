extends "res://tools/environment/prop.gd"
## Tarkan Usta: örsün başında çömelmiş yaşlı demirci. Deri önlük, ak sakal, elinde çekiç; yanında körük ve ocak.
## Çekiç iner kalkar, ocağın közü yanar.


func _init() -> void:
	super()
	frame_size = Vector2i(80, 56)
	foot = Vector2(40, 52)


func animations() -> Dictionary:
	return waves(6, 6.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var swing := sin(p.wave * TAU)
	# Taş ocak ve köz
	canvas.cloth(PackedVector2Array([Vector2(18, 0), Vector2(19, -10), Vector2(33, -10), Vector2(34, 0)]), STONE, 1)
	for i in 4:
		canvas.dot(Vector2(22 + i * 3, -11 - (i % 2)), EMBER[1 + (i + int(p.wave * 6.0)) % 3])
	# Körük
	canvas.cloth(PackedVector2Array([Vector2(26, -12), Vector2(30, -20), Vector2(36, -18), Vector2(34, -11)]), Palette.LEATHER, 1)
	# Örs
	canvas.cloth(PackedVector2Array([Vector2(-2, 0), Vector2(0, -6), Vector2(12, -6), Vector2(14, 0)]), TIMBER, 0)
	canvas.cloth(PackedVector2Array([Vector2(-3, -6), Vector2(-1, -10), Vector2(14, -10), Vector2(16, -7)]), METAL, 1)
	canvas.dot(Vector2(6, -11), EMBER[2])
	canvas.line(Vector2(3, -11), Vector2(9, -11), EMBER[3], true)
	# Çömelmiş demirci: önlük, kollar, çekiç
	canvas.cloth(PackedVector2Array([Vector2(-22, 0), Vector2(-20, -22), Vector2(-9, -23), Vector2(-5, 0)]), Palette.LEATHER, 2)
	canvas.cloth(PackedVector2Array([Vector2(-17, -1), Vector2(-16, -18), Vector2(-9, -18), Vector2(-8, -1)]), Palette.HIDE, 1)
	var hand := Vector2(-2, -16 - swing * 6.0)
	canvas.capsule(Vector2(-11, -19), hand, 2.0, 1.6, Palette.SKIN)
	canvas.capsule(hand, hand + Vector2(4, -3 + swing * 2.0), 1.0, 1.0, TIMBER)
	canvas.capsule(hand + Vector2(3, -5 + swing * 2.0), hand + Vector2(6, -1 + swing * 2.0), 2.2, 2.2, METAL)
	canvas.capsule(Vector2(-12, -14), Vector2(-1, -9), 1.8, 1.5, Palette.SKIN)
	# Baş: ak sakal, keçe börk
	canvas.ellipse(Vector2(-14, -27), Vector2(4, 4.5), Palette.SKIN)
	canvas.ellipse(Vector2(-12, -23), Vector2(3.6, 3.2), Palette.BONE)
	canvas.dot(Vector2(-11, -28), Palette.OUTLINE)
	canvas.cloth(PackedVector2Array([Vector2(-19, -29), Vector2(-16, -35), Vector2(-11, -35), Vector2(-9, -29)]), FELT, 1)
	canvas.outline()
