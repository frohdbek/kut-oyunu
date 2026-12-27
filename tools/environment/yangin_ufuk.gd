extends "res://tools/environment/gun_batimi_ufuk.gd"
## Girişin yanan ormanı ve açıklıktan görünen oba. Orman tek tek ağaçtır, `YanginOrmani` dizer; ateş arkalarındadır,
## dipleri ondan ısınır. vadi_oba: ufuktaki çadırlar; ışıklar sahnede kapılarına ve ocaklarına oturur.

const PINE_FAR: Array[Color] = [Color("191420"), Color("251b27"), Color("35252d"), Color("523030")]
const PINE_MID: Array[Color] = [Color("0c080e"), Color("150d14"), Color("22141a"), Color("3d1f1f")]
const FIRE_LOW := Color("a8421f")
const PINE_SIZE := Vector2i(120, 270)
const VALLEY := Vector2i(220, 64)
const VALLEY_FELT: Array[Color] = [Color("0d0c18"), Color("1c1a2c"), Color("332f4a"), Color("565072")]
## Vadideki çadırlar: x, sırttan aşağıda oluşu, yarı genişlik
const VALLEY_YURTS: Array[Vector3] = [Vector3(42, 1, 6), Vector3(70, 0, 7), Vector3(128, 0, 7), Vector3(158, 1, 6), Vector3(182, 2, 5),
		Vector3(54, 7, 9), Vector3(88, 6, 10), Vector3(116, 8, 11), Vector3(145, 7, 9), Vector3(172, 8, 8)]


static func images() -> Dictionary[String, Image]:
	var out: Dictionary[String, Image] = {vadi_oba = _valley(), yo_sis = _haze()}
	for i in 5:
		out["yo_uzak%d" % (i + 1)] = _tree(i, PINE_FAR, 0.7)
		out["yo_orta%d" % (i + 1)] = _tree(i, PINE_MID, 1.0)
	return out


## 0, 1: ayakta kara ladin; 2: dalları yanmış; 3: yarıdan kırılmış; 4: eğilmiş, çatallı.
static func _tree(kind: int, ramp: Array[Color], size: float) -> Image:
	var image := Image.create_empty(PINE_SIZE.x, PINE_SIZE.y, false, Image.FORMAT_RGBA8)
	var foot := float(PINE_SIZE.y - 2)
	match kind:
		0: _spruce(image, 60.0, foot, 262.0 * size, 7.0 * size + 1.0, ramp, 11, 0.3)
		1: _spruce(image, 60.0, foot, 214.0 * size, 6.0 * size + 1.0, ramp, 23, 0.2)
		2:
			_bare(image, Vector2(60, foot), Vector2(63, foot - 250.0 * size), 5.4 * size, ramp, 3)
		3:
			_bare(image, Vector2(58, foot), Vector2(54, foot - 128.0 * size), 7.0 * size, ramp, 7)
		4:
			_bare(image, Vector2(48, foot), Vector2(84, foot - 196.0 * size), 5.4 * size, ramp, 9)
			_bare(image, Vector2(59, foot - 74.0 * size), Vector2(38, foot - 168.0 * size), 3.4 * size, ramp, 13)
	for x in PINE_SIZE.x: # Arkadaki ateş: dipler kızarır
		for y in PINE_SIZE.y:
			var color := image.get_pixel(x, y)
			if color.a > 0.0:
				var warm := pow(clampf(1.0 - (foot - y) / 130.0, 0.0, 1.0), 2.0)
				image.set_pixel(x, y, color.lerp(FIRE_LOW, warm * (0.34 if ramp == PINE_FAR else 0.12)))
	return image


