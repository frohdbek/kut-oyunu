extends RefCounted
## Karoların üstüne binen büyük kabartma: 16 piksellik karo tekrarını kırar. SIZE pikselde bir dikişsiz tekrar eder.
## <tema>_relief.png: kırmızı arka duvarın kabartısı, yeşil duvardaki oyuk, mavi toprağın katmanları ve gömülüler (0.5 nötr).
## <tema>_deep.png: oyukların ardında görünen uzak boşluk; kamerayla daha yavaş kayar.
## Oyunda scenes/levels/ground_relief.gdshader ve ground_shade.gdshader okur.

const SIZE := 512
const STEPS := 14.0 ## Kabartının ton sayısı; piksel çizimin basamakları

## haze: oyuğun dibinden öne doğru tonlar. hollow: oyuğun payı (0 yok). shape: uzak sütunların biçimi
const LOOKS := {
	oba = {haze = [Color("0b0c18"), Color("141628"), Color("20233b"), Color("303453")], hollow = 0.3, shape = &"pillar", bury = [&"stone", &"bone", &"skull", &"shard", &"root"]},
	orman = {haze = [Color("071012"), Color("0d1d1f"), Color("163032"), Color("234a49")], hollow = 0.4, shape = &"root", bury = [&"stone", &"root", &"root", &"root", &"bone"]},
	magara = {haze = [Color("160e08"), Color("2a1b0f"), Color("442c17"), Color("664222")], hollow = 0.42, shape = &"rock", bury = [&"stone", &"stone", &"bone", &"skull", &"rib"]},
	bayterek = {haze = [Color("120c0b"), Color("1d1412"), Color("2a1d19"), Color("3a2a22")], hollow = 0.0, shape = &"rock", bury = []},
	tamu = {haze = [Color("1a0708"), Color("36100d"), Color("5e1b11"), Color("933119")], hollow = 0.42, shape = &"fang", bury = [&"stone", &"bone", &"skull", &"rib", &"ember"]},
}


static func images(theme: String) -> Dictionary[String, Image]:
	return {relief = _relief(theme), deep = _deep(theme)}


## 0..1, dikişsiz. Boyu period pikselde bir değişir.
static func _field(period: float, salt: int, octaves := 3, stretch := Vector2.ONE) -> PackedByteArray:
	var noise := FastNoiseLite.new()
	noise.seed = salt
	noise.frequency = 1.0 / period
	noise.fractal_octaves = octaves
	var small := Vector2i(int(SIZE * stretch.x), int(SIZE * stretch.y))
	var image := noise.get_seamless_image(small.x, small.y, false, false, 0.25)
	image.convert(Image.FORMAT_L8)
	if small != Vector2i(SIZE, SIZE):
		image.resize(SIZE, SIZE, Image.INTERPOLATE_BILINEAR)
	return image.get_data()


static func _hash(x: int, y: int, salt: int) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453, 1.0)


