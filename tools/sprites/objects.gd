extends RefCounted
## Tek karelik, elle çizilmiş küçük nesneler.

const Palette := preload("res://tools/sprites/palette.gd")

const ARROW := [
	".rr.............ee..",
	"..rR...........eEEe.",
	"BBBBBBBBBBBBBBBEEWWE",
	"..rR...........eEEe.",
	".rr.............ee..",
]
const COLORS := {
	r = Palette.CRIMSON[2], R = Palette.CRIMSON[3], B = Palette.BONE[2],
	e = Palette.EMBER[1], E = Palette.EMBER[2], W = Palette.EMBER[3],
}


static func images() -> Dictionary[String, Image]:
	return {arrow = _draw(ARROW)}


static func _draw(rows: Array) -> Image:
	var image := Image.create_empty(str(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in str(rows[y]).length():
			image.set_pixel(x, y, COLORS.get(str(rows[y])[x], Color.TRANSPARENT))
	return image
