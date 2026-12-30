extends "res://tools/sprites/albasti_beden.gd"
## Albastı'nın 1. formu, kambur: al giysili, iki büklüm; başı alp'in üstüne sarkar, kolları yere iner, ayakları geriye dönüktür.
## Pençesi ve saçıyla vurur: üçüncü vuruş saçın kırbacıdır.

const UPPER := 57.0
const LOWER := 48.0


func _init() -> void:
	super()
	iris = Color("b5302a")
	glow_colors = [iris]
	hip0 = Vector2(-12, -56)
	chest0 = Vector2(6, -101)
	glints = {claw_1_windup = "hand", claw_2_windup = "whip", claw_3_windup = "hand"}
	# Eller, ayaklar ve kırbaç ayak noktasına göre; chest kalçadan omuza, face omuzdan yüze.
	rest = {
		hip = hip0, chest = chest0 - hip0, face = Vector2(37, 6), tilt = 30.0, jaw = 0.0,
		hand = Vector2(34, -13), far_hand = Vector2(62, -12), grip = 158.0, far_grip = 154.0, splay = 0.0,
		near_foot = Vector2(-14, 0), far_foot = Vector2(4, 0), wave = 0.0, sway = 0.0,
		air = 0.0, flow = Vector2(-0.3, -1.0), airborne = false, shock = 0.0,
		whip = Vector2(60, -30), coil = Vector2(-20, -120), whip_w = 0.0, spread = 1.2, tear = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	shock(canvas, p.shock)
	_floor_hair(canvas, p)
	_back_hair(canvas, p)
	limb(canvas, p, _b(p, 12, -101), p.far_hand, UPPER, LOWER + 5.0, 1.0, p.far_grip, skin_far, 3.2, 13.0)
	leg(canvas, p, p.hip + Vector2(4, 0), p.far_foot, 28.0, 27.5, skin_far)
	leg(canvas, p, p.hip + Vector2(-4, 0), p.near_foot, 28.0, 27.5, skin)
	_dress(canvas, p)
	_things_behind(canvas, p)
	var nape := _b(p, 4, -106)
	var jaw := _h(p, -7, -5)
	canvas.merged([[nape, nape.lerp(jaw, 0.5) + Vector2(0, -3), 3.8, 3.0], [nape.lerp(jaw, 0.5) + Vector2(0, -3), jaw, 3.0, 2.8]], skin, skin[0])
	limb(canvas, p, _b(p, 1, -100), p.hand, UPPER, LOWER, 1.0, p.grip, skin, 3.8, 15.0)
	face(canvas, p)
	head_hair(canvas, p, _b(p, 8, -106), Vector2(face_at(p).x - 22.0, 0), 9.0)
	_things_front(canvas, p)
	whip(canvas, p, _h(p, -8, -12), hair)


func _floor_hair(canvas: Canvas, p: Dictionary) -> void:
	var x: float = p.hip.x
	for l: Array in [[-8, -82, 7.0], [-2, -66, 13.0], [8, 54, 7.0], [-12, -78, 0.0], [2, 40, 3.0]]:
		if p.air > 0.0 and l[1] > 0:
			continue # Havada saç yalnızca sırttan akar
		tube(canvas, spread(p, Vector2(x + l[0] - p.air * 8.0, p.hip.y * lerpf(0.1, 0.9, p.air)), l[1], l[2], l[1]), 4.2, 0.6, hair_far, int(l[1]))


func _back_hair(canvas: Canvas, p: Dictionary) -> void:
	for i in 6:
		var points := [_b(p, 8 - i * 3, -112 + i), _b(p, -20 - i * 2, -112 + i * 3)]
		points.append_array(hang(p, _b(p, -34 - i * 2.4, -82 + i * 2), Vector2(p.hip.x - 22 - i * 9, -4), -3.0 - i, i * 0.7, 74.0))
		tube(canvas, points, 5.6, 2.2, hair_far if i < 3 else hair, i * 2)


## Kalçanın altındaki etek gövdeyle az döner, daha çok sarkar.
func _skirt(p: Dictionary, x: float, y: float) -> Vector2:
	var loose: Vector2 = p.hip + (Vector2(x, y) - hip0)
	var drop := clampf((y - hip0.y) / 40.0, 0.0, 1.0)
	loose.x += (sin((p.wave + x * 0.03) * TAU) * 1.6 - p.sway * 2.4) * drop
	loose = loose.lerp(p.hip + Vector2(x - hip0.x, 0) * 0.6 + p.flow * (y - hip0.y), p.air * 0.7 * drop)
	return loose.lerp(_b(p, x, y), 0.35 * (1.0 - drop * 0.5)) if y > hip0.y else _b(p, x, y)


func _dress(canvas: Canvas, p: Dictionary) -> void:
	var body := PackedVector2Array()
	for at: Array in [[12, -106], [2, -112], [-12, -108], [-24, -92], [-27, -72], [-25, -52], [-32, -26], [-26, -30], [-22, -17], [-16, -28], [-9, -20], [-4, -31], [5, -24], [3, -50], [-3, -66], [2, -84], [14, -94]]:
		body.append(_skirt(p, at[0], at[1]))
	canvas.cloth(body, AL, 5)
	for at: Array in [[-6, -109], [-14, -105], [-20, -98], [-24, -89], [-26, -80], [-26, -70], [-25, -61]]: # Omurganın boğumları giysiyi iter
		canvas.ellipse(_b(p, at[0], at[1]), Vector2(2.6, 2.2), AL)
	for i in 4:
		canvas.line(_b(p, -12 + i * 2, -90 + i * 7), _b(p, 1 - i, -86 + i * 7), AL[1], true)
	if p.tear > 0.0: # Yırtılan giysinin altından kaburga
		for i in 5:
			var from := _b(p, -20 + i, -96 + i * 9)
			var to := _b(p, -20 + i + 24.0 * p.tear, -90 + i * 9)
			canvas.cloth(PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(0, -2.6 * p.tear), to, from.lerp(to, 0.5) + Vector2(0, 2.6 * p.tear)]), skin_far)


