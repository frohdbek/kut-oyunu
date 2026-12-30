extends "res://tools/environment/prop.gd"
## Azılı yaban domuzu: yüksek omuzlu, kama başlı, sırtı diken diken. Azı dişleri çarpık ve uzundur.
## Kılının altında sönmeyen korlar vardır; dövüşte belli belirsiz, öldükten sonra açık görünür (`KorDerisi`).

const BRISTLE: Array[Color] = [Color("0d0a0f"), Color("231a1c"), Color("3d2d29"), Color("6a4f3c")]
const FAR: Array[Color] = [Color("0b090d"), Color("150f13"), Color("241a1b"), Color("35272a")]
const SKIN: Array[Color] = [Color("1a1015"), Color("3b2527"), Color("5f3d3a"), Color("8a5d50")]
const TUSK: Array[Color] = [Color("4a3a30"), Color("8d7a5f"), Color("cdbd98"), Color("f2e8cc")]
const KOR: Array[Color] = [Color("38140f"), Color("571f13")] ## Kılın altındaki kor: kabuk ve özü

const CRACKS := [ ## Korların çatlakları, gövdeye göre kırık çizgiler
	[Vector2(-24, -4), Vector2(-18, 1), Vector2(-19, 6), Vector2(-13, 9)], [Vector2(-9, -9), Vector2(-4, -3), Vector2(-6, 3), Vector2(0, 7), Vector2(4, 6)],
	[Vector2(8, -13), Vector2(12, -6), Vector2(9, 0), Vector2(15, 5)], [Vector2(20, -10), Vector2(23, -4), Vector2(20, 2)], [Vector2(-15, -10), Vector2(-12, -5)],
]


func _init() -> void:
	super()
	frame_size = Vector2i(160, 104)
	foot = Vector2(74, 100)
	zoom = 1.0
	glow_colors = [KOR[1], KOR[0]]
	rest = {body = Vector2(0, -33), pitch = 0.0, head = Vector2(31, -1), nod = 14.0, gape = 0.0, wave = 0.0, dead = 0.0, hackle = 0.0,
		front_near = Vector2(17, 0), front_far = Vector2(25, 0), back_near = Vector2(-23, 0), back_far = Vector2(-15, 0), tail = 0.0}


func fills_between() -> bool:
	return true


func draw(canvas: Canvas, p: Dictionary) -> void:
	var turn := deg_to_rad(p.pitch)
	var on := func(x: float, y: float) -> Vector2: return p.body + Vector2(x, y).rotated(turn)
	_leg(canvas, on.call(19, 9), p.front_far, 1.0, FAR)
	_leg(canvas, on.call(-16, 9), p.back_far, -1.0, FAR)
	_tail(canvas, on.call(-33, -4), p)
	_spine(canvas, p, turn)
	var head: Vector2 = p.body + p.head
	canvas.merged([
		[on.call(-19, 0), on.call(-4, -2), 15.5, 17.0], [on.call(-4, -2), on.call(13, -5), 17.0, 20.0],
		[on.call(14, -4), head + Vector2(-3, -1), 17.5, 11.5],
	], BRISTLE, BRISTLE[0])
	# Kıl: sırttan aşağı taranmış kısa çizgiler, karında seyrek
	for i in 58:
		var x := -32.0 + noise(i, 3.0) * 60.0
		var y := -17.0 + noise(i, 7.0) * 27.0
		var at: Vector2 = on.call(x, y)
		canvas.line(at, at + Vector2(-3.4, 2.2 + noise(i, 5.0) * 1.6).rotated(turn), BRISTLE[3 if y < -9.0 else 2 if i % 3 else 0], true)
	for crack: Array in CRACKS:
		for i in crack.size() - 1:
			var from: Vector2 = on.call(crack[i].x, crack[i].y)
			var to: Vector2 = on.call(crack[i + 1].x, crack[i + 1].y)
			canvas.line(from + Vector2(0, 1), to + Vector2(0, 1), KOR[0], true)
			canvas.line(from, to, KOR[1] if i % 2 == 0 else KOR[0], true)
		canvas.dot(on.call(crack[1].x + 1, crack[1].y), KOR[1], true)
	_leg(canvas, on.call(11, 11), p.front_near, 1.0, BRISTLE)
	_leg(canvas, on.call(-22, 9), p.back_near, -1.0, BRISTLE)
	_head(canvas, head, p)
	canvas.outline()


