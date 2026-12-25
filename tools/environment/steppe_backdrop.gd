extends RefCounted
## Bozkır geçitlerinin arka planı ve ufuktaki Bayterek.
## Kurgan Yazısı yıldızlı gecedir: göğü boydan boya Kuş Yolu (Samanyolu) keser, ufuk düz, kurgan tümsekleri seyrek.
## Ak Yazı sabahtır: altın ışık doğudan, sis alçakta, uzak sırtlar soluk.
## Gök ekrana sabittir; öbür katmanlar WIDTH pikselde bir dikişsiz tekrar eder. Bayterek ayrı, tek resimdir.

const Backdrop := preload("res://tools/environment/backdrop.gd")
const SCREEN := Vector2i(480, 270)
const WIDTH := 640

const NIGHT_SKY: Array[Color] = [
	Color("05070f"), Color("080b18"), Color("0c1022"), Color("10162c"), Color("161d36"), Color("1e2541"), Color("292e4b"),
]
const NIGHT_FAR: Array[Color] = [Color("0c0f1f"), Color("111528"), Color("171c33")]
const NIGHT_NEAR: Array[Color] = [Color("07080f"), Color("0b0d18"), Color("10131f")]
const MORNING_SKY: Array[Color] = [
	Color("5d6f8a"), Color("7486a0"), Color("8d9db1"), Color("a9b3bd"), Color("c4c2b8"), Color("d9c9a6"), Color("e8c98c"),
]
const MORNING_FAR: Array[Color] = [Color("6f7a8a"), Color("808a97"), Color("929aa3")]
const MORNING_NEAR: Array[Color] = [Color("3c4450"), Color("4a525d"), Color("5a616a")]
const DUSK_FAR: Array[Color] = [Color("8a7480"), Color("9a828a"), Color("ad9493")] ## Gün batımı: rengi saate göre sahnede koyulaşır (`BozkirSaati`)
const DUSK_NEAR: Array[Color] = [Color("4a3d48"), Color("5a4a50"), Color("6e5a59")]
const GOLD_SKY: Array[Color] = [
	Color("55668f"), Color("7680a0"), Color("9f94a5"), Color("c9a29b"), Color("e3ab86"), Color("eeb678"), Color("f6cd92"),
]
const RED_SKY: Array[Color] = [
	Color("25244a"), Color("3a2f5a"), Color("5c3a61"), Color("87465a"), Color("b8574a"), Color("dc7540"), Color("f0a04c"),
]
const DUSK_SUN: Array[Color] = [Color("f6a13f"), Color("fcc45a"), Color("ffe08c"), Color("fff3c4")]
const SUN: Array[Color] = [Color("f0d49a"), Color("f7e3b4"), Color("fff3d6")]
const TREE: Array[Color] = [Color("2a3040"), Color("3a4254"), Color("4d5669"), Color("68728a")]
const CROWN: Array[Color] = [Color("26303a"), Color("34424a"), Color("47595e"), Color("66807f")]
const CLOUD: Array[Color] = [Color("8d97a8"), Color("aab3c0"), Color("cfd4da")]


static func images() -> Dictionary[String, Image]:
	return {
		yazi_gece_sky = _night_sky(), yazi_gece_far = _hills(NIGHT_FAR, 176.0, 5, true), yazi_gece_near = _near(NIGHT_NEAR, 196.0, 21),
		yazi_sabah_sky = _morning_sky(), yazi_sabah_far = _hills(MORNING_FAR, 168.0, 7, false), yazi_sabah_near = _near(MORNING_NEAR, 192.0, 23),
		gun_batimi_far = _hills(DUSK_FAR, 172.0, 3, false), gun_batimi_near = _meadow(DUSK_NEAR, 194.0),
		gun_batimi_altin_sky = _dusk_sky(GOLD_SKY, 1.25, Color("fbe2a4"), Color("a98d92")), gun_batimi_kizil_sky = _dusk_sky(RED_SKY, 1.0, Color("f39a5a"), Color("6d3b5a")), gun_batimi_gunes = _low_sun(),
		bayterek = _bayterek(),
	}


static func _noise(x: float, y: float, salt: float) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453, 1.0)


## Kuş Yolu: ekranın sol altından sağ üstüne, doğuya uzanan parlak kuşak.
static func _band(x: float, y: float) -> float:
	var along := Vector2(x - 40.0, y - 230.0).dot(Vector2(0.83, -0.56))
	var across := Vector2(x - 40.0, y - 230.0).dot(Vector2(0.56, 0.83))
	var wobble := sin(along * 0.03) * 8.0 + sin(along * 0.011 + 1.3) * 12.0
	return maxf(0.0, 1.0 - absf(across - wobble) / (26.0 + along * 0.05))


