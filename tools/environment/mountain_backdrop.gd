extends "res://tools/environment/backdrop.gd"
## Bölge 3 arka planı: Tepegöz'ün dağı. Kanlı şafak göğü ve ocağın isi, sivri kayalık zirveler, yakında iri kaya blokları.
## Gök ekrana sabittir; öbür katmanlar WIDTH pikselde bir dikişsiz tekrar eder.

## Şafak: yukarıda soğuk kül rengi, ufukta kanlı altın. Mağaranın ağzından çıkan is göğü boyar.
const DAG_SKY: Array[Color] = [
	Color("1c1a26"), Color("292430"), Color("3a2f38"), Color("54393b"), Color("75463a"),
	Color("9a5a38"), Color("c17a3e"), Color("e2a552"),
]
const SUN := Vector2(392, 168) ## Henüz doğmadı; sırtın ardında
const SMOKE: Array[Color] = [Color("17131a"), Color("221a20"), Color("30242a")]
const CRAG_FAR: Array[Color] = [Color("3a2a30"), Color("4b3436"), Color("66443c"), Color("a06a45")]
const CRAG_MIDDLE: Array[Color] = [Color("231a20"), Color("2f2226"), Color("422d2b"), Color("744a35")]
const CRAG_NEAR: Array[Color] = [Color("120d10"), Color("1b1316"), Color("281b1b"), Color("452e25")]


static func images() -> Dictionary[String, Image]:
	return {
		magara_sky = _dawn(),
		magara_far = _crags(CRAG_FAR, 150.0, 70.0, 1, 1.0),
		magara_middle = _crags(CRAG_MIDDLE, 178.0, 52.0, 2, 1.0),
		magara_near = _boulders(1.0),
	}


static func _dawn() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var height := clampf(y / 178.0, 0.0, 1.0)
			var value := pow(height, 1.6) * (DAG_SKY.size() - 1.0) * 0.72
			value += maxf(0.0, 1.0 - (Vector2(x, y) - SUN).length() / 190.0) * 2.4
			# Uzun, ince şafak bulutları
			var streak := sin(y * 0.55 + sin(x * 0.011) * 3.0) + sin(y * 0.23 + x * 0.013 + 2.0)
			if streak > 1.1 and y < 165:
				value -= (streak - 1.1) * 1.6 * height
			image.set_pixel(x, y, _blend(DAG_SKY, value))
	# Son yıldızlar
	for i in 26:
		var at := Vector2i(int(_noise(i, 1, 31) * 478.0), int(_noise(i, 2, 31) * 60.0))
		image.set_pixelv(at, image.get_pixelv(at).lerp(Color("e8dcc8"), 0.25 + _noise(i, 3, 31) * 0.3))
	# Dağın içindeki ocağın isi: geniş, yana yatan duman
	for i in 70:
		var t := i / 69.0
		var center := Vector2(150.0 + t * 150.0 + sin(t * 9.0) * 9.0, 176.0 - pow(t, 0.8) * 168.0)
		var radius := 7.0 + t * 34.0
		for y in range(int(center.y - radius), int(center.y + radius)):
			for x in range(int(center.x - radius), int(center.x + radius)):
				if not Rect2i(Vector2i.ZERO, SCREEN).has_point(Vector2i(x, y)):
					continue
				var away := Vector2(x - center.x, y - center.y).length() / radius
				if away < 1.0:
					var here := image.get_pixel(x, y)
					image.set_pixel(x, y, here.lerp(SMOKE[2 if x - center.x > radius * 0.2 else 1], (1.0 - away) * 0.17 * (1.15 - t)))
	return image


## Kırık sırtlı zirveler. Her tepe iki yamaçtır; yamaçları sürekli gürültü kırar.
## Güneş sağdan doğar: tepelerin sağ yamacı aydınlıktır.
static func _crags(ramp: Array[Color], base: float, rise: float, salt: int, lit_side := -1.0) -> Image:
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
				lit = side * lit_side > 0.0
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
static func _boulders(lit_side := -1.0) -> Image:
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
					var value := 1.0 + (0.9 if offset.x * lit_side > 0.1 and offset.y < -0.3 else 0.0) - maxf(offset.y, 0.0)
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