## Sırt dikenleri: ensede en uzun, öfkelenince kabarır.
func _spine(canvas: Canvas, p: Dictionary, turn: float) -> void:
	for i in 17:
		var t := i / 16.0
		var x := lerpf(-30.0, 28.0, t)
		var top := lerpf(-11.0, -23.0, smoothstep(0.0, 0.62, t)) + maxf(t - 0.72, 0.0) * 30.0
		var tall: float = (5.0 + 6.0 * smoothstep(0.1, 0.7, t)) * (1.0 + p.hackle * 0.55) + (i % 3) * 1.4
		var root: Vector2 = p.body + Vector2(x, top + 4.0).rotated(turn)
		var tip := root + Vector2(-4.5 - sin((p.wave + t) * TAU) * 0.9, -tall).rotated(turn)
		canvas.cloth(PackedVector2Array([root + Vector2(4, 1), tip, root + Vector2(-3.2, 2.5)]), [BRISTLE[0], BRISTLE[1], BRISTLE[2], BRISTLE[3]])


func _tail(canvas: Canvas, root: Vector2, p: Dictionary) -> void:
	var tip := root + Vector2(-7, 7 + p.tail * 5.0)
	canvas.capsule(root + Vector2(3, 0), tip, 1.6, 0.9, BRISTLE)
	canvas.ellipse(tip + Vector2(-1, 1), Vector2(2.2, 2.8), BRISTLE)


func _leg(canvas: Canvas, hip: Vector2, hoof: Vector2, bend: float, ramp: Array[Color]) -> void:
	var fetlock := hoof + Vector2(-0.5, -4.5)
	var knee := joint(hip, fetlock, 10.5, 9.0, -bend)
	canvas.capsule(hip, knee, 7.4, 4.0, ramp)
	canvas.capsule(knee, fetlock, 3.3, 2.3, ramp)
	canvas.capsule(fetlock, hoof + Vector2(1.5, -1.6), 2.3, 2.7, SKIN)
	canvas.line(hoof + Vector2(1.4, -3), hoof + Vector2(2.0, -0.4), SKIN[0], true)


func _head(canvas: Canvas, at: Vector2, p: Dictionary) -> void:
	var turn := deg_to_rad(p.nod)
	var on := func(x: float, y: float) -> Vector2: return at + Vector2(x, y).rotated(turn)
	canvas.cloth(PackedVector2Array([on.call(-9, -7), on.call(-13, -19), on.call(-2, -10)]), FAR) # Uzaktaki kulak
	# Alt çene ve ağız
	canvas.capsule(on.call(2, 7), on.call(17, 10 + p.gape * 6.0), 5.4, 2.8, BRISTLE)
	if p.gape > 0.1:
		canvas.capsule(on.call(7, 6), on.call(18, 7 + p.gape * 3.0), 1.8, 1.4, [SKIN[0], SKIN[0], SKIN[1], SKIN[1]] as Array[Color])
	canvas.merged([[on.call(-4, -1), on.call(6, 1), 12.0, 9.0], [on.call(6, 1), on.call(20, 4), 8.6, 5.2]], BRISTLE, BRISTLE[0])
	canvas.ellipse(on.call(23.5, 4.6), Vector2(3.4, 4.8), SKIN) # Burun
	canvas.dot(on.call(24.8, 3.2), SKIN[0])
	canvas.dot(on.call(24.6, 6.4), SKIN[0])
	for i in 5: # Yanak kılları
		canvas.line(on.call(-6.0 + i * 3.0, 6.0 + (i % 2)), on.call(-10.0 + i * 3.0, 11.0 + (i % 2) * 2.0), BRISTLE[2 if i % 2 else 1])
	canvas.line(on.call(8, -4), on.call(18, 0), BRISTLE[3], true) # Burun sırtına vuran ışık
	# Kulak
	canvas.cloth(PackedVector2Array([on.call(-6, -8), on.call(-12, -21), on.call(3, -10)]), BRISTLE)
	canvas.line(on.call(-9, -16), on.call(-4, -10), SKIN[1], true)
	if p.dead < 0.5:
		canvas.ellipse(on.call(7.4, -2.6), Vector2(1.9, 1.5), [SKIN[0], SKIN[0], Color("c98f3a"), Color("f3d27a")] as Array[Color])
		canvas.line(on.call(4.4, -5.6), on.call(10.4, -3.8), BRISTLE[0], true)
	else:
		canvas.line(on.call(5.6, -2.4), on.call(9.2, -2.0), BRISTLE[0], true)
	# Azılar: büyüğü aşağıdan yukarı kıvrılır, ucu çarpık
	for tusk: Array in [[17.0, 8.0, 1.0], [12.0, 9.0, 0.72]]:
		var root: Vector2 = on.call(tusk[0], tusk[1])
		var knee: Vector2 = on.call(tusk[0] + 6.5 * tusk[2], tusk[1] + 1.0)
		var tip: Vector2 = on.call(tusk[0] + 8.0 * tusk[2], tusk[1] - 14.0 * tusk[2])
		canvas.merged([[root, knee, 2.5 * tusk[2], 2.2 * tusk[2]], [knee, knee.lerp(tip, 0.55) + Vector2(1.4, 0).rotated(turn), 2.2 * tusk[2], 1.5], [knee.lerp(tip, 0.55) + Vector2(1.4, 0).rotated(turn), tip, 1.5, 0.5]], TUSK, TUSK[0])


