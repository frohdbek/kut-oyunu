extends "res://tools/environment/prop.gd"
## Domuzun eşelediği ekili tarla (OT-210); `kind` seçer. serit: sabanla sürülmüş toprak, geriye giden evlekler; üstü yolun ardında
## durur, önü zeminin kıyısını örter. sira: arkadaki ekin duvarı. ekin: ayakta duran tutam. ezik: yatırılmış ekin.
## cukur: burunla açılmış oyuk ve ardına yığılmış toprak. kesek: yığından kopan iri topak.

const SOIL: Array[Color] = [Color("150d12"), Color("2c1b1c"), Color("4a2e26"), Color("6d4733"), Color("8f6345")]
const CROP: Array[Color] = [Color("2d2118"), Color("5c4422"), Color("957033"), Color("c99d4c"), Color("efcd80")]

const SIZES := { ## kare, ayak
	serit = [Vector2i(160, 32), Vector2(0, 30)], sira = [Vector2i(160, 34), Vector2(0, 32)], ekin = [Vector2i(34, 40), Vector2(17, 38)],
	ezik = [Vector2i(56, 14), Vector2(28, 11)], cukur = [Vector2i(84, 40), Vector2(42, 30)], kesek = [Vector2i(20, 14), Vector2(10, 12)],
}

const LIFT := 6.0 ## Karenin zemininin altı kırpılır; kıyısı aşağı taşan parça bu kadar yukarı çizilir, sahnede aşağı konur

var turn := 1.0 ## Çeşit
var kind := "serit":
	set(value):
		turn = float(value.right(1)) if value.right(1).is_valid_int() else 1.0
		kind = value.rstrip("0123456789")
		frame_size = SIZES[kind][0]
		foot = SIZES[kind][1]


func draw(canvas: Canvas, _p: Dictionary) -> void:
	match kind:
		"serit": _strip(canvas)
		"sira": _row(canvas)
		"ekin": _clump(canvas)
		"ezik": _flat(canvas)
		"cukur": _pit(canvas)
		"kesek": _clod(canvas, Vector2(0, -4), 6.0)


# Yinelenen şeritte iki uç birbirine uysun diye gürültü 160 pikselde bir başa döner.
func _loop(x: float, salt: float, step: float) -> float:
	var count := 160.0 / step
	var at := fposmod(x, 160.0) / step
	return lerpf(noise(fposmod(floorf(at), count), salt), noise(fposmod(floorf(at) + 1.0, count), salt), smoothstep(0.0, 1.0, at - floorf(at)))


func _strip(canvas: Canvas) -> void:
	for x in 160:
		var back := -17.0 - roundf(_loop(x, 3.0 + turn, 20.0) * 2.0)
		for y in range(int(back), 5):
			# Evlek: uzakta sık, yakında geniş; sırtı ışık alır, dibi karanlık
			var near := (y + 19.0) / 22.0
			var row := pow(maxf(near, 0.0), 0.62) * 4.6 + (_loop(x, 9.0 + turn, 16.0) - 0.5) * 0.35
			var ridge := fposmod(row, 1.0)
			var light := 2.7 if ridge < 0.28 else 2.0 if ridge < 0.52 else 1.1 if ridge < 0.8 else 0.4
			light += (noise(x + turn * 160.0, y + 40.0) - 0.5) * 1.3
			if y > 0: # Kıyı: toprağın yüzü, pütürlü
				light = 1.6 - y * 0.35 + (noise(x, y + 70.0) - 0.5) * 1.2
				if y > 1.0 + _loop(x, 30.0 + turn, 8.0) * 3.6:
					continue
			canvas.dot(Vector2(x, y - LIFT), SOIL[clampi(roundi(light), 0, 4)])
	for i in 13: # Yolun üstünde keseler ve anız
		var x := noise(i, 50.0 + turn) * 150.0 + 5.0
		var y := -2.0 - LIFT - noise(i, 60.0 + turn) * 11.0
		if i % 3 == 0:
			for k in 3:
				canvas.line(Vector2(x + k * 2, y), Vector2(x + k * 2 + (k - 1), y - 3.0 - k % 2), CROP[2 + k % 2])
		else:
			_clod(canvas, Vector2(x, y), 1.6 + noise(i, 70.0) * 1.6)


