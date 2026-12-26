extends "res://tools/environment/backdrop.gd"
## Bayterek'in göğü katlıdır: her kat kendi resmini alır (`FloorLook.sky`). Hepsi ekrana sabittir.
## Bulut kurşuni fırtına, kaz geçidi ak sis, Demir Kazık dönen yıldızlar, ay dalı gümüş gece, güneş dalı altın, yuva göğün tepesi: üstü yıldızlı lacivert, ufku altın.

const STORM_SKY: Array[Color] = [Color("171b29"), Color("22283a"), Color("30384d"), Color("424c63"), Color("5a657c"), Color("7c8799")]
const MIST_SKY: Array[Color] = [Color("3f5b80"), Color("56749a"), Color("7691b0"), Color("a0b1c1"), Color("d3c9b8"), Color("f6dfb4")]
const PUFF_FAR: Array[Color] = [Color("5d7797"), Color("7a93ae"), Color("a3b4c4"), Color("e6d6bb")]
const PUFF_MIST: Array[Color] = [Color("48637f"), Color("6f8aa5"), Color("a9bac8"), Color("f4e6cc")]
const STAR_SKY: Array[Color] = [Color("04060f"), Color("070b1d"), Color("0c1230"), Color("131c47"), Color("1e2b60"), Color("30407c")]
const MOON_SKY: Array[Color] = [Color("0a1020"), Color("111a30"), Color("1b2845"), Color("2b3c5f"), Color("43577c"), Color("6b7fa0")]
const SUN_SKY: Array[Color] = [Color("b0622a"), Color("cd7f33"), Color("e39e46"), Color("f2bd64"), Color("fbd88c"), Color("fff0c0")]
const PEAK_SKY: Array[Color] = [Color("0f1a42"), Color("1d3668"), Color("356699"), Color("6ba3bd"), Color("cfcfae"), Color("ffdf9a")]
const PUFF_PEAK: Array[Color] = [Color("56698c"), Color("8a93a6"), Color("d3bfa2"), Color("ffeec6")]
const PUFF_STORM: Array[Color] = [Color("262c3d"), Color("363e52"), Color("4c566b"), Color("6b768b")]
const PUFF_NIGHT: Array[Color] = [Color("141d35"), Color("202c4a"), Color("334263"), Color("5a6c90")]
const PUFF_GOLD: Array[Color] = [Color("a85f2c"), Color("ca8541"), Color("ebb366"), Color("ffe3a4")]


static func images() -> Dictionary[String, Image]:
	return {
		bayterek_bulut_sky = _storm(), bayterek_kaz_sky = _mist(), bayterek_kazik_sky = _stars(),
		bayterek_ay_sky = _moonlit(), bayterek_gunes_sky = _sunlit(), bayterek_yuva_sky = _summit(),
	}


static func _fill(ramp: Array[Color], value: Callable) -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			image.set_pixel(x, y, _blend(ramp, clampf(value.call(x, y), 0.0, ramp.size() - 1.0)))
	return image


## Yumuşak gürültü: üst üste binen dalgalar, bulutun iç düzeni.
static func _billow(x: float, y: float) -> float:
	return (sin(x * 0.021 + sin(y * 0.05) * 1.7) + sin(x * 0.047 - y * 0.033 + 1.3) * 0.6 + sin(x * 0.011 + y * 0.081 + 4.0) * 0.5) / 2.1


## Bulut denizi: tepeleri yuvarlak kümeler, `top` satırından aşağısını doldurur.
static func _cloud_sea(image: Image, ramp: Array[Color], top: float, bulge: float, salt: float) -> void:
	for x in SCREEN.x:
		var crest := top
		for i in 3:
			var width := 46.0 / (1.0 + i * 0.8)
			var cell := fposmod(x + salt * 31.0 + i * 17.0, width) / width - 0.5
			crest -= sqrt(maxf(0.25 - cell * cell, 0.0)) * bulge / (1.0 + i * 0.7)
		crest += sin(x * 0.02 + salt) * 6.0
		for y in range(maxi(int(crest), 0), SCREEN.y):
			var depth := (y - crest) / 34.0
			image.set_pixel(x, y, _blend(ramp, clampf(3.0 - depth * 2.4 + _billow(x * 1.6, y * 1.8 + salt * 20.0) * 0.7, 0.0, 3.0)))


