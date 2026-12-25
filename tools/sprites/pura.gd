extends "res://tools/environment/prop.gd"
## Pura: göğün üç boynuzlu koçu. Postu fırtına bulutu gibi küme küme, bacakları kara, iki yanda kıvrık, alnında dik bir
## boynuzu vardır; gürlerken boynuzunun ucunda ve toynağında şimşek çakar.

const WOOL: Array[Color] = [Color("232a3e"), Color("54617f"), Color("93a3bb"), Color("dfe8ee")]
const HIDE: Array[Color] = [Color("0b0b14"), Color("1c1d2d"), Color("33364b"), Color("565a72")]
const HIDE_FAR: Array[Color] = [Color("0a0a12"), Color("131420"), Color("212337"), Color("343850")]
const HORN: Array[Color] = [Color("3b2a22"), Color("7d5c3a"), Color("c39a5c"), Color("f1d79a")]
const HORN_FAR: Array[Color] = [Color("3b2a22"), Color("3b2a22"), Color("7d5c3a"), Color("c39a5c")]
const BOLT: Array[Color] = [Color("5fa8e8"), Color("d9f4ff")]


func _init() -> void:
	super()
	frame_size = Vector2i(128, 96)
	foot = Vector2(58, 92)
	zoom = 1.0
	glow_colors = [BOLT[1], BOLT[0]]
	rest = {body = Vector2(0, -31), pitch = 0.0, head = Vector2(27, -10), nod = 8.0, gape = 0.0, spark = 0.0, wave = 0.0, dead = 0.0,
		front_near = Vector2(17, 0), front_far = Vector2(23, 0), back_near = Vector2(-19, 0), back_far = Vector2(-13, 0), tail = 0.0}


func fills_between() -> bool:
	return true


func draw(canvas: Canvas, p: Dictionary) -> void:
	var turn := deg_to_rad(p.pitch)
	var chest: Vector2 = p.body + Vector2(14, -1).rotated(turn)
	var rump: Vector2 = p.body + Vector2(-15, 0).rotated(turn)
	_leg(canvas, chest + Vector2(5, 5), p.front_far, 1.0, HIDE_FAR, p.spark)
	_leg(canvas, rump + Vector2(5, 5), p.back_far, -1.0, HIDE_FAR, 0.0)
	var head: Vector2 = p.body + p.head
	_horn(canvas, head + Vector2(-1, -4).rotated(deg_to_rad(p.nod)), p, true)
	canvas.merged([[rump, chest, 14.0, 15.0], [chest, head + Vector2(-6, 1), 11.0, 7.0]], HIDE, HIDE[0])
	# Post: tek bulut kütlesi, üstünde kıvrım kıvrım bukleler
	var puffs := []
	for spot: Array in [[-24, 2, 7.5], [-12, 8, 7.5], [1, 9, 8], [14, 8, 7.5], [-21, -7, 8], [20, 2, 8], [-8, -3, 11], [7, -2, 11], [-12, -12, 7.5], [18, -10, 8.5], [0, -14, 8.5], [10, -15, 7.5]]:
		var at: Vector2 = p.body + Vector2(spot[0], spot[1] + sin((p.wave + spot[0] * 0.03) * TAU) * 0.6).rotated(turn)
		puffs.append([at, at + Vector2(0.5, 0), spot[2], spot[2]])
	canvas.merged(puffs, WOOL, WOOL[0])
	for i in 22:
		var spot := Vector2(-25.0 + (i % 8) * 6.6 + (i / 8) * 2.6, -15.0 + (i / 8) * 9.5 + noise(i, 4.0) * 3.0)
		_curl(canvas, p.body + spot.rotated(turn), 2.0 + noise(i, 9.0) * 1.4, i / 8)
	for i in 3: # Kuyruk
		canvas.ellipse(rump + Vector2(-13 - i * 2.4, -2 + i * 2.6 + p.tail * i), Vector2(3.6 - i * 0.6, 3.2 - i * 0.5), WOOL)
	_leg(canvas, chest + Vector2(-1, 7), p.front_near, 1.0, HIDE, p.spark)
	_leg(canvas, rump + Vector2(-2, 6), p.back_near, -1.0, HIDE, 0.0)
	_head(canvas, head, p)
	if p.spark > 0.3:
		_crackle(canvas, head + Vector2(13, -19).rotated(deg_to_rad(p.nod)), p.wave * 7.0)
	canvas.outline()


