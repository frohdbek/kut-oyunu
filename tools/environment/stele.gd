extends "res://tools/environment/prop.gd"
## Hanın zafer yazıtı: kaplumbağa kaideli dikili taş. Yüzünde sağdan sola Göktürk harfleri; tepesinde koçboynuzu.
## Yazının altına sonradan kazılan ad silinmiştir: taze kazınmış yerde boy damgasının yarım izi kalmıştır (MD-05).

const Balbal := preload("res://tools/environment/balbal.gd")
## Silinen yerin görünüşü. Değişince: build_sprites.gd -- stele, ardından --import
const FRESH := Color("8b8c98") ## Yeni kazınmış taş
const SCRAPED := Rect2i(-7, -23, 15, 14) ## Kazınan yer, ayağa göre
const SCRAPE_COVER := 0.88 ## Ortasında kazıntının kapladığı pay
const TAMGA_AT := Vector2(0, -16) ## Damga izinin yeri
const TAMGA_LEFT := 0.0 ## Damganın bu x değerinin sağında kalan çizgileri silinmemiştir; -9 bütün damgayı gösterir
const TEXT_ROWS := 7 ## Kazınan yerin üstündeki yazı satırı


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
		for row in TEXT_ROWS:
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
	for y in range(SCRAPED.position.y, SCRAPED.end.y):
		for x in range(SCRAPED.position.x, SCRAPED.end.x):
			if noise(x * 2.0 + y * 5.0, 12.0) > (0.75 if not SCRAPED.grow_individual(-2, -2, -2, -2).has_point(Vector2i(x, y)) else 1.0 - SCRAPE_COVER):
				canvas.dot(Vector2(x, y), STONE[3] if noise(x + y * 3.0, 4.0) > 0.3 else FRESH, true)
	for stroke: Array in Balbal.tamga_lines():
		if stroke[0].x >= TAMGA_LEFT and stroke[1].x >= TAMGA_LEFT:
			canvas.line(TAMGA_AT + stroke[0], TAMGA_AT + stroke[1], STONE[0], true)
		else:
			canvas.dot(TAMGA_AT + stroke[1], STONE[1], true)
	# Liken
	for i in 18:
		canvas.dot(Vector2(-8 + noise(i, 1.0) * 16.0, -7 - noise(i, 7.0) * 4.0 - (24.0 if i % 3 == 0 else 0.0)), LICHEN[1 + i % 2], true)
