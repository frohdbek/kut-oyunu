extends "res://tools/environment/steppe_backdrop.gd"
## Gün batımı bölümünün ufku: karlı dağ, dağın eteği ve eteğe oturan sağlam oba, önlerinden geçen orta sırt.
## Işık soldan, batıdaki alçak güneşten gelir. Dağ ve etek tekrar etmez; `BozkirSaati` uzaklığa göre küçültüp sağa iter.

const ROCK: Array[Color] = [Color("5d4f63"), Color("75636f"), Color("957f7f"), Color("bfa391"), Color("e6cfae")]
const SNOW: Array[Color] = [Color("9f92a3"), Color("c9b9b8"), Color("f6e9d2")]
const SLOPE: Array[Color] = [Color("4c4047"), Color("65544f"), Color("857054"), Color("a98f5f"), Color("c9ad72")]
const FELT: Array[Color] = [Color("4a3b44"), Color("80675f"), Color("c9ae93"), Color("fff0cf")]
const MOUND: Array[Color] = [Color("231d28"), Color("2f2730"), Color("40343a")]
const MASSIF := Vector2i(720, 170)
const SKIRT := Vector2i(640, 190)
const WOOD := Vector2i(560, 300) ## Nöbet yerinin batısındaki orman; tabanı y 292, sağ kenarı seyrekleşir
const WOOD_BACK: Array[Color] = [Color("0b0d14"), Color("12161d"), Color("1b2228"), Color("29332f")]
const WOOD_NEAR: Array[Color] = [Color("05060b"), Color("0a0d13"), Color("121920"), Color("22302f")]
const MIDDLE := Vector2i(1280, 270)
## Doruklar: x, yükseklik, sol ve sağ yamacın eğimi
const PEAKS: Array[Vector4] = [Vector4(70, 34, 0.5, 0.42), Vector4(150, 62, 0.6, 0.5), Vector4(232, 84, 0.72, 0.62), Vector4(318, 128, 0.86, 0.8),
		Vector4(372, 104, 0.8, 0.62), Vector4(452, 116, 0.78, 0.7), Vector4(536, 74, 0.6, 0.55), Vector4(612, 50, 0.5, 0.45), Vector4(668, 28, 0.4, 0.4)]
## Çadırlar: x, sırttan aşağıda oluşu, yarı genişlik. Arkadakiler küçük, öndekiler büyüktür.
const YURTS: Array[Vector3] = [Vector3(212, 6, 6), Vector3(243, 4, 7), Vector3(268, 7, 7), Vector3(352, 5, 7), Vector3(381, 6, 8), Vector3(414, 7, 6),
		Vector3(186, 15, 8), Vector3(226, 16, 10), Vector3(284, 19, 11), Vector3(364, 18, 11), Vector3(402, 17, 9), Vector3(440, 15, 8),
		Vector3(200, 30, 12), Vector3(252, 33, 14), Vector3(330, 36, 15), Vector3(386, 33, 13), Vector3(428, 28, 11)]


static func images() -> Dictionary[String, Image]:
	return {gb_dag = _massif(), gb_etek = _skirt(), gb_orta = _middle(), gb_orman = _forest(false), gb_orman_on = _forest(true)}


static func _soft_noise(x: float, salt: float) -> float:
	var i := floorf(x)
	var t := x - i
	return lerpf(_noise(i, 3.0, salt), _noise(i + 1.0, 3.0, salt), t * t * (3.0 - 2.0 * t)) * 2.0 - 1.0


static func _shade(ramp: Array[Color], value: float, x: int, y: int) -> Color:
	return ramp[clampi(Backdrop._dither(value, x, y), 0, ramp.size() - 1)]


## Bu sütunda en yüksek dağın yüzeyi (y) ve doruğundan yatay uzaklık.
static func _peak(x: float) -> Vector2:
	var result := Vector2(INF, 0.0)
	var jag := _soft_noise(x / 15.0, 1.0) * 6.0 + _soft_noise(x / 5.0, 2.0) * 2.6
	for peak in PEAKS:
		var from := x - peak.x
		var here := 160.0 - peak.y + pow(absf(from), 0.95) * (peak.z if from < 0.0 else peak.w) + jag * minf(absf(from) / 14.0, 1.0)
		if here < result.x:
			result = Vector2(here, from)
	return result


