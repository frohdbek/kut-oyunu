extends RefCounted
## Tek karelik küçük nesneler.

const Palette := preload("res://tools/sprites/palette.gd")

const ARROW := [
	".rr.............ee..",
	"..rR...........eEEe.",
	"BBBBBBBBBBBBBBBEEWWE",
	"..rR...........eEEe.",
	".rr.............ee..",
]
const LIGHT_STEPS := 7.0
const COLORS := {
	r = Palette.CRIMSON[2], R = Palette.CRIMSON[3], B = Palette.BONE[2],
	e = Palette.EMBER[1], E = Palette.EMBER[2], W = Palette.EMBER[3],
}


static func images() -> Dictionary[String, Image]:
	return {arrow = _draw(ARROW), light = _light(64)}


static func _draw(rows: Array) -> Image:
	var image := Image.create_empty(str(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in str(rows[y]).length():
			image.set_pixel(x, y, COLORS.get(str(rows[y])[x], Color.TRANSPARENT))
	return image


## Basamaklı yuvarlak ışık; sahnede toplamalı karışımla ve renklendirilerek kullanılır.
static func _light(radius: int) -> Image:
	var image := Image.create_empty(radius * 2, radius * 2, false, Image.FORMAT_RGBA8)
	for y in radius * 2:
		for x in radius * 2:
			var distance := Vector2(x + 0.5 - radius, y + 0.5 - radius).length() / radius
			var steps := ceilf((1.0 - distance) * LIGHT_STEPS)
			if steps > 0.0:
				image.set_pixel(x, y, Color(1, 1, 1, pow(steps / LIGHT_STEPS, 1.6)))
	return image
