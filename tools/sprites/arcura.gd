extends "res://tools/sprites/rig.gd"
## Arçura: orman iyesi. Kütük gibi bekler; doğrulunca uzun kollu, dal boynuzlu bir ağaç gövdesidir.

const Stump := preload("res://tools/environment/stump.gd")
const UPPER := 13.0
const LOWER := 14.0
const TRUNK := 19.0


func _init() -> void:
	frame_size = Vector2i(128, 96)
	foot = Vector2(64, 92)
	rest.merge({
		hip = Vector2(-1, -18.0), lean = 14.0, near_foot = Vector2(-7, 0), far_foot = Vector2(6, 0),
		hand = Vector2(5, 23), far_hand = Vector2(8, 22), eyes = 0.5, wave = 0.0,
	}, true)


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.has("stump"):
		if p.has("reach_out"):
			for side: float in [-1.0, 1.0]:
				_limb(canvas, Vector2(side * 6.0, -14.0 - p.stump), Vector2(side * 17.0, -20.0 - p.reach_out), Vector2(side * 22.0, -3.0), 2.6)
		Stump.paint(canvas, p.stump, p.eyes)
		return
	_arm(canvas, p, "far_hand", Vector2(5, 4))
	_leg(canvas, p, "far")
	_antlers(canvas, p)
	_trunk(canvas, p)
	_leg(canvas, p, "near")
	_arm(canvas, p, "hand", Vector2(-4, 4))


func _top(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -TRUNK).rotated(deg_to_rad(p.lean))


func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var bend := knee(p, side)
	var end := ankle(p, side)
	canvas.merged([[hip_joint(p, side), bend, 4.6, 3.4], [bend, end, 3.4, 3.2]], Palette.BARK, Palette.BARK[0])
	# Kök ayak
	for spread: float in [-5.0, 2.0, 7.0]:
		canvas.capsule(end, end + Vector2(spread, 2.0), 2.4, 1.0, Palette.BARK)


func _trunk(canvas: Canvas, p: Dictionary) -> void:
	var top := _top(p)
	var turn := deg_to_rad(p.lean)
	var at := func(x: float, y: float) -> Vector2: return top + Vector2(x, y).rotated(turn)
	canvas.merged([
		[p.hip + Vector2(0, 1), at.call(0, 6), 7.4, 8.6], [at.call(0, 6), at.call(1, -8), 8.6, 7.6],
	], Palette.BARK, Palette.BARK[0])
	for splinter: Array in [[-6, 6], [-3, 10], [0, 5], [3, 8], [6, 5]]:
		var x: float = splinter[0]
		canvas.cloth(PackedVector2Array([at.call(x - 2.2, -13), at.call(x + 0.4, -14 - splinter[1]), at.call(x + 2.4, -13)]), Palette.BARK)
	for i in 5:
		var x := -6.0 + i * 3.0
		canvas.line(at.call(x, 17), at.call(x * 0.9, -2), Palette.BARK[1 if i % 2 else 0], true)
	# Omuzdan sarkan yosun
	for i in 7:
		var x := -9.0 + i * 2.3
		var length := 5.0 + fposmod(i * 3.7, 6.0)
		for y in int(length):
			var sway: float = sin((p.wave + y * 0.05 + i * 0.2) * TAU) * y * 0.14 - p.sway * y * 0.08
			canvas.dot(at.call(x, 0.0) + Vector2(sway, y), Palette.FOREST[1 if y > length * 0.6 else 2 + int((i + y) % 4 == 0)])
	# Yüz: kovuk, gözler, çatlak ağız
	canvas.ellipse(at.call(4, -7), Vector2(5.2, 3.2), [Palette.BARK[0], Palette.OUTLINE, Palette.OUTLINE, Palette.OUTLINE])
	for x: float in [2.0, 6.5]:
		canvas.dot(at.call(x, -7), Palette.WISP[2 if p.eyes > 0.6 else 1])
		canvas.dot(at.call(x, -8), Palette.WISP[0])
		if p.eyes > 0.6:
			canvas.dot(at.call(x + 1.0, -7), Palette.WISP[1])
	var mouth := 1.0 + 2.6 * maxf(p.eyes - 0.5, 0.0) * 2.0
	canvas.ellipse(at.call(5, 0), Vector2(3.4, mouth), [Palette.BARK[0], Palette.OUTLINE, Palette.OUTLINE, Palette.OUTLINE])


