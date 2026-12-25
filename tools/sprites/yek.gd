extends "res://tools/environment/prop.gd"
## Yek (kara neme): Erlik'e bağlı kötü ruhların genel adı (İnan s. 41). Yıldırımdan kaçarken ağaçlara, kovuklara
## tırmanıp saklanır (İnan s. 30; Ögel M2 s. 282); tavana tutunması buradan. Görünüşü [SERBEST]:
## is kara, aç, dört ayaklı; dirsekleri ve dizleri sırtından yüksek, başı yere yakın, omurgasında kor yanar.
## `cling`: tavanda, baş aşağı. `wall`: duvarda, baş yukarı. İkisi de yerdeki pozun çevrilmişidir.

const SOOT: Array[Color] = [Color("0a080e"), Color("1c171f"), Color("352a33"), Color("5b4650")]
const FAR: Array[Color] = [Color("08070c"), Color("141018"), Color("241c24"), Color("3a2d35")]
const HORN: Array[Color] = [Color("2a2023"), Color("5f4c43"), Color("9a7f66"), Color("cdb38e")]
const HOT := Palette.EMBER
const UPPER := 17.0
const LOWER := 27.0
const DEPTH := 18.0 ## Sahnedeki gövde yüksekliği: tavandaki pozun ayak çizgisi buradan çevrilir


func _init() -> void:
	super()
	frame_size = Vector2i(144, 128)
	foot = Vector2(66, 84)
	rest = {
		body = Vector2(0, -12), pitch = 0.0, arch = 3.0, head = Vector2(15, 1), look = 4.0, jaw = 0.2,
		near_hand = Vector2(20, 0), far_hand = Vector2(33, 0), near_foot = Vector2(-25, 0), far_foot = Vector2(-13, 0),
		glow = 0.5, curl = 0.0, wave = 0.0, cling = false, wall = false, airborne = false,
	}
	glow_colors = [HOT[3], HOT[2]]


func fills_between() -> bool:
	return true


func draw(canvas: Canvas, p: Dictionary) -> void:
	var turn := deg_to_rad(p.pitch)
	var chest: Vector2 = p.body + Vector2(10, 0).rotated(turn)
	var rump: Vector2 = p.body + Vector2(-13, 1).rotated(turn)
	var hump: Vector2 = p.body + Vector2(-1, -p.arch).rotated(turn)
	_limb(canvas, chest + Vector2(3, -1), p.far_hand, -1.0, FAR, true)
	_limb(canvas, rump + Vector2(4, -1), p.far_foot, 1.0, FAR, false)
	# Aç gövde: iri göğüs, içeri kaçmış karın, sivri sağrı
	canvas.merged([[rump, hump, 3.6, 3.6], [hump, chest, 3.8, 6.2], [rump, rump + Vector2(-4, 2).rotated(turn), 3.0, 1.6]], SOOT, SOOT[0])
	for i in 4: # Kaburgaların arasından kor sızar
		var rib := chest.lerp(hump, 0.12 + i * 0.24) + Vector2(0, -2.5)
		canvas.line(rib, rib + Vector2(-1.5, 5.5).rotated(turn), HOT[2] if p.glow > 0.75 else HOT[1], true)
	# Omurga dikenleri
	for i in 6:
		var t := i / 5.0
		var spine := rump.lerp(hump, minf(t * 2.0, 1.0)).lerp(chest, maxf(t * 2.0 - 1.0, 0.0)) + Vector2(0, -3.6 - t * 1.6).rotated(turn)
		canvas.capsule(spine, spine + Vector2(-2.6, -3.4 - (i % 2)).rotated(turn), 1.1, 0.4, SOOT)
		canvas.dot(spine + Vector2(0, 1), HOT[3] if p.glow > 0.75 else HOT[2], true)
	_head(canvas, chest + Vector2(p.head).rotated(turn), deg_to_rad(p.look) + turn * 0.4, p)
	_limb(canvas, rump, p.near_foot, 1.0, SOOT, false)
	_limb(canvas, chest + Vector2(-2, 0), p.near_hand, -1.0, SOOT, true)


