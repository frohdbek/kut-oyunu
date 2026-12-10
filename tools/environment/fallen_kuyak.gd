extends "res://tools/environment/prop.gd"
## Mağarada ölmüş bir savaşçının kalıntısı: kemiklerin üstünde demir kuyak. Alınabilir olduğu için renkleri canlıdır.


func _init() -> void:
	super()
	frame_size = Vector2i(56, 32)
	foot = Vector2(28, 28)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Altta dağılmış kemikler
	canvas.capsule(Vector2(-18, -1), Vector2(-6, -2), 1.3, 1.1, Palette.BONE)
	canvas.capsule(Vector2(8, -1), Vector2(19, -1.5), 1.3, 1.1, Palette.BONE)
	canvas.capsule(Vector2(12, -3), Vector2(17, -6), 1.1, 1.0, Palette.BONE)
	# Sırtüstü yatan kuyak: gövde ve kısa pullu etek
	var coat := PackedVector2Array([
		Vector2(-12, -3), Vector2(-10, -11), Vector2(4, -12), Vector2(9, -8), Vector2(10, -1), Vector2(-12, -1),
	])
	canvas.cloth(coat, Palette.IRON, 1)
	var row := 0
	var y := -10.0
	while y < -1.0:
		canvas.line(Vector2(-12, y), Vector2(10, y), Palette.IRON[0], true)
		var x := -11.0 + (0.0 if row % 2 == 0 else 1.5)
		while x < 10.0:
			canvas.dot(Vector2(x, y - 1.0), Palette.IRON[3], true)
			x += 3.0
		y += 2.0
		row += 1
	canvas.capsule(Vector2(-9, -9), Vector2(-14, -6), 3.0, 2.6, Palette.IRON)
	canvas.line(Vector2(-11, -5), Vector2(9, -5), Palette.LEATHER[2], true)
	canvas.dot(Vector2(-1, -5), Palette.GOLD[3], true)
	# Kızıl kaftandan kalan bir parça ve kafatası
	canvas.cloth(PackedVector2Array([Vector2(10, -4), Vector2(16, -3), Vector2(14, 0), Vector2(9, 0)]), Palette.CRIMSON)
	canvas.ellipse(Vector2(-17, -4), Vector2(3.6, 3.2), Palette.BONE)
	canvas.dot(Vector2(-16, -4), Palette.OUTLINE)
	canvas.dot(Vector2(-18, -2), Palette.OUTLINE)
