extends "res://tools/environment/prop.gd"
## Boşluğu örten örgülü kökler. Üst kenarı düz, altından ince kökler sarkar. Uçları toprağa girer.

const HALF := 96


func _init() -> void:
	super()
	frame_size = Vector2i(HALF * 2, 48)
	foot = Vector2(HALF, 10)
	rest = {wave = 0.0, airborne = true}


func draw(canvas: Canvas, _p: Dictionary) -> void:
	for i in 26:
		var x := -84.0 + i * 6.8 + noise(i, 1.0) * 4.0
		var length := 8.0 + noise(i, 2.0) * 18.0
		for y in int(length):
			canvas.dot(Vector2(x + sin(y * 0.35 + i) * 1.6, 8 + y), TIMBER[0 if y > length * 0.6 else 1])
	for strand: Array in [[7.5, 2.4, 0.3, 3.2], [5.0, 2.2, 2.4, 3.4], [2.4, 1.0, 4.4, 2.8]]:
		var last := Vector2(-HALF + 4, _height(-HALF + 4, strand))
		for x in range(-HALF + 12, HALF - 3, 8):
			var at := Vector2(x, _height(x, strand))
			canvas.capsule(last, at, strand[3], strand[3], TIMBER)
			last = at
	for i in 60:
		canvas.dot(Vector2(-90 + i * 3 + int(noise(i, 4.0) * 3.0), -1 + int(noise(i, 7.0) * 3.0)), LICHEN[1 + i % 3], true)


func _height(x: float, strand: Array) -> float:
	return strand[0] + strand[1] * sin(x * 0.09 + strand[2])