func _antlers(canvas: Canvas, p: Dictionary) -> void:
	var top := _top(p)
	var turn := deg_to_rad(p.lean * 0.7)
	for branch: Array in [
		[Vector2(-4, -11), Vector2(-10, -20), Vector2(-9, -31)], [Vector2(-9, -19), Vector2(-16, -23), Vector2(-20, -29)],
		[Vector2(4, -11), Vector2(9, -21), Vector2(7, -30)], [Vector2(8, -19), Vector2(14, -22), Vector2(18, -29)],
	]:
		_limb(canvas, top + branch[0].rotated(turn), top + branch[1].rotated(turn), top + branch[2].rotated(turn), 1.7)


func _limb(canvas: Canvas, from: Vector2, middle: Vector2, to: Vector2, radius: float) -> void:
	canvas.merged([[from, middle, radius, radius * 0.75], [middle, to, radius * 0.75, 0.7]], Palette.BARK, Palette.BARK[0])


func _arm(canvas: Canvas, p: Dictionary, key: String, offset: Vector2) -> void:
	var start := _top(p) + offset.rotated(deg_to_rad(p.lean))
	var hand := reach(start, start + p[key], UPPER + LOWER)
	var elbow := joint(start, hand, UPPER, LOWER, -1.0)
	canvas.merged([[start, elbow, 3.6, 2.5], [elbow, hand, 2.8, 2.2]], Palette.BARK, Palette.BARK[0])
	canvas.dot(elbow + Vector2(-1, -1), Palette.FOREST[3], true)
	canvas.dot(elbow, Palette.FOREST[2], true)
	var direction := (hand - elbow).normalized()
	for spread: float in [-0.6, -0.1, 0.45]:
		var finger := direction.rotated(spread)
		canvas.capsule(hand + finger, hand + finger * 6.5 + Vector2(0, 0.8), 1.1, 0.5, Palette.BARK)