## Sırttan yukarı kırılan uzun uzuv; ucunda yere (tavana, duvara) saplanan üç tırnak.
func _limb(canvas: Canvas, root: Vector2, tip: Vector2, bend: float, ramp: Array[Color], is_arm: bool) -> void:
	var upper := UPPER if is_arm else UPPER - 1.0
	var end := reach(root, tip, upper + LOWER)
	var elbow := joint(root, end, upper, LOWER, -bend)
	canvas.capsule(root, elbow, 2.7, 1.5, ramp)
	canvas.capsule(elbow, end, 1.7, 1.0, ramp)
	var spur := (elbow - root).normalized()
	canvas.line(elbow, elbow + spur * 3.0, ramp[3])
	var way := (end - elbow).normalized()
	var grips := end.y > -1.5 # Basan el yere yayılır, havadaki açılır
	for i in 3:
		var claw := Vector2(4.5 - i * 3.0, 0) if grips else way.rotated((i - 1) * 0.65 - bend * 0.35) * 5.0
		var knuckle := end + Vector2(0, -2.0) if grips else end
		canvas.line(knuckle, end + claw + (Vector2(0, -0.6) if grips else Vector2.ZERO), HORN[2 if ramp == SOOT else 1])


## Uzun çene, geriye yatık iki boynuz, tek sıra kor göz.
func _head(canvas: Canvas, at: Vector2, turn: float, p: Dictionary) -> void:
	var fore := Vector2.RIGHT.rotated(turn)
	var up := fore.rotated(-PI * 0.5)
	var open: float = p.jaw
	for side: float in [1.0, 0.0]:
		var root := at + up * 3.4 + fore * (1.0 - side * 2.5)
		var mid := root + up * 5.5 - fore * 4.0
		canvas.merged([[root, mid, 1.8, 1.3], [mid, mid + up * 4.0 - fore * 6.5, 1.3, 0.3]], HORN, HORN[0])
	var hinge := at - up * 1.5
	var down := fore.rotated(open * 1.15)
	if open > 0.3:
		canvas.capsule(hinge + fore, hinge + fore * 6.0 + (down - fore) * 3.0, 2.6, 1.6, HOT)
	canvas.capsule(hinge, hinge + down * 11.0, 2.1, 0.9, SOOT)
	canvas.merged([[at, at + fore * 10.5 + up * 0.4, 4.8, 1.8]], SOOT, SOOT[0])
	for i in 4:
		canvas.dot(at + fore * (4.0 + i * 1.7) - up * 1.6, HORN[3], true)
		if open > 0.3:
			canvas.dot(hinge + down * (4.0 + i * 1.6) + up * 1.3, HORN[3])
	for i in 2:
		canvas.dot(at + fore * (3.0 + i) + up * 1.2, HOT[3])
	canvas.dot(at + fore * 1.0 + up * 1.6, HOT[2])


## Yerdeki poz çizilir, sonra tavana ya da duvara çevrilir.
func render(p: Dictionary) -> Image:
	var turned: bool = p.cling or p.wall
	var image := super(pose({airborne = true}, p) if turned else p)
	if p.cling:
		image.flip_y()
		return _moved(image, Vector2i(0, roundi(foot.y - DEPTH) - (frame_size.y - 1 - roundi(foot.y)) - 1))
	if p.wall:
		var turned_image := Image.create_empty(frame_size.x, frame_size.y, false, Image.FORMAT_RGBA8)
		for y in frame_size.y:
			for x in frame_size.x: # (x, y) → ayak çizgisi sağdaki duvar olur, baş yukarı bakar
				var from := Vector2i(roundi(foot.x) - (y - roundi(foot.y) + 10), roundi(foot.y) + (x - roundi(foot.x) - 13))
				if Rect2i(Vector2i.ZERO, frame_size).has_point(from):
					turned_image.set_pixel(x, y, image.get_pixelv(from))
		return turned_image
	return image


func _moved(image: Image, by: Vector2i) -> Image:
	var result := Image.create_empty(frame_size.x, frame_size.y, false, Image.FORMAT_RGBA8)
	result.blit_rect(image, Rect2i(Vector2i.ZERO, frame_size), by)
	return result


