extends "res://tools/environment/burnt_yurt.gd"
## Yeniden kurulan çadır (son sahneleri): ak keçe, koçboynuzlu kuşak ve kapı.

const WHITE_FELT: Array[Color] = [Color("5c5560"), Color("948b88"), Color("c9bfae"), Color("ece2cb")]


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var shape := PackedVector2Array([Vector2(-WALL, 0), Vector2(-WALL - 1, EAVE), Vector2(-WALL * 0.72, -41), Vector2(-WALL * 0.4, -52), CROWN + Vector2(-9, 0),
			CROWN + Vector2(9, 0), Vector2(WALL * 0.4, -52), Vector2(WALL * 0.72, -41), Vector2(WALL + 1, EAVE), Vector2(WALL, 0)])
	canvas.cloth(shape, WHITE_FELT)
	for i in 9: # Kat izleri
		var x := -WALL + 6.0 + i * 10.0
		canvas.line(Vector2(x, EAVE), Vector2(x * 0.3, -54), WHITE_FELT[1], true)
	for x in range(int(-WALL) + 3, int(WALL), 7):
		canvas.line(Vector2(x, -1), Vector2(x, EAVE + 8), WHITE_FELT[1], true)
	canvas.line(Vector2(-WALL, -10), Vector2(WALL, -10), ROPE[1], true)
	for y in 8: # Kuşak
		for x in range(int(-WALL) - 1, int(WALL) + 2):
			canvas.dot(Vector2(x, EAVE + y - 1), RED[1] if y == 0 or y == 7 else RED[2], true)
	for i in 9:
		for y in HORNS.size():
			for x in str(HORNS[y]).length():
				if str(HORNS[y])[x] == "#":
					canvas.dot(Vector2(-WALL + 1 + i * 10.4 + x, EAVE + 1 + y), ROPE[2], true)
	# Kapı: ağaç çerçeve, kızıl keçe
	canvas.merged([[Vector2(-9, 0), Vector2(-9, -23), 1.4, 1.4], [Vector2(9, 0), Vector2(9, -23), 1.4, 1.4], [Vector2(-10, -24), Vector2(10, -24), 1.5, 1.5]], TIMBER, TIMBER[0])
	canvas.cloth(PackedVector2Array([Vector2(-7, 0), Vector2(-7, -22), Vector2(7, -22), Vector2(7, 0)]), RED)
	_ring(canvas)


func draw_light(_canvas: Canvas, _p: Dictionary) -> void:
	pass


func _init() -> void:
	super()
	frame_size = Vector2i(112, 76)
	foot = Vector2(56, 73)
