extends "res://tools/sprites/albasti_beden.gd"
## Albastı'nın 2. formu, dört ayak: giysisi yırtılmış, dirsekleri sırtından yüksek, karnı yerde; karanlıkta gözleri ve ağzı parlar.
## Sürünerek atılır, ısırır gibi pençeler; ardındaki saç pençesi yere iner.

const UPPER := 42.0
const LOWER := 88.0


func _init() -> void:
	super()
	hip0 = Vector2(-36, -43)
	chest0 = Vector2(23, -62)
	throat = THROAT
	glints = {claw_1_windup = "hand", claw_2_windup = "far_hand"} # Kırbaç karanlıkta seçilmez: uyarı yüzünde
	iris = Color("e8553a")
	rest = {
		hip = hip0, chest = chest0 - hip0, face = Vector2(34, 8), tilt = 8.0, jaw = 0.4,
		hand = Vector2(38, -13), far_hand = Vector2(66, -13), grip = 156.0, far_grip = 150.0, splay = 0.2,
		near_foot = Vector2(-44, 0), far_foot = Vector2(-20, 0), wave = 0.0, sway = 0.0,
		air = 0.0, flow = Vector2(-0.8, -0.5), airborne = false, shock = 0.0,
		whip = Vector2(-34, -84), coil = Vector2(-78, -58), whip_w = 1.0, spread = 2.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	shock(canvas, p.shock)
	_floor_hair(canvas, p)
	whip(canvas, p, _tail(p), hair, 5, 4.0)
	limb(canvas, p, _b(p, 26, -62), p.far_hand, UPPER, LOWER - 4.0, 1.0, p.far_grip, skin_far, 3.4, 14.0)
	leg(canvas, p, p.hip + Vector2(3, -1), p.far_foot, 22.0, 50.0, skin_far)
	for i in 6: # Saç sırttan dökülür
		var points := [_b(p, 30 - i * 9, -72 + i), _b(p, 14 - i * 11, -84 + i * 2)]
		points.append_array(hang(p, _b(p, -12 - i * 9, -66 + i * 2), Vector2(p.hip.x + 20 - i * 12, -4), -5.0, i * 0.8, 64.0))
		tube(canvas, points, 5.4, 2.4, hair_far, i * 2)
	_shroud(canvas, p)
	leg(canvas, p, p.hip + Vector2(0, 1), p.near_foot, 24.0, 58.0, skin)
	_things_behind(canvas, p)
	limb(canvas, p, _b(p, 20, -62), p.hand, UPPER, LOWER, 1.0, p.grip, skin, 4.0, 16.0)
	var nape := _b(p, 30, -62)
	canvas.merged([[nape, _h(p, -8, -2), 3.8, 3.0]], skin, skin[0])
	face(canvas, p)
	head_hair(canvas, p, _b(p, 30, -66), Vector2(face_at(p).x - 6, 0), 8.0)
	_things_front(canvas, p)


## Saç pençesinin kökü: kalçanın gerisinde, yerde; havada kalçada.
func _tail(p: Dictionary) -> Vector2:
	return Vector2(p.hip.x - 14, lerpf(-4.0, p.hip.y, p.air))


func _floor_hair(canvas: Canvas, p: Dictionary) -> void:
	var x: float = p.hip.x
	for l: Array in [[6, -74, 5.0], [16, -62, 14.0], [2, -84, 0.0], [44, 58, 6.0], [36, 72, 0.0]]:
		if p.air > 0.0 and l[1] > 0:
			continue
		tube(canvas, spread(p, Vector2(x + l[0], p.hip.y * lerpf(0.1, 0.9, p.air)), l[1], l[2], l[1]), 5.0, 0.6, hair_far, int(l[1]))


func _loose(p: Dictionary, x: float, y: float) -> Vector2:
	var at := _b(p, x, y)
	var drop := clampf((y + 42.0) / 20.0, 0.0, 1.0)
	return at + Vector2(sin((p.wave + x * 0.04) * TAU) * 1.4 - p.sway * 1.8, 0) * drop


func _shroud(canvas: Canvas, p: Dictionary) -> void:
	var body := PackedVector2Array()
	for at: Array in [[36, -58], [30, -70], [14, -82], [-6, -86], [-26, -78], [-42, -60], [-46, -42], [-52, -26], [-42, -32], [-38, -20], [-30, -32], [-20, -26], [-14, -40], [0, -50], [18, -50], [30, -50]]:
		body.append(_loose(p, at[0], at[1]))
	canvas.cloth(body, shroud, 6)
	for i in 8:
		canvas.ellipse(_b(p, 28 - i * 9.4, -72 - sin(i / 7.0 * PI) * 14.0 + i * 1.6), Vector2(3.0, 2.6), shroud)
	var bone: Array[Color] = [shroud[0], shroud[1], shroud[1], shroud[2]]
	for i in 6: # Kaburgalar
		tube(canvas, [_b(p, 20 - i * 7, -76 if i in [1, 2, 3] else -74), _b(p, 22 - i * 7, -62), _b(p, 17 - i * 7, -52)], 1.0, 0.7, bone)
	if not has_things:
		return
	# Yırtılan al giysinin artıkları
	for l: Array in [[-40, -62, 34.0, 3.0], [-29, -58, 24.0, 2.6], [2, -54, 17.0, 2.2], [14, -53, 11.0, 2.0]]:
		var root := _b(p, l[0], l[1])
		var rag := []
		for k in 4:
			var t := k / 3.0
			var down := Vector2(0, 1).lerp(p.flow, p.air)
			rag.append(root + down * l[2] * t + Vector2((sin((p.wave - t * 0.6) * TAU + l[0]) * 2.2 - p.sway * 2.0) * t, 0))
		tube(canvas, rag, l[3], 0.6, AL)


func _things_behind(canvas: Canvas, p: Dictionary) -> void:
	band(canvas, p, _b(p, -8, -84), 40.0, 0.0)
	bootie(canvas, _b(p, -24, -46), Palette.GOLD, -0.2)
	if p.whip_w > 0.5:
		var line := whip_points(p, _tail(p), 1, 5)
		band(canvas, p, line[1], 22.0, 1.0, 1.9)
		bootie(canvas, line[2], AL, 0.6)


func _things_front(canvas: Canvas, p: Dictionary) -> void:
	var low := face_at(p) + Vector2(-13, 14)
	band(canvas, p, low, 20.0, 0.5, 1.8)
	bootie(canvas, low + Vector2(3, 0) + Vector2(0, 1).lerp(p.flow, p.air) * 24.0, AL, 0.2)


func lights_of(p: Dictionary) -> PackedVector2Array:
	var line := whip_points(p, _tail(p), 1, 5)
	return PackedVector2Array([_b(p, -20, -56), (line[3] as Vector2) + Vector2(0, 3), line[1], face_at(p) + Vector2(-6, 24), _tail(p) + Vector2(-34, -5).lerp(Vector2(-4, 4), p.air), _b(p, 6, -88)])


func animations() -> Dictionary:
	var stalk := pose({hip = Vector2(-36, -40), chest = Vector2(59, -15), face = Vector2(35, 4), tilt = 4.0})
	# Sürünerek atılma: geriye çekilir, sonra yere yapışık fırlar
	var coiled := pose({hip = Vector2(-42, -36), chest = Vector2(50, -26), face = Vector2(30, 2), tilt = -4.0, jaw = 0.8, hand = Vector2(6, -13), far_hand = Vector2(36, -13), sway = -1.6,
			near_foot = Vector2(-46, 0), far_foot = Vector2(-28, 0), whip = Vector2(-62, -112), coil = Vector2(-88, -70)})
	var lunge := pose({hip = Vector2(-26, -34), chest = Vector2(62, -6), face = Vector2(36, 2), tilt = 10.0, jaw = 1.0, hand = Vector2(88, -20), grip = 116.0, far_hand = Vector2(50, -13), splay = 1.4,
			near_foot = Vector2(-54, 0), far_foot = Vector2(-34, 0), whip = Vector2(-70, -40), coil = Vector2(-76, -70), sway = 2.0})
	var hooked := pose({hip = Vector2(-32, -38), chest = Vector2(58, -14), face = Vector2(33, 2), tilt = 0.0, jaw = 0.8, hand = Vector2(46, -13), far_hand = Vector2(40, -46), far_grip = 60.0, splay = 1.2})
	var rake := pose({hip = Vector2(-24, -38), chest = Vector2(60, -10), face = Vector2(36, 4), tilt = 12.0, jaw = 0.8, hand = Vector2(42, -13), far_hand = Vector2(96, -30), far_grip = 104.0, splay = 1.4,
			near_foot = Vector2(-50, 0), far_foot = Vector2(-26, 0), whip = Vector2(-66, -48), coil = Vector2(-78, -72), sway = 2.0})
	# Isırır gibi: iki pençe açılır, baş geri çekilir; ikisi birden kapanır
	var gaping := pose({hip = Vector2(-42, -40), chest = Vector2(46, -40), face = Vector2(28, -4), tilt = -24.0, jaw = 1.0, hand = Vector2(16, -122), grip = 20.0, far_hand = Vector2(72, -104), far_grip = 70.0, splay = 1.8,
			near_foot = Vector2(-50, 0), far_foot = Vector2(-28, 0), whip = Vector2(-64, -116), coil = Vector2(-90, -76), sway = -2.0})
	var snap := pose({hip = Vector2(-22, -36), chest = Vector2(62, -8), face = Vector2(40, 8), tilt = 26.0, jaw = 0.4, hand = Vector2(76, -16), grip = 200.0, far_hand = Vector2(94, -34), far_grip = 214.0, splay = 0.4,
			near_foot = Vector2(-52, 0), far_foot = Vector2(-30, 0), whip = Vector2(-60, -44), coil = Vector2(-74, -70), sway = 2.6})
	# Saç pençesi: sırtının üstünden kalkar, önüne iner
	var reared := pose({hip = Vector2(-38, -40), chest = Vector2(56, -22), face = Vector2(33, 0), tilt = -14.0, jaw = 1.0, whip = Vector2(-10, -160), coil = Vector2(-66, -122), spread = 3.4, splay = 1.4, sway = -1.5})
	var slammed := pose({hip = Vector2(-34, -36), chest = Vector2(58, -8), face = Vector2(33, 6), tilt = 20.0, jaw = 1.0, whip = Vector2(84, -10), coil = Vector2(38, -128), spread = 4.0, splay = 1.4, sway = 2.0, shock = 0.8})

	var crouch := pose({hip = Vector2(-38, -26), chest = Vector2(57, -8), face = Vector2(34, 2), tilt = -8.0, jaw = 0.4, whip = Vector2(-86, -36), coil = Vector2(-82, -44)})
	var rising := pose({airborne = true, air = 1.0, flow = Vector2(-0.5, 0.75), hip = Vector2(-26, -44), chest = Vector2(48, -42), face = Vector2(28, -4), tilt = -26.0, jaw = 0.8, hand = Vector2(50, -120), grip = 30.0, far_hand = Vector2(76, -100), far_grip = 50.0,
			near_foot = Vector2(-40, 0), far_foot = Vector2(-18, 4), whip = Vector2(-66, 4), coil = Vector2(-60, -28)})
	var hovering := pose({airborne = true, air = 1.0, flow = Vector2(-0.5, -0.6), hip = Vector2(-30, -78), chest = Vector2(56, 10), face = Vector2(26, 16), tilt = 46.0, jaw = 1.0, hand = Vector2(-2, -22), grip = 200.0, far_hand = Vector2(76, -28), far_grip = 150.0, splay = 1.8,
			near_foot = Vector2(-62, -24), far_foot = Vector2(-28, -18), whip = Vector2(-60, -146), coil = Vector2(-78, -110), spread = 3.6})
	var diving := pose({airborne = true, air = 1.0, flow = Vector2(-0.3, -0.85), hip = Vector2(-32, -76), chest = Vector2(52, 20), face = Vector2(24, 16), tilt = 56.0, jaw = 1.0, hand = Vector2(8, -8), grip = 184.0, far_hand = Vector2(52, -10), far_grip = 170.0, splay = 1.4,
			near_foot = Vector2(-68, -50), far_foot = Vector2(-40, -44), whip = Vector2(-50, -152), coil = Vector2(-58, -114), spread = 3.0})
	var impact := pose({hip = Vector2(-36, -24), chest = Vector2(58, -2), face = Vector2(34, 4), tilt = 14.0, jaw = 1.0, hand = Vector2(24, -12), far_hand = Vector2(80, -12), splay = 2.0, sway = -3.0,
			near_foot = Vector2(-60, 0), far_foot = Vector2(-30, 0), whip = Vector2(-92, -86), coil = Vector2(-82, -44), spread = 4.0})
	var spent := pose({hip = Vector2(-36, -23), chest = Vector2(57, 0), face = Vector2(32, 8), tilt = 24.0, jaw = 0.4, hand = Vector2(30, -12), far_hand = Vector2(72, -12), near_foot = Vector2(-56, 0), far_foot = Vector2(-28, 0),
			whip = Vector2(-96, -14), coil = Vector2(-80, -20)})

	var curled := pose({hip = Vector2(-34, -28), chest = Vector2(48, -8), face = Vector2(20, 14), tilt = 60.0, hand = Vector2(20, -13), far_hand = Vector2(40, -13), whip = Vector2(-30, -60), coil = Vector2(-70, -48)})
	var calling := pose({hip = Vector2(-40, -36), chest = Vector2(48, -36), face = Vector2(26, -12), tilt = -34.0, jaw = 1.0, hand = Vector2(24, -13), far_hand = Vector2(58, -13), whip = Vector2(-50, -128), coil = Vector2(-86, -84), spread = 3.8, splay = 1.8})
	var struck := pose({hip = Vector2(-44, -42), chest = Vector2(52, -30), face = Vector2(28, -8), tilt = -28.0, jaw = 1.0, hand = Vector2(14, -34), grip = 110.0, far_hand = Vector2(62, -20), splay = 1.6, sway = 3.0, whip = Vector2(-30, -96), coil = Vector2(-84, -74)})
	var slumped := pose({hip = Vector2(-36, -23), chest = Vector2(57, 2), face = Vector2(28, 13), tilt = 50.0, jaw = 0.4, hand = Vector2(28, -11), far_hand = Vector2(70, -11), near_foot = Vector2(-58, 0), far_foot = Vector2(-30, 0),
			whip = Vector2(-104, -6), coil = Vector2(-80, -14)})
	# 1. formdan geliş: yere yığılmıştır, dirsekleri tek tek ters döner, sonra başını kaldırıp çığlık atar
	var heap := pose({hip = Vector2(-28, -30), chest = Vector2(46, -8), face = Vector2(28, 12), tilt = 40.0, jaw = 0.4, hand = Vector2(24, -13), far_hand = Vector2(50, -13), near_foot = Vector2(-42, 0), far_foot = Vector2(-20, 0),
			whip = Vector2(-70, -4), coil = Vector2(-60, -8), whip_w = 0.0})
	var one := pose({hip = Vector2(-32, -34), chest = Vector2(54, -8), face = Vector2(30, 10), tilt = 34.0, jaw = 0.4, hand = Vector2(38, -13), whip = Vector2(-86, -30), coil = Vector2(-74, -36), whip_w = 0.5}, heap)
	# 3. forma geçiş: yere yığılır, kıpırtısız kalır
	var flat := pose({hip = Vector2(-34, -16), chest = Vector2(56, 4), face = Vector2(30, 2), tilt = 66.0, jaw = 0.0, hand = Vector2(40, -9), far_hand = Vector2(82, -9), near_foot = Vector2(-66, 0), far_foot = Vector2(-40, 0),
			whip = Vector2(-108, -3), coil = Vector2(-78, -5), splay = 0.4})

	return {
		Idle = {fps = 7.0, loop = true, frames = waving(rest, 8, 1.4)},
		Chase = {fps = 8.0, loop = true, frames = waving(stalk, 8, 1.4)},
		Chase_move = {fps = 13.0, loop = true, frames = _crawl(stalk, 8)},
		claw_1_windup = _once(_tween(stalk, coiled, 5) + _shiver(coiled, 2, 0.4)),
		claw_1_active = _once([lunge, pose({hand = lunge.hand + Vector2(-5, 7), grip = 136.0}, lunge)]),
		claw_1_recovery = _once(_tween(lunge, hooked, 3)),
		claw_2_windup = _once(_tween(hooked, pose({far_hand = Vector2(34, -54), far_grip = 40.0, hip = hooked.hip + Vector2(-4, 1)}, hooked), 4)),
		claw_2_active = _once([rake, pose({far_hand = rake.far_hand + Vector2(-6, 13), far_grip = 140.0}, rake)]),
		claw_2_recovery = _once(_tween(rake, stalk, 6)),
		claw_3_windup = _once(_tween(rake, gaping, 4) + _shiver(gaping, 2, 0.5)),
		claw_3_active = _once([snap, pose({face = snap.face + Vector2(-2, 3), tilt = 32.0}, snap)]),
		claw_3_recovery = _once(_shiver(snap, 2, 0.8) + _tween(snap, stalk, 6)),
		slam_windup = _once(_tween(stalk, crouch, 4)),
		slam_active = _once([pose({shock = 1.0}, impact)]),
		slam_recovery = _once([pose({shock = 1.5}, blend(impact, spent, 0.3)), pose({shock = 2.1}, blend(impact, spent, 0.7))]
				+ _tween(spent, pose({hip = spent.hip + Vector2(0, 1)}, spent), 2) + _tween(spent, stalk, 4)),
		lash_windup = _once(_tween(stalk, reared, 5) + [pose({whip = reared.whip + Vector2(-8, 2)}, reared)]),
		lash_active = _once([slammed]),
		lash_recovery = _once(_tween(slammed, pose({whip = Vector2(80, -4), coil = Vector2(40, -96), shock = 1.8}, slammed), 3) + _tween(pose({whip = Vector2(20, -100), coil = Vector2(-50, -96), shock = 0.0}, slammed), stalk, 4)),
		Slam_rise = {fps = 10.0, loop = true, frames = waving(rising, 4, 0.0)},
		Slam_hover = {fps = 12.0, loop = true, frames = waving(hovering, 6, 1.0)},
		Slam_drop = {fps = 14.0, loop = true, frames = waving(diving, 4, 0.0)},
		Teleport = _once(_tween(stalk, curled, 4) + _tween(curled, stalk, 4), 16.0),
		Summon = _once(_tween(curled, calling, 3) + _shiver(calling, 5), 10.0),
		Shift_in = _once(_shiver(heap, 2) + _tween(heap, one, 2, 2.0) + _shiver(one, 2) + _tween(one, rest, 2, 2.0) + _tween(rest, calling, 3) + _shiver(calling, 9, 1.3) + _tween(calling, stalk, 2), 10.0),
		Shift_out = _once(_tween(struck, calling, 2) + _shiver(calling, 3) + _tween(calling, slumped, 3, 2.0) + _tween(slumped, flat, 3, 1.6) + _tween(flat, flat, 5), 8.0),
		Hurt = _once([struck, pose({hip = struck.hip + Vector2(-2, 1)}, struck)] + _tween(struck, slumped, 3) + _tween(slumped, stalk, 2), 8.0),
		Stunned = {fps = 6.0, loop = true, frames = waving(slumped, 6, 1.0)},
		Dead = _once(_tween(struck, calling, 3) + _shiver(calling, 3) + _tween(calling, flat, 8), 7.0),
	}


## Örümcek gibi: çaprazdaki el ile ayak birlikte adım atar, gövde alçakta kalır.
func _crawl(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var one := _foot(phase, 17.0, 12.0, 0.6)
		var two := _foot(fposmod(phase + 0.5, 1.0), 17.0, 12.0, 0.6)
		frames.append(pose({
			hand = base.hand + Vector2(one.x, one.y), far_hand = base.far_hand + Vector2(two.x, two.y),
			near_foot = base.near_foot + Vector2(two.x * 0.8, two.y * 0.6), far_foot = base.far_foot + Vector2(one.x * 0.8, one.y * 0.6),
			hip = base.hip + Vector2(0, sin(phase * TAU * 2.0) * 1.8), chest = base.chest + Vector2(0, sin(phase * TAU * 2.0 + 1.6) * 2.4),
			tilt = base.tilt + sin(phase * TAU) * 7.0, face = base.face + Vector2(0, sin(phase * TAU * 2.0 + 0.6) * 1.6),
			wave = base.wave + phase, whip = base.whip + Vector2(-10, 6), sway = 0.8,
		}, base))
	return frames