## Çapraz ayaklar birlikte: hızlı, seri tıkırtı.
func skitter(base: Dictionary, count: int, stride: float, lift: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var step := func(offset: float) -> Vector2:
			var at := _foot(fposmod(phase + offset, 1.0), stride, lift, 0.55)
			return Vector2(at.x, at.y)
		frames.append(pose({
			near_hand = base.near_hand + step.call(0.0), far_foot = base.far_foot + step.call(0.08),
			far_hand = base.far_hand + step.call(0.5), near_foot = base.near_foot + step.call(0.58),
			body = base.body + Vector2(0, 1.2 * cos(phase * TAU * 2.0)), pitch = base.pitch + 2.5 * sin(phase * TAU),
			head = base.head + Vector2(0, 0.8 * sin(phase * TAU * 2.0)),
		}, base))
	return frames


func breaths(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var swell := sin(i / float(count) * TAU)
		frames.append(pose({arch = base.arch + swell * 1.2, head = base.head + Vector2(swell * 0.8, -swell * 0.7), glow = 0.6 + swell * 0.3}, base))
	return frames


func animations() -> Dictionary:
	var stalk := pose({body = Vector2(1, -11), head = Vector2(16, 0), look = -4.0, jaw = 0.3})
	var cling := pose({cling = true, look = -24.0, head = Vector2(15, -1)})
	var hunt := pose({cling = true, look = -34.0, head = Vector2(15, -3), jaw = 0.35})
	var wall := pose({wall = true, look = -48.0, head = Vector2(10, -5), jaw = 0.4, near_hand = Vector2(20, 0), far_hand = Vector2(25, 0), near_foot = Vector2(-19, 0), far_foot = Vector2(-11, 0)})
	var leap := pose({airborne = true, body = Vector2(2, -17), pitch = -12.0, arch = 0.0, head = Vector2(13, -1), look = -4.0, jaw = 1.0, glow = 1.0,
			near_hand = Vector2(38, -20), far_hand = Vector2(40, -27), near_foot = Vector2(-39, -8), far_foot = Vector2(-36, -14)})
	var back := pose({airborne = true, body = Vector2(0, -7), pitch = 180.0, arch = 1.0, head = Vector2(12, 3), look = 180.0, jaw = 0.7,
			near_hand = Vector2(-20, -22), far_hand = Vector2(-10, -28), near_foot = Vector2(22, -20), far_foot = Vector2(12, -26)})
	return {
		Idle = {fps = 4.0, loop = true, frames = breaths(rest, 4)},
		Chase = {fps = 6.0, loop = true, frames = breaths(stalk, 4)},
		Chase_move = {fps = 16.0, loop = true, frames = skitter(stalk, 6, 8.0, 6.0)},
		Cling = {fps = 3.0, loop = true, frames = breaths(cling, 4)},
		Cling_move = {fps = 14.0, loop = true, frames = skitter(hunt, 6, 7.0, 5.0)},
		Climb = {fps = 8.0, loop = false, frames = [
			pose({airborne = true, body = Vector2(0, -16), pitch = -40.0, head = Vector2(11, -3), jaw = 0.3, near_hand = Vector2(16, -44), far_hand = Vector2(24, -42), near_foot = Vector2(-22, -2), far_foot = Vector2(-14, 2)}),
		]},
		Wall = {fps = 6.0, loop = true, frames = breaths(wall, 4)},
		# Göğsünü kaldırıp kollarını açar, çenesi ayrılır; sonra boylu boyunca atılır
		pounce_windup = {fps = 8.0, loop = false, frames = [
			pose({body = Vector2(-4, -11), pitch = -10.0, near_hand = Vector2(16, 0), far_hand = Vector2(24, -8), jaw = 0.5, glow = 1.0}, stalk),
			pose({body = Vector2(-8, -12), pitch = -34.0, near_hand = Vector2(14, -36), far_hand = Vector2(24, -34), look = 10.0, jaw = 0.9, glow = 1.0}, stalk),
			pose({body = Vector2(-10, -12), pitch = -42.0, near_hand = Vector2(8, -44), far_hand = Vector2(22, -42), look = 14.0, jaw = 1.0, glow = 1.0}, stalk),
			pose({body = Vector2(-11, -10), pitch = -36.0, near_hand = Vector2(6, -43), far_hand = Vector2(20, -41), look = 14.0, jaw = 1.0, glow = 1.0}, stalk),
		]},
		pounce_active = {fps = 10.0, loop = false, frames = [
			leap, pose({pitch = 0.0, near_hand = Vector2(38, -13), far_hand = Vector2(40, -19)}, leap), pose({pitch = 14.0, body = Vector2(2, -14), near_hand = Vector2(36, -2), far_hand = Vector2(40, -6), near_foot = Vector2(-37, -20), far_foot = Vector2(-33, -25)}, leap),
		]},
		pounce_recovery = {fps = 8.0, loop = false, frames = [
			pose({body = Vector2(7, -7), pitch = 10.0, near_hand = Vector2(29, 0), far_hand = Vector2(37, 0), near_foot = Vector2(-24, 0), jaw = 0.6}),
			pose({body = Vector2(5, -8), pitch = 6.0, near_hand = Vector2(27, 0), far_hand = Vector2(35, 0), near_foot = Vector2(-23, 0), jaw = 0.3}),
			pose({}, stalk),
		]},
		# Tavanda: iki koluyla bırakır, sarkıp ağzını açar; sonra düşer
		drop_windup = {fps = 8.0, loop = false, frames = [
			pose({look = -60.0, jaw = 0.6, glow = 1.0, head = Vector2(10, -6)}, hunt),
			pose({look = -80.0, jaw = 1.0, glow = 1.0, body = Vector2(-2, -18), pitch = -26.0, head = Vector2(9, -7), near_hand = Vector2(14, -34), far_hand = Vector2(24, -30)}, hunt),
			pose({look = -84.0, jaw = 1.0, glow = 1.0, body = Vector2(-3, -20), pitch = -34.0, head = Vector2(9, -7), near_hand = Vector2(10, -42), far_hand = Vector2(23, -38)}, hunt),
		]},
		drop_active = {fps = 10.0, loop = false, frames = [
			pose({airborne = true, body = Vector2(0, -20), pitch = 24.0, look = 30.0, jaw = 1.0, glow = 1.0, near_hand = Vector2(20, 4), far_hand = Vector2(30, -4), near_foot = Vector2(-28, -38), far_foot = Vector2(-16, -42)}),
			pose({airborne = true, body = Vector2(0, -16), pitch = 16.0, look = 30.0, jaw = 1.0, glow = 1.0, near_hand = Vector2(21, 2), far_hand = Vector2(33, -2), near_foot = Vector2(-31, -28), far_foot = Vector2(-20, -34)}),
		]},
		drop_recovery = {fps = 8.0, loop = false, frames = [
			pose({body = Vector2(2, -6), near_hand = Vector2(28, 0), far_hand = Vector2(37, 0), near_foot = Vector2(-31, 0), far_foot = Vector2(-20, 0), jaw = 0.4}),
			pose({body = Vector2(2, -7), near_hand = Vector2(27, 0), far_hand = Vector2(36, 0), near_foot = Vector2(-30, 0), far_foot = Vector2(-19, 0), jaw = 0.3}),
			pose({}, stalk),
		]},
		Hurt = {fps = 10.0, loop = false, frames = [
			pose({body = Vector2(-6, -15), pitch = -22.0, look = -50.0, jaw = 0.9, near_hand = Vector2(17, -14), far_hand = Vector2(24, -20), glow = 1.0}),
			pose({body = Vector2(-4, -12), pitch = -8.0, look = -20.0, jaw = 0.5}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = [
			pose({body = Vector2(0, -6), look = 34.0, head = Vector2(11, 1), near_hand = Vector2(29, 0), far_hand = Vector2(37, 0), near_foot = Vector2(-32, 0), far_foot = Vector2(-21, 0), glow = 0.2}),
			pose({body = Vector2(1, -5), look = 26.0, head = Vector2(12, 1), near_hand = Vector2(29, 0), far_hand = Vector2(37, 0), near_foot = Vector2(-32, 0), far_foot = Vector2(-21, 0), glow = 0.2}),
		]},
		Fallen = {fps = 12.0, loop = false, frames = [pose({airborne = true, pitch = -70.0, body = Vector2(-4, -18), jaw = 1.0, near_hand = Vector2(10, -44), far_hand = Vector2(18, -40)}), back]},
		Fallen_up = {fps = 9.0, loop = false, frames = [back, pose({airborne = true, pitch = 60.0, body = Vector2(0, -12), jaw = 0.5}), rest]},
		Dead = {fps = 9.0, loop = false, frames = [
			pose({body = Vector2(-6, -15), pitch = -26.0, look = -50.0, jaw = 1.0, near_hand = Vector2(17, -16), far_hand = Vector2(24, -22), glow = 1.0}),
			pose({airborne = true, pitch = -90.0, body = Vector2(-2, -14), jaw = 1.0, near_hand = Vector2(4, -40), far_hand = Vector2(10, -38), near_foot = Vector2(-10, 0), far_foot = Vector2(-4, -2)}),
			back,
			pose({near_hand = Vector2(-9, -15), far_hand = Vector2(-4, -19), near_foot = Vector2(9, -14), far_foot = Vector2(4, -18), jaw = 0.3, glow = 0.2}, back),
		]},
	}
