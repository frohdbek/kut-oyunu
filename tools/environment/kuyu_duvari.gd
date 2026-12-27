extends SceneTree
## Dönen canların kuyusunun duvarı (OT-166): yanlarda örme taş, ortada kuyunun derinine açılan yırtık boşluk.
## Taşta Albastı'nın tırnakları, el izleri, takılmış saçlar; oyuklarda çalınan canların eşyaları.
## Üretim: godot --headless --path . -s res://tools/environment/kuyu_duvari.gd, ardından --import

const SIZE := Vector2i(192, 896)
const STONE: Array[Color] = [Color("0d0c17"), Color("191829"), Color("26253c"), Color("373652"), Color("4a4a6a")]
const HAIR: Array[Color] = [Color("07060c"), Color("14121e"), Color("2a2638")]
const BLOOD: Array[Color] = [Color("2c0a12"), Color("5c121b"), Color("8f2425")]
const BONE: Array[Color] = [Color("5b5450"), Color("9c917f"), Color("cfc4a8")]
const RED: Array[Color] = [Color("4a141c"), Color("7d232a"), Color("a63c36")]

var image: Image


func _initialize() -> void:
	seed(166)
	image = Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for y in SIZE.y:
		for side in 2:
			var reach := _reach(side, y)
			for i in reach:
				var x := i if side == 0 else SIZE.x - 1 - i
				_dot(x, y, _masonry(x, y, float(i) / reach))
			for k in 2: # Kırık kenar: ince soğuk ışık, sonra gölge
				var x := reach - 1 - k if side == 0 else SIZE.x - reach + k
				_dot(x, y, STONE[4] if k == 0 else STONE[2])
	for i in 15: # Tırnak izleri: derin beş oluk, aşağı doğru kayan
		_claw(Vector2(randf_range(8, 34) if i % 2 == 0 else randf_range(150, 172), 26 + i * 58 + randf_range(-8, 8)), randf_range(0.8, 1.35), -1.0 if i % 2 else 1.0)
	for i in 9:
		_hand(Vector2i(randi_range(8, 28) if i % 2 else randi_range(160, 180), 60 + i * 92 + randi_range(-10, 10)), i % 2 == 0)
	for i in 34: # Kırık kenara takılıp boşluğa sarkan saç
		var side := i % 2
		var y := randi_range(4, SIZE.y - 70)
		_hair(Vector2(_reach(side, y) - 3 if side == 0 else SIZE.x - _reach(side, y) + 2, y), randf_range(22, 66), 1.0 if side == 0 else -1.0)
	for i in 6:
		_niche(Vector2i(14 if i % 2 else 166, 104 + i * 138), i)
	image.save_png("res://assets/sprites/kuyu_duvari.png")
	print("kuyu_duvari.png")
	quit()


func _dot(x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE.x and y < SIZE.y:
		color.a = 1.0
		image.set_pixel(x, y, color)


func _over(x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE.x and y < SIZE.y and image.get_pixel(x, y).a > 0.0:
		_dot(x, y, color)


## Duvarın boşluğa kadar eni; taş sıraları kırık olduğundan basamak basamak değişir.
func _reach(side: int, y: int) -> int:
	var row := y / 14
	return int(50 + 12.0 * sin(row * 0.9 + side * 2.4) + 9.0 * (_hash(row, side) - 0.5) * 2.0 + 2.0 * _hash(y / 3, side + 5))


func _masonry(x: int, y: int, depth: float) -> Color:
	var row := y / 14
	var shift := int(_hash(row, 1) * 24.0)
	var stone := (x + shift) / 26
	var inside := Vector2i((x + shift) % 26, y % 14)
	if inside.y == 0 or inside.x == 0:
		return STONE[0]
	var tone := _hash(stone, row + 7) * 1.1 + (0.7 if inside.y == 1 else 0.0) - (0.6 if inside.y == 13 else 0.0) - depth * 0.35
	tone += (_hash(x * 3 + 1, y * 5) - 0.5) * 0.5
	return STONE[clampi(int(tone + 1.0), 0, 2)]


func _claw(at: Vector2, scale: float, lean: float) -> void:
	for i in 5:
		var length := int((40.0 - absf(i - 2.0) * 7.0) * scale)
		for y in length:
			var t := float(y) / length
			var x := int(at.x + i * 5.0 * scale + lean * t * 9.0 + sin(t * 5.0 + i) * 0.8)
			var wide := 1 if t < 0.12 or t > 0.8 else 2
			var top := int(at.y + absf(i - 2) * 3.0)
			for k in wide:
				_over(x + k, top + y, STONE[0])
			_over(x + wide, top + y, STONE[4] if _hash(y, i) > 0.35 else STONE[2])
			if _hash(y, i + 3) > 0.62:
				_over(x, top + y, BLOOD[1 + int(_hash(y, i + 9) * 2.0)])


## Kanlı avuç, parmakları aşağı sürüklenmiş.
func _hand(at: Vector2i, small: bool) -> void:
	var r := 3 if small else 4
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if x * x + y * y <= r * r and _hash(at.x + x, at.y + y) > 0.2:
				_over(at.x + x, at.y + y, BLOOD[1])
	for i in 4:
		for y in r + 3:
			_over(at.x - r + 1 + i * 2, at.y - r - y, BLOOD[2 if y < 3 else 1])
		for y in int(6 + _hash(i, at.y) * 16):
			if _hash(y, i + at.y) > 0.3:
				_over(at.x - r + 1 + i * 2, at.y + r + y, BLOOD[0])


func _hair(at: Vector2, length: float, lean: float) -> void:
	for strand in 5:
		var tone := HAIR[strand % 3]
		var own := length * (0.6 + _hash(strand, at.y) * 0.4)
		for y in int(own):
			var t := y / own
			_dot(int(at.x + strand * lean + sin(t * 4.0 + strand + at.y) * 3.0 * t + lean * 7.0 * t), int(at.y) + y, tone)


## Duvara oyulmuş göz: içinde patik, tarak ya da bilezik.
func _niche(at: Vector2i, kind: int) -> void:
	for y in range(-11, 9):
		var half := 10 if y > -5 else 10 - (-5 - y)
		for x in range(-half, half + 1):
			_dot(at.x + x, at.y + y, Color("06060c"))
		_dot(at.x - half - 1, at.y + y, STONE[2])
		_dot(at.x + half + 1, at.y + y, STONE[4])
	for x in range(-12, 13):
		_dot(at.x + x, at.y + 9, STONE[4])
		_dot(at.x + x, at.y + 10, STONE[2])
	match kind % 3:
		0: # Bir çift patik
			for foot in 2:
				for x in 7:
					for y in range(-2 if x > 2 else -5, 1):
						_dot(at.x - 8 + foot * 9 + x, at.y + 8 + y, RED[2 if y < -3 or x == 6 else 1])
		1: # Kemik tarak
			for x in 13:
				_dot(at.x - 6 + x, at.y + 2, BONE[2])
				_dot(at.x - 6 + x, at.y + 3, BONE[1])
				if x % 2 == 0:
					for y in 4:
						_dot(at.x - 6 + x, at.y + 4 + y, BONE[1 if y < 3 else 0])
		2: # Kundak bezi
			for x in range(-7, 8):
				for y in range(-int(5.0 * sqrt(1.0 - pow(x / 8.0, 2.0))), 1):
					_dot(at.x + x, at.y + 8 + y, RED[clampi(1 + int(sin(x * 0.9 + y * 0.5) * 1.6), 0, 2)])


func _hash(x: float, y: float) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7) * 43758.5453, 1.0)
