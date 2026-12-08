extends RefCounted
## Bölge 1 arka planı: gece göğü, bulut, karlı dağlar, çamlı sırtlar, uzaktaki yanık obalar.
## Gök ekrana sabittir, tonları desensizdir; öbür katmanlar WIDTH pikselde bir dikişsiz tekrar eder.

const SCREEN := Vector2i(480, 270)
const WIDTH := 640
const BAYER: Array[int] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

const SKY: Array[Color] = [
	Color("060915"), Color("090d1d"), Color("0d1226"), Color("121830"), Color("191e3a"),
	Color("232343"), Color("302849"), Color("412e4c"), Color("55364b"),
]
const MOON := Vector2(372, 58)
const MOON_RADIUS := 18.0
const MOON_TONES: Array[Color] = [Color("8f8a84"), Color("bdb5a2"), Color("ded4ba"), Color("f4ecd4")]
const PEAK: Array[Color] = [Color("10122a"), Color("181a34"), Color("252846"), Color("484e74")]
const RIDGE: Array[Color] = [Color("0f1124"), Color("15182e"), Color("1d2039")]
const STEPPE: Array[Color] = [Color("090b17"), Color("0d0f1e"), Color("131628")]
const CLOUD: Array[Color] = [Color("1a1d36"), Color("262a49"), Color("3b4064")]
const FIRE: Array[Color] = [Color("4a1c22"), Color("9c3a1c"), Color("ee8a32")]


static func images() -> Dictionary[String, Image]:
	return {oba_sky = _sky(), oba_clouds = _clouds(), oba_mountains = _mountains(), oba_ridge = _ridge(), oba_steppe = _steppe()}


static func _noise(x: int, y: int, salt: int) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453, 1.0)


