extends "res://tools/environment/backdrop.gd"
## Bölge 2 arka planı: sisin ardında sıra sıra karartılar. Uzaktaki gövdeler sise karışır, yakındakiler koyudur.

const FOG_SKY: Array[Color] = [Color("070c12"), Color("0a1218"), Color("0e1920"), Color("142229"), Color("1b2d33"), Color("24393c"), Color("2f4745")]
const FAR: Array[Color] = [Color("1a2b30"), Color("203438"), Color("273e40")]
const MIDDLE: Array[Color] = [Color("101c22"), Color("15252a"), Color("1c2f32")]
const NEAR: Array[Color] = [Color("080e13"), Color("0c151a"), Color("121e22")]
const PALE_MOON := Vector2(120, 62)


static func images() -> Dictionary[String, Image]:
	return {
		orman_sky = _fog_sky(),
		orman_far = _trunks(FAR, 26, Vector2(3, 6), 1, 176.0),
		orman_middle = _trunks(MIDDLE, 15, Vector2(6, 10), 2, 190.0),
		orman_near = _trunks(NEAR, 8, Vector2(11, 17), 3, 206.0),
		orman_fog = _fog(),
	}


static func _fog_sky() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var value := pow(clampf(y / 190.0, 0.0, 1.0), 1.4) * 5.2
			var distance := Vector2(x, y).distance_to(PALE_MOON)
			value += maxf(0.0, 1.0 - distance / 110.0) * 2.6
			value += _wave(x * 1.33, [[3, 0.3, y * 0.004], [7, 0.15, y * 0.009]])
			var color := FOG_SKY[clampi(_dither(value, x, y), 0, FOG_SKY.size() - 1)]
			if distance < 15.0:
				color = Color("5f7a70") if _dither(1.0 - distance / 24.0, x, y) else Color("4a625c")
			image.set_pixel(x, y, color)
	return image


## Yan yana gövdeler ve yukarıda birleşen dallar. WIDTH'te başa döner.
static func _trunks(ramp: Array[Color], count: int, radius: Vector2, salt: int, ground: float) -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	for x in WIDTH:
		_column(image, x, int(ground + _wave(x, [[2, 4.0, salt * 0.2], [5, 3.0, salt * 0.37], [13, 1.2, 0.1]])), ramp, 1.8, 46.0)
		# Yukarıdaki iğne yaprak örtüsü
		var depth := int(16.0 + salt * 7.0 + _wave(x, [[4, 8.0, salt * 0.3], [9, 5.0, 0.2]]) + _noise(x / 2, salt, 5) * 11.0)
		for y in depth:
			image.set_pixel(x, y, ramp[0 if y < depth - 4 or _noise(x, y, salt) < 0.5 else 1])
	for i in count:
		var center := (i + 0.2 + _noise(i, salt, 3) * 0.6) * WIDTH / count
		var half := lerpf(radius.x, radius.y, _noise(i, salt, 7)) * 0.5
		var lean := (_noise(i, salt, 9) - 0.5) * 26.0
		for y in SCREEN.y:
			var up := 1.0 - y / ground
			var middle := center + lean * up + sin(y * 0.03 + i) * 1.5
			var width := half * (1.0 - up * 0.35) + maxf(0.0, y - ground + 16.0) * 0.25
			for x in range(floori(middle - width), ceili(middle + width) + 1):
				var across := (x - middle) / maxf(width, 1.0)
				var tone := 2 if across < -0.45 else 0 if across > 0.2 else 1
				if _noise(x, y / 7, salt + i) > 0.82:
					tone = maxi(tone - 1, 0)
				image.set_pixel(posmod(x, WIDTH), y, ramp[tone])
		for j in 4:
			_bare_branch(image, Vector2(center + lean * (0.35 + j * 0.15), ground * (0.65 - j * 0.15)), -1.0 if (i + j) % 2 else 1.0, 14.0 + _noise(i, j, salt) * 26.0, ramp[0])
	return image


static func _bare_branch(image: Image, root: Vector2, side: float, length: float, color: Color) -> void:
	for i in int(length):
		var t := i / length
		var at := root + Vector2(side * i, -i * 0.45 + sin(i * 0.5) * 1.2)
		for y in 1 + int((1.0 - t) * 2.5):
			if at.y + y >= 0.0:
				image.set_pixel(posmod(int(at.x), WIDTH), int(at.y) + y, color)
		if i % 9 == 8:
			for j in int(6.0 * (1.0 - t) + 2.0):
				if at.y - j >= 0.0:
					image.set_pixel(posmod(int(at.x + side * j * 0.5), WIDTH), int(at.y) - j, color)


## Yatay sis bulutları; saydamlığı desenle değil alfa ile, yumuşakça değişir.
static func _fog() -> Image:
	var image := Image.create_empty(WIDTH, 120, false, Image.FORMAT_RGBA8)
	for y in 120:
		for x in WIDTH:
			var cloud := 0.5 + 0.5 * _wave(x, [[2, 0.4, y * 0.006], [3, 0.3, 0.3 - y * 0.011], [7, 0.2, y * 0.02], [11, 0.1, 0.6]])
			var band := sin(y / 119.0 * PI)
			# 8 basamak: pixel art'a uygun, yumuşak ama görünür katmanlar
			var alpha := floorf(clampf(cloud * band * 1.2 - 0.15, 0.0, 1.0) * 8.0 + (BAYER[y % 4 * 4 + x % 4] + 0.5) / 16.0) / 8.0
			image.set_pixel(x, y, Color(0.62, 0.74, 0.7, alpha))
	return image
