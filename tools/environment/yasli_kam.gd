extends "res://tools/environment/prop.gd"
## Ölü kam: kambur, uzun ak sakallı; başında kuş tüyleri ve geyik boynuzu, sırtında şeritli, çıngıraklı kaftan.
## Elleri boştur ama davul çalar gibi durur: davulu artık alp'tedir. Renkleri soluktur, sahnede ruh ışığı verilir.

const ROBE: Array[Color] = [Color("151a26"), Color("2b3447"), Color("47546b"), Color("7484a0")]


func _init() -> void:
	super()
	frame_size = Vector2i(72, 72)
	foot = Vector2(36, 68)


func animations() -> Dictionary:
	return waves(6, 4.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var sway := sin(p.wave * TAU)
	var beat := maxf(sin(p.wave * TAU), 0.0) ## Sağ el boşluğa vurur
	var head := Vector2(5 + sway * 0.6, -45)
	# Etek ve kaftan; dibi yere değmeden dağılır
	canvas.cloth(PackedVector2Array([Vector2(-13 + sway, -2), Vector2(-9, -24), Vector2(-7, -38), Vector2(5, -40), Vector2(9, -26), Vector2(11 + sway, -2)]), ROBE, 4)
	for i in 7: # Şeritler ve uçlarında çıngırak
		var x := -10.0 + i * 3.2
		var tip := Vector2(x + sway * 1.6, -5 - (i % 3) * 3)
		canvas.line(Vector2(x * 0.7, -26), tip, RED[3] if i % 2 == 0 else ROPE[3])
		canvas.dot(tip + Vector2(0, 1), BRASS[3])
	canvas.line(Vector2(-8, -27), Vector2(8, -28), BRASS[2], true)
	# Kambur sırt ve post
	canvas.ellipse(Vector2(-4, -37), Vector2(8, 6), Palette.FUR)
	# Sol kol boşluktaki davulu tutar, sağ kol vurur
	canvas.capsule(Vector2(-2, -35), Vector2(8, -29), 2.6, 2.2, ROBE)
	canvas.capsule(Vector2(8, -29), Vector2(17, -31), 2.2, 1.6, ROBE)
	canvas.ellipse(Vector2(18.5, -31), Vector2(1.8, 1.8), Palette.PALE)
	canvas.capsule(Vector2(5, -36), Vector2(12, -38 - beat * 3.0), 2.4, 2.0, ROBE)
	canvas.ellipse(Vector2(14, -38 - beat * 4.0), Vector2(1.8, 1.8), Palette.PALE)
	# Baş, sakal
	canvas.ellipse(head, Vector2(4.6, 5.0), Palette.PALE)
	canvas.cloth(PackedVector2Array([head + Vector2(-2, 4), head + Vector2(4.5, 3), head + Vector2(4 + sway, 12), head + Vector2(1 + sway, 17), head + Vector2(-2, 10)]), Palette.BONE, 2)
	for eye: float in [1.0, 4.0]: # Sönmüş göz: çukurda soluk ışık
		canvas.line(head + Vector2(eye - 1, 0), head + Vector2(eye, 0), Palette.OUTLINE, true)
		canvas.dot(head + Vector2(eye, 0), Color("8fe0ff"))
	# Başlık: kuşak, tüyler, geyik boynuzları
	canvas.capsule(head + Vector2(-4.5, -5), head + Vector2(4.5, -5), 1.5, 1.5, Palette.LEATHER)
	canvas.dot(head + Vector2(3, -5), BRASS[3])
	for side: float in [-1.0, 1.0]:
		var root := head + Vector2(side * 3, -6)
		canvas.line(root, root + Vector2(side * 5, -7), Palette.BONE[2])
		canvas.line(root + Vector2(side * 5, -7), root + Vector2(side * 4, -13), Palette.BONE[3])
		canvas.line(root + Vector2(side * 3, -4), root + Vector2(side * 8, -6), Palette.BONE[2])
	for i in 3:
		canvas.line(head + Vector2(-1 + i, -6), head + Vector2(-3 + i * 3 + sway * 0.5, -13 - (i % 2) * 2), Palette.FUR[3])
	canvas.outline()