## Ara değeri iki ton arasında desenli karıştırır.
static func _dither(value: float, x: int, y: int) -> int:
	return int(floorf(value + (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0))


## Tonlar arasında desensiz geçiş.
static func _blend(ramp: Array[Color], value: float) -> Color:
	value = clampf(value, 0.0, ramp.size() - 1.001)
	return ramp[int(value)].lerp(ramp[int(value) + 1], fposmod(value, 1.0))


## WIDTH'te başa dönen dalga toplamı. waves: [devir sayısı, yükseklik, kayma]
static func _wave(x: float, waves: Array) -> float:
	var total := 0.0
	for wave: Array in waves:
		total += sin((x / WIDTH * wave[0] + wave[2]) * TAU) * wave[1]
	return total


static func _sky() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var height := clampf(y / 172.0, 0.0, 1.0)
			# Samanyolu: köşegen boyunca hafif aydınlık
			var band := absf((y - 95.0) + (x - 120.0) * 0.42)
			var value := height * height * (SKY.size() - 1.0) * 0.55 + height * (SKY.size() - 1.0) * 0.45 + maxf(0.0, 1.0 - band / 46.0) * 0.7
			value += maxf(0.0, 1.0 - Vector2(x, y).distance_to(MOON) / 95.0) * 1.5
			image.set_pixel(x, y, _blend(SKY, value))
	var random := RandomNumberGenerator.new()
	random.seed = 7
	for i in 190:
		var at := Vector2i(random.randi_range(1, SCREEN.x - 2), random.randi_range(1, 165))
		if i > 90:
			at.y = 95 - int((at.x - 120) * 0.42) + int(random.randfn(0.0, 14.0))
		if at.y < 1 or at.y > 165 or Vector2(at).distance_to(MOON) < 40.0:
			continue
		var glow := random.randf() * (1.0 - at.y / 240.0)
		image.set_pixelv(at, Color("3d4468").lerp(Color("e4e6f2"), glow))
		if i % 19 == 0:
			for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				image.set_pixelv(at + side, Color("4a5278"))
			image.set_pixelv(at, Color("f3f4fb"))
	_moon(image)
	return image


static func _moon(image: Image) -> void:
	for y in range(int(MOON.y - MOON_RADIUS) - 1, int(MOON.y + MOON_RADIUS) + 2):
		for x in range(int(MOON.x - MOON_RADIUS) - 1, int(MOON.x + MOON_RADIUS) + 2):
			var offset := (Vector2(x, y) - MOON) / MOON_RADIUS
			if offset.length() > 1.0:
				continue
			var value := 2.9 - maxf(0.0, offset.dot(Vector2(-0.6, 0.8)) + 0.15) * 1.6
			for crater: Array in [[Vector2(-0.35, -0.25), 0.28], [Vector2(0.3, 0.25), 0.34], [Vector2(0.1, -0.55), 0.17], [Vector2(-0.25, 0.45), 0.2], [Vector2(0.6, -0.2), 0.14]]:
				var inside: float = offset.distance_to(crater[0]) / crater[1]
				if inside < 1.0:
					value -= 0.95
				elif inside < 1.25 and offset.y > crater[0].y:
					value += 0.5
			image.set_pixel(x, y, MOON_TONES[clampi(_dither(value, x, y), 0, 3)])


static func _clouds() -> Image:
	var image := Image.create_empty(WIDTH, 150, false, Image.FORMAT_RGBA8)
	for strip: Array in [[60, 46, 150, 7], [250, 84, 210, 9], [430, 30, 120, 5], [540, 104, 190, 8], [120, 118, 170, 6]]:
		for i in int(strip[2]):
			var t := i / float(strip[2])
			var x := posmod(strip[0] + i, WIDTH)
			var swell: float = sin(t * PI) * strip[3] * (0.55 + 0.45 * sin(t * 21.0 + strip[0])) * (0.8 + 0.2 * sin(t * 47.0))
			for y in range(-int(swell), int(swell * 0.45) + 1):
				var edge := float(y + swell) / maxf(swell * 1.45, 1.0)
				var tone := 2 if edge < 0.22 else 1 if edge < 0.6 else 0
				if sin(t * PI) < 0.35 and (x + y) % 2 == 0:
					continue
				image.set_pixel(x, strip[1] + y, Color(CLOUD[tone], 0.75))
	return image


## Arkadan öne doğru tek tek zirveler. Işık aydan, sağdan gelir; sırt çizgisi iki yüzü ayırır.
static func _mountains() -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	for peak: Array in [
		[70, 92, 1.05], [215, 84, 1.0], [395, 95, 1.1], [560, 86, 1.0], [20, 112, 1.3], [140, 108, 1.2], [300, 106, 1.25],
		[475, 112, 1.3], [620, 108, 1.2], [100, 128, 1.6], [255, 130, 1.7], [350, 126, 1.5], [520, 130, 1.7], [430, 134, 1.8], [185, 136, 1.8], [590, 136, 1.8],
	]:
		_peak(image, peak[0], peak[1], peak[2])
	return image


static func _triangle(value: float) -> float:
	return absf(fposmod(value, 1.0) - 0.5) * 2.0


static func _peak(image: Image, center: int, top: int, spread: float) -> void:
	var snow := (150 - top) * 0.5
	for y in range(top, SCREEN.y):
		var drop := y - top
		var ridge := center + drop * 0.1 + (_triangle(drop / 19.0 + center * 0.31) - 0.5) * minf(drop * 0.4, 9.0)
		var left := center - drop * spread * 0.95 - _noise(y / 3, center, 17) * 3.0
		var right := center + drop * spread * 1.1 + _noise(y / 3, center, 19) * 3.0
		for x in range(int(left), int(right) + 1):
			var is_lit := x > ridge
			var away := absf(x - ridge)
			var value := (1.75 if is_lit else 0.55) - drop / 75.0
			# Yamaçtan inen oluklar
			if fposmod(away - drop * 0.75 + center, 21.0) < 6.0:
				value -= 0.5 if is_lit else -0.35
			if drop + _triangle(x / 9.0) * 9.0 + _noise(x / 2, center, 23) * 4.0 < snow:
				value = 2.8 if is_lit else 1.9
			image.set_pixel(posmod(x, WIDTH), y, PEAK[clampi(_dither(value, x, y), 0, 3)])


static func _ridge() -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	for x in WIDTH:
		var top := int(156.0 + _wave(x, [[2, 9.0, 0.15], [5, 5.0, 0.6], [11, 1.6, 0.3]]))
		_column(image, x, top, RIDGE, 1.9, 46.0)
	# Sırt boyunca çam koruları
	for i in 120:
		var x := int(_noise(i, 1, 3) * WIDTH)
		if _wave(x, [[3, 1.0, 0.4], [7, 0.6, 0.1]]) < 0.1:
			continue
		var base := int(158.0 + _wave(x, [[2, 9.0, 0.15], [5, 5.0, 0.6], [11, 1.6, 0.3]]))
		_pine(image, Vector2i(x, base), 9 + int(_noise(i, 2, 5) * 11.0), RIDGE[0])
	return image


static func _steppe() -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	var shape := [[1, 5.0, 0.1], [3, 5.0, 0.45], [8, 1.5, 0.2]]
	for x in WIDTH:
		_column(image, x, int(181.0 + _wave(x, shape)), STEPPE, 1.6, 40.0)
	# Ufuktaki öbür obalar: kimi karanlık, kimi hâlâ yanıyor
	for yurt: Array in [[70, 15, true], [92, 12, false], [108, 16, false], [300, 13, false], [322, 17, true], [345, 12, false], [520, 14, false], [541, 16, true]]:
		var base := Vector2i(yurt[0], int(182.0 + _wave(yurt[0], shape)))
		_far_yurt(image, base, yurt[1], yurt[2])
	for x: int in [84, 133, 311, 360, 505, 560]:
		var base := int(182.0 + _wave(x, shape))
		for y in 18:
			image.set_pixel(x, base - y, STEPPE[0])
		for y in 5:
			image.set_pixel(x + 1, base - 16 + y, STEPPE[0])
	for i in 60:
		var x := int(_noise(i, 9, 7) * WIDTH)
		if _wave(x, [[2, 1.0, 0.75]]) > 0.4:
			_pine(image, Vector2i(x, int(183.0 + _wave(x, shape))), 14 + int(_noise(i, 3, 11) * 16.0), STEPPE[0])
	return image


## Sırtı hafif aydınlık, aşağı indikçe koyulaşan sütun.
static func _column(image: Image, x: int, top: int, ramp: Array[Color], light: float, fade: float) -> void:
	for y in range(top, SCREEN.y):
		image.set_pixel(x, y, ramp[clampi(_dither(light - (y - top) / fade * light, x, y), 0, ramp.size() - 1)])


static func _pine(image: Image, base: Vector2i, height: int, color: Color) -> void:
	for y in height:
		var half := int((height - y) * 0.26 * (0.65 + 0.35 * float((height - y) % 4) / 3.0))
		for x in range(-half, half + 1):
			image.set_pixel(posmod(base.x + x, WIDTH), base.y - y, color)


static func _far_yurt(image: Image, base: Vector2i, half: int, burning: bool) -> void:
	var height := int(half * 1.15)
	for y in height:
		var wall := int(half * 0.45)
		var width := half if y < wall else int(half * (1.0 - float(y - wall) / (height - wall) * 0.82))
		for x in range(-width, width + 1):
			var color := STEPPE[0]
			if burning and x > 0 and _noise(x + base.x, y, 13) > 0.35 + float(y) / height * 0.5 + absf(x - half * 0.5) / half * 0.5:
				color = FIRE[2 if y < 3 else 1 if y < wall else 0]
			image.set_pixel(posmod(base.x + x, WIDTH), base.y - y, color)
	if not burning:
		return
	for i in 46:
		# Yükselen duman
		var drift := base.x + int(half * 0.4 + i * 0.28 + sin(i * 0.23) * 3.0)
		for x in 1 + i / 9:
			if (drift + x + i) % 2 == 0 or i < 14:
				image.set_pixel(posmod(drift + x, WIDTH), base.y - height - i, Color(CLOUD[2], 0.75 - i * 0.014))
