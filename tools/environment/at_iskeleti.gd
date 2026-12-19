extends "res://tools/environment/prop.gd"
## Kurgana sahibiyle gömülmüş at: yan yatmış iskelet, başında gem, sırtında çürümüş eyer.


func _init() -> void:
	super()
	frame_size = Vector2i(96, 40)
	foot = Vector2(48, 38)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var bone: Array[Color] = [Palette.BONE[0], Palette.BONE[1], Palette.BONE[1], Palette.BONE[2]]
	# Bükülüp altına toplanmış bacaklar
	for leg: Array in [[-20, -8, -32, -5, -22, -2], [-17, -7, -27, -3, -14, -1], [12, -7, 22, -3, 10, -1], [15, -8, 28, -5, 18, -2]]:
		canvas.capsule(Vector2(leg[0], leg[1]), Vector2(leg[2], leg[3]), 1.7, 1.3, bone)
		canvas.capsule(Vector2(leg[2], leg[3]), Vector2(leg[4], leg[5]), 1.3, 1.1, bone)
		canvas.dot(Vector2(leg[4], leg[5]), Palette.BONE[0])
	# Leğen, omurga, kaburgalar
	canvas.ellipse(Vector2(-19, -11), Vector2(5.5, 4.5), bone)
	for i in 13:
		canvas.ellipse(Vector2(-18 + i * 2.8, -14.0 - sin(i / 12.0 * PI) * 3.0), Vector2(1.6, 1.5), bone)
	for i in 6:
		var x := -11.0 + i * 4.6
		canvas.capsule(Vector2(x, -15), Vector2(x - 2, -8), 0.9, 0.9, bone)
		canvas.capsule(Vector2(x - 2, -8), Vector2(x + 1, -2), 0.9, 0.7, bone)
	# Boyun ve uzun kafatası
	for i in 6:
		canvas.ellipse(Vector2(18 + i * 2.2, -15.0 - i * 1.4), Vector2(1.9, 1.7), bone)
	canvas.ellipse(Vector2(32, -22), Vector2(5.0, 4.2), Palette.BONE)
	canvas.capsule(Vector2(34, -20), Vector2(43, -13), 3.0, 2.0, Palette.BONE)
	for eye: Vector2 in [Vector2(33, -22), Vector2(34, -22), Vector2(33, -23)]:
		canvas.dot(eye, Palette.OUTLINE)
	canvas.line(Vector2(36, -15), Vector2(42, -11), Palette.OUTLINE)
	# Gem ve kızıl yele bağı
	canvas.line(Vector2(37, -20), Vector2(39, -13), Palette.GOLD[1])
	canvas.dot(Vector2(38, -16), Palette.GOLD[3])
	canvas.line(Vector2(27, -24), Vector2(24, -17), Palette.CRIMSON[1])
	canvas.dot(Vector2(24, -16), Palette.CRIMSON[2])
	# Eyer: çökmüş tahta, kızıl keçe, altın kaş
	canvas.cloth(PackedVector2Array([Vector2(-8, -17), Vector2(8, -17), Vector2(11, -9), Vector2(-6, -8)]), Palette.CRIMSON, 2)
	canvas.capsule(Vector2(-7, -18), Vector2(7, -18), 1.7, 1.7, Palette.LEATHER)
	canvas.capsule(Vector2(7, -18), Vector2(9, -22), 1.3, 1.0, Palette.GOLD)
