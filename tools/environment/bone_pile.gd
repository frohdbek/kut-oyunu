extends "res://tools/environment/prop.gd"
## Tepegöz'ün artığı: kemik yığını, koç kafatası, kırık kaburgalar.


func _init() -> void:
	super()
	frame_size = Vector2i(72, 32)
	foot = Vector2(36, 30)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var bone: Array[Color] = [Palette.BONE[0], Palette.BONE[1], Palette.BONE[1], Palette.BONE[2]]
	# Uzun kemikler, üst üste
	for b: Array in [[-28, -2, -8, -6], [-18, -1, 4, -9], [-6, -3, 22, -1], [6, -8, 26, -4], [-24, -8, -6, -12], [10, -2, 30, -9]]:
		var from := Vector2(b[0], b[1])
		var to := Vector2(b[2], b[3])
		canvas.capsule(from, to, 1.6, 1.6, bone)
		canvas.ellipse(from, Vector2(2.4, 2.0), bone)
		canvas.ellipse(to, Vector2(2.4, 2.0), bone)
	# Kaburgalar
	for i in 5:
		var x := -14.0 + i * 3.5
		for j in 6:
			canvas.dot(Vector2(x + sin(j * 0.5) * 2.0, -4.0 - j * 1.4 + absf(j - 2.5) * 0.6), Palette.BONE[2 if j < 3 else 1])
	# Koç kafatası ve kıvrık boynuzları
	canvas.ellipse(Vector2(14, -10), Vector2(6.5, 5.0), Palette.BONE)
	canvas.ellipse(Vector2(19, -7), Vector2(3.5, 2.6), Palette.BONE)
	canvas.dot(Vector2(13, -11), Palette.OUTLINE)
	canvas.dot(Vector2(16, -11), Palette.OUTLINE)
	for side: float in [-1.0, 1.0]:
		for i in 18:
			var turn := i / 17.0 * TAU * 0.85
			var radius := 5.0 - i * 0.18
			var at := Vector2(14 + side * 5.0, -13) + Vector2(cos(turn) * side, sin(turn)) * radius
			canvas.ellipse(at, Vector2.ONE * (1.6 - i * 0.05), [Palette.BONE[0], Palette.BONE[1], Palette.BONE[1], Palette.BONE[2]])
	# İnsan kafatası
	canvas.ellipse(Vector2(-12, -8), Vector2(4.5, 4.0), Palette.BONE)
	canvas.dot(Vector2(-13, -8), Palette.OUTLINE)
	canvas.dot(Vector2(-10, -8), Palette.OUTLINE)