static func _night_sky() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var height := clampf(y / 190.0, 0.0, 1.0)
			var band := _band(x, y)
			# Kuşağın ortasında koyu toz yarığı
			var rift := maxf(0.0, 1.0 - absf(Vector2(x - 40.0, y - 230.0).dot(Vector2(0.56, 0.83)) - sin(x * 0.02) * 4.0) / 5.0) * band
			var value := height * (NIGHT_SKY.size() - 1.0) * 0.8 + band * 3.2 - rift * 2.0
			var sky := Backdrop._blend(NIGHT_SKY, value)
			image.set_pixel(x, y, sky.lerp(Color("5a5f8c"), band * band * 0.45 * (1.0 - rift)))
	var random := RandomNumberGenerator.new()
	random.seed = 31
	for i in 2000:
		var at := Vector2i(random.randi_range(1, SCREEN.x - 2), random.randi_range(1, 180))
		var band := _band(at.x, at.y)
		if random.randf() > 0.3 + band * 0.7:
			continue
		var glow := random.randf() * (1.0 - at.y / 230.0) * (0.5 + band)
		image.set_pixelv(at, image.get_pixelv(at).lerp(Color("e6e9f5"), clampf(glow, 0.0, 1.0)))
		if i % 37 == 0:
			for side: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				image.set_pixelv(at + side, image.get_pixelv(at + side).lerp(Color("8c95bd"), 0.6))
			image.set_pixelv(at, Color("f6f7fc"))
	Backdrop._moon(image)
	return image


static func _morning_sky() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	var sun := Vector2(400, 150)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var height := clampf(y / 200.0, 0.0, 1.0)
			var value := height * height * (MORNING_SKY.size() - 1.0)
			value += maxf(0.0, 1.0 - Vector2(x, y).distance_to(sun) / 220.0) * 1.6
			image.set_pixel(x, y, Backdrop._blend(MORNING_SKY, value))
	# Alçak güneş sisin ardında
	for y in range(int(sun.y) - 14, int(sun.y) + 15):
		for x in range(int(sun.x) - 14, int(sun.x) + 15):
			var distance := Vector2(x, y).distance_to(sun)
			if distance < 13.0:
				var tone := 2 if distance < 8.0 else 1 if distance < 11.0 else 0
				image.set_pixel(x, y, image.get_pixel(x, y).lerp(SUN[tone], 0.85))
	# İnce bulut çizgileri
	for strip: Array in [[30, 60, 200], [230, 42, 170], [120, 96, 240], [330, 80, 140]]:
		for i in int(strip[2]):
			var x: int = strip[0] + i
			if x >= SCREEN.x:
				continue
			var thick := int(sin(float(i) / strip[2] * PI) * 2.5)
			for dy in range(-thick, thick + 1):
				var at := Vector2i(x, strip[1] + dy)
				image.set_pixelv(at, image.get_pixelv(at).lerp(CLOUD[1 if dy < 0 else 0], 0.45))
	return image


## Uzak ufuk: alçak sırtlar ve seyrek kurgan tümsekleri.
static func _hills(ramp: Array[Color], base: float, salt: int, kurgans: bool) -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	var shape := [[1, 7.0, 0.1 + salt * 0.03], [3, 4.0, 0.45], [7, 1.5, 0.2]]
	for x in WIDTH:
		var top := base + Backdrop._wave(x, shape)
		if kurgans:
			for mound: Array in [[90, 22, 7], [270, 30, 10], [300, 14, 4], [470, 24, 8], [590, 18, 5]]:
				var offset: float = absf(x - mound[0])
				if offset < mound[1]:
					top -= mound[2] * (1.0 - pow(offset / mound[1], 2.0))
		Backdrop._column(image, x, int(top), ramp, 1.8, 50.0)
	return image


