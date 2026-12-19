extends "res://tools/sprites/rig.gd"
## Ulu Arçura: ormanın eski iyesi. Arçura'nın büyüğü değil, başka bir gövde: yumrukları yere değen, sırtı
## kızıl yapraklı, göğsünün kovuğunda kor yanan kambur bir ulu ağaç. Toprağa gömülür (`sink`), alttan fırlar.

const WOOD: Array[Color] = [Color("17110f"), Color("3b2d2a"), Color("6b5446"), Color("a78b6c")]
const WOOD_FAR: Array[Color] = [Color("120e0f"), Color("2a2022"), Color("493a36"), Color("6e5a4a")]
const LEAF: Array[Color] = [Color("2a0b10"), Color("6b1a1c"), Color("a8352a"), Color("d96a3a")]
const SPINE := 50.0
const ARM_A := 32.0
const ARM_B := 34.0


func _init() -> void:
	frame_size = Vector2i(264, 192)
	foot = Vector2(124, 184)
	# hand, far_hand yere göre (omuza değil): yumrukların yeri. heart: korun açıklığı, claws: topraktan çıkan köklerin boyu
	rest = {
		hip = Vector2(-18, -34), lean = 44.0, near_foot = Vector2(-22, 0), far_foot = Vector2(-6, 0), near_toe = 0.0, far_toe = 0.0,
		hand = Vector2(34, -5), far_hand = Vector2(50, -5), head = 0.0, heart = 0.45, wave = 0.0, sway = 0.0, sink = 0.0, claws = 0.0,
		blade = 0.0, jaw = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.sink < 120.0:
		_arm(canvas, p, "far_hand", Vector2(10, 4), WOOD_FAR)
		_leg(canvas, p, "far", WOOD_FAR)
		_leaves(canvas, p, 0)
		_body(canvas, p)
		_leg(canvas, p, "near", WOOD)
		_leaves(canvas, p, 1)
		_head(canvas, p)
		_arm(canvas, p, "hand", Vector2(-8, 8), WOOD)
	if p.claws > 0.0:
		_claws(canvas, p.claws)


func _down(p: Dictionary, at: Vector2) -> Vector2:
	return at + Vector2(0, p.sink)


func _at(p: Dictionary, x: float, y: float) -> Vector2:
	return _down(p, p.hip + Vector2(0, -SPINE).rotated(deg_to_rad(p.lean)) + Vector2(x, y).rotated(deg_to_rad(p.lean)))


func _leg(canvas: Canvas, p: Dictionary, side: String, ramp: Array[Color]) -> void:
	var start := _down(p, p.hip + Vector2(-4 if side == "near" else 6, 0))
	var end: Vector2 = _down(p, p[side + "_foot"] + Vector2(0, -5))
	var bend := joint(start, end, 18.0, 17.0, 1.0)
	canvas.merged([[start, bend, 10.0, 7.5], [bend, end, 7.5, 7.0]], ramp, ramp[0])
	for spread: float in [-13.0, -5.0, 6.0, 14.0]:
		canvas.capsule(end, end + Vector2(spread, 5.0), 4.0, 1.2, ramp)


func _body(canvas: Canvas, p: Dictionary) -> void:
	canvas.merged([
		[_down(p, p.hip), _at(p, 0, 26), 15.0, 19.0], [_at(p, 0, 26), _at(p, 0, 4), 19.0, 23.0], [_at(p, -12, 2), _at(p, 12, 6), 16.0, 14.0],
	], WOOD, WOOD[0])
	# Kabuk yarıkları
	for i in 8:
		var x := -17.0 + i * 4.6
		canvas.line(_at(p, x, -6 + (i * 5) % 9), _at(p, x * 0.75, 44 - (i * 7) % 12), WOOD[1 if i % 2 else 0], true)
	for i in 14:
		canvas.dot(_at(p, -18.0 + fposmod(i * 9.7, 22.0), fposmod(i * 13.3, 44.0)), WOOD[3], true)
	# Göğsün kovuğu: kor yürek
	var glow: float = p.heart
	canvas.ellipse(_at(p, 13, 16), Vector2(8.5, 10.5), [WOOD[0], Palette.OUTLINE, Palette.OUTLINE, Palette.OUTLINE])
	var beat := 1.0 + sin(p.wave * TAU * 2.0) * 0.12
	canvas.ellipse(_at(p, 13, 16), Vector2(6.5, 8.0) * glow * beat, Palette.EMBER)
	canvas.ellipse(_at(p, 13, 16), Vector2(3.2, 4.2) * glow * beat, [Palette.AMBER[0], Palette.AMBER[1], Palette.AMBER[2], Palette.AMBER[2]])
	for i in 4:
		canvas.line(_at(p, 5.5 + i * 5.0, 6), _at(p, 8.0 + i * 3.5, 27), WOOD[2], i % 2 == 0)
	# Sırtta raf mantarları
	for i in 3:
		var root := _at(p, -21 + i * 1.5, 12 + i * 11)
		canvas.capsule(root, root + Vector2(-8, -1), 3.0, 2.0, Palette.BONE)


## Omuzdan ve sırttan taşan kızıl yapraklar.
func _leaves(canvas: Canvas, p: Dictionary, layer: int) -> void:
	for i in 11 if layer == 0 else 8:
		var t := i / (10.0 if layer == 0 else 7.0)
		var swing: float = sin((p.wave + i * 0.21) * TAU) * 1.6 - p.sway
		var at := _at(p, lerpf(-30.0, 16.0, t), (-14.0 - sin(t * PI) * 15.0) if layer == 0 else (-6.0 + t * -6.0 + 13.0 * (1.0 - t)))
		at += Vector2(swing, 0)
		var size: float = (11.0 if layer == 0 else 7.5) - absf(t - 0.5) * 4.0
		canvas.ellipse(at, Vector2(size, size * 0.8), LEAF)
		for k in 7:
			var turn := k * 0.9 + i
			canvas.dot(at + Vector2(cos(turn) * size * 0.9, sin(turn) * size * 0.75), LEAF[3 if k % 3 == 0 else 1], k % 2 == 0)
	if layer == 1:
		return
	# Yaprakların arasından çıkan kuru dallar
	for branch: Array in [[-26, -44, -40, -60], [-10, -50, -4, -70], [6, -46, 22, -62]]:
		var root := _at(p, branch[0] * 0.5, -12)
		var tip := root + Vector2(branch[2] - branch[0], branch[3] - branch[1] - 10.0)
		canvas.merged([[root, root.lerp(tip, 0.6) + Vector2(2, 0), 2.6, 1.8], [root.lerp(tip, 0.6) + Vector2(2, 0), tip, 1.8, 0.7]], WOOD_FAR, WOOD_FAR[0])


## Boynu yok: baş göğsün önünde, kırık bir kütük ağzı gibi.
func _head(canvas: Canvas, p: Dictionary) -> void:
	var at := _at(p, 8, -16) + Vector2(12, 8)
	var turn := deg_to_rad(p.head)
	var put := func(x: float, y: float) -> Vector2: return at + Vector2(x, y).rotated(turn)
	for horn: Array in [[-6, -10, -14, -24], [-3, -12, 0, -30], [5, -10, 16, -23]]:
		canvas.capsule(put.call(horn[0], horn[1]), put.call(horn[2], horn[3]), 3.4, 0.7, WOOD)
	canvas.merged([[put.call(-6, -4), put.call(9, -3), 10.0, 9.0]], WOOD, WOOD[0])
	canvas.merged([[put.call(-2, 8 + p.jaw * 5.0), put.call(13, 6 + p.jaw * 8.0), 5.0, 4.0]], WOOD, WOOD[0])
	canvas.merged([[put.call(0, 3 + p.jaw * 2.0), put.call(16, 2 + p.jaw * 4.0), 0.8 + p.jaw * 3.0, 0.8 + p.jaw * 4.0]], [Palette.OUTLINE, Palette.EMBER[0], Palette.EMBER[1], Palette.EMBER[1]], Palette.OUTLINE)
	# Kaş çıkıntısı, altında iki kor göz
	canvas.merged([[put.call(-3, -8), put.call(17, -6), 3.2, 2.4]], WOOD, WOOD[0])
	for x: float in [4.0, 12.0]:
		canvas.ellipse(put.call(x, -3), Vector2(2.4, 1.6), [Palette.AMBER[0], Palette.AMBER[1], Palette.AMBER[1], Palette.AMBER[2]])
	# Yosun sakal
	for i in 9:
		var length := 8.0 + fposmod(i * 4.3, 8.0)
		for y in int(length):
			canvas.dot(put.call(-6.0 + i * 2.4, 10 + p.jaw * 7.0) + Vector2(sin((p.wave + i * 0.17 + y * 0.04) * TAU) * y * 0.12 - p.sway * y * 0.1, y), Palette.FOREST[1 + (i + y) % 3])


## Kol yumruğa doğru kalınlaşır; yumruk budaklı bir kütüktür.
func _arm(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color]) -> void:
	var start := _at(p, offset.x, offset.y)
	var hand := reach(start, _down(p, p[key]), ARM_A + ARM_B)
	var elbow := joint(start, hand, ARM_A, ARM_B, -1.0)
	canvas.merged([[start, elbow, 8.0, 6.5], [elbow, hand, 7.0, 11.0]], ramp, ramp[0])
	var along := (hand - elbow).normalized()
	for i in 4:
		canvas.line(elbow + along.orthogonal() * (-4.0 + i * 2.6), hand + along.orthogonal() * (-7.0 + i * 4.2), ramp[1 if i % 2 else 0], true)
	for side: float in [-1.0, 1.0]:
		canvas.capsule(elbow + along.orthogonal() * side * 4.0, elbow + along.orthogonal() * side * 11.0 - along * 4.0, 2.4, 0.6, ramp)
	canvas.merged([[hand - along.orthogonal() * 5.0, hand + along.orthogonal() * 5.0, 10.0, 10.0]], ramp, ramp[0])
	for i in 3:
		canvas.dot(hand + Vector2(-5 + i * 5, -3), ramp[3], true)
	canvas.ellipse(elbow.lerp(start, 0.4) + Vector2(0, -5), Vector2(6, 4), LEAF)