func _things_behind(canvas: Canvas, p: Dictionary) -> void:
	var x: float = p.hip.x
	band(canvas, p, _back_at(p, 0.42), 34.0, 0.0)
	bootie(canvas, _back_at(p, 0.22), Palette.GOLD, -0.3)
	if p.air <= 0.0:
		var far := spread(p, Vector2(x - 8, -5), -82.0, 7.0, -82.0)
		band(canvas, p, far[3] + Vector2(0, -4), 5.0, 1.0, 1.8)
		bootie(canvas, (far[2] as Vector2) + Vector2(0, -4), Palette.NAVY, 0.1)


func _things_front(canvas: Canvas, p: Dictionary) -> void:
	band(canvas, p, _front_at(p, 0.32), 32.0, 0.6)
	bootie(canvas, _front_at(p, 0.72), AL, 0.4 + p.sway * 0.06)


## Sırttaki saçta (0 yukarı, 1 yer) ve başın önündeki saçta bir yer.
func _back_at(p: Dictionary, t: float) -> Vector2:
	var line := curve(hang(p, _b(p, -44, -76), Vector2(p.hip.x - 58, -4), -7.0, 2.8, 74.0), 4)
	return line[int(t * (line.size() - 1))]


func _front_at(p: Dictionary, t: float) -> Vector2:
	var line := curve(hang(p, face_at(p) + Vector2(-17, 3), Vector2(face_at(p).x - 40, 0), -4.0, 1.6, 66.0), 4)
	return line[int(t * (line.size() - 1))]


