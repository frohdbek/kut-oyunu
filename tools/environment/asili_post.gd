extends "res://tools/environment/prop.gd"
## Tepegöz'ün kileri: tavandan kancayla sarkan koyun postu, kaburga ve bir çobanın çarığı.
## Dede Korkut: her gün iki adam ve beş yüz koyun yer (Ergin s. 104–105).

const FLEECE: Array[Color] = [Color("2a2018"), Color("5d4c38"), Color("94805e"), Color("c4b088")]


func _init() -> void:
	super()
	frame_size = Vector2i(80, 72)
	foot = Vector2(40, 2)


func animations() -> Dictionary:
	return waves(6, 4.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var sway := sin(p.wave * TAU)
	_chain(canvas, -22, 18, sway)
	_hide(canvas, Vector2(-22 + sway, 18), sway)
	_chain(canvas, 8, 12, -sway)
	_ribs(canvas, Vector2(8 - sway, 12))
	_chain(canvas, 28, 26, sway)
	_boot(canvas, Vector2(28 + sway, 26))


func _chain(canvas: Canvas, x: float, length: int, sway: float) -> void:
	for y in length:
		if y % 4 < 3:
			canvas.dot(Vector2(x + sway * y / length + (y / 4) % 2, y), METAL[2 if y % 4 == 0 else 1])
	canvas.line(Vector2(x + sway - 2, length), Vector2(x + sway + 2, length + 2), METAL[3], true)


func _hide(canvas: Canvas, at: Vector2, sway: float) -> void:
	canvas.merged([
		[at + Vector2(0, 4), at + Vector2(sway, 20), 6.0, 9.0], [at + Vector2(sway, 20), at + Vector2(sway * 2.0, 32), 9.0, 6.0],
		[at + Vector2(-6, 10), at + Vector2(-11, 20), 3.0, 2.0], [at + Vector2(6, 10), at + Vector2(11, 22), 3.0, 2.0],
		[at + Vector2(-5, 30), at + Vector2(-8 + sway, 42), 3.0, 1.6], [at + Vector2(5, 30), at + Vector2(8 + sway, 43), 3.0, 1.6],
	], FLEECE, FLEECE[0])
	for i in 16:
		canvas.dot(at + Vector2(-7 + noise(i, 1) * 14.0, 6 + noise(i, 2) * 26.0), FLEECE[3 if i % 2 else 1], true)
	canvas.line(at + Vector2(-2, 12), at + Vector2(1, 24), RED[2], true)
	canvas.line(at + Vector2(2, 15), at + Vector2(4, 22), RED[1], true)


func _ribs(canvas: Canvas, at: Vector2) -> void:
	canvas.capsule(at + Vector2(0, 2), at + Vector2(1, 32), 1.8, 1.4, Palette.BONE)
	for i in 6:
		var y := 6.0 + i * 4.0
		var reach := 9.0 - absf(i - 2.0) * 1.1
		for side: float in [-1.0, 1.0]:
			for j in 10:
				var t := j / 9.0
				canvas.dot(at + Vector2(side * sin(t * 2.2) * reach, y + t * t * 6.0), Palette.BONE[2 if side < 0.0 else 1])
				if i < 3:
					canvas.dot(at + Vector2(side * sin(t * 2.2) * (reach - 1.0), y + t * t * 6.0), RED[2])
	canvas.line(at + Vector2(-3, 34), at + Vector2(3, 33), RED[2])


func _boot(canvas: Canvas, at: Vector2) -> void:
	canvas.merged([[at + Vector2(0, 2), at + Vector2(0, 11), 3.0, 2.6], [at + Vector2(0, 11), at + Vector2(6, 13), 2.8, 2.0]], Palette.LEATHER, Palette.LEATHER[0])
	canvas.line(at + Vector2(-3, 4), at + Vector2(3, 4), Palette.BONE[1], true)