func _step(phase: float, stride: float, lift: float) -> Vector2:
	var at := _foot(fposmod(phase, 1.0), stride, lift, 0.6)
	return Vector2(at.x, at.y)


func _walk(count: int, stride: float, lift: float, extra := {}, is_gallop := false) -> Array:
	var frames := []
	for i in count:
		var t := i / float(count)
		var order: Array = [0.0, 0.12, 0.55, 0.67] if is_gallop else [0.0, 0.5, 0.75, 0.25]
		var bob := sin(t * TAU * (1.0 if is_gallop else 2.0)) * (3.2 if is_gallop else 1.0)
		var made := {body = rest.body + Vector2(0, bob), pitch = (cos(t * TAU) * 6.0 if is_gallop else 0.0), wave = t, tail = sin(t * TAU) * 0.8,
			front_near = Vector2(17, 0) + _step(t + order[0], stride, lift), front_far = Vector2(23, 0) + _step(t + order[1], stride, lift),
			back_near = Vector2(-23, 0) + _step(t + order[2], stride, lift), back_far = Vector2(-17, 0) + _step(t + order[3], stride, lift)}
		made.merge(extra, true)
		frames.append(pose(made))
	return frames


func animations() -> Dictionary:
	var idle := []
	for i in 6:
		var t := i / 6.0
		idle.append(pose({body = rest.body + Vector2(0, sin(t * TAU) * 0.9), wave = t, nod = 14.0 + sin(t * TAU - 0.8) * 3.0, tail = sin(t * TAU) * 0.7, gape = 0.2 + sin(t * TAU) * 0.2}))
	var low := pose({head = Vector2(31, 6), nod = 34.0, body = Vector2(-4, -31), pitch = 5.0, hackle = 1.0})
	var paw := pose({front_near = Vector2(8, -6), body = Vector2(-6, -31)}, low)
	var scrape := pose({front_near = Vector2(2, 0), wave = 0.5}, low)
	var skid := pose({body = Vector2(-5, -28), pitch = -9.0, head = Vector2(28, -7), nod = -4.0, front_near = Vector2(28, 0), front_far = Vector2(35, 0), back_near = Vector2(-13, 0), back_far = Vector2(-6, 0), gape = 0.9})
	var panting := pose({gape = 0.8, nod = 24.0, head = Vector2(30, 4)})
	var coil := pose({body = Vector2(-6, -27), pitch = 7.0, head = Vector2(24, 9), nod = 48.0, hackle = 1.0, front_near = Vector2(12, 0), front_far = Vector2(20, 0)})
	var toss := pose({body = Vector2(5, -36), pitch = -11.0, head = Vector2(33, -15), nod = -38.0, gape = 0.8, hackle = 1.0, front_near = Vector2(22, -3), front_far = Vector2(29, -5)})
	var dig := pose({body = Vector2(2, -28), pitch = 12.0, head = Vector2(31, 13), nod = 30.0, hackle = 1.0, back_near = Vector2(-26, 0), back_far = Vector2(-20, 0)})
	var heave := pose({body = Vector2(9, -31), pitch = 2.0, head = Vector2(35, 2), nod = -10.0, hackle = 1.0, front_near = Vector2(24, 0), front_far = Vector2(31, 0)}, dig)
	var limp := pose({head = Vector2(29, 11), nod = 44.0, body = Vector2(-1, -28), pitch = 6.0, gape = 0.8})
	var kneel := pose({body = Vector2(4, -22), pitch = 15.0, head = Vector2(28, 12), nod = 26.0, front_near = Vector2(26, 0), front_far = Vector2(33, 0), gape = 0.7})
	var down := pose({body = Vector2(2, -15), pitch = 4.0, head = Vector2(33, 6), nod = 14.0, front_near = Vector2(31, 0), front_far = Vector2(37, 0), back_near = Vector2(-31, 0), back_far = Vector2(-37, 0), dead = 1.0, gape = 0.5})
	var charge := {head = Vector2(33, 5), nod = 24.0, hackle = 1.0, gape = 0.3}
	var gallop := _walk(6, 15.0, 9.0, charge, true)
	# Giriş: başı toprağın içinde kazar, durur, doğrulup kılını kabartır, dişini gösterir
	var root_in := pose({body = Vector2(1, -27), pitch = 15.0, head = Vector2(27, 17), nod = 52.0, front_near = Vector2(15, 0), front_far = Vector2(24, 0)})
	# Burun toprağa girer, ileri sürülür, silkerek savurur (`DomuzArenasi.HEAVE` o karede toprak atar), çiğner, yeniden dalar
	var plow := pose({body = Vector2(4, -27), head = Vector2(32, 16), nod = 45.0, front_near = Vector2(11, 0), wave = 0.2}, root_in)
	var plow_far := pose({body = Vector2(8, -28), pitch = 12.0, head = Vector2(35, 14), nod = 36.0, front_near = Vector2(8, 0), wave = 0.35, tail = 0.5}, root_in)
	var fling := pose({body = Vector2(3, -31), pitch = 3.0, head = Vector2(35, 1), nod = -14.0, gape = 0.25, wave = 0.5, tail = 1.0, hackle = 0.35}, root_in)
	var shake := pose({head = Vector2(33, 4), nod = 14.0, wave = 0.6, tail = 0.4}, fling)
	var chew := pose({body = Vector2(1, -30), pitch = 7.0, head = Vector2(31, 9), nod = 26.0, gape = 0.45, wave = 0.75}, root_in)
	var still := pose({head = Vector2(29, 12), nod = 40.0, wave = 0.2}, root_in)
	var rise := pose({body = Vector2(-2, -34), pitch = -3.0, head = Vector2(31, -5), nod = 6.0, hackle = 0.7})
	var tall := pose({body = Vector2(-2, -36), pitch = -6.0, head = Vector2(31, -9), nod = -4.0, hackle = 1.0, wave = 0.4})
	var snarl := pose({gape = 0.75, nod = 8.0, head = Vector2(33, -4), wave = 0.6, hackle = 1.25}, tall)
	return {
		Kaz = {fps = 7.0, loop = true, frames = [root_in, plow, plow_far, fling, pose({nod = -2.0, head = Vector2(36, 2)}, fling), shake, pose({nod = 4.0}, shake), chew, pose({gape = 0.05, nod = 29.0}, chew), chew, pose({gape = 0.1, head = Vector2(29, 13), nod = 40.0}, chew)]},
		Dur = {fps = 2.0, loop = true, frames = [still, pose({body = still.body + Vector2(0, 0.7), wave = 0.35}, still)]},
		Dogrul = {fps = 5.0, loop = false, frames = [still, blend(still, rise, 0.3), blend(still, rise, 0.65), rise, tall, tall]},
		Hirla = {fps = 9.0, loop = true, frames = [snarl, pose({body = snarl.body + Vector2(0, 0.8), gape = 0.9, wave = 0.75}, snarl), pose({nod = 10.0, wave = 0.9}, snarl)]},
		Idle = {fps = 6.0, loop = true, frames = idle},
		Chase = {fps = 6.0, loop = true, frames = idle},
		Chase_move = {fps = 12.0, loop = true, frames = _walk(8, 9.0, 5.0)},
		charge_windup = {fps = 10.0, loop = false, frames = [low, paw, scrape, paw, scrape]},
		charge_active = {fps = 14.0, loop = false, frames = gallop + gallop + gallop},
		charge_recovery = {fps = 10.0, loop = false, frames = [skid, skid, blend(skid, panting, 0.6), panting, panting, pose({})]},
		whip_windup = {fps = 10.0, loop = false, frames = [skid, coil, coil]},
		whip_active = {fps = 14.0, loop = false, frames = [blend(coil, toss, 0.6), toss]},
		whip_recovery = {fps = 10.0, loop = false, frames = [toss, blend(toss, panting, 0.6), panting, panting, pose({})]},
		gore_windup = {fps = 10.0, loop = false, frames = [low, dig, dig]},
		gore_active = {fps = 14.0, loop = false, frames = [blend(dig, heave, 0.5), heave]},
		gore_recovery = {fps = 10.0, loop = false, frames = [heave, panting, panting, pose({})]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({head = Vector2(25, -9), nod = -20.0, body = Vector2(-5, -32), pitch = -7.0, gape = 1.0}), pose({nod = 4.0})]},
		Stunned = {fps = 5.0, loop = true, frames = [limp, pose({head = Vector2(31, 12), nod = 49.0, wave = 0.5}, limp)]},
		Dead = {fps = 6.0, loop = false, frames = [limp, kneel, blend(kneel, down, 0.7), pose({body = Vector2(2, -14)}, down), down]},
	}
