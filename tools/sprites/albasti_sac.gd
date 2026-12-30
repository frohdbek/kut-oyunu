extends "res://tools/sprites/albasti_beden.gd"
## Albastı'nın 3. formu, saçtan yükselen: belden aşağısı saçtır, gövdesi kundak bezine sarılıdır, sırtındaki yumakta çalınan canlar durur.
## Saç kırbacıyla vurur, saçının üstünde yükselip yukarıdan iner. Ölünce yumak çözülür (`knot` 1'den 0'a).

const UPPER := 41.0
const LOWER := 65.0


func _init() -> void:
	super()
	hip0 = Vector2(-5, -40)
	chest0 = Vector2(0, -102)
	iris = Color("9fe4ea")
	throat = Color("5fb8c4")
	glints = {claw_1_windup = "whip", claw_2_windup = "whip", claw_3_windup = "hand", lash_windup = "whip"}
	rest = {
		hip = hip0, chest = chest0 - hip0, face = Vector2(24, -13), tilt = 14.0, jaw = 0.0,
		hand = Vector2(32, -26), far_hand = Vector2(56, -40), grip = 160.0, far_grip = 162.0, splay = 0.3,
		wave = 0.0, sway = 0.0, air = 0.0, flow = Vector2(-0.3, 1.0), airborne = false, shock = 0.0,
		whip = Vector2(-50, -90), coil = Vector2(-88, -76), whip_w = 1.0, spread = 1.2, knot = 1.0, puff = 1.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	shock(canvas, p.shock)
	for i in 9: # Yere yayılan, onu kaldıran saç
		var a := -1.0 + i * 0.25
		var root: Vector2 = p.hip + Vector2(-1 + a * 8, -4)
		var points := [root, p.hip.lerp(Vector2(p.hip.x, -4), 0.45) + Vector2(a * 26 * p.puff, 0)]
		if p.air > 0.0:
			points = [root]
			points.append_array(hang(p, root, Vector2.ZERO, 0.0, a * 5.0, 60.0 + (i % 3) * 14.0))
		else:
			points.append_array(spread(p, Vector2(p.hip.x + 1 + a * 50 * p.puff, -4), a * 46.0, 4.0 + (i % 3) * 4.0, i * 1.3).slice(1))
		tube(canvas, points, 7.0, 0.7, hair_far, i * 2)
	whip(canvas, p, _root(p), hair, 3, 4.6)
	_ball(canvas, p)
	limb(canvas, p, _b(p, 6, -100), p.far_hand, UPPER - 2.0, LOWER - 12.0, 1.0, p.far_grip, skin_far, 3.2, 17.0)
	_wrapped(canvas, p)
	for i in 7: # Belden aşağısı saç: gövdeyi yutar
		var root: Vector2 = p.hip + Vector2(-13 + i * 4.4, -18 + absf(i - 3) * 2)
		var points := [root]
		points.append_array(hang(p, p.hip + Vector2(-15 + i * 5, 0), Vector2(p.hip.x - 34 * p.puff + i * 11.5 * p.puff, -3), (i - 3) * 1.5, i * 0.9, 58.0))
		tube(canvas, points, 5.0, 2.4, hair, i * 2)
	_things_behind(canvas, p)
	var nape := _b(p, 6, -106)
	canvas.merged([[nape, _h(p, -7, 2), 3.2, 2.8]], skin, skin[0])
	limb(canvas, p, _b(p, -3, -102), p.hand, UPPER, LOWER, 1.0, p.grip, skin, 3.7, 15.0)
	face(canvas, p)
	_locks(canvas, p)
	_things_front(canvas, p)


func _root(p: Dictionary) -> Vector2:
	return p.hip + Vector2(-16, 8 - 8 * p.air)


func _ball_at(p: Dictionary) -> Vector2:
	return _b(p, -30, -94) + Vector2(sin(p.wave * TAU) * 1.0 - p.sway * 1.5, (1.0 - p.knot) * 10.0)


## Sırttaki yumak: iç içe dolanmış tutamlar. Çözüldükçe küçülür, uçları yere dökülür.
func _ball(canvas: Canvas, p: Dictionary) -> void:
	var at := _ball_at(p)
	var size: Vector2 = Vector2(20, 22) * (0.35 + 0.65 * p.knot)
	canvas.merged([[_b(p, -6, -100), at, 8.0, 9.0]], hair_far, hair_far[0])
	canvas.ellipse(at, size, hair_far)
	for i in 7:
		var t := i * 0.9 + sin(p.wave * TAU) * 0.08
		tube(canvas, [at + Vector2(cos(t), sin(t)) * size * 0.95, at + Vector2(cos(t + 1.2), sin(t + 1.2)) * size * 0.62, at + Vector2(cos(t + 2.6), sin(t + 2.6)) * size * 0.9], 2.6, 1.6, hair, i)
	if p.knot < 0.95:
		var loose: float = 1.0 - p.knot
		for i in 6:
			var root := at + Vector2(-size.x + i * size.x * 0.4, size.y * 0.5)
			tube(canvas, hang(p, root, Vector2(root.x - 14 + i * 4, lerpf(root.y + 6.0, -2.0, loose)), -4.0, i * 1.1), 2.6, 0.8, hair if i % 2 else hair_far, i)


func _wrapped(canvas: Canvas, p: Dictionary) -> void:
	var body := PackedVector2Array()
	for at: Array in [[10, -108], [-2, -112], [-14, -106], [-20, -92], [-18, -74], [-14, -58], [-17, -40], [8, -40], [4, -58], [0, -74], [5, -90], [12, -98]]:
		body.append(_b(p, at[0], at[1]))
	canvas.cloth(body, SWADDLE)
	for i in 11:
		var y := -106.0 + i * 6.0
		var x := -18.0 + absf(i - 3) * 0.6
		canvas.line(_b(p, x - 2, y + 4), _b(p, x + 26, y - 1), SWADDLE[0], true)
		canvas.line(_b(p, x - 2, y + 2), _b(p, x + 26, y - 3), STITCH if i % 3 == 1 else SWADDLE[1], true)
	for l: Array in [[-15, -62, 20.0], [6, -60, 16.0]]: # Al giysiden kalan
		var root := _b(p, l[0], l[1])
		tube(canvas, [root, root + Vector2(sin(p.wave * TAU) - p.sway, l[2] * 0.5), root + Vector2(sin(p.wave * TAU - 1.0) * 2.0 - p.sway * 2.0, l[2])], 2.4, 0.6, AL)


func _locks(canvas: Canvas, p: Dictionary) -> void:
	tube(canvas, [_h(p, 2, -13), _h(p, -6, -14), _h(p, -14, -9), _b(p, -4, -114), _b(p, -20, -108)], 4.6, 5.4, hair, 1)
	var at := face_at(p)
	var lean := deg_to_rad(p.tilt * 0.35)
	for i in 4:
		var points := [at + Vector2(-1.0 - i * 3.0, -13.0).rotated(lean)]
		points.append_array(hang(p, at + Vector2(-9.0 - i * 3.0, 4.0).rotated(lean), Vector2(at.x - 12 - i * 7, maxf(at.y + 66.0, -30.0) if at.y < -70.0 else -2.0), -2.0, i * 0.9, 58.0))
		tube(canvas, points, 3.4, 1.6, hair, i * 3)
	tube(canvas, [_h(p, 3, -13), _h(p, 12, -6), _h(p, 13, 8) + Vector2(-p.sway, 0), at + Vector2(16 + sin(p.wave * TAU) * 2.0 - p.sway * 2.0, 30)], 2.0, 0.5, hair, 2)


func _things_behind(canvas: Canvas, p: Dictionary) -> void:
	band(canvas, p, _ball_at(p) + Vector2(-5, 18), 38.0, 0.0)
	var line := whip_points(p, _root(p), 1, 3)
	if p.whip_w > 0.5:
		band(canvas, p, line[2], 22.0, 1.2, 1.8)
	bootie(canvas, p.hip + Vector2(-20, 6), AL, 0.3)


func _things_front(canvas: Canvas, p: Dictionary) -> void:
	bootie(canvas, p.hip + Vector2(-34, minf(-p.hip.y * 0.7, 28.0)).lerp(Vector2(-6, 12), p.air), Palette.GOLD, -0.2)
	bootie(canvas, p.hip + Vector2(9, 14), AL, 0.2)


func lights_of(p: Dictionary) -> PackedVector2Array:
	var at := _ball_at(p)
	var size: float = 0.35 + 0.65 * p.knot
	var out := PackedVector2Array()
	for l: Array in [[-1, 1], [-8, -9], [7, -4], [-11, 5], [3, -14], [4, 11], [-3, 14]]:
		out.append(at + Vector2(l[0], l[1]) * size)
	out.append(whip_points(p, _root(p), 1, 3)[2] + Vector2(3, 0))
	out.append(p.hip + Vector2(-9, 20))
	return out


func animations() -> Dictionary:
	var stalk := pose({chest = Vector2(10, -61), face = Vector2(25, -9), tilt = 20.0, hand = Vector2(40, -30), far_hand = Vector2(62, -46)})
	var glide := pose({hip = Vector2(-2, -42), chest = Vector2(18, -58), face = Vector2(27, -6), tilt = 22.0, sway = 2.0, whip = Vector2(-80, -84), coil = Vector2(-90, -50)}, stalk)
	# Kırbaç yukarıdan öne iner
	var over := pose({hip = Vector2(-10, -42), chest = Vector2(-2, -62), face = Vector2(22, -14), tilt = 0.0, jaw = 0.4, whip = Vector2(-66, -158), coil = Vector2(-72, -112), hand = Vector2(20, -50), far_hand = Vector2(48, -70), far_grip = 70.0, splay = 1.4, sway = -2.0})
	var lash := pose({hip = Vector2(2, -40), chest = Vector2(24, -54), face = Vector2(26, -3), tilt = 30.0, jaw = 0.8, whip = Vector2(98, -24), coil = Vector2(66, -146), spread = 3.0, hand = Vector2(20, -34), far_hand = Vector2(34, -60), sway = 2.4})
	# Kırbaç dipten süpürür
	var low := pose({hip = Vector2(-8, -36), chest = Vector2(16, -56), face = Vector2(26, -6), tilt = 26.0, jaw = 0.4, whip = Vector2(-96, -20), coil = Vector2(-66, -14), hand = Vector2(12, -40), far_hand = Vector2(40, -44), sway = -1.0})
	var sweep := pose({hip = Vector2(4, -38), chest = Vector2(8, -60), face = Vector2(25, -10), tilt = 12.0, jaw = 0.8, whip = Vector2(96, -46), coil = Vector2(54, -8), spread = 3.0, hand = Vector2(10, -60), grip = 230.0, far_hand = Vector2(54, -92), far_grip = 60.0, splay = 1.2, sway = 2.0})
	# Yükselip iki eli ve kırbacıyla birden iner
	var loom := pose({hip = Vector2(-8, -56), chest = Vector2(-2, -62), face = Vector2(23, -12), tilt = 4.0, jaw = 1.0, whip = Vector2(-20, -176), coil = Vector2(-76, -146), hand = Vector2(10, -154), grip = 10.0, far_hand = Vector2(58, -152), far_grip = 40.0, splay = 1.8, sway = -2.0})
	var rend := pose({hip = Vector2(6, -36), chest = Vector2(34, -48), face = Vector2(26, 4), tilt = 40.0, jaw = 1.0, whip = Vector2(100, -10), coil = Vector2(84, -132), spread = 3.6, hand = Vector2(76, -26), grip = 130.0, far_hand = Vector2(92, -38), far_grip = 116.0, splay = 1.2, sway = 3.0})
	var reared := pose({hip = Vector2(-10, -46), chest = Vector2(-10, -61), face = Vector2(20, -17), tilt = -22.0, jaw = 1.0, whip = Vector2(-84, -150), coil = Vector2(-94, -92), hand = Vector2(8, -60), grip = 220.0, far_hand = Vector2(50, -76), far_grip = 60.0, splay = 1.6, puff = 0.7, sway = -2.0})
	var slammed := pose({hip = Vector2(0, -30), chest = Vector2(30, -50), face = Vector2(26, 6), tilt = 44.0, jaw = 1.0, whip = Vector2(74, -8), coil = Vector2(48, -116), spread = 4.0, hand = Vector2(30, -13), far_hand = Vector2(66, -13), splay = 1.6, puff = 1.3, sway = 2.0, shock = 0.8})
	# Hayalet atılışı: yere koşut süzülür
	var drawn := pose({hip = Vector2(-18, -44), chest = Vector2(-6, -60), face = Vector2(22, -13), tilt = 4.0, jaw = 0.4, hand = Vector2(-16, -70), grip = 260.0, far_hand = Vector2(10, -60), far_grip = 230.0, whip = Vector2(-86, -60), coil = Vector2(-80, -30), puff = 0.7, sway = -2.0})
	var soaring := pose({airborne = true, air = 1.0, flow = Vector2(-1.0, 0.12), hip = Vector2(-24, -44), chest = Vector2(56, -20), face = Vector2(26, 0), tilt = 14.0, jaw = 1.0, hand = Vector2(92, -44), grip = 96.0, far_hand = Vector2(96, -66), far_grip = 84.0, splay = 1.4, whip = Vector2(-112, -84), coil = Vector2(-74, -70), sway = 1.0})

	var crouch := pose({hip = Vector2(-6, -24), chest = Vector2(12, -56), face = Vector2(24, -8), tilt = 6.0, jaw = 0.4, hand = Vector2(34, -13), far_hand = Vector2(58, -13), puff = 1.35, whip = Vector2(-88, -30), coil = Vector2(-74, -24)})
	var rising := pose({airborne = true, air = 1.0, flow = Vector2(-0.05, 0.86), hip = Vector2(-6, -44), chest = Vector2(4, -62), face = Vector2(22, -15), tilt = -10.0, hand = Vector2(6, -30), grip = 184.0, far_hand = Vector2(34, -36), far_grip = 170.0, whip = Vector2(-40, 16), coil = Vector2(-46, -20)})
	var hovering := pose({airborne = true, air = 1.0, flow = Vector2(-0.5, 0.5), hip = Vector2(-10, -56), chest = Vector2(18, -54), face = Vector2(24, 2), tilt = 40.0, jaw = 1.0, hand = Vector2(4, -164), grip = 0.0, far_hand = Vector2(66, -140), far_grip = 40.0, splay = 1.8, whip = Vector2(-90, -140), coil = Vector2(-84, -84), spread = 3.0})
	var diving := pose({airborne = true, air = 1.0, flow = Vector2(-0.35, -0.8), hip = Vector2(-20, -78), chest = Vector2(34, 26), face = Vector2(18, 18), tilt = 70.0, jaw = 1.0, hand = Vector2(8, -6), grip = 180.0, far_hand = Vector2(40, -8), far_grip = 168.0, splay = 1.4, whip = Vector2(-70, -150), coil = Vector2(-60, -110), spread = 3.0})
	var impact := pose({hip = Vector2(-10, -26), chest = Vector2(34, -40), face = Vector2(26, 8), tilt = 44.0, jaw = 1.0, hand = Vector2(26, -12), far_hand = Vector2(66, -12), splay = 2.0, puff = 1.5, sway = -3.0, whip = Vector2(-88, -110), coil = Vector2(-84, -56), spread = 3.6})
	var spent := pose({hip = Vector2(-8, -24), chest = Vector2(34, -38), face = Vector2(24, 12), tilt = 52.0, jaw = 0.4, hand = Vector2(28, -12), far_hand = Vector2(62, -12), puff = 1.3, whip = Vector2(-98, -12), coil = Vector2(-70, -20)})

	var curled := pose({hip = Vector2(-6, -34), chest = Vector2(18, -52), face = Vector2(18, 4), tilt = 56.0, hand = Vector2(22, -62), grip = 20.0, far_hand = Vector2(34, -66), far_grip = 0.0, whip = Vector2(-44, -70), coil = Vector2(-72, -54)})
	var calling := pose({hip = Vector2(-8, -56), chest = Vector2(-6, -62), face = Vector2(20, -18), tilt = -26.0, jaw = 1.0, hand = Vector2(-30, -140), grip = 330.0, far_hand = Vector2(66, -138), far_grip = 40.0, splay = 1.8, whip = Vector2(-90, -150), coil = Vector2(-92, -96), spread = 3.6, puff = 1.1})
	var struck := pose({hip = Vector2(-14, -40), chest = Vector2(-12, -60), face = Vector2(20, -18), tilt = -28.0, jaw = 1.0, hand = Vector2(30, -70), grip = 70.0, far_hand = Vector2(54, -84), far_grip = 50.0, splay = 1.6, sway = 3.0, whip = Vector2(-60, -60), coil = Vector2(-88, -50)})
	# Kutu koparılınca saç onu taşımaz: yere çöker, başı düşer
	var kneeling := pose({hip = Vector2(-10, -18), chest = Vector2(36, -44), face = Vector2(24, 14), tilt = 60.0, jaw = 0.4, hand = Vector2(22, -11), far_hand = Vector2(58, -11), puff = 1.25, whip = Vector2(-100, -5), coil = Vector2(-66, -10)})
	# 2. formdan geliş: yığılmış durur, saçı kabarır, onu havaya kaldırır
	var heap := pose({hip = Vector2(-20, -11), chest = Vector2(56, -14), face = Vector2(26, 5), tilt = 66.0, hand = Vector2(40, -9), far_hand = Vector2(80, -9), knot = 0.05, puff = 0.7, whip = Vector2(-90, -4), coil = Vector2(-60, -6), whip_w = 0.6})
	var swell := pose({hip = Vector2(-14, -22), chest = Vector2(44, -32), face = Vector2(20, 14), tilt = 78.0, hand = Vector2(36, -10), grip = 184.0, far_hand = Vector2(64, -10), far_grip = 180.0, knot = 0.4, puff = 1.4, whip = Vector2(-92, -40), coil = Vector2(-72, -20), whip_w = 0.8})
	var hung := pose({hip = Vector2(-8, -58), chest = Vector2(20, -58), face = Vector2(14, 10), tilt = 82.0, hand = Vector2(16, -34), grip = 182.0, far_hand = Vector2(34, -44), far_grip = 178.0, knot = 0.8, puff = 1.0, whip = Vector2(-84, -110), coil = Vector2(-90, -64)})
	# Ölüm: yumak çözülür, saç onu bırakır
	var letting := pose({hip = Vector2(-8, -44), chest = Vector2(4, -62), face = Vector2(21, -14), tilt = -20.0, jaw = 0.4, hand = Vector2(24, -34), far_hand = Vector2(46, -44), knot = 0.5, whip = Vector2(-92, -30), coil = Vector2(-80, -26), whip_w = 0.7})
	var undone := pose({hip = Vector2(-9, -40), chest = Vector2(8, -58), tilt = -6.0, knot = 0.0, puff = 1.2, whip = Vector2(-94, -12), coil = Vector2(-76, -12), whip_w = 0.55}, letting)
	var gone := pose({hip = Vector2(-12, -14), chest = Vector2(46, -32), face = Vector2(24, 13), tilt = 70.0, jaw = 0.0, hand = Vector2(30, -9), far_hand = Vector2(66, -9), splay = 0.4, knot = 0.0, puff = 1.4, whip = Vector2(-96, -3), coil = Vector2(-62, -5), whip_w = 0.4})

	return {
		Idle = {fps = 7.0, loop = true, frames = waving(rest, 8, 2.2)},
		Chase = {fps = 8.0, loop = true, frames = waving(stalk, 8, 2.2)},
		Chase_move = {fps = 9.0, loop = true, frames = waving(glide, 8, 2.4)},
		claw_1_windup = _once(_tween(stalk, over, 5) + [pose({whip = over.whip + Vector2(-6, 3)}, over)]),
		claw_1_active = _once([lash, pose({whip = lash.whip + Vector2(-4, 12), spread = 3.8}, lash)]),
		claw_1_recovery = _once(_tween(pose({whip = Vector2(30, -20), coil = Vector2(10, -70)}, lash), low, 3)),
		claw_2_windup = _once(_tween(low, pose({whip = Vector2(-104, -12), coil = Vector2(-70, -10), hip = Vector2(-11, -35)}, low), 4)),
		claw_2_active = _once([sweep, pose({whip = sweep.whip + Vector2(-8, -18), spread = 3.8}, sweep)]),
		claw_2_recovery = _once(_tween(pose({whip = Vector2(20, -80), coil = Vector2(-20, -60)}, sweep), stalk, 6)),
		claw_3_windup = _once(_tween(pose({whip = Vector2(20, -80), coil = Vector2(-20, -60)}, sweep), loom, 4) + [pose({hip = loom.hip + Vector2(-1, -1)}, loom)]),
		claw_3_active = _once([rend, pose({whip = rend.whip + Vector2(-4, 4), spread = 4.4}, rend)]),
		claw_3_recovery = _once(_tween(rend, pose({whip = Vector2(20, -70), coil = Vector2(-20, -70)}, blend(rend, stalk, 0.5)), 3) + _tween(pose({whip = Vector2(20, -70), coil = Vector2(-20, -70)}, blend(rend, stalk, 0.5)), stalk, 4)),
		slam_windup = _once(_tween(stalk, crouch, 4)),
		slam_active = _once([pose({shock = 1.0}, impact)]),
		slam_recovery = _once([pose({shock = 1.5}, blend(impact, spent, 0.3)), pose({shock = 2.1}, blend(impact, spent, 0.7))]
				+ _tween(spent, pose({hip = spent.hip + Vector2(0, 1)}, spent), 2) + _tween(spent, stalk, 4)),
		lash_windup = _once(_tween(stalk, reared, 5) + [pose({whip = reared.whip + Vector2(-5, 2)}, reared)]),
		lash_active = _once([slammed]),
		lash_recovery = _once(_tween(slammed, pose({whip = Vector2(70, -4), coil = Vector2(44, -84), shock = 1.8}, slammed), 3) + _tween(pose({whip = Vector2(10, -70), coil = Vector2(-30, -70), shock = 0.0}, slammed), stalk, 4)),
		dash_windup = _once(_tween(stalk, drawn, 5) + [pose({hip = drawn.hip + Vector2(-2, 0)}, drawn)]),
		dash_active = _once(waving(soaring, 4, 1.0)),
		dash_recovery = _once([pose({hip = Vector2(0, -34), chest = Vector2(44, -36), sway = -3.0}, spent)] + _tween(spent, pose({hip = spent.hip + Vector2(0, 1)}, spent), 4) + _tween(spent, stalk, 4)),
		Fade = _once(_tween(kneeling, curled, 4) + _tween(curled, stalk, 4), 8.5),
		Slam_rise = {fps = 10.0, loop = true, frames = waving(rising, 4, 0.0)},
		Slam_hover = {fps = 12.0, loop = true, frames = waving(hovering, 6, 1.0)},
		Slam_drop = {fps = 14.0, loop = true, frames = waving(diving, 4, 0.0)},
		Teleport = _once(_tween(stalk, curled, 4) + _tween(curled, stalk, 4), 16.0),
		Shift_in = _once(_tween(heap, heap, 6) + _tween(heap, swell, 5, 1.8) + _shiver(swell, 2, 0.6) + _tween(swell, hung, 5, 1.4) + _tween(hung, hung, 2) + _tween(hung, calling, 1, 1.0) + _shiver(calling, 6, 1.0) + _tween(calling, stalk, 2), 9.0),
		Hurt = _once([struck, pose({hip = struck.hip + Vector2(-2, 1)}, struck)] + _tween(struck, kneeling, 3) + _tween(kneeling, stalk, 2), 8.0),
		Stunned = {fps = 6.0, loop = true, frames = waving(kneeling, 6, 1.0)},
		Dead = _once(_tween(struck, letting, 3) + _tween(letting, undone, 6) + _shiver(undone, 2, 0.5) + _tween(undone, gone, 8, 1.4) + _tween(gone, gone, 3), 6.5),
	}