## Yün buklesi: altı gölgeli küçük yay.
func _curl(canvas: Canvas, at: Vector2, size: float, row: int) -> void:
	for i in 7:
		var way := Vector2.from_angle(-2.6 + i * 0.72) * size
		canvas.line(at + way, at + way, WOOL[0 if i > 3 else 1], true)
	if row < 2:
		canvas.line(at + Vector2(-size * 0.5, -size - 1.0), at + Vector2(size * 0.6, -size - 1.0), WOOL[3], true)


func _leg(canvas: Canvas, hip: Vector2, hoof: Vector2, bend: float, ramp: Array[Color], spark: float) -> void:
	var fetlock := hoof + Vector2(-1, -5)
	var knee := joint(hip, fetlock, 10.5, 9.5, -bend)
	canvas.capsule(hip, knee, 5.6, 3.1, ramp)
	canvas.capsule(knee, fetlock, 2.7, 2.0, ramp)
	canvas.capsule(fetlock, hoof + Vector2(1.2, -1.8), 2.2, 2.8, HORN)
	canvas.line(hoof + Vector2(1.5, -3), hoof + Vector2(2.0, -0.5), HORN[0], true)
	if spark > 0.6:
		canvas.line(hoof + Vector2(-5, -1), hoof + Vector2(6, -1), BOLT[1])


func _head(canvas: Canvas, at: Vector2, p: Dictionary) -> void:
	var turn := deg_to_rad(p.nod)
	var on := func(x: float, y: float) -> Vector2: return at + Vector2(x, y).rotated(turn)
	if p.gape > 0.1:
		canvas.capsule(on.call(5, 4), on.call(13, 7 + p.gape * 3.0), 2.4, 1.8, HIDE)
	canvas.merged([[on.call(-3, -1), on.call(6, 1), 7.2, 5.6], [on.call(6, 1), on.call(15, 4), 5.6, 3.9]], HIDE, HIDE[0])
	canvas.ellipse(on.call(16, 3.6), Vector2(2.6, 2.6), HIDE_FAR)
	canvas.dot(on.call(17.4, 2.6), HIDE[0])
	canvas.capsule(on.call(-6, 2), on.call(-12, 5), 2.0, 1.0, HIDE) # Kulak
	for i in 3: # Alın perçemi
		canvas.ellipse(on.call(-4.5 + i * 3.6, -6.0 + i * 0.7), Vector2(3.6, 3.0), WOOL)
	if p.dead < 0.5:
		canvas.ellipse(on.call(6, -1.4), Vector2(1.9, 1.4), [BOLT[0], BOLT[1], BOLT[1], BOLT[1]] as Array[Color])
	else:
		canvas.line(on.call(4.6, -1.4), on.call(7.6, -1.0), HIDE[0], true)
	# Alındaki dik boynuz
	canvas.capsule(on.call(3, -5), on.call(9, -13), 2.8, 1.9, HORN)
	canvas.capsule(on.call(9, -13), on.call(13, -20), 1.9, 0.6, HORN)
	for i in 3:
		canvas.line(on.call(3.0 + i * 2.2, -8.0 - i * 2.7), on.call(6.4 + i * 2.0, -6.6 - i * 2.9), HORN[0], true)
	_horn(canvas, on.call(-3, -4), p, false)


## Koçboynuzu: geriye çıkar, aşağı kıvrılıp öne döner.
func _horn(canvas: Canvas, root: Vector2, p: Dictionary, is_far: bool) -> void:
	var at := root
	var ramp := HORN_FAR if is_far else HORN
	var parts := []
	for i in 13:
		var t := i / 12.0
		var way := deg_to_rad(p.nod * 0.8 + 212.0 - t * 385.0 + (14.0 if is_far else 0.0))
		var next := at + Vector2.from_angle(way) * lerpf(5.4, 2.9, t)
		parts.append([at, next, lerpf(4.1, 1.0, t), lerpf(4.1, 1.0, t + 0.08)])
		at = next
	canvas.merged(parts, ramp, ramp[0])
	for i in range(1, 11, 2):
		var side: Vector2 = (parts[i][1] - parts[i][0]).orthogonal().normalized() * float(parts[i][2])
		canvas.line(parts[i][0] - side, parts[i][0] + side * 0.4, ramp[0], true)


func _crackle(canvas: Canvas, at: Vector2, salt: float) -> void:
	for arm in 4:
		var from := at
		var way := Vector2.from_angle(arm * 1.57 + noise(arm, salt) * 1.4)
		for i in 3:
			var next := from + way.rotated((noise(i + arm * 3.0, salt) - 0.5) * 2.0) * 4.0
			canvas.line(from, next, BOLT[1] if i < 2 else BOLT[0])
			from = next


func _step(phase: float, stride: float, lift: float) -> Vector2:
	var at := _foot(fposmod(phase, 1.0), stride, lift, 0.6)
	return Vector2(at.x, at.y)


