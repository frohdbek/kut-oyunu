extends "res://tools/sprites/alp_govde.gd"
## Alp'in bedeninden ayrılan kutu: aynı siluet, gök renginde; belden aşağısı dumana dönüşür.

const FADE_START := -20.0 ## Bedenin dağılmaya başladığı yükseklik
const WHITE := Color("eefaff")


func _init() -> void:
	is_lit = false


func animations() -> Dictionary:
	var hover := pose({
		hip = Vector2(0, -22), lean = 6.0, near_foot = Vector2(-5, -3), far_foot = Vector2(2, -2), near_toe = 60.0, far_toe = 60.0,
		hand = Vector2(-4, 10), far_hand = Vector2(7, 8), no_blade = true, no_shield = true, airborne = true, wave = 0.0,
	})
	var dash := pose({hip = Vector2(-4, -23), lean = 38.0, head = -20.0, near_foot = Vector2(-18, -6), far_foot = Vector2(-14, -4),
			hand = Vector2(-9, 5), far_hand = Vector2(9, 5), sway = 5.0}, hover)
	var grab := pose({hip = Vector2(1, -22), lean = 18.0, hand = Vector2(13, -1), far_hand = Vector2(13, 3), sway = 2.0}, hover)
	return {
		Idle = {fps = 7.0, loop = true, frames = _drift(hover)},
		Fly = {fps = 10.0, loop = true, frames = _drift(dash)},
		Rip = {fps = 12.0, loop = false, frames = [
			grab, pose({hand = Vector2(14, -2), wave = 0.3}, grab),
			pose({lean = -10.0, head = -12.0, hand = Vector2(3, 2), far_hand = Vector2(4, 4), wave = 0.6}, grab),
			pose({lean = -4.0, hand = Vector2(0, 5), far_hand = Vector2(3, 6), wave = 0.8}, grab),
		]},
	}


func _drift(base: Dictionary) -> Array:
	var frames := []
	for i in 6:
		var wave := i / 6.0
		frames.append(pose({wave = wave, hip = base.hip + Vector2(0, sin(wave * TAU) * 0.8), sway = base.sway + sin(wave * TAU)}, base))
	return frames


func render(p: Dictionary) -> Image:
	var solid := super(p)
	var image := Image.create_empty(frame_size.x, frame_size.y, false, Image.FORMAT_RGBA8)
	for y in frame_size.y:
		var depth := clampf((y - foot.y - FADE_START) / -FADE_START, 0.0, 1.0)
		var shift := roundi(sin((p.wave - depth * 0.8) * TAU) * depth * 3.5)
		for x in range(4, frame_size.x - 4):
			var color := solid.get_pixel(x - shift, y)
			# Aşağı indikçe pikseller seyrelir.
			if color.a == 0.0 or _keeps(color) or fposmod(x * 0.618 + y * 0.382 + p.wave, 1.0) < depth * 0.85:
				continue
			image.set_pixel(x, y, _ghost(color, depth))
	for y in frame_size.y:
		for x in frame_size.x:
			var color := solid.get_pixel(x, y)
			if color.a > 0.0 and _keeps(color):
				image.set_pixel(x, y, Color(color, 0.95))
	return image


## Ruhla birlikte dağılmayan renkler (alp_ruh_kilic.gd).
func _keeps(_color: Color) -> bool:
	return false


func _ghost(color: Color, depth: float) -> Color:
	var light := color.get_luminance()
	if light < 0.06:
		return Color(Palette.SKY[1], 0.85 - depth * 0.4)
	var ramp: Array[Color] = [Palette.SKY[1], Palette.SKY[2], Palette.SKY[2].lerp(Palette.SKY[3], 0.5), Palette.SKY[3], WHITE]
	return Color(ramp[mini(int(light * 3.6), 4)], 0.92 - depth * 0.35)