func animations() -> Dictionary:
	var ready := pose({near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0), hip = Vector2(-1, -17)})
	var bent := pose({hip = Vector2(-2, -11), lean = 34.0, near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0),
			hand = Vector2(6, 18), far_hand = Vector2(10, 17)})
	return {
		Idle = {fps = 2.0, loop = true, frames = [pose({stump = 0.0, eyes = 0.0})]},
		Rise = {fps = 8.0, loop = false, frames = [
			pose({stump = 0.0, eyes = 1.0}),
			pose({stump = 2.0, eyes = 1.0, reach_out = 2.0}),
			pose({stump = 6.0, eyes = 1.0, reach_out = 8.0}),
			pose({eyes = 1.0}, bent),
			pose({eyes = 1.0, hip = Vector2(-2, -15), lean = 6.0, hand = Vector2(-10, 14), far_hand = Vector2(16, 12)}, ready),
		]},
		Chase = {fps = 5.0, loop = true, frames = _breathe(ready)},
		Chase_move = {fps = 7.0, loop = true, frames = gait(ready, 8, 8.0, 4.0, 0.58, 1.2, 4.0)},
		lash_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 8.0, hand = Vector2(-10, 18)}, ready),
			pose({lean = 0.0, hand = Vector2(-21, 8), far_hand = Vector2(12, 16), eyes = 1.0, sway = -2.0}, ready),
			pose({hip = Vector2(-4, -16), lean = -6.0, hand = Vector2(-25, 0), far_hand = Vector2(14, 14), eyes = 1.0, sway = -3.0}, ready),
		]},
		lash_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(3, -16), lean = 22.0, far_foot = Vector2(13, 0), hand = Vector2(22, 6), far_hand = Vector2(-4, 20), eyes = 1.0, sway = 4.0}, ready),
			pose({hip = Vector2(4, -16), lean = 26.0, far_foot = Vector2(14, 0), hand = Vector2(26, 2), far_hand = Vector2(-8, 18), eyes = 1.0, sway = 5.0}, ready),
		]},
		lash_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(4, -16), lean = 28.0, far_foot = Vector2(14, 0), hand = Vector2(18, 14), far_hand = Vector2(-2, 20), sway = 2.0}, ready),
			pose({hip = Vector2(2, -16), lean = 22.0, far_foot = Vector2(12, 0), hand = Vector2(10, 20), far_hand = Vector2(4, 21)}, ready),
		]},
		pound_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 6.0, hand = Vector2(10, -4), far_hand = Vector2(15, -4), eyes = 1.0}, ready),
			pose({hip = Vector2(-3, -17), lean = -6.0, hand = Vector2(-2, -24), far_hand = Vector2(8, -22), eyes = 1.0, sway = -2.0}, ready),
			pose({hip = Vector2(-5, -17), lean = -14.0, hand = Vector2(-10, -22), far_hand = Vector2(-2, -23), eyes = 1.0, sway = -3.0}, ready),
		]},
		pound_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(4, -14), lean = 38.0, far_foot = Vector2(14, 0), hand = Vector2(21, 8), far_hand = Vector2(23, 5), eyes = 1.0, sway = 5.0}, ready),
			pose({hip = Vector2(5, -12), lean = 46.0, far_foot = Vector2(15, 0), hand = Vector2(18, 15), far_hand = Vector2(21, 13), eyes = 1.0, sway = 5.0}, ready),
		]},
		pound_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(5, -12), lean = 48.0, far_foot = Vector2(15, 0), hand = Vector2(17, 15), far_hand = Vector2(20, 14), sway = 2.0}, ready),
			pose({hip = Vector2(5, -12), lean = 47.0, far_foot = Vector2(15, 0), hand = Vector2(16, 15), far_hand = Vector2(19, 14)}, ready),
			pose({hip = Vector2(3, -14), lean = 34.0, far_foot = Vector2(12, 0), hand = Vector2(10, 19), far_hand = Vector2(13, 18)}, ready),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17), lean = -14.0, hand = Vector2(12, 12), far_hand = Vector2(18, 8), eyes = 1.0, sway = -4.0}),
			pose({hip = Vector2(-3, -17), lean = 2.0, hand = Vector2(8, 18), far_hand = Vector2(13, 15), sway = -2.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = [
			bent, pose({lean = 37.0, hip = Vector2(-2, -10.5)}, bent), pose({lean = 40.0, hip = Vector2(-2, -10)}, bent), pose({lean = 37.0, hip = Vector2(-2, -10.5)}, bent),
		]},
		Dead = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17), lean = -12.0, hand = Vector2(12, 8), far_hand = Vector2(18, 4), eyes = 1.0}),
			pose({eyes = 0.0}, bent),
			pose({eyes = 0.0, lean = 46.0, dissolve = 0.2}, bent),
			pose({eyes = 0.0, lean = 52.0, dissolve = 0.45}, bent),
			pose({eyes = 0.0, lean = 56.0, dissolve = 0.7}, bent),
			pose({eyes = 0.0, lean = 58.0, dissolve = 0.92}, bent),
		]},
	}


func _breathe(base: Dictionary) -> Array:
	var frames := []
	for i in 4:
		var breath: float = [0.0, 0.5, 1.0, 0.5][i]
		frames.append(pose({hip = base.hip + Vector2(0, breath), lean = base.lean + breath * 2.0, wave = i / 4.0}, base))
	return frames


func fall_angle() -> float:
	return -84.0