static func _massif() -> Image:
	var image := Image.create_empty(MASSIF.x, MASSIF.y, false, Image.FORMAT_RGBA8)
	for x in MASSIF.x:
		var top: float = _peak(x).x
		for y in range(maxi(int(top), 0), MASSIF.y):
			var deep := y - top
			# Doruktan inen sırt çizgisi dümdüz değil, kıvrılarak iner
			var side: float = _peak(x + _soft_noise(y / 19.0, 12.0) * minf(deep, 50.0) * 0.55 + _soft_noise(y / 6.0, 13.0) * minf(deep, 20.0) * 0.22 - deep * 0.16).y
			# Yamaçlardan inen sırtlar: her biri bir yanı aydınlık, öbür yanı gölgede bırakır
			var spur := _soft_noise((x + clampf(side, -40.0, 40.0) * deep * 0.006) / 11.0, 5.0)
			var value := 2.1 - clampf(side / 5.0, -1.0, 1.0) * 0.75 + spur * 1.25 - deep * 0.012
			if deep < 1.5:
				value += 0.8
			var snow := (160.0 - y) - 82.0 + spur * 13.0 - absf(side) * 0.25
			var color := _shade(SNOW, 1.35 - clampf(side / 4.0, -1.0, 1.0) * 0.7 + spur * 0.8, x, y) if snow > 0.0 else _shade(ROCK, value, x, y)
			color.a = 1.0 - smoothstep(118.0, 166.0, y) # Eteği pusa karışır
			color.a *= smoothstep(0.0, 60.0, x) * smoothstep(0.0, 60.0, MASSIF.x - 1 - x)
			image.set_pixel(x, y, color)
	return image


## Eteğin sırtı; iki ucu ufkun altına iner, bu yüzden oba hiçbir uzaklıkta havada kalmaz.
static func _crest(x: float) -> float:
	var away := (x - 318.0) / 320.0
	return 44.0 + 118.0 * pow(absf(away), 1.75) + _soft_noise(x / 46.0, 7.0) * 5.0 + _soft_noise(x / 17.0, 8.0) * 1.6


static func _skirt() -> Image:
	var image := Image.create_empty(SKIRT.x, SKIRT.y, false, Image.FORMAT_RGBA8)
	for x in SKIRT.x:
		var top := _crest(x)
		for y in range(int(top), SKIRT.y):
			var deep := y - top
			var lay := _soft_noise((x + deep * 1.4) / 34.0, 9.0) + _soft_noise((x - deep * 2.0) / 13.0, 10.0) * 0.5
			var value := 3.0 - minf(deep, 70.0) * 0.022 + lay * 0.85 - smoothstep(300.0, 560.0, x) * 0.9
			if deep < 1.6:
				value += 0.9
			image.set_pixel(x, y, _shade(SLOPE, value, x, y))
	# Obaya çıkan patika
	for i in 260:
		var t := i / 259.0
		var x := 318.0 + sin(t * 5.2) * lerpf(10.0, 46.0, t) - t * 26.0
		var y := _crest(x) + 12.0 + t * 90.0
		for j in int(1.0 + t * 4.0):
			if int(x) + j < SKIRT.x and int(y) < SKIRT.y:
				image.set_pixel(int(x) + j, int(y), SLOPE[4])
	for yurt in YURTS:
		_yurt(image, Vector2(yurt.x, _crest(yurt.x) + yurt.y), yurt.z)
	# Ağıl ve sürü
	for i in 34:
		var at := Vector2(468 + cos(i / 34.0 * TAU) * 21.0, _crest(468) + 21 + sin(i / 34.0 * TAU) * 5.0)
		for j in 4:
			image.set_pixelv(Vector2i(at) - Vector2i(0, j), SLOPE[0])
	for i in 12:
		var at := Vector2i(int(454 + _noise(i, 1, 3) * 28.0), int(_crest(468) + 19 + _noise(i, 2, 3) * 5.0))
		image.fill_rect(Rect2i(at, Vector2i(3, 2)), FELT[2 + i % 2])
	for i in 16: # Yamaçta otlayanlar
		var x := 120.0 + _noise(i, 4, 3) * 70.0
		image.fill_rect(Rect2i(int(x), int(_crest(x) + 12 + _noise(i, 5, 3) * 26.0), 3, 2), SLOPE[0 if i % 3 else 1])
	return image


