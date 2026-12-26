extends "res://tools/environment/ak_yurt.gd"
## Alp'in boyuna göre gerçek boyda ak çadır (gün batımı): kapısından eğilerek girilir, tepesinden duman çıkar.

const HALF := 86.0
const RIM := -50.0
const TOP := -112.0
const DOOR := Vector2(12, 43) ## Yarı genişlik, yükseklik
const CLOTH: Array[Color] = [Color("5c5560"), Color("948b88"), Color("c9bfae"), Color("ece2cb")]


func _init() -> void:
	super()
	frame_size = Vector2i(204, 140)
	foot = Vector2(102, 136)


func draw(canvas: Canvas, _p: Dictionary) -> void:
	var roof: Array[Vector2] = [Vector2(-HALF - 3, RIM), Vector2(-HALF * 0.8, -68), Vector2(-HALF * 0.52, -87), Vector2(-HALF * 0.24, -103), Vector2(-15, TOP)]
	var shape := PackedVector2Array([Vector2(-HALF, 0)])
	shape.append_array(roof)
	for i in roof.size():
		shape.append(roof[-1 - i] * Vector2(-1, 1))
	shape.append(Vector2(HALF, 0))
	canvas.cloth(shape, CLOTH)
	for i in 12: # Çatı çubuklarının keçeye vuran izleri
		var x := -HALF + 7.0 + i * 14.4
		canvas.line(Vector2(x, RIM), Vector2(x * 0.62, -80), CLOTH[1], true)
		canvas.line(Vector2(x * 0.62, -80), Vector2(x * 0.18, TOP + 3), CLOTH[1], true)
	for i in 46: # Keçenin kırışığı ve isi
		var at := Vector2(lerpf(-HALF + 3, HALF - 3, noise(i, 3.0)), lerpf(-3, RIM + 16, noise(i, 8.0)))
		canvas.line(at, at + Vector2(noise(i, 5.0) * 3.0 - 1.5, 4 + noise(i, 9.0) * 6.0), CLOTH[1 if i % 3 else 3], true)
	for x in range(int(-HALF), int(HALF) + 1): # Etek: yerden kapan is
		for y in range(-4 - posmod(x * 7, 3), 1):
			canvas.dot(Vector2(x, y), CLOTH[0 if y > -2 else 1], true)
	for y: float in [-16.0, -30.0]:
		canvas.line(Vector2(-HALF, y), Vector2(HALF, y), ROPE[1], true)
		canvas.line(Vector2(-HALF, y + 1), Vector2(HALF, y + 1), CLOTH[0], true)
	for side: float in [-1.0, 1.0]: # Çatıyı bağlayan çapraz ipler
		canvas.line(Vector2(side * 14, TOP + 5), Vector2(side * 58, RIM + 12), ROPE[1], true)
		canvas.line(Vector2(side * 14, TOP + 5), Vector2(side * 30, RIM + 12), ROPE[1], true)
	_belt(canvas, RIM - 1.0, HALF + 2.0)
	_door(canvas)
	# Tepe çemberi ve yana çekili örtüsü
	canvas.merged([[Vector2(-15, TOP), Vector2(15, TOP), 2.4, 2.4]], TIMBER, TIMBER[0])
	canvas.cloth(PackedVector2Array([Vector2(1, TOP - 4), Vector2(17, TOP - 2), Vector2(24, TOP + 9), Vector2(10, TOP + 7)]), CLOTH)
	canvas.outline()


func _belt(canvas: Canvas, top: float, wide: float) -> void:
	for y in 11:
		for x in range(int(-wide), int(wide) + 1):
			canvas.dot(Vector2(x, top + y), RED[1] if y in [0, 10] else ROPE[2] if y in [1, 9] else RED[2], true)
	for i in int(wide * 2.0 / 11.0) + 1:
		for y in HORNS.size():
			for x in str(HORNS[y]).length():
				if str(HORNS[y])[x] == "#":
					canvas.dot(Vector2(-wide + 2 + i * 11.0 + x, top + 3 + y), ROPE[3], true)


func _door(canvas: Canvas) -> void:
	canvas.merged([[Vector2(-DOOR.x, 0), Vector2(-DOOR.x, -DOOR.y), 2.0, 2.0], [Vector2(DOOR.x, 0), Vector2(DOOR.x, -DOOR.y), 2.0, 2.0],
			[Vector2(-DOOR.x - 3, -DOOR.y - 1), Vector2(DOOR.x + 3, -DOOR.y - 1), 2.2, 2.2]], TIMBER, TIMBER[0])
	canvas.cloth(PackedVector2Array([Vector2(-DOOR.x + 2, 0), Vector2(-DOOR.x + 2, -DOOR.y + 2), Vector2(DOOR.x - 2, -DOOR.y + 2), Vector2(DOOR.x - 2, 0)]), RED)
	for y: float in [-34.0, -22.0, -10.0]:
		for i in 2:
			for row in HORNS.size():
				for x in str(HORNS[row]).length():
					if str(HORNS[row])[x] == "#":
						canvas.dot(Vector2(-9 + i * 10.0 + x, y + row), ROPE[2 if i == 0 else 3], true)
	canvas.line(Vector2(-DOOR.x + 3, -1), Vector2(DOOR.x - 3, -1), ROPE[1], true)