func _clod(canvas: Canvas, at: Vector2, size: float) -> void:
	canvas.ellipse(at, Vector2(size, size * 0.72), [SOIL[0], SOIL[1], SOIL[2], SOIL[4]] as Array[Color])


func _stalk(canvas: Canvas, root: Vector2, tip: Vector2, shade: int) -> void:
	var middle := root.lerp(tip, 0.55) + Vector2(0, -1.5)
	canvas.line(root, middle, CROP[shade])
	canvas.line(middle, tip, CROP[shade + 1])
	var lean := (tip - middle).normalized()
	for i in 5: # Eğik başak
		var at := tip + (lean + Vector2(0.0, i * 0.12)) * i
		canvas.dot(at, CROP[mini(shade + 2, 4)])
		canvas.dot(at + Vector2(1, 0), CROP[shade + 1])


func _row(canvas: Canvas) -> void:
	for x in 160:
		var top := -13.0 - _loop(x, 5.0 + turn, 10.0) * 5.0
		for y in range(int(top), 1):
			canvas.dot(Vector2(x, y), CROP[0] if noise(x, y) < 0.72 else CROP[1])
	for i in 52:
		var x := i * 3.05 + noise(i, 8.0 + turn) * 2.0
		var tall := 17.0 + noise(i, 11.0 + turn) * 8.0
		_stalk(canvas, Vector2(x, 0), Vector2(x + 2.5 + noise(i, 14.0) * 3.0, -tall), i % 3 if i % 5 else 0)


func _clump(canvas: Canvas) -> void:
	for i in 13:
		var x := -9.0 + i * 1.5 + noise(i, turn) * 1.5
		_stalk(canvas, Vector2(x, 0), Vector2(x * 1.35 + 2.0 + noise(i, turn + 4.0) * 3.0, -21.0 - noise(i, turn + 7.0) * 10.0), 1 if i % 3 == 0 else 2)
	canvas.outline()


func _flat(canvas: Canvas) -> void:
	for i in 16:
		var x := -22.0 + noise(i, turn) * 30.0
		var side := 1.0 if noise(i, turn + 2.0) > 0.25 else -1.0
		var root := Vector2(x, -noise(i, turn + 5.0) * 4.0)
		_stalk(canvas, root, root + Vector2(side * (12.0 + noise(i, turn + 8.0) * 6.0), -1.0 - noise(i, 9.0) * 3.0), i % 3)


func _pit(canvas: Canvas) -> void:
	# Ardındaki yığın
	var heap: Array = []
	for i in 6:
		var x := -24.0 + i * 10.0 + noise(i, turn) * 5.0
		heap.append([Vector2(x, -13), Vector2(x + 4, -14 - noise(i, turn + 3.0) * 5.0), 4.0, 3.4])
	canvas.merged(heap, [SOIL[0], SOIL[1], SOIL[2], SOIL[4]] as Array[Color], SOIL[0])
	for i in 9:
		_clod(canvas, Vector2(-34.0 + noise(i, turn + 6.0) * 68.0, -12.0 - noise(i, turn + 9.0) * 8.0), 1.5 + noise(i, 12.0) * 2.0)
	# Oyuk: yırtık ağızlı, dibi kara, arka duvarında yaş toprak
	for x in range(-27, 28):
		var edge := sqrt(maxf(1.0 - pow(x / 27.0, 2.0), 0.0))
		var top := -4.0 * edge + noise(x, turn + 20.0) * 1.4 - 0.6
		var low := 6.5 * edge + noise(floorf(x / 3.0), turn + 24.0) * 1.8 - 1.0
		for y in range(floori(top), ceili(low)):
			var deep := (y - top) / maxf(low - top, 1.0)
			canvas.dot(Vector2(x, y - 8), SOIL[2] if deep < 0.14 else SOIL[1] if deep < 0.28 + noise(x, y) * 0.15 else Color("08050a"))
	for i in 5: # Kopmuş kökler
		var x := -18.0 + i * 9.0 + noise(i, turn + 30.0) * 4.0
		canvas.line(Vector2(x, -11), Vector2(x + noise(i, 31.0) * 4.0 - 2.0, -7), CROP[1])