## Gömülüyken topraktan çıkan kök parmaklar (fırlamadan önceki uyarı ve fırlayış).
func _claws(canvas: Canvas, size: float) -> void:
	for i in 9:
		var side := (i - 4.0) / 4.0
		var height := size * (1.0 - absf(side) * 0.55) * (0.8 + fposmod(i * 0.37, 0.4))
		var root := Vector2(side * 38.0, 2)
		var tip := root + Vector2(side * 10.0 - 3.0, -height)
		canvas.merged([[root, root.lerp(tip, 0.6), 5.0, 3.0], [root.lerp(tip, 0.6), tip, 3.0, 0.8]], WOOD if i % 2 else WOOD_FAR, WOOD[0])


func animations() -> Dictionary:
	var ready := pose({})
	var asleep := pose({hip = Vector2(-10, -16), lean = 62.0, hand = Vector2(30, -4), far_hand = Vector2(42, -4), head = 26.0, heart = 0.0}) 
	var roar := pose({hip = Vector2(-16, -38), lean = 12.0, hand = Vector2(8, -34), far_hand = Vector2(58, -42), head = -22.0, jaw = 1.0, heart = 0.9, sway = -3.0})
	# Yumruk: iki kol birden tepeye kalkar, yere iner
	var lifted := pose({hip = Vector2(-22, -40), lean = 4.0, hand = Vector2(-34, -124), far_hand = Vector2(-14, -130), head = -16.0, jaw = 0.6, heart = 0.8, sway = -3.0})
	var smashed := pose({hip = Vector2(-6, -32), lean = 58.0, hand = Vector2(56, -6), far_hand = Vector2(68, -6), far_foot = Vector2(8, 0), head = 10.0, jaw = 0.9, heart = 0.8, sway = 4.0})
	# Süpürme: yakın kol geriye açılır, yerden biçer
	var wound := pose({hip = Vector2(-24, -34), lean = 30.0, hand = Vector2(-72, -30), far_hand = Vector2(36, -5), head = -6.0, jaw = 0.3, sway = -3.0})
	var swept := pose({hip = Vector2(-8, -31), lean = 48.0, hand = Vector2(66, -18), far_hand = Vector2(28, -5), head = 6.0, jaw = 0.8, sway = 5.0})
	# Kök: yumrukları toprağa saplar
	var plunged := pose({hip = Vector2(-12, -28), lean = 62.0, hand = Vector2(34, 8), far_hand = Vector2(48, 8), head = 16.0, heart = 1.0, jaw = 0.4})
	var down := pose({hip = Vector2(-12, -17), lean = 66.0, hand = Vector2(22, -4), far_hand = Vector2(38, -4), head = 24.0, heart = 1.25, jaw = 0.5})
	var burst := pose({hip = Vector2(-8, -44), lean = 16.0, hand = Vector2(-30, -118), far_hand = Vector2(44, -120), head = -24.0, jaw = 1.0, heart = 1.0, sway = -4.0, claws = 34.0})
	return {
		Idle = {fps = 3.0, loop = true, frames = _breathe(asleep, 4, 0.8)},
		Rise = {fps = 7.0, loop = false, frames = [asleep] + _tween(asleep, ready, 3) + _tween(ready, roar, 2) + [roar, pose({wave = 0.3}, roar)]},
		Chase = {fps = 6.0, loop = true, frames = _breathe(ready, 6, 1.4)},
		Chase_move = {fps = 7.0, loop = true, frames = _lumber(ready)},
		fists_windup = {fps = 8.0, loop = false, frames = _tween(ready, lifted, 4) + [pose({hip = lifted.hip + Vector2(-2, -1)}, lifted)]},
		fists_active = {fps = 8.0, loop = false, frames = [pose({claws = 12.0}, smashed)]},
		fists_recovery = {fps = 8.0, loop = false, frames = [smashed, pose({jaw = 0.2}, smashed)] + _tween(smashed, ready, 3)},
		sweep_windup = {fps = 8.0, loop = false, frames = _tween(ready, wound, 4)},
		sweep_active = {fps = 8.0, loop = false, frames = [pose({hand = Vector2(20, -8), lean = 44.0}, swept), swept]},
		sweep_recovery = {fps = 8.0, loop = false, frames = [pose({hand = Vector2(70, -30)}, swept)] + _tween(swept, ready, 3)},
		roots_windup = {fps = 8.0, loop = false, frames = _tween(ready, plunged, 4)},
		roots_active = {fps = 8.0, loop = false, frames = [pose({heart = 1.3, jaw = 1.0}, plunged)]},
		roots_recovery = {fps = 8.0, loop = false, frames = [plunged] + _tween(plunged, ready, 3)},
		Burrow = {fps = 9.0, loop = false, frames = [plunged, pose({sink = 14.0}, plunged), pose({sink = 34.0}, plunged), pose({sink = 60.0}, plunged), pose({sink = 88.0}, plunged), pose({sink = 99.0, claws = 10.0}, plunged)]},
		erupt_windup = {fps = 8.0, loop = false, frames = [pose({sink = 130.0, claws = 7.0}), pose({sink = 130.0, claws = 13.0}), pose({sink = 130.0, claws = 10.0}), pose({sink = 130.0, claws = 18.0})]},
		erupt_active = {fps = 8.0, loop = false, frames = [pose({sink = 30.0, claws = 46.0}, burst), burst]},
		erupt_recovery = {fps = 8.0, loop = false, frames = [burst] + _tween(burst, down, 2) + _breathe(down, 4, 1.0) + _tween(down, ready, 2)},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-26, -36), lean = 24.0, hand = Vector2(22, -12), far_hand = Vector2(44, -14), head = -14.0, jaw = 0.8, sway = -4.0}),
			pose({hip = Vector2(-22, -35), lean = 34.0, jaw = 0.4, sway = -2.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = _breathe(down, 6, 1.0)},
		Dead = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(-24, -34), lean = 20.0, jaw = 1.0, heart = 1.2}), pose({heart = 0.9}, down), pose({heart = 0.5, lean = 72.0}, down),
			pose({heart = 0.2, lean = 78.0, sink = 4.0}, down), pose({heart = 0.0, lean = 82.0, sink = 8.0}, down), pose({heart = 0.0, lean = 84.0, sink = 10.0}, down),
		]},
	}