static func _relief(theme: String) -> Image:
	var look: Dictionary = LOOKS[theme]
	var salt := theme.hash() % 1000
	var broad := _field(150.0, salt + 1, 2)
	var warp := _field(90.0, salt + 2, 3)
	var fine := _field(16.0, salt + 3, 3)
	var gap := _field(120.0, salt + 4, 2)
	var upright := theme == "bayterek" or theme == "tamu"
	var wall := PackedFloat32Array()
	var hollow := PackedFloat32Array()
	var ground := PackedFloat32Array()
	wall.resize(SIZE * SIZE)
	hollow.resize(SIZE * SIZE)
	ground.resize(SIZE * SIZE)
	for y in SIZE:
		for x in SIZE:
			var i := y * SIZE + x
			var bend := (warp[i] / 255.0 - 0.5)
			# Kaya katmanları: üstü ışık alan, altı gölgede kalan basamaklar. Ağaçta ve bazaltta dikey durur.
			var along := (x + bend * 34.0) / 32.0 if upright else (y + bend * 60.0) / 42.667
			var ledge := fposmod(along, 1.0)
			var number := posmod(floori(along), 16 if upright else 12)
			var value := 0.36 + broad[i] / 255.0 * 0.28 + (_hash(number, 3, salt) - 0.5) * 0.14
			value += (0.12 if ledge < 0.12 else 0.0) - (0.17 * smoothstep(0.72, 1.0, ledge))
			value += (fine[i] / 255.0 - 0.5) * 0.3
			wall[i] = value
			hollow[i] = 1.0 if look.hollow > 0.0 and gap[i] / 255.0 + bend * 0.25 + (fine[i] / 255.0 - 0.5) * 0.12 > 1.0 - look.hollow else 0.0
			# Toprak katmanları kalınlı inceli; aralarında ince kara çizgi
			var depth := (y + bend * 46.0) / 512.0 * 13.0 + sin(y / 512.0 * TAU * 3.0) * 0.5
			if theme == "bayterek":
				depth = (x + bend * 26.0) / 512.0 * 24.0
			var bed := posmod(floori(depth), 24 if theme == "bayterek" else 13)
			var inside := fposmod(depth, 1.0)
			var soil := 0.38 + _hash(bed, 7, salt) * 0.26 + (fine[i] / 255.0 - 0.5) * 0.22
			if inside < 0.06:
				soil -= 0.2
			elif inside < 0.14:
				soil += 0.1
			ground[i] = soil
	_carve(wall, hollow)
	var random := RandomNumberGenerator.new()
	random.seed = salt
	if not look.bury.is_empty():
		for n in 64:
			_bury(ground, look.bury[random.randi() % look.bury.size()], Vector2(random.randf(), random.randf()) * SIZE, random)
	var image := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	for y in SIZE:
		for x in SIZE:
			var i := y * SIZE + x
			image.set_pixel(x, y, Color(_step(wall[i], x, y), hollow[i], _step(ground[i], x, y)))
	return image


static func _step(value: float, x: int, y: int) -> float:
	return clampf(floorf(value * STEPS + _hash(x, y, 5) * 0.55 + 0.2) / STEPS, 0.0, 1.0)


## Oyuğun ağzı: üst kenarın altı gölgede, alt kenar ışık alan bir eşiktir.
static func _carve(wall: PackedFloat32Array, hollow: PackedFloat32Array) -> void:
	for y in SIZE:
		for x in SIZE:
			var i := y * SIZE + x
			if hollow[i] > 0.0:
				continue
			for step in range(1, 7):
				if hollow[posmod(y - step, SIZE) * SIZE + x] > 0.0: # Hemen üstü boş: eşik
					wall[i] += 0.3 if step <= 2 else 0.1
					break
				if hollow[posmod(y + step, SIZE) * SIZE + x] > 0.0: # Hemen altı boş: sarkan dudak
					wall[i] -= 0.24 - step * 0.03
					break
				if step < 4 and (hollow[y * SIZE + posmod(x - step, SIZE)] > 0.0 or hollow[y * SIZE + posmod(x + step, SIZE)] > 0.0):
					wall[i] -= 0.1
					break


static func _dot(ground: PackedFloat32Array, at: Vector2, value: float) -> void:
	ground[posmod(floori(at.y), SIZE) * SIZE + posmod(floori(at.x), SIZE)] = value


static func _blob(ground: PackedFloat32Array, at: Vector2, radius: Vector2, turn: float, tone: float) -> void:
	var reach := ceili(maxf(radius.x, radius.y)) + 1
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var local := Vector2(x, y).rotated(-turn) / radius
			var far := local.length()
			if far < 1.0:
				_dot(ground, at + Vector2(x, y), 0.12 if far > 0.8 and y > 0 else tone + clampf(-y / radius.y, -1.0, 1.0) * 0.13)