## Yakın bozkır: dalgalı yer, balbal dizileri, yalnız ağaçlar, ıssız çadırlar.
static func _near(ramp: Array[Color], base: float, salt: int) -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	var shape := [[2, 5.0, 0.3], [5, 2.5, 0.7 + salt * 0.01], [11, 1.0, 0.1]]
	for x in WIDTH:
		Backdrop._column(image, x, int(base + Backdrop._wave(x, shape)), ramp, 1.4, 34.0)
	var dark := ramp[0]
	# Balbal dizileri: doğuya bakan taşlar
	for row: Array in [[40, 9], [380, 12]]:
		for i in int(row[1]):
			var x: int = row[0] + i * 6
			var ground := int(base + Backdrop._wave(x, shape))
			var height := 5 + int(_noise(x, i, salt) * 3.0)
			for y in height:
				for dx in range(0, 2 + int(y > height - 2)):
					image.set_pixel(posmod(x + dx, WIDTH), ground - y, dark)
	# Yalnız ağaçlar
	for tree: Array in [[220, 18], [520, 14]]:
		var ground := int(base + Backdrop._wave(tree[0], shape))
		for y in int(tree[1]):
			image.set_pixel(tree[0], ground - y, dark)
		for i in 40:
			var angle := _noise(i, tree[0], salt) * TAU
			var reach: float = _noise(i, 3, tree[0]) * tree[1] * 0.45
			image.set_pixel(posmod(tree[0] + int(cos(angle) * reach * 1.4), WIDTH), ground - int(tree[1]) + int(sin(angle) * reach * 0.7), dark)
	# Issız çadırlar
	for yurt: Array in [[130, 9], [150, 7], [600, 8]]:
		var ground := int(base + Backdrop._wave(yurt[0], shape))
		var half: int = yurt[1]
		for y in int(half * 1.1):
			var width := half if y < half * 0.45 else int(half * (1.0 - (y - half * 0.45) / (half * 0.65) * 0.8))
			for dx in range(-width, width + 1):
				image.set_pixel(posmod(yurt[0] + dx, WIDTH), ground - y, dark)
	return image


## Gün batımı: ışık batıdan, sol alttan yayılır; alttan aydınlanan ince bulut şeritleri. Güneş ayrı resimdir, alçalır.
static func _dusk_sky(ramp: Array[Color], power: float, lit: Color, shaded: Color) -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	var glow := Vector2(120, 178)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var value := pow(clampf(y / 182.0, 0.0, 1.0), power) * (ramp.size() - 1.0) * 0.86
			value += maxf(0.0, 1.0 - (Vector2(x, y) - glow).length() / 330.0) * 1.7 - 0.25
			image.set_pixel(x, y, Backdrop._blend(ramp, value))
	for strip: Array in [[-40, 34, 230, 4], [150, 52, 210, 3], [300, 30, 220, 5], [20, 74, 170, 3], [210, 88, 240, 4], [-20, 112, 190, 3], [330, 116, 170, 3], [120, 132, 200, 2]]:
		for i in int(strip[2]):
			var x: int = strip[0] + i
			if x < 0 or x >= SCREEN.x:
				continue
			var body := sin(float(i) / strip[2] * PI)
			var thick: float = body * strip[3] * (0.7 + 0.5 * sin(i * 0.11 + strip[1])) + sin(i * 0.37) * 0.8
			for dy in range(-int(maxf(thick, 0.0)), int(maxf(thick * 0.6, 0.0)) + 1):
				var at := Vector2i(x, strip[1] + dy)
				var tone := lit if dy >= int(thick * 0.2) else shaded
				image.set_pixelv(at, image.get_pixelv(at).lerp(tone, 0.55 * minf(body * 2.0, 1.0)))
	return image


static func _low_sun() -> Image:
	var image := Image.create_empty(96, 96, false, Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var distance := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(48, 48))
			if distance < 19.0:
				image.set_pixel(x, y, DUSK_SUN[3 if distance < 11.0 else 2 if distance < 16.0 else 1])
			elif distance < 46.0:
				image.set_pixel(x, y, Color(DUSK_SUN[0], pow(1.0 - (distance - 19.0) / 27.0, 2.0) * 0.5))
	return image


## Gün batımının yakın bozkırı: dalgalı otluk, seyrek ağaç kümeleri. Issız çadır da taş dizisi de yoktur.
static func _meadow(ramp: Array[Color], base: float) -> Image:
	var image := Image.create_empty(WIDTH, SCREEN.y, false, Image.FORMAT_RGBA8)
	var shape := [[1, 5.0, 0.62], [3, 4.0, 0.1], [7, 1.6, 0.4]]
	for x in WIDTH:
		Backdrop._column(image, x, int(base + Backdrop._wave(x, shape)), ramp, 1.5, 40.0)
	for tree: Array in [[70, 13], [79, 9], [262, 16], [430, 11], [441, 15], [450, 8], [590, 12]]:
		var ground := int(base + Backdrop._wave(tree[0], shape))
		var tall: int = tree[1]
		for y in tall:
			image.set_pixel(tree[0], ground - y, ramp[0])
		for i in tall * 7:
			var angle := _noise(i, tree[0], 3) * TAU
			var reach: float = sqrt(_noise(i, 5, tree[0])) * tall * 0.42
			var at := Vector2i(posmod(tree[0] + int(cos(angle) * reach * 1.25), WIDTH), ground - tall + int(sin(angle) * reach * 0.8))
			image.set_pixelv(at, ramp[1] if cos(angle) > 0.5 and sin(angle) < 0.2 else ramp[0])
	for i in 150: # Sırtın üstünde ot püskülleri
		var x := int(_noise(i, 8, 1) * WIDTH)
		var ground := int(base + Backdrop._wave(x, shape))
		for y in 1 + int(_noise(i, 2, 7) * 2.5):
			image.set_pixel(x, ground - y, ramp[1])
	return image