static func _storm() -> Image:
	var image := _fill(STORM_SKY, func(x: int, y: int) -> float: return 1.5 + y / 120.0 + _billow(x, y * 1.4) * 1.4)
	_cloud_sea(image, PUFF_STORM, 196.0, 30.0, 1.0)
	_cloud_sea(image, PUFF_STORM, 236.0, 24.0, 4.0)
	return image


static func _mist() -> Image:
	# Güneş sağ altta, sisin içinde yuvarlağı seçilmeden durur; yukarısı soğuk mavidir ki ak kaz ve alp öne çıksın
	var sun := Vector2(372, 150)
	var image := _fill(MIST_SKY, func(x: int, y: int) -> float:
		return 0.5 + y / 105.0 + _billow(x * 0.7, y) * 0.55 + maxf(0.0, 1.0 - Vector2(x - sun.x, (y - sun.y) * 1.5).length() / 230.0) * 2.7)
	for tower: Array in [[60, 150, 46], [128, 172, 34], [292, 168, 38], [430, 142, 52], [500, 170, 40]]:
		_tower(image, PUFF_FAR, Vector2(tower[0], tower[1]), tower[2], sun)
	_cloud_sea(image, PUFF_FAR, 198.0, 24.0, 2.0)
	_cloud_sea(image, PUFF_MIST, 226.0, 22.0, 5.0)
	_cloud_sea(image, PUFF_MIST, 252.0, 16.0, 9.0)
	return image


## Kule bulut: üst üste binen kümeler, güneşe bakan yanı ışıklı, dibi sise karışır.
static func _tower(image: Image, ramp: Array[Color], at: Vector2, size: float, sun: Vector2) -> void:
	for i in 26:
		var t := i / 25.0
		var center := at + Vector2((_noise(i, int(at.x), 91) - 0.5) * size * (0.8 + t * 1.5), (t - 0.55) * size * 1.7)
		var radius := size * (0.2 + _noise(i, int(at.x), 93) * 0.2) * (0.7 + t * 0.5)
		var toward := (sun - center).normalized()
		for y in range(maxi(int(center.y - radius), 0), mini(int(center.y + radius) + 1, SCREEN.y)):
			for x in range(maxi(int(center.x - radius), 0), mini(int(center.x + radius) + 1, SCREEN.x)):
				var away := Vector2(x - center.x, y - center.y) / radius
				if away.length() < 1.0:
					var lit := 1.5 + away.dot(toward) * 1.2 - maxf(away.y, 0.0) * 0.6
					image.set_pixel(x, y, image.get_pixel(x, y).lerp(_blend(ramp, clampf(lit, 0.0, 3.0)), 0.85 * (1.0 - t * 0.35)))


## Dönen gök: yıldızlar Demir Kazık'ın çevresinde kısa yaylar çizer.
static func _stars() -> Image:
	var pole := Vector2(240, 84)
	var image := _fill(STAR_SKY, func(x: int, y: int) -> float:
		var far := Vector2(x, y).distance_to(pole)
		return 0.6 + y / 95.0 + maxf(0.0, 1.0 - far / 170.0) * 1.5 + _billow(x, y) * 0.3)
	var random := RandomNumberGenerator.new()
	random.seed = 77
	for i in 330:
		var radius := sqrt(random.randf()) * 300.0 + 10.0
		var start := random.randf() * TAU
		var length := random.randf_range(0.05, 0.3)
		var bright := random.randf_range(0.2, 0.95)
		var tint := Color("dfe8ff") if random.randf() > 0.25 else Color("ffe9bd")
		var steps := maxi(int(length * radius), 2)
		for step in steps:
			var at := Vector2i(pole + Vector2.from_angle(start + length * step / steps) * radius)
			if Rect2i(Vector2i.ZERO, SCREEN).has_point(at):
				image.set_pixelv(at, image.get_pixelv(at).lerp(tint, bright * (0.35 + 0.65 * step / steps)))
	for i in 8:
		for r in 12:
			var at := Vector2i(pole + Vector2.from_angle(i * TAU / 8.0) * r * (1.0 if i % 2 == 0 else 0.5))
			image.set_pixelv(at, image.get_pixelv(at).lerp(Color("fffbe6"), 1.0 - r / 12.0))
	_cloud_sea(image, PUFF_NIGHT, 246.0, 16.0, 3.0)
	return image


