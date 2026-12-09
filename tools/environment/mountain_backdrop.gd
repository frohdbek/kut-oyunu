extends "res://tools/environment/backdrop.gd"
## Bölge 3 arka planı: Tepegöz'ün dağı. Soğuk gece göğü, sivri kayalık zirveler, yakında iri kaya blokları.
## Gök ekrana sabittir; öbür katmanlar WIDTH pikselde bir dikişsiz tekrar eder.

const DAG_SKY: Array[Color] = [
	Color("05070d"), Color("080b13"), Color("0c1019"), Color("111520"), Color("171a27"),
	Color("1f202e"), Color("2a2734"), Color("372e37"),
]
const SMALL_MOON := Vector2(96, 48)
const CRAG_FAR: Array[Color] = [Color("12131d"), Color("191a26"), Color("222331"), Color("33343f")]
const CRAG_MIDDLE: Array[Color] = [Color("0d0d15"), Color("13131c"), Color("1b1a24"), Color("292731")]
const CRAG_NEAR: Array[Color] = [Color("08080d"), Color("0e0d14"), Color("16141c"), Color("221f28")]


static func images() -> Dictionary[String, Image]:
	return {
		magara_sky = _night(),
		magara_far = _crags(CRAG_FAR, 150.0, 70.0, 1),
		magara_middle = _crags(CRAG_MIDDLE, 178.0, 52.0, 2),
		magara_near = _boulders(),
	}


static func _night() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var height := clampf(y / 190.0, 0.0, 1.0)
			var value := pow(height, 1.3) * (DAG_SKY.size() - 1.0) * 0.85
			value += maxf(0.0, 1.0 - Vector2(x, y).distance_to(SMALL_MOON) / 80.0) * 1.3
			image.set_pixel(x, y, _blend(DAG_SKY, value))
	var random := RandomNumberGenerator.new()
	random.seed = 31
	for i in 150:
		var at := Vector2i(random.randi_range(1, SCREEN.x - 2), random.randi_range(1, 150))
		if Vector2(at).distance_to(SMALL_MOON) < 26.0:
			continue
		image.set_pixelv(at, Color("323748").lerp(Color("cfd3e0"), random.randf() * (1.0 - at.y / 200.0)))
	# Küçük, soluk ay; ışığı sahnedeki ay ışığıdır.
	for y in range(-11, 12):
		for x in range(-11, 12):
			var offset := Vector2(x, y) / 10.0
			if offset.length() <= 1.0:
				var value := 2.6 - maxf(0.0, offset.dot(Vector2(0.7, 0.7)) + 0.2) * 1.7
				image.set_pixel(int(SMALL_MOON.x) + x, int(SMALL_MOON.y) + y, MOON_TONES[clampi(_dither(value, x, y), 0, 3)])
	return image


## Kırık sırtlı zirveler. Her tepe iki yamaçtır; yamaçları sürekli gürültü kırar.
## Ay soldan vurur: öndeki tepenin sol yamacı aydınlıktır.
static func _crags(ramp: Array[Color], base: float, rise: float, salt: int) -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	var peaks := 6 + salt * 3
	for x in WIDTH:
		var top := INF
		var lit := false
		var jag := _smooth(x, 37, salt) * 9.0 + _smooth(x, 97, salt + 3) * 3.5 + _noise(x / 2, salt, 11) * 1.5
		for i in peaks:
			var center := (i + _noise(i, salt, 3) * 0.8) * WIDTH / peaks
			var side := _wrap(x - center)
			var height := rise * (0.4 + _noise(i, salt, 5) * 0.6)
			var slope := (0.7 + _noise(i, salt, 7) * 0.6) if side < 0.0 else (0.9 + _noise(i, salt, 9) * 0.8)
			var here := base - height + pow(absf(side), 0.92) * slope + jag * minf(absf(side) / 12.0, 1.0)
			if here < top:
				top = here
				lit = side < 0.0
		for y in range(maxi(int(top), 0), SCREEN.y):
			var depth := (y - top) / 70.0
			var value := (2.4 if lit else 1.2) - depth * 1.5
			if y - top < 1.5 and lit:
				value += 0.6 # Sırt çizgisi ayı yakalar
			# Kaya katmanları: yamaca eğik ince çizgiler
			if fposmod(y * 0.8 + x * 0.3 * (1.0 if lit else -1.0) + salt * 7.0 + _smooth(x, 53, salt) * 6.0, 15.0) < 1.4:
				value -= 0.6
			image.set_pixel(x, y, ramp[clampi(_dither(value, x, y), 0, ramp.size() - 1)])
	return image


## -1..1, yumuşak ve WIDTH'te başa dönen gürültü. cycles: WIDTH boyunca kaç dalga.
static func _smooth(x: float, cycles: int, salt: int) -> float:
	var at := x / WIDTH * cycles
	var i := floori(at)
	var t := at - i
	var a := _noise(posmod(i, cycles), salt, 71)
	var b := _noise(posmod(i + 1, cycles), salt, 71)
	return lerpf(a, b, t * t * (3.0 - 2.0 * t)) * 2.0 - 1.0


## Yakın yamaç: yuvarlak kaya blokları ve aralarda kuru dikenler.
static func _boulders() -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	var ground := [[1, 6.0, 0.2], [4, 4.0, 0.5], [9, 1.5, 0.1]]
	for x in WIDTH:
		_column(image, x, int(204.0 + _wave(x, ground)), CRAG_NEAR, 1.6, 40.0)
	for i in 11:
		var center := Vector2((i + _noise(i, 3, 41)) * WIDTH / 11.0, 0.0)
		center.y = 206.0 + _wave(center.x, ground)
		var radius := Vector2(14.0 + _noise(i, 4, 41) * 22.0, 9.0 + _noise(i, 5, 41) * 18.0)
		for y in range(int(center.y - radius.y), SCREEN.y):
			for x in range(int(center.x - radius.x), int(center.x + radius.x) + 1):
				var offset := Vector2(x - center.x, minf(y - center.y, 0.0)) / radius
				var inside := pow(absf(offset.x), 2.2) + pow(absf(offset.y), 2.2)
				if inside < 1.0:
					var value := 1.0 + (0.9 if offset.x < -0.1 and offset.y < -0.3 else 0.0) - maxf(offset.y, 0.0)
					image.set_pixel(posmod(x, WIDTH), y, CRAG_NEAR[clampi(_dither(value, x, y), 0, 3)])
	for i in 40:
		var x := _noise(i, 6, 43) * WIDTH
		var root := 206.0 + _wave(x, ground)
		for j in 4:
			var lean := (_noise(i, j, 47) - 0.5) * 1.6
			for k in int(6.0 + _noise(i, j, 53) * 10.0):
				image.set_pixel(posmod(int(x + lean * k), WIDTH), int(root) - k, CRAG_NEAR[0])
	return image


## WIDTH'te başa dönen fark: -WIDTH/2 ile WIDTH/2 arası.
static func _wrap(value: float) -> float:
	return fposmod(value + WIDTH * 0.5, WIDTH) - WIDTH * 0.5