func lights_of(p: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array([_front_at(p, 0.42) + Vector2(4, 0), _back_at(p, 0.1), _back_at(p, 0.62), _front_at(p, 0.86), _back_at(p, 0.95) + Vector2(-8, -3), _front_at(p, 0.12)])
	return out


func fall_angle() -> float:
	return 0.0


func animations() -> Dictionary:
	var stalk := pose({hip = Vector2(-10, -56), chest = Vector2(22, -44), face = Vector2(36, 9), tilt = 34.0, hand = Vector2(40, -14), far_hand = Vector2(64, -14)})
	var high := pose({hip = Vector2(-16, -57), chest = Vector2(8, -48), face = Vector2(33, 4), tilt = 20.0, jaw = 0.4, hand = Vector2(-2, -150), grip = 20.0, splay = 1.2,
			far_hand = Vector2(58, -20), sway = -1.0})
	var cut := pose({hip = Vector2(4, -50), chest = Vector2(34, -36), face = Vector2(34, 12), tilt = 44.0, jaw = 0.5, hand = Vector2(82, -26), grip = 118.0, splay = 0.8,
			far_hand = Vector2(50, -12), near_foot = Vector2(-20, 0), far_foot = Vector2(18, 0), sway = 2.0})
	var low := pose({hip = Vector2(-4, -50), chest = Vector2(32, -36), face = Vector2(34, 8), tilt = 36.0, jaw = 0.4, hand = Vector2(8, -18), grip = 215.0, splay = 0.6,
			far_hand = Vector2(14, -34), far_grip = 230.0, far_foot = Vector2(14, 0), sway = 0.0})
	var rake := pose({hip = Vector2(6, -54), chest = Vector2(26, -43), face = Vector2(34, 2), tilt = 22.0, jaw = 0.8, hand = Vector2(72, -96), grip = 52.0, splay = 1.2,
			far_hand = Vector2(90, -52), far_grip = 84.0, near_foot = Vector2(-18, 0), far_foot = Vector2(18, 0), sway = 2.0})
	# Saçın kırbacı: başını geriye atar, saçı tepesinde toplanır, öne iner
	var gather := pose({hip = Vector2(-16, -57), chest = Vector2(4, -48), face = Vector2(28, -4), tilt = -8.0, jaw = 1.0, hand = Vector2(26, -26), far_hand = Vector2(44, -34), splay = 1.4,
			whip = Vector2(-52, -152), coil = Vector2(-22, -148), whip_w = 1.0, spread = 1.4, sway = -2.0})
	var strike := pose({hip = Vector2(4, -50), chest = Vector2(34, -36), face = Vector2(32, 14), tilt = 48.0, jaw = 1.0, hand = Vector2(40, -13), far_hand = Vector2(66, -12), splay = 0.8,
			near_foot = Vector2(-20, 0), far_foot = Vector2(18, 0), whip = Vector2(100, -14), coil = Vector2(98, -104), whip_w = 1.0, spread = 2.4, sway = 2.4})

	# Yere çakılma
	var crouch := pose({hip = Vector2(-10, -34), chest = Vector2(30, -36), face = Vector2(34, 6), tilt = 26.0, hand = Vector2(36, -12), far_hand = Vector2(56, -12), sway = 0.6})
	var rising := pose({airborne = true, air = 1.0, flow = Vector2(-0.12, 0.85), hip = Vector2(-4, -58), chest = Vector2(8, -48), face = Vector2(24, 6), tilt = 30.0, hand = Vector2(8, -14), far_hand = Vector2(28, -18),
			grip = 180.0, far_grip = 176.0, near_foot = Vector2(-12, 4), far_foot = Vector2(0, 2)})
	var hovering := pose({airborne = true, air = 1.0, flow = Vector2(-0.62, -0.62), hip = Vector2(-14, -66), chest = Vector2(26, -36), face = Vector2(26, 20), tilt = 62.0, jaw = 1.0, hand = Vector2(54, -128), far_hand = Vector2(76, -96),
			grip = 40.0, far_grip = 70.0, splay = 1.4, near_foot = Vector2(-34, -30), far_foot = Vector2(-22, -24)})
	var diving := pose({airborne = true, air = 1.0, flow = Vector2(-0.36, -0.9), hip = Vector2(-14, -62), chest = Vector2(24, -28), face = Vector2(22, 22), tilt = 66.0, jaw = 1.0, hand = Vector2(26, -8), far_hand = Vector2(46, -10),
			grip = 175.0, far_grip = 165.0, splay = 1.0, near_foot = Vector2(-44, -50), far_foot = Vector2(-36, -40)})
	var impact := pose({hip = Vector2(-18, -34), chest = Vector2(34, -22), face = Vector2(30, 14), tilt = 46.0, jaw = 1.0, hand = Vector2(28, -11), far_hand = Vector2(58, -11), splay = 1.8, sway = -3.0,
			near_foot = Vector2(-30, 0), far_foot = Vector2(-8, 0)})
	var spent := pose({hip = Vector2(-16, -36), chest = Vector2(32, -20), face = Vector2(28, 16), tilt = 52.0, jaw = 0.4, hand = Vector2(30, -12), far_hand = Vector2(54, -12),
			near_foot = Vector2(-28, 0), far_foot = Vector2(-8, 0)})

	# Büyü, yara, ölüm
	var curled := pose({hip = Vector2(-10, -44), chest = Vector2(26, -36), face = Vector2(20, 18), tilt = 62.0, hand = Vector2(26, -40), far_hand = Vector2(38, -44), grip = 30.0, far_grip = 20.0})
	var struck := pose({hip = Vector2(-18, -54), chest = Vector2(4, -46), face = Vector2(28, -6), tilt = -6.0, jaw = 1.0, hand = Vector2(40, -40), grip = 110.0, far_hand = Vector2(58, -56), far_grip = 70.0, splay = 1.4, sway = 3.0})
	var slumped := pose({hip = Vector2(-14, -33), chest = Vector2(34, -20), face = Vector2(24, 20), tilt = 74.0, jaw = 0.4, hand = Vector2(26, -11), far_hand = Vector2(48, -11), near_foot = Vector2(-28, 0), far_foot = Vector2(-6, 0)})
	# 2. forma geçiş: iki büklüm sarsılır, dirsekleri kırılır, giysisi yırtılır, dört ayağının üstüne düşer
	var buckle := pose({hip = Vector2(-16, -46), chest = Vector2(30, -26), face = Vector2(30, 12), tilt = 50.0, jaw = 0.5, hand = Vector2(22, -12), far_hand = Vector2(44, -12), tear = 0.3})
	var crack := pose({hip = Vector2(-20, -52), chest = Vector2(20, -44), face = Vector2(28, -4), tilt = -12.0, jaw = 1.0, hand = Vector2(16, -30), grip = 200.0, far_hand = Vector2(66, -34), far_grip = 110.0, splay = 1.8, tear = 0.7, sway = 2.0})
	var broken := pose({hip = Vector2(-26, -44), chest = Vector2(44, -14), face = Vector2(32, 10), tilt = 26.0, jaw = 0.8, hand = Vector2(24, -13), far_hand = Vector2(50, -13), near_foot = Vector2(-40, 0), far_foot = Vector2(-20, 0), tear = 1.0})

	return {
		Idle = {fps = 6.0, loop = true, frames = waving(rest, 8, 1.6)},
		Chase = {fps = 7.0, loop = true, frames = waving(stalk, 8, 1.4)},
		Chase_move = {fps = 9.0, loop = true, frames = _walk(stalk, 8)},
		claw_1_windup = _once(_tween(stalk, high, 5) + [pose({hand = high.hand + Vector2(-3, -1)}, high)]),
		claw_1_active = _once([cut, pose({hand = cut.hand + Vector2(-6, 9), grip = 135.0}, cut)]),
		claw_1_recovery = _once(_tween(pose({hand = Vector2(58, -14), grip = 150.0}, cut), low, 3)),
		claw_3_windup = _once(_tween(low, pose({hand = low.hand + Vector2(-5, -5), hip = low.hip + Vector2(-3, 1)}, low), 4)),
		claw_3_active = _once([rake, pose({hand = rake.hand + Vector2(-6, -8), grip = 30.0, far_hand = rake.far_hand + Vector2(-6, -9)}, rake)]),
		claw_3_recovery = _once(_tween(rake, stalk, 6)),
		claw_2_windup = _once(_tween(pose({whip = Vector2(-20, -96), coil = Vector2(0, -122), whip_w = 0.0}, rake), gather, 4) + [pose({whip = gather.whip + Vector2(-4, 4)}, gather)]),
		claw_2_active = _once([strike, pose({whip = strike.whip + Vector2(-3, 8), spread = 2.8}, strike)]),
		claw_2_recovery = _once(_tween(strike, pose({whip = Vector2(58, -4), coil = Vector2(58, -50), whip_w = 0.0}, stalk), 7)),
		slam_windup = _once(_tween(stalk, crouch, 4)),
		slam_active = _once([pose({shock = 1.0}, impact)]),
		slam_recovery = _once([pose({shock = 1.5}, blend(impact, spent, 0.3)), pose({shock = 2.1}, blend(impact, spent, 0.7))]
				+ _tween(spent, pose({hip = spent.hip + Vector2(0, 1)}, spent), 2) + _tween(spent, stalk, 4)),
		Slam_rise = {fps = 10.0, loop = true, frames = waving(rising, 4, 0.0)},
		Slam_hover = {fps = 12.0, loop = true, frames = waving(hovering, 6, 1.0)},
		Slam_drop = {fps = 14.0, loop = true, frames = waving(diving, 4, 0.0)},
		Teleport = _once(_tween(stalk, curled, 4) + _tween(curled, stalk, 4), 16.0),
		Shift_out = _once(_tween(struck, buckle, 3) + _shiver(buckle, 3) + _tween(buckle, crack, 1, 1.0) + _shiver(crack, 4, 1.4) + _tween(crack, broken, 2, 1.6) + _shiver(broken, 3, 0.6), 7.0),
		Hurt = _once([struck, pose({hip = struck.hip + Vector2(-2, 1)}, struck)] + _tween(struck, slumped, 3) + _tween(slumped, stalk, 2), 8.0),
		Stunned = {fps = 6.0, loop = true, frames = waving(slumped, 6, 1.0)},
		Dead = _once(_tween(struck, crack, 3) + _shiver(crack, 3) + _tween(crack, slumped, 8), 7.0),
	}


## Ağır adım: eller de yere basıp çeker, ayaklar geriye dönük sürünür.
func _walk(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var near := _foot(phase, 11.0, 6.0, 0.6)
		var far := _foot(fposmod(phase + 0.5, 1.0), 11.0, 6.0, 0.6)
		var near_hand := _foot(fposmod(phase + 0.55, 1.0), 12.0, 11.0, 0.62)
		var far_hand := _foot(fposmod(phase + 0.05, 1.0), 12.0, 11.0, 0.62)
		frames.append(pose({
			near_foot = Vector2(-12 + near.x, near.y), far_foot = Vector2(4 + far.x, far.y),
			hand = base.hand + Vector2(near_hand.x, near_hand.y), far_hand = base.far_hand + Vector2(far_hand.x - 4, far_hand.y),
			hip = base.hip + Vector2(0, cos(phase * TAU * 2.0) * 1.6), face = base.face + Vector2(sin(phase * TAU * 2.0) * 1.4, cos(phase * TAU * 2.0 + 0.8) * 1.4),
			tilt = base.tilt + sin(phase * TAU) * 3.0, wave = base.wave + phase, sway = sin(phase * TAU * 2.0) * 0.8 + 0.8,
		}, base))
	return frames
