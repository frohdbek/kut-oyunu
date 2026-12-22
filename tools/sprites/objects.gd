extends RefCounted
## Tek karelik küçük nesneler.

const Palette := preload("res://tools/sprites/palette.gd")

static func images() -> Dictionary[String, Image]:
	return {light = _light(64)}


## Kenara doğru yumuşakça sönen yuvarlak ışık; sahnede toplamalı karışımla ve renklendirilerek kullanılır.
static func _light(radius: int) -> Image:
	var image := Image.create_empty(radius * 2, radius * 2, false, Image.FORMAT_RGBA8)
	for y in radius * 2:
		for x in radius * 2:
			var distance := Vector2(x + 0.5 - radius, y + 0.5 - radius).length() / radius
			var near := 1.0 - distance
			if near > 0.0:
				image.set_pixel(x, y, Color(1, 1, 1, pow(near, 1.45)))
	return image
