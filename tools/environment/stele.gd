extends "res://tools/environment/prop.gd"
## Hanın zafer yazıtı: kaplumbağa kaideli dikili taş. Yüzünde sağdan sola Göktürk harfleri; tepesinde koçboynuzu.
## Yazının altına sonradan kazılan ad silinmiştir: taze kazınmış yerde boy damgasının yarım izi kalmıştır (MD-05).

const Balbal := preload("res://tools/environment/balbal.gd")
const FRESH := Color("8b8c98") ## Yeni kazınmış taş


func _init() -> void:
	super()
	frame_size = Vector2i(48, 80)
	foot = Vector2(24, 77)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	# Kaplumbağa kaide
	canvas.ellipse(Vector2(0, -4), Vector2(15, 5), STONE)
	canvas.ellipse(Vector2(13, -4), Vector2(4, 3), STONE)
	# Dikili taş
	canvas.cloth(PackedVector2Array([Vector2(-9, -7), Vector2(9, -7), Vector2(8, -58), Vector2(0, -64), Vector2(-8, -58)]), STONE)
	# Koçboynuzu
	for side: float in [-1.0, 1.0]:
		canvas.line(Vector2(0, -60), Vector2(side * 4, -63), STONE[0], true)
		canvas.line(Vector2(side * 4, -63), Vector2(side * 6, -60), STONE[0], true)
		canvas.dot(Vector2(side * 5, -59), STONE[0], true)
	# Yazı: dört satır çentik; altı silinen adın yeri
	for column in 4:
		var x := 5.5 - column * 3.6
		for row in 7:
			var y := -52.0 + row * 4.0
			var kind := int(noise(row * 4 + column, 9.0) * 4.0)
			match kind:
				0:
					canvas.line(Vector2(x, y), Vector2(x, y + 3), STONE[0], true)
				1:
					canvas.line(Vector2(x, y), Vector2(x, y + 3), STONE[0], true)
					canvas.line(Vector2(x, y + 1), Vector2(x + 1.5, y), STONE[0], true)
				2:
					canvas.line(Vector2(x - 1, y), Vector2(x + 1, y + 3), STONE[0], true)
					canvas.line(Vector2(x + 1, y), Vector2(x - 1, y + 3), STONE[0], true)
				_:
					canvas.line(Vector2(x, y), Vector2(x, y + 3), STONE[0], true)
					canvas.line(Vector2(x, y + 2), Vector2(x - 1.5, y + 3), STONE[0], true)
	# Silinen ad: yosunsuz, açık renkli kazıntı; içinde damganın bir yanı silinmemiş
	for y in range(-23, -9):
		for x in range(-7, 8):
			if noise(x * 2.0 + y * 5.0, 12.0) > (0.75 if absi(x) > 5 or y < -21 or y > -12 else 0.12):
				canvas.dot(Vector2(x, y), STONE[3] if noise(x + y * 3.0, 4.0) > 0.3 else FRESH, true)
	for stroke: Array in Balbal.tamga_lines():
		if stroke[0].x >= 0.0 and stroke[1].x >= 0.0:
			canvas.line(Vector2(0, -16) + stroke[0], Vector2(0, -16) + stroke[1], STONE[0], true)
		else:
			canvas.dot(Vector2(0, -16) + stroke[1], STONE[1], true)
	# Liken
	for i in 18:
		canvas.dot(Vector2(-8 + noise(i, 1.0) * 16.0, -7 - noise(i, 7.0) * 4.0 - (24.0 if i % 3 == 0 else 0.0)), LICHEN[1 + i % 2], true)