static func _bury(ground: PackedFloat32Array, kind: StringName, at: Vector2, random: RandomNumberGenerator) -> void:
	var turn := random.randf_range(-0.9, 0.9)
	match kind:
		&"stone":
			for i in random.randi_range(1, 3):
				_blob(ground, at + Vector2(random.randf_range(-16, 16), random.randf_range(-7, 7)),
						Vector2(random.randf_range(4, 13), random.randf_range(3, 7)), turn * 0.3, 0.6)
		&"bone":
			var way := Vector2.from_angle(turn)
			var length := random.randf_range(12, 24)
			for i in int(length):
				for thick: float in [-1.0, 0.0, 1.0]:
					_dot(ground, at + way * i + way.orthogonal() * -thick, 0.62 if thick > 0.0 else 0.82)
			for tip: float in [0.0, length]:
				for side: float in [-2.0, 2.0]:
					_blob(ground, at + way * tip + way.orthogonal() * side, Vector2(2.6, 2.4), 0.0, 0.8)
		&"skull":
			_blob(ground, at, Vector2(6.5, 6.0), 0.0, 0.8)
			_blob(ground, at + Vector2(1.5, 6), Vector2(3.8, 3.2), 0.0, 0.72)
			for eye: Vector2 in [Vector2(-1.5, 1), Vector2(3.0, 1)]:
				_blob(ground, at + eye, Vector2(1.7, 1.9), 0.0, 0.1)
		&"rib":
			for i in 5:
				var size := 26.0 - absf(i - 2.0) * 4.0
				for step in 40:
					var angle := lerpf(-1.9, 0.5, step / 39.0)
					var tip := at + Vector2(i * 9.0, 0.0) + Vector2(cos(angle) * size * 0.35, sin(angle) * size)
					_dot(ground, tip, 0.8)
					_dot(ground, tip + Vector2.RIGHT, 0.6)
		&"shard":
			for i in 3:
				var corner := at + Vector2(i * 7.0, random.randf_range(-3, 3))
				for y in 6:
					for x in 6 - y:
						_dot(ground, corner + Vector2(x, y), 0.78 if y == 0 else 0.6 if y != 2 else 0.35)
		&"root", &"ember":
			var way := Vector2.from_angle(random.randf_range(0.2, 2.9))
			var spot := at
			for i in random.randi_range(40, 90):
				way = way.rotated(random.randf_range(-0.22, 0.22))
				spot += way
				_dot(ground, spot, 0.95 if kind == &"ember" else 0.74)
				if kind == &"root" and i < 50:
					_dot(ground, spot + Vector2.DOWN, 0.28)
					_dot(ground, spot + Vector2.UP, 0.66)


## Uzak boşluk: açık pusun önünde üç sıra karaltı; yakın sıra koyudur.
static func _deep(theme: String) -> Image:
	var look: Dictionary = LOOKS[theme]
	var haze: Array = look.haze
	var salt := theme.hash() % 1000
	var glow := _field(170.0, salt + 11, 3)
	var ragged := _field(40.0, salt + 12, 3)
	var image := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGB8)
	for y in SIZE:
		for x in SIZE:
			var i := y * SIZE + x
			var value := 2.0 + (glow[i] / 255.0 - 0.45) * 2.6
			for row in 3:
				var count: int = [9, 7, 5][row]
				var width := SIZE / float(count)
				var cell := floori(x / width)
				for near: int in [cell - 1, cell, cell + 1]:
					var id := posmod(near, count)
					var center := (near + 0.25 + _hash(id, row, salt) * 0.5) * width
					var half := width * (0.1 + _hash(id, row + 5, salt) * 0.12)
					var phase := y / float(SIZE) * TAU + _hash(id, row + 9, salt) * TAU
					var rough := (ragged[i] / 255.0 - 0.5) * 9.0
					match look.shape:
						&"rock": # Sütun ortada incelir; bazıları kopuktur: sarkıt ve dikit
							half *= 0.35 + 1.5 * pow(absf(cos(phase * 0.5)), 2.0) - (0.6 if id % 2 == 0 else 0.0)
						&"root":
							center += sin(phase * 2.0) * width * 0.24
							half *= 0.55 + 0.2 * sin(phase * 3.0)
						&"fang":
							var down := fposmod(phase / TAU, 1.0)
							half *= (1.9 * down - 0.25) * smoothstep(1.0, 0.86, down)
						&"pillar": # Yontma direk, belli aralıkla başlık
							half *= 0.8 + (0.5 if posmod(y + id * 37, 128) < 9 else 0.0)
							rough *= 0.2
					if absf(x - center) < half + rough:
						value = 1.55 - row * 0.7 + (0.35 if x < center - half * 0.4 else 0.0)
			var tone := clampf(floorf(value * 3.0 + _hash(x, y, 9) * 0.5) / 3.0, 0.0, 2.999)
			image.set_pixel(x, y, Color(haze[int(tone)], 1.0).lerp(Color(haze[mini(int(tone) + 1, 3)], 1.0), fposmod(tone, 1.0)))
	return image