func _tween(from: Dictionary, to: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		frames.append(pose({wave = i * 0.1}, blend(from, to, ease((i + 1.0) / count, 0.6))))
	return frames


func _breathe(base: Dictionary, count: int, depth: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		frames.append(pose({wave = phase, hip = base.hip + Vector2(0, sin(phase * TAU) * depth), lean = base.lean + sin(phase * TAU) * depth}, base))
	return frames


## Yumruklarına dayanarak yürür: kollar ve bacaklar çapraz.
func _lumber(base: Dictionary) -> Array:
	var frames := []
	for i in 8:
		var phase := i / 8.0
		var near := _foot(phase, 12.0, 6.0, 0.6)
		var far := _foot(fposmod(phase + 0.5, 1.0), 12.0, 6.0, 0.6)
		var hand := _foot(fposmod(phase + 0.45, 1.0), 14.0, 11.0, 0.6)
		var other := _foot(fposmod(phase + 0.95, 1.0), 14.0, 11.0, 0.6)
		frames.append(pose({
			wave = phase, near_foot = base.near_foot + Vector2(near.x, near.y), far_foot = base.far_foot + Vector2(far.x, far.y),
			hand = base.hand + Vector2(hand.x, hand.y), far_hand = base.far_hand + Vector2(other.x, other.y),
			hip = base.hip + Vector2(0, 2.2 * cos(phase * TAU * 2.0)), sway = sin(phase * TAU) * 1.5, lean = base.lean + sin(phase * TAU) * 2.5,
		}, base))
	return frames


func fall_angle() -> float:
	return -60.0