## Keçe çadır: gölgesi yamaca düşer, etekleri otun içinde kalır.
static func _yurt(image: Image, foot: Vector2, half: float) -> void:
	var wall := half * 0.62
	var dome := half * 0.72
	for x in range(int(-half * 0.6), int(half * 2.7)): # Batan güneşin uzun gölgesi, sağa
		for y in range(-1, int(half * 0.22) + 1):
			var at := Vector2i(foot) + Vector2i(x, y)
			if Rect2i(Vector2i.ZERO, SKIRT).has_point(at) and image.get_pixelv(at).a > 0.5:
				image.set_pixelv(at, SLOPE[0 if x < half * 1.6 else 1])
	for x in range(int(-half), int(half) + 1):
		var across := x / half
		var high := wall + dome * sqrt(maxf(0.0, 1.0 - pow(absf(across) * 0.96, 2.3)))
		for y in range(int(-high), 1):
			var value := 2.7 - (across + 1.0) * 1.25
			if -y > wall:
				value += 0.45
			elif -y > wall - 1.2:
				value -= 1.3 # Kuşak
			if half > 7.5: # Kenar çizgisi: çadır alacakaranlıkta da yamaçtan ayrılır
				if absf(across) > 0.94 or across > 0.0 and y < int(-high) + 1:
					value = 0.0
				elif y < int(-high) + 2:
					value = 3.2
			image.set_pixelv(Vector2i(foot) + Vector2i(x, y), _shade(FELT, value, x + int(foot.x), y + int(foot.y)))
	var door := maxi(int(half * 0.16), 1)
	image.fill_rect(Rect2i(int(foot.x) - door, int(foot.y - wall * 0.8), door * 2, int(wall * 0.8) + 1), FELT[0])
	image.fill_rect(Rect2i(int(foot.x) - 1, int(foot.y - wall - dome - 1), 3, 2), FELT[0]) # Tündük
	for i in int(half * 2.2): # Dibindeki ot
		image.set_pixelv(Vector2i(foot) + Vector2i(int(i - half * 1.1), 0 if i % 3 else -1), SLOPE[1 + i % 2])


## Yolun hemen ardındaki orta sırt: seyrek tümsekler, çalı ve tek tük taş. Hızlı akar, uzaklık duygusunu o verir.
static func _middle() -> Image:
	var image := Image.create_empty(MIDDLE.x, MIDDLE.y, false, Image.FORMAT_RGBA8)
	for x in MIDDLE.x:
		var turn := x / float(MIDDLE.x) * TAU
		var top := 214.0 + sin(turn * 2.0 + 0.6) * 5.0 + sin(turn * 5.0) * 3.0 + sin(turn * 13.0 + 1.0) * 1.2
		var tuft := int(_noise(x / 3, 1.0, 13.0) * 4.0)
		for y in range(int(top) - tuft, MIDDLE.y):
			image.set_pixel(x, y, _shade(MOUND, 2.2 - (y - top) * 0.09 + (0.6 if y < top else 0.0), x, y))
	for i in 9:
		var x := int((i + _noise(i, 5, 17) * 0.8) * MIDDLE.x / 9.0)
		var root := 216
		if i % 3 == 0: # Yatık taş
			for y in 13:
				for j in range(-4 + y / 5, 5 - y / 4):
					image.set_pixel(posmod(x + j + y / 5, MIDDLE.x), root - y, MOUND[2 if j < 0 else 1])
		else: # Çalı
			for j in 70:
				var lean := (_noise(j, i, 19) - 0.5) * 2.2
				var tall := 5.0 + _noise(j, i, 23) * 13.0
				for k in int(tall):
					image.set_pixel(posmod(int(x + (j % 14) - 7 + lean * k * 0.4), MIDDLE.x), root - k, MOUND[0 if k < tall * 0.7 else 1])
	return image