static func _moonlit() -> Image:
	var moon := Vector2(338, 92)
	var image := _fill(MOON_SKY, func(x: int, y: int) -> float:
		return 0.5 + y / 110.0 + maxf(0.0, 1.0 - Vector2(x, y).distance_to(moon) / 190.0) * 2.6 + _billow(x, y) * 0.4)
	for y in range(int(moon.y) - 44, int(moon.y) + 45):
		for x in range(int(moon.x) - 44, int(moon.x) + 45):
			var far := Vector2(x, y).distance_to(moon)
			if far < 42.0: # Yelbegen'in ısırdığı yer karanlık kalır
				var bitten := Vector2(x, y).distance_to(moon + Vector2(-30, -22)) < 24.0
				var spot := _billow(x * 4.0, y * 4.0) > 0.42
				var tone := Color("3c4d70") if bitten else Color("c4d2e6") if spot else Color("e9f1fb")
				image.set_pixel(x, y, image.get_pixel(x, y).lerp(tone, clampf((42.0 - far) * 0.9, 0.0, 1.0)))
	for i in 150:
		var at := Vector2i(int(_noise(i, 3, 1) * SCREEN.x), int(_noise(i, 7, 2) * 190.0))
		if Vector2(at).distance_to(moon) > 60.0:
			image.set_pixelv(at, image.get_pixelv(at).lerp(Color("eaf0ff"), _noise(i, 5, 3) * 0.8))
	_cloud_sea(image, PUFF_NIGHT, 214.0, 24.0, 2.0)
	_cloud_sea(image, PUFF_NIGHT, 246.0, 18.0, 6.0)
	return image


static func _sunlit() -> Image:
	var sun := Vector2(240, 70)
	var image := _fill(SUN_SKY, func(x: int, y: int) -> float:
		var away := Vector2(x, y) - sun
		var rays := maxf(0.0, sin(away.angle() * 14.0)) * maxf(0.0, 1.0 - away.length() / 300.0)
		return 1.2 + maxf(0.0, 1.0 - away.length() / 260.0) * 3.6 + rays * 0.8 + _billow(x, y) * 0.25)
	for y in range(int(sun.y) - 40, int(sun.y) + 41):
		for x in range(int(sun.x) - 40, int(sun.x) + 41):
			var far := Vector2(x, y).distance_to(sun)
			if far < 38.0:
				image.set_pixel(x, y, image.get_pixel(x, y).lerp(Color("fffbe8"), clampf((38.0 - far) * 0.4, 0.0, 1.0)))
	_cloud_sea(image, PUFF_GOLD, 212.0, 26.0, 1.0)
	_cloud_sea(image, PUFF_GOLD, 246.0, 18.0, 4.0)
	return image


## Göğün tepesi: ağacın ulaştığı son yer. Yukarısı gündüz de yıldızlıdır, ufuk altın; bulut denizi ayağın altındadır.
static func _summit() -> Image:
	var sun := Vector2(330, 176)
	var image := _fill(PEAK_SKY, func(x: int, y: int) -> float:
		var glow := maxf(0.0, 1.0 - Vector2(x - sun.x, (y - sun.y) * 1.7).length() / 250.0)
		return pow(y / 205.0, 1.25) * 3.7 + glow * 1.5 + maxf(0.0, _billow(x * 0.6, y * 3.2) - 0.45) * 0.9)
	for i in 170:
		var at := Vector2i(int(_noise(i, 3, 11) * SCREEN.x), int(pow(_noise(i, 7, 12), 1.6) * 120.0))
		image.set_pixelv(at, image.get_pixelv(at).lerp(Color("eaf4ff"), _noise(i, 5, 13) * 0.75 * (1.0 - at.y / 130.0)))
	for tower: Array in [[56, 196, 44], [120, 212, 30], [250, 216, 26], [418, 200, 48], [470, 214, 34]]:
		_tower(image, PUFF_PEAK, Vector2(tower[0], tower[1]), tower[2], sun)
	_cloud_sea(image, PUFF_PEAK, 226.0, 22.0, 3.0)
	_cloud_sea(image, PUFF_PEAK, 252.0, 14.0, 7.0)
	return image