func _walk(count: int, stride: float, lift: float, extra := {}, is_gallop := false) -> Array:
	var frames := []
	for i in count:
		var t := i / float(count)
		var order: Array = [0.0, 0.12, 0.55, 0.67] if is_gallop else [0.0, 0.5, 0.75, 0.25]
		var bob := sin(t * TAU * (1.0 if is_gallop else 2.0)) * (3.0 if is_gallop else 1.0)
		var made := {body = rest.body + Vector2(0, bob), pitch = (cos(t * TAU) * 7.0 if is_gallop else 0.0), wave = t, tail = sin(t * TAU) * 0.8,
			front_near = Vector2(17, 0) + _step(t + order[0], stride, lift), front_far = Vector2(21, 0) + _step(t + order[1], stride, lift),
			back_near = Vector2(-19, 0) + _step(t + order[2], stride, lift), back_far = Vector2(-15, 0) + _step(t + order[3], stride, lift)}
		made.merge(extra, true)
		frames.append(pose(made))
	return frames


func animations() -> Dictionary:
	var idle := []
	for i in 6:
		var t := i / 6.0
		idle.append(pose({body = rest.body + Vector2(0, sin(t * TAU) * 0.7), wave = t, nod = 8.0 + sin(t * TAU - 0.8) * 3.0, tail = sin(t * TAU) * 0.6}))
	var low := pose({head = Vector2(28, 0), nod = 36.0, body = Vector2(-3, -30), pitch = 5.0})
	var paw := pose({head = Vector2(27, 1), nod = 42.0, body = Vector2(-5, -30), pitch = 7.0, front_near = Vector2(10, -7), spark = 0.5})
	var stamp := pose({front_near = Vector2(17, 0), spark = 1.0, wave = 0.5}, paw)
	var toss := pose({head = Vector2(31, -16), nod = -34.0, body = Vector2(5, -33), pitch = -9.0, gape = 0.6, spark = 0.5})
	var skid := pose({body = Vector2(-4, -27), pitch = -8.0, head = Vector2(25, -14), nod = -12.0, front_near = Vector2(27, 0), front_far = Vector2(32, 0), back_near = Vector2(-9, 0), back_far = Vector2(-4, 0), gape = 0.8})
	var limp := pose({head = Vector2(25, 5), nod = 48.0, body = Vector2(-1, -27), pitch = 5.0, gape = 0.7})
	return {
		Idle = {fps = 5.0, loop = true, frames = idle},
		Idle_move = {fps = 9.0, loop = true, frames = _walk(8, 7.0, 4.0)},
		Chase = {fps = 5.0, loop = true, frames = idle},
		Chase_move = {fps = 12.0, loop = true, frames = _walk(8, 9.0, 5.0)},
		toss_windup = {fps = 10.0, loop = false, frames = [pose({}), low, low]},
		toss_active = {fps = 14.0, loop = false, frames = [blend(low, toss, 0.6), toss]},
		toss_recovery = {fps = 10.0, loop = false, frames = [toss, blend(toss, rest, 0.6), pose({})]},
		ram_windup = {fps = 10.0, loop = false, frames = [pose({}), paw, stamp, paw, stamp]},
		ram_active = {fps = 14.0, loop = false, frames = _walk(6, 13.0, 9.0, {head = Vector2(31, 0), nod = 34.0, spark = 0.5}, true) + _walk(6, 13.0, 9.0, {head = Vector2(31, 0), nod = 34.0, spark = 0.5}, true)},
		ram_recovery = {fps = 10.0, loop = false, frames = [skid, skid, blend(skid, rest, 0.6), pose({})]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({head = Vector2(22, -17), nod = -26.0, body = Vector2(-5, -30), pitch = -7.0, gape = 1.0}), pose({nod = -6.0})]},
		Stunned = {fps = 5.0, loop = true, frames = [limp, pose({head = Vector2(27, 6), nod = 53.0, wave = 0.5}, limp)]},
		Dead = {fps = 9.0, loop = false, frames = [limp, pose({body = Vector2(2, -17), pitch = 12.0, head = Vector2(24, 7), nod = 30.0, front_near = Vector2(25, 0), front_far = Vector2(31, 0), back_near = Vector2(-20, 0), back_far = Vector2(-26, 0), dead = 1.0}),
				pose({body = Vector2(2, -13), pitch = 3.0, head = Vector2(27, 6), nod = 12.0, front_near = Vector2(28, 0), front_far = Vector2(33, 0), back_near = Vector2(-24, 0), back_far = Vector2(-29, 0), dead = 1.0})]},
	}
