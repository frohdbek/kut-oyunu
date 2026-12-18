extends "res://tools/environment/mountain_backdrop.gd"
## Bölge 5 arka planı: Tamu'nun kovuğu. Göğü yoktur; tavandan kara dişler iner, dipte kızıl bir ırmağın ışığı durur.

const CAVERN: Array[Color] = [
	Color("070406"), Color("0b0508"), Color("11070a"), Color("1a0a0c"), Color("290f0f"),
	Color("421611"), Color("662213"), Color("8f3417"),
]
const TEETH_FAR: Array[Color] = [Color("12070a"), Color("1a0a0d"), Color("260f10"), Color("3d1813")]
const TEETH_MIDDLE: Array[Color] = [Color("0b0507"), Color("11080a"), Color("190c0e"), Color("281211")]
const TEETH_NEAR: Array[Color] = [Color("060304"), Color("0a0507"), Color("100709"), Color("1a0b0c")]


static func images() -> Dictionary[String, Image]:
	return {
		tamu_sky = _cavern(),
		tamu_far = _jaws(TEETH_FAR, 168.0, 44.0, 2, 62),
		tamu_middle = _jaws(TEETH_MIDDLE, 200.0, 40.0, 3, 84),
		tamu_near = _recolored(_boulders(), CRAG_NEAR, TEETH_NEAR),
	}


static func _cavern() -> Image:
	var image := Image.create_empty(SCREEN.x, SCREEN.y, false, Image.FORMAT_RGBA8)
	for y in SCREEN.y:
		for x in SCREEN.x:
			var river := 176.0 + sin(x / float(SCREEN.x) * TAU * 1.5) * 7.0
			var value := 0.6 + 5.0 * exp(-pow((y - river) / 42.0, 2.0)) + 2.0 * exp(-pow((y - river) / 7.0, 2.0)) * (0.7 + 0.3 * sin(x * 0.07))
			image.set_pixel(x, y, _blend(CAVERN, clampf(value, 0.0, CAVERN.size() - 1.0)))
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
