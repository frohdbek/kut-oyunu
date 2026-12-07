extends "res://tools/sprites/kurt.gd"
## Kara Kurt: hırlayarak pusar, uzun sıçrar, vurunca uzaklaşır.


func animations() -> Dictionary:
	var prowl := pose({
		chest = Vector2(9, -14), rump = Vector2(-10, -15), head = Vector2(10, -3), head_angle = 4.0, jaw = 14.0,
		front_near = Vector2(8, 0), front_far = Vector2(14, 0), tail = 165.0, bristle = 1.4,
	})
	var run := pose({chest = Vector2(9, -15.5), rump = Vector2(-10, -15.5), head = Vector2(10, -4), head_angle = 2.0, tail = 178.0})
	return {
		Idle = {fps = 4.0, loop = true, frames = _breathing(pose({}), 0.7)},
		Chase = {fps = 6.0, loop = true, frames = _breathing(prowl, 0.6)},
		Chase_move = {fps = 18.0, loop = true, frames = gallop(pose({jaw = 10.0}, run), 8, 8.5, 6.0, 0.38)},
		Retreat = {fps = 18.0, loop = true, frames = gallop(pose({tail = 140.0}, run), 8, 8.0, 5.5, 0.38)},
		leap_windup = {fps = 8.0, loop = false, frames = [
			pose({chest = Vector2(7, -13)}, prowl),
			pose({chest = Vector2(4, -10.5), rump = Vector2(-12, -13), head = Vector2(10, -2), jaw = 20.0, bristle = 2.0}, prowl),
			pose({chest = Vector2(2, -9.0), rump = Vector2(-13, -11.5), head = Vector2(10, -2), jaw = 26.0, bristle = 2.6, tail = 190.0}, prowl),
		]},
		leap_active = {fps = 8.0, loop = false, frames = [
			pose({chest = Vector2(10, -19), rump = Vector2(-9, -14), head = Vector2(9, -5), head_angle = -14.0, jaw = 20.0,
					front_near = Vector2(18, -10), front_far = Vector2(21, -12), back_near = Vector2(-18, 0), back_far = Vector2(-15, 0), tail = 170.0}),
			pose({chest = Vector2(10, -17), rump = Vector2(-10, -15), head = Vector2(10, -3), head_angle = 0.0, jaw = 38.0,
					front_near = Vector2(22, -11), front_far = Vector2(24, -9), back_near = Vector2(-22, -6), back_far = Vector2(-19, -4), tail = 185.0}),
			pose({chest = Vector2(10, -15), rump = Vector2(-9, -17), head = Vector2(10, -1), head_angle = 12.0, jaw = 30.0,
					front_near = Vector2(18, -3), front_far = Vector2(21, -2), back_near = Vector2(-18, -9), back_far = Vector2(-15, -8), tail = 205.0}),
		]},
		leap_recovery = {fps = 8.0, loop = false, frames = [
			pose({chest = Vector2(8, -10), rump = Vector2(-9, -15.5), head = Vector2(10, -1), head_angle = 8.0, front_near = Vector2(15, 0), front_far = Vector2(18, 0), back_near = Vector2(-8, 0), back_far = Vector2(-4, 0), tail = 200.0}),
			pose({chest = Vector2(8, -12), rump = Vector2(-10, -14), head = Vector2(9, -3), front_near = Vector2(12, 0), front_far = Vector2(16, 0), back_near = Vector2(-11, 0), back_far = Vector2(-7, 0), tail = 170.0}),
			pose({chest = Vector2(9, -14.5), head = Vector2(9, -5), tail = 150.0}),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({chest = Vector2(6, -15), rump = Vector2(-11, -13), head = Vector2(5, -8), head_angle = -30.0, jaw = 34.0, front_near = Vector2(9, -3), tail = 80.0}),
			pose({chest = Vector2(6, -14), rump = Vector2(-11, -13), head = Vector2(7, -5), head_angle = -10.0, jaw = 20.0, tail = 95.0}),
			pose({chest = Vector2(8, -14), head = Vector2(9, -2), head_angle = 14.0, tail = 110.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = _dazed()},
		Dead = {fps = 12.0, loop = false, frames = _dead()},
	}


func _breathing(base: Dictionary, depth: float) -> Array:
	var frames := []
	for i in 4:
		var breath: float = [0.0, 0.5, 1.0, 0.5][i] * depth
		frames.append(pose({
			chest = base.chest + Vector2(0, breath), head = base.head + Vector2(0, breath * 0.6),
			tail = base.tail + sin(i * PI * 0.5) * 6.0,
		}, base))
	return frames


func _lying() -> Dictionary:
	return pose({
		chest = Vector2(8, -7.0), rump = Vector2(-10, -6.0), head = Vector2(9, -1), head_angle = 14.0,
		front_near = Vector2(18, 0), front_far = Vector2(20, 0), back_near = Vector2(-4, 0), back_far = Vector2(-1, 0), tail = 168.0,
	})


func _dazed() -> Array:
	var frames := []
	for i in 4:
		var rock: float = [0.0, 1.0, 2.0, 1.0][i]
		frames.append(pose({chest = Vector2(8, -9.0 + rock * 0.4), head = Vector2(8, -6 + rock), head_angle = -6.0 + rock * 8.0, jaw = 12.0}, _lying()))
	return frames


func _dead() -> Array:
	var lying := _lying()
	return [
		pose({chest = Vector2(6, -14), rump = Vector2(-11, -13), head = Vector2(5, -8), head_angle = -34.0, jaw = 36.0, tail = 70.0}),
		pose({chest = Vector2(8, -10), rump = Vector2(-10, -10), head = Vector2(9, -3), head_angle = 10.0, jaw = 16.0}, lying),
		pose({dissolve = 0.12}, lying), pose({dissolve = 0.32}, lying), pose({dissolve = 0.55}, lying),
		pose({dissolve = 0.78}, lying), pose({dissolve = 0.93}, lying),
	]


func fall_angle() -> float:
	return -165.0