static func _bare(image: Image, from: Vector2, to: Vector2, radius: float, ramp: Array[Color], salt: int) -> void:
	var length := from.distance_to(to)
	for i in int(length):
		var t := i / length
		var at := from.lerp(to, t) + Vector2(_soft_noise(t * 5.0, salt) * 2.5, 0)
		var half := radius * (1.0 - t * 0.6)
		for dx in range(-ceili(half), ceili(half) + 1):
			_put(image, int(at.x) + dx, int(at.y), _shade(ramp, 1.2 + dx / half * 1.0 + _noise(dx, i / 6, salt) * 0.8 - 0.4, int(at.x) + dx, int(at.y)))
	for i in 9: # Kalan dallar: kısa, aşağı sarkık
		var t := 0.3 + i * 0.075
		var root := from.lerp(to, t)
		var side := -1.0 if (i + salt) % 2 else 1.0
		var reach := (0.35 + _noise(i, salt, 71) * 0.65) * 26.0 * (1.2 - t)
		for d in int(reach):
			var along := d / reach
			var y := root.y - d * 0.3 + along * along * 13.0
			for k in 2 if along < 0.6 else 1:
				_put(image, int(root.x + side * d), int(y) + k, ramp[1 if k else 2])


## Yanan ormanın dibindeki ışıklı duman: aşağıda kor, yukarıda is.
static func _haze() -> Image:
	var image := Image.create_empty(640, 270, false, Image.FORMAT_RGBA8)
	for x in 640:
		var turn := x / 640.0 * TAU
		var lift := sin(turn * 2.0) * 13.0 + sin(turn * 5.0 + 1.0) * 7.0 + sin(turn * 11.0 + 2.0) * 3.0
		for y in 270:
			var t := clampf((y + lift) / 215.0, 0.0, 1.0)
			var billow := _soft_noise(x / 26.0, floorf(y / 21.0) + 3.0) * 0.05
			var color := Color("15131f").lerp(Color("33212a"), smoothstep(0.35, 0.72, t + billow)).lerp(Color("7a3420"), smoothstep(0.7, 0.92, t + billow)).lerp(Color("c0582a"), smoothstep(0.92, 1.04, t))
			color = color.lerp(Color("0c0910"), smoothstep(228.0, 262.0, y)) # Zeminin altı: dere yarıklarının dibi
			color.a = 0.35 + 0.65 * smoothstep(0.0, 0.6, t)
			image.set_pixel(x, y, color)
	return image


static func _valley_crest(x: float) -> float:
	return 26.0 + pow(absf(x - 110.0) / 110.0, 2.2) * 30.0 + _soft_noise(x / 21.0, 17.0) * 1.6


## Tepede oba: gökten koyu tepe, üstünde kubbesi, tündüğü ve kapısı okunan çadırlar, çit ve tuğ.
static func _valley() -> Image:
	var image := Image.create_empty(VALLEY.x, VALLEY.y, false, Image.FORMAT_RGBA8)
	for x in VALLEY.x:
		for y in range(int(_valley_crest(x)), VALLEY.y):
			image.set_pixel(x, y, _shade(VALLEY_FELT, 1.0 - (y - _valley_crest(x)) * 0.07, x, y))
	for yurt in VALLEY_YURTS:
		var foot := Vector2(yurt.x, roundf(_valley_crest(yurt.x) + yurt.y))
		var wall := yurt.z * 0.62
		var dome := yurt.z * 0.74
		for x in range(int(-yurt.z), int(yurt.z) + 1):
			var across := x / yurt.z
			var high := wall + dome * sqrt(maxf(0.0, 1.0 - pow(absf(across) * 0.96, 2.2)))
			for y in range(int(-high) - 1, 1):
				var is_edge := y < int(-high) + 1 or absf(across) > 0.93
				_put(image, int(foot.x) + x, int(foot.y) + y, VALLEY_FELT[3 if is_edge and y < -wall * 0.6 else 2 if across < 0.35 else 1])
		for x in range(int(-yurt.z), int(yurt.z) + 1):
			_put(image, int(foot.x) + x, int(foot.y - wall), VALLEY_FELT[1])
		image.fill_rect(Rect2i(int(foot.x) - 1, int(foot.y - wall - dome) - 2, 3, 2), VALLEY_FELT[0])
		var door := maxi(int(yurt.z * 0.22), 1)
		image.fill_rect(Rect2i(int(foot.x) - door, int(foot.y - wall * 0.85), door * 2 + 1, int(wall * 0.85) + 1), VALLEY_FELT[0])
	for i in 15: # Çit
		var x := 14 + i * 2
		for k in 5:
			_put(image, x, int(_valley_crest(x)) - k + 1, VALLEY_FELT[0])
	return image