## Bayterek: kökleri yayılmış dev gövde, bulutlara karışan taç. Ayağı resmin altındadır (160, 540).
## Rengi gece ve sabah için sahnede modulate ile ayarlanır.
static func _bayterek() -> Image:
	var size := Vector2i(320, 540)
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var foot := Vector2(160, 540)
	# Gövde: aşağıda geniş, yukarı daralır; ışık sağdan
	for y in range(150, size.y):
		var t := (size.y - y) / 380.0
		var half := lerpf(46.0, 20.0, pow(t, 0.7)) + maxf(0.0, 1.0 - t * 7.0) * 70.0 * (1.0 - t * 7.0)
		var lean := sin(t * 2.4) * 6.0
		for x in range(int(foot.x + lean - half), int(foot.x + lean + half) + 1):
			var across := (x - foot.x - lean) / half
			var groove := sin(x * 0.55 + y * 0.03) * 0.3 + _noise(x / 3.0, y / 9.0, 3) * 0.3
			var value := 1.1 + across * 1.2 + groove
			image.set_pixel(x, y, TREE[clampi(Backdrop._dither(value, x, y), 0, 3)])
	# Dallar: gövdeden göğe açılır
	for branch: Array in [[Vector2(160, 250), Vector2(40, 170), 11.0], [Vector2(162, 240), Vector2(285, 160), 11.0],
			[Vector2(158, 215), Vector2(80, 110), 8.0], [Vector2(164, 210), Vector2(240, 100), 8.0], [Vector2(160, 190), Vector2(130, 60), 7.0],
			[Vector2(162, 190), Vector2(196, 56), 7.0], [Vector2(160, 230), Vector2(20, 210), 6.0], [Vector2(162, 228), Vector2(300, 205), 6.0]]:
		var from: Vector2 = branch[0]
		var to: Vector2 = branch[1]
		for i in 120:
			var t := i / 119.0
			var at := from.lerp(to, t) + Vector2(0, -sin(t * PI) * 14.0)
			var radius: float = lerpf(branch[2], 1.5, t)
			for dy in range(-int(radius), int(radius) + 1):
				for dx in range(-int(radius), int(radius) + 1):
					if Vector2(dx, dy).length() <= radius:
						var p := Vector2i(at) + Vector2i(dx, dy)
						if Rect2i(Vector2i.ZERO, size).has_point(p):
							image.set_pixelv(p, TREE[1 if dx < 0 else 2])
	# Taç: iç içe yaprak kümeleri, üstte buluta karışır
	var random := RandomNumberGenerator.new()
	random.seed = 77
	for i in 160:
		var center := Vector2(random.randf_range(8, 312), random.randf_range(30, 200))
		if pow((center.x - 160.0) / 150.0, 2.0) + pow((center.y - 125.0) / 80.0, 2.0) > 1.0 or random.randf() < 0.35:
			continue
		var radius := random.randf_range(10.0, 24.0)
		for y in range(int(center.y - radius), int(center.y + radius)):
			for x in range(int(center.x - radius), int(center.x + radius)):
				var offset := (Vector2(x, y) - center) / radius
				var edge := offset.length() + (_noise(x / 2.0, y / 2.0, i) - 0.5) * 0.35
				if edge > 1.0 or not Rect2i(Vector2i.ZERO, size).has_point(Vector2i(x, y)):
					continue
				var value := 1.4 + offset.dot(Vector2(0.6, -0.8)) * 1.3 + (_noise(x, y, 9) - 0.5) * 0.6
				image.set_pixel(x, y, CROWN[clampi(Backdrop._dither(value, x, y), 0, 3)])
	# Kökler: ufka yayılan kalın kollar
	for root: Array in [[-1.0, 150.0, 10.0], [1.0, 150.0, 10.0], [-1.0, 90.0, 6.0], [1.0, 100.0, 7.0]]:
		for i in int(root[1]):
			var t := i / float(root[1])
			var at := foot + Vector2(root[0] * (30.0 + i), -lerpf(26.0, 2.0, pow(t, 0.5)))
			var radius: float = lerpf(root[2], 1.0, t)
			for dy in range(-int(radius), int(radius) + 1):
				var p := Vector2i(at) + Vector2i(0, dy)
				if Rect2i(Vector2i.ZERO, size).has_point(p):
					image.set_pixelv(p, TREE[1 if dy < 0 else 0])
	return image