## Sık çam ormanı: arkada kapkara dip, önünde üç sıra gövde ve sarkık dal. `is_front` alp'in önünden geçen seyrek sıradır.
static func _forest(is_front: bool) -> Image:
	var image := Image.create_empty(WOOD.x, WOOD.y, false, Image.FORMAT_RGBA8)
	if is_front:
		for i in 7:
			_spruce(image, 18.0 + i * 52.0 + _noise(i, 1, 61) * 24.0, 300.0, 290.0, 9.0 + _noise(i, 2, 61) * 4.0, WOOD_NEAR, i + 40, 0.42)
		for i in 260: # Dipteki eğrelti ve kuru dal
			var x := _noise(i, 3, 61) * 400.0
			for k in int(6 + _noise(i, 4, 61) * 22.0):
				_put(image, int(x + k * (_noise(i, 5, 61) - 0.5) * 1.8), 299 - k, WOOD_NEAR[0 if i % 4 else 1])
		return image
	for x in 470: # Dip: gövdelerin arası görünmez
		var top := 26.0 + _soft_noise(x / 23.0, 21.0) * 16.0 + _soft_noise(x / 6.0, 22.0) * 7.0 + pow(maxf(x - 330.0, 0.0) / 140.0, 2.0) * 190.0
		for y in range(maxi(int(top), 0), WOOD.y):
			image.set_pixel(x, y, WOOD_NEAR[0].lerp(WOOD_BACK[1], clampf((x - 250.0) / 220.0, 0.0, 1.0) * 0.7))
	for row in 3:
		var ramp: Array[Color] = WOOD_BACK if row < 2 else WOOD_NEAR
		var trees: int = [22, 17, 11][row]
		for i in trees:
			var x := (i + _noise(i, row, 31) * 0.9) * (500.0 + row * 14.0) / trees
			var tall := lerpf(272.0, 120.0, clampf((x - 330.0) / 190.0, 0.0, 1.0)) * (0.86 + _noise(i, row, 33) * 0.2)
			_spruce(image, x, 286.0 + row * 4.0, tall, 3.0 + row * 1.8 + _noise(i, row, 35) * 2.0, ramp, i + row * 50, 0.16)
	for i in 420: # Orman kenarının çalısı
		var x := _noise(i, 6, 37) * 520.0
		for k in int(3 + _noise(i, 7, 37) * 15.0):
			_put(image, int(x + k * (_noise(i, 8, 37) - 0.5) * 1.6), 294 - k, WOOD_NEAR[1 if i % 3 else 2])
	return image


static func _put(image: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, color)


## Ladin: aşağıdan yukarı daralan, dalları sarkık. Ateşe bakan sağ yanı biraz ışık tutar. `bare`: dipte dalsız kalan pay.
static func _spruce(image: Image, x: float, foot: float, tall: float, trunk: float, ramp: Array[Color], salt: int, bare: float) -> void:
	for y in int(tall * 0.97):
		var t := y / tall
		var half := trunk * 0.5 * (1.0 - t * 0.75)
		for dx in range(-ceili(half), ceili(half) + 1):
			_put(image, int(x) + dx, int(foot) - y, _shade(ramp, 1.0 + dx / half * 0.9 + _noise(dx, y / 5, salt) * 0.8 - 0.3, dx + int(x), y))
	var tiers := int(tall / 13.0)
	for i in tiers:
		var t := lerpf(bare, 1.0, i / float(tiers - 1))
		var reach := trunk * 0.6 + (1.0 - t) * tall * 0.17 * (0.75 + _noise(i, salt, 41) * 0.5) + 4.0 * (1.0 - t) + 1.0
		for side: int in [-1, 1]:
			var y := foot - t * tall + _noise(i, salt + side, 43) * 7.0
			for d in int(reach):
				var along := d / reach
				var droop := y + along * along * 13.0 + along * 4.0
				for k in int(3.0 + (1.0 - along) * 7.0 + _noise(d, i + salt, 47) * 6.0):
					_put(image, int(x) + side * d, int(droop) + k, _shade(ramp, 1.5 - k * 0.22 + side * 0.5 * along, int(x) + d, int(droop) + k))
