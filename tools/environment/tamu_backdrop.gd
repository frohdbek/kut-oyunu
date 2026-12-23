extends "res://tools/environment/mountain_backdrop.gd"
## Bölge 5 arka planı: Tamu'nun kovuğu. Göğü yoktur; tavandan kara dişler iner, dipte kızıl bir ırmağın ışığı durur.

const CAVERN: Array[Color] = [
	Color("070406"), Color("0b0508"), Color("11070a"), Color("1a0a0c"), Color("290f0f"),
	Color("4a1812"), Color("742714"), Color("a8431a"), Color("de7a2c"),
]
const TEETH_FAR: Array[Color] = [Color("230d0e"), Color("33120f"), Color("4a1a13"), Color("7a2e18")]
const TEETH_MIDDLE: Array[Color] = [Color("12080a"), Color("1b0b0d"), Color("291111"), Color("4a1c14")]
const FALLS: Array[Vector3] = [Vector3(74, 58, 4.5), Vector3(214, 96, 2.5), Vector3(338, 40, 6.0), Vector3(436, 84, 3.0)] ## Uzak ateş ırmakları: x, döküldüğü y, yarı genişlik
const TEETH_NEAR: Array[Color] = [Color("060304"), Color("0a0507"), Color("100709"), Color("1a0b0c")]


static func images() -> Dictionary[String, Image]:
	return {
		tamu_sky = _cavern(),
		tamu_far = _jaws(TEETH_FAR, 168.0, 44.0, 2, 62),
		tamu_middle = _chains(_jaws(TEETH_MIDDLE, 200.0, 40.0, 3, 84), TEETH_MIDDLE[0], TEETH_MIDDLE[3], 5, 7),
		tamu_near = _recolored(_boulders(), CRAG_NEAR, TEETH_NEAR),
	}


static func _cavern() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var river := 176.0 + sin(x / float(SCREEN.x) * TAU * 1.5) * 7.0
			var value := 0.6 + 5.0 * exp(-pow((y - river) / 42.0, 2.0)) + 2.0 * exp(-pow((y - river) / 7.0, 2.0)) * (0.7 + 0.3 * sin(x * 0.07))
			value += _billow(x, y) * 0.9 * exp(-pow((y - 120.0) / 80.0, 2.0)) # Kızıl duman
			for fall in FALLS:
				var away := absf(x - fall.x - sin(y * 0.05 + fall.x) * 1.5)
				if y > fall.y and y < river:
					var pour := smoothstep(0.0, 14.0, y - fall.y)
					value += 3.2 * exp(-away / (fall.z * 5.0)) * pour
					if away < fall.z:
						value = 6.2 + sin(y * 0.4 + x * 2.0) * 0.5 + (0.6 if away < fall.z * 0.4 else 0.0)
			image.set_pixel(x, y, _blend(CAVERN, clampf(value, 0.0, CAVERN.size() - 1.0)))
	return image


static func _billow(x: float, y: float) -> float:
	return (sin(x * 0.026 + sin(y * 0.06) * 1.7) + sin(x * 0.051 - y * 0.04 + 1.3) * 0.6 + sin(x * 0.013 + y * 0.09 + 4.0) * 0.5) / 2.1


## Tavandan sarkan zincirler; ucunda kanca durur.
static func _chains(image: Image, color: Color, lit: Color, salt: int, count: int) -> Image:
	for i in count:
		var x := int((i + _noise(i, salt, 81) * 0.8) * WIDTH / count)
		var length := int(90.0 + _noise(i, salt, 83) * 70.0)
		for y in length:
			var link := y % 7
			for side in ([-1, 1] if link in [1, 2, 3, 4] else [0]):
				image.set_pixel(posmod(x + side, WIDTH), y, lit if side == 1 and link == 2 else color)
		for step in 9:
			var turn := Vector2.from_angle(-0.4 + step * 0.42) * 4.0
			image.set_pixel(posmod(x + int(turn.x), WIDTH), length + 3 + int(turn.y), color)
	return image


## Altta sırtlar, üstte aynı sırtın ters çevrilmişi: uzaktan bir ağzın dişleri.
static func _jaws(ramp: Array[Color], base: float, rise: float, salt: int, roof: int) -> Image:
	var image := _crags(ramp, base, rise, salt)
	var teeth := _crags(ramp, float(SCREEN.y - roof), rise * 1.3, salt + 1)
	teeth.flip_y()
	for y in SCREEN.y:
		for x in WIDTH:
			var color := teeth.get_pixel(x, y)
			if color.a > 0.0:
				image.set_pixel(x, y, color)
	return image


static func _recolored(image: Image, from: Array[Color], to: Array[Color]) -> Image:
	for y in image.get_height():
		for x in image.get_width():
			var color := image.get_pixel(x, y)
			for i in from.size():
				if color.a > 0.0 and color.is_equal_approx(from[i]):
					image.set_pixel(x, y, to[i])
					break
	return image
