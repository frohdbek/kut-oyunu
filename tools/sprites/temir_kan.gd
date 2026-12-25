extends "res://tools/environment/prop.gd"
## Temir Kan: Erlik'in oğlu (İnan s. 40), demirhanenin bekçisi. "Demir çokmarlı demir dev, demirden bir dağ gibi durur"
## (Ögel M2 s. 435): biçimi buradan. Yuvarlak hiçbir yeri yok: örs omuzlar, aralarına gömülü küçük baş, ocak kapağı
## göğüs, sütun bacaklar. Elinde zincirli demir çokmar; zincir kolundan boşalır [SERBEST].
## `plates` göğsünde ve omuzlarında kalan pul: her sayfa bir eksiğidir (`temir_kan_2`, `_1`, `_0`).

const IRON: Array[Color] = [Color("0c0d15"), Color("272935"), Color("4b4e5f"), Color("888ca0")]
const FAR: Array[Color] = [Color("090a10"), Color("1a1b25"), Color("323441"), Color("555868")]
const SLAG: Array[Color] = [Color("150c0c"), Color("33201d"), Color("573731"), Color("7f564a")]
const TRIM := Palette.BRASS
const HOT := Palette.EMBER

var plates := 3


func _init() -> void:
	super()
	frame_size = Vector2i(224, 144)
	foot = Vector2(94, 136)
	rest = {
		body = Vector2(0, -46), tilt = 0.0, sink = 0.0, near_foot = Vector2(-15, 0), far_foot = Vector2(15, 0),
		hand = Vector2(-6, 35), far_hand = Vector2(13, 28), club = Vector2(17, 23), chain = 0.0, glow = 0.45, airborne = false,
	}
	glow_colors = [HOT[3], HOT[2]]


func fills_between() -> bool:
	return true


## Köşeli levha: üstü ışık, altı gölge; kenarında perçin.
func _plate(canvas: Canvas, points: Array, ramp: Array[Color], rivets := 0) -> void:
	var shape := PackedVector2Array(points)
	var low := Vector2(INF, INF)
	var high := -low
	for point in shape:
		low = low.min(point)
		high = high.max(point)
	canvas.cloth(shape, ramp)
	for i in shape.size(): # Üst kenarlar ışığı alır, alt kenarlar kararır
		var a := shape[i]
		var b := shape[(i + 1) % shape.size()]
		var middle := (a + b) * 0.5
		if absf(b.x - a.x) > absf(b.y - a.y) * 0.8:
			canvas.line(a, b, ramp[3] if middle.y < (low.y + high.y) * 0.5 else ramp[0], true)
	for i in rivets:
		canvas.dot(Vector2(lerpf(low.x + 3.0, high.x - 3.0, i / maxf(rivets - 1.0, 1.0)), low.y + 3.0), ramp[3], true)


func _at(points: Array, at: Vector2, angle: float) -> Array:
	return points.map(func(point: Vector2) -> Vector2: return at + point.rotated(angle))


func draw(canvas: Canvas, p: Dictionary) -> void:
	var tilt := deg_to_rad(p.tilt)
	var body: Vector2 = p.body
	var chest := body + Vector2(0, -14).rotated(tilt)
	_arm(canvas, p, body + Vector2(21, -20).rotated(tilt), p.far_hand, FAR, false)
	_leg(canvas, body + Vector2(10, 9).rotated(tilt), p.far_foot, FAR)
	_leg(canvas, body + Vector2(-10, 9).rotated(tilt), p.near_foot, IRON)
	_torso(canvas, p, body, tilt)
	_shoulder(canvas, body + Vector2(20, -25).rotated(tilt), tilt + 0.1, FAR, plates > 1, 0.8)
	_head(canvas, p, chest + Vector2(5, -15).rotated(tilt), tilt)
	_arm(canvas, p, body + Vector2(-20, -20).rotated(tilt), p.hand, IRON, true)
	_shoulder(canvas, body + Vector2(-19, -26).rotated(tilt), tilt - 0.08, IRON, plates > 0, 1.0)


## Örs biçimli omuz: düz üst, sivri burun. Pulu düşünce altından kor cüruf çıkar.
func _shoulder(canvas: Canvas, at: Vector2, angle: float, ramp: Array[Color], has_plate: bool, size: float) -> void:
	if has_plate:
		_plate(canvas, _at([Vector2(-21, -9) * size, Vector2(14, -10) * size, Vector2(14, -2) * size, Vector2(9, 3) * size, Vector2(10, 9) * size, Vector2(-9, 9) * size, Vector2(-8, 2) * size, Vector2(-13, -2) * size], at, angle), ramp, 4)
	else:
		canvas.cloth(PackedVector2Array(_at([Vector2(-8, -5), Vector2(-2, -8), Vector2(7, -6), Vector2(10, 2), Vector2(6, 8), Vector2(-7, 8)], at, angle)), SLAG)
		for i in 3:
			canvas.line(at + Vector2(-5 + i * 4, -4), at + Vector2(-3 + i * 3, 5), HOT[2 if i % 2 else 1], true)
		canvas.dot(at + Vector2(-4, -6), HOT[3], true)


func _torso(canvas: Canvas, p: Dictionary, body: Vector2, tilt: float) -> void:
	# Kürek kemiğinden bele daralan kasa, altında demir etek
	_plate(canvas, _at([Vector2(-15, 0), Vector2(15, 0), Vector2(19, 15), Vector2(-19, 15)], body, tilt), FAR, 0)
	for i in 5:
		_plate(canvas, _at([Vector2(-18 + i * 7.4, 5), Vector2(-11.4 + i * 7.4, 5), Vector2(-11 + i * 7.6, 17 - (i % 2) * 3), Vector2(-19 + i * 7.6, 17 - (i % 2) * 3)], body, tilt), IRON if i % 2 == 0 else FAR, 0)
	_plate(canvas, _at([Vector2(-24, -31), Vector2(22, -31), Vector2(26, -18), Vector2(17, 3), Vector2(-17, 3), Vector2(-27, -18)], body, tilt), IRON, 0)
	# Dövme izleri: elde dövülmüş, dökülmemiş
	for dent: Vector2 in [Vector2(-19, -22), Vector2(-15, -12), Vector2(-20, -15), Vector2(-13, -26), Vector2(20, -19), Vector2(-11, -3), Vector2(17, -8)]:
		canvas.line(body + dent.rotated(tilt), body + (dent + Vector2(2, 1)).rotated(tilt), IRON[0], true)
		canvas.dot(body + (dent + Vector2(1, 2)).rotated(tilt), IRON[3], true)
	# Pirinç kuşak, ortasında koçboynuzu
	canvas.line(body + Vector2(-17, 2).rotated(tilt), body + Vector2(17, 2).rotated(tilt), TRIM[1], true)
	canvas.line(body + Vector2(-17, 3).rotated(tilt), body + Vector2(17, 3).rotated(tilt), TRIM[2], true)
	for side: float in [-1.0, 1.0]:
		var last := Vector2(3, 7)
		for step: Vector2 in [Vector2(1.5, 2), Vector2(4.5, 0), Vector2(7.5, 2), Vector2(7.0, 5.5), Vector2(4.5, 5.0)]:
			var next := Vector2(3.0 + step.x * side, step.y)
			canvas.line(body + last.rotated(tilt), body + next.rotated(tilt), TRIM[3])
			last = next
	# Göğsü ocak kapağı: parmaklığın ardında kor
	var hot: float = p.glow + (3 - plates) * 0.2
	var gate := _at([Vector2(-8, -24), Vector2(16, -24), Vector2(14, -4), Vector2(-6, -4)], body, tilt)
	canvas.cloth(PackedVector2Array(gate), [HOT[0], HOT[1], HOT[2 if hot > 0.4 else 1], HOT[3 if hot > 0.75 else 2]] as Array[Color])
	if plates > 2:
		for i in 4:
			var x := -5.0 + i * 5.6
			canvas.line(body + Vector2(x, -24).rotated(tilt), body + Vector2(x * 0.9, -4).rotated(tilt), IRON[0])
			canvas.line(body + Vector2(x + 1, -24).rotated(tilt), body + Vector2(x * 0.9 + 1, -4).rotated(tilt), IRON[2])
		canvas.line(body + Vector2(-8, -14).rotated(tilt), body + Vector2(15, -14).rotated(tilt), IRON[1])
	else: # Kapak koptu: ağzı açık fırın
		for i in 3:
			canvas.line(body + Vector2(-3 + i * 7, -23).rotated(tilt), body + Vector2(-2 + i * 6, -19).rotated(tilt), IRON[1])
		canvas.ellipse(body + Vector2(4, -12).rotated(tilt), Vector2(6.0, 5.0), [HOT[1], HOT[2], HOT[3], HOT[3]] as Array[Color])


## Omuzların arasına gömülmüş sivri tulga: tek yarık göz, çeneden göğse inen demir örgü sakal.
func _head(canvas: Canvas, p: Dictionary, at: Vector2, tilt: float) -> void:
	for i in 5: # Sakal: ucu sivri demir şeritler
		var x := -4.0 + i * 3.0
		var length := 17.0 - absf(i - 2.4) * 3.4
		canvas.cloth(PackedVector2Array(_at([Vector2(x - 1.6, 4), Vector2(x + 1.6, 4), Vector2(x + 1.2, length - 3.0), Vector2(x + 0.2, length)], at, tilt)), IRON if i % 2 == 0 else FAR)
		canvas.dot(at + Vector2(x, length * 0.5).rotated(tilt), TRIM[2], true)
	_plate(canvas, _at([Vector2(-8, -5), Vector2(9, -5), Vector2(9, 5), Vector2(-7, 5)], at, tilt), FAR, 0)
	_plate(canvas, _at([Vector2(-10, -4), Vector2(-6, -11), Vector2(-0.5, -19), Vector2(1.5, -19), Vector2(7, -11), Vector2(11, -4)], at, tilt), IRON, 0)
	canvas.line(at + Vector2(-9, -4).rotated(tilt), at + Vector2(10, -4).rotated(tilt), TRIM[2])
	canvas.line(at + Vector2(0.5, -18).rotated(tilt), at + Vector2(0.5, -24).rotated(tilt), TRIM[2])
	canvas.line(at + Vector2(-1, -1).rotated(tilt), at + Vector2(9, -1).rotated(tilt), IRON[0])
	canvas.line(at + Vector2(-1, 0).rotated(tilt), at + Vector2(9, 0).rotated(tilt), IRON[0])
	var eye: Color = HOT[3] if p.glow > 0.4 else HOT[1]
	for x: float in [2.0, 7.0]:
		canvas.line(at + Vector2(x, -1).rotated(tilt), at + Vector2(x + 1.0, -1).rotated(tilt), eye)


## Sütun bacak: dört köşe baldır, düz taban.
func _leg(canvas: Canvas, hip: Vector2, at: Vector2, ramp: Array[Color]) -> void:
	var ground := at + Vector2(0, -7)
	var knee := joint(hip, ground, 16.0, 16.0, 1.0)
	var side := (knee - hip).normalized().orthogonal()
	_plate(canvas, [hip + side * 7.0, hip - side * 7.0, knee - side * 6.0, knee + side * 6.0], ramp)
	_plate(canvas, [knee + Vector2(-7.5, -4), knee + Vector2(8, -5), ground + Vector2(9, 3), ground + Vector2(-9, 3)], ramp, 2)
	_plate(canvas, [ground + Vector2(-10, 1), ground + Vector2(10, 1), ground + Vector2(14, 7), ground + Vector2(-11, 7)], ramp)


func _arm(canvas: Canvas, p: Dictionary, root: Vector2, target: Vector2, ramp: Array[Color], armed: bool) -> void:
	var hand := reach(root, root + target, 38.0)
	var elbow := joint(root, hand, 18.0, 20.0, -1.0)
	var side := (elbow - root).normalized().orthogonal()
	_plate(canvas, [root + side * 5.5, root - side * 5.5, elbow - side * 5.0, elbow + side * 5.0], ramp)
	if armed:
		_club(canvas, hand, hand + p.club, p.chain)
	var way := (hand - elbow).normalized()
	side = way.orthogonal()
	_plate(canvas, [elbow + side * 5.5 - way * 3.0, elbow - side * 5.5 - way * 3.0, hand - side * 8.0, hand + side * 8.0], ramp)
	_plate(canvas, [hand + side * 6.5 - way, hand - side * 6.5 - way, hand - side * 6.0 + way * 7.0, hand + side * 6.0 + way * 7.0], ramp)
	for i in 3:
		canvas.line(hand + side * (-3.5 + i * 3.2) + way * 2.0, hand + side * (-3.5 + i * 3.2) + way * 7.0, ramp[0], true)


## Çokmar: dişli, dört köşe demir baş. `chain` 0 iken kısa sapta, arttıkça zinciri boşalır.
func _club(canvas: Canvas, hand: Vector2, head: Vector2, chain: float) -> void:
	var way := (head - hand).normalized()
	if chain > 0.05:
		var count := maxi(roundi(hand.distance_to(head) / 5.0), 2)
		for i in count:
			var t := i / float(count)
			var at := hand.lerp(head, t) + Vector2(0, sin(t * PI) * 5.0 * (1.0 - chain))
			if i % 2 == 0:
				canvas.line(at, at + way * 4.0, IRON[3])
			else:
				canvas.capsule(at, at + way * 2.0, 1.6, 1.6, FAR)
	else:
		canvas.capsule(hand - way * 4.0, head, 2.2, 2.2, SLAG)
	club_head(canvas, head, way.angle())


func club_head(canvas: Canvas, at: Vector2, angle: float) -> void:
	for i in 8: # Dişler
		var out := Vector2.from_angle(angle + i * TAU / 8.0)
		canvas.capsule(at + out * 8.0, at + out * 14.0, 2.4, 0.4, IRON)
	_plate(canvas, _at([Vector2(-10, -5), Vector2(-5, -10), Vector2(5, -10), Vector2(10, -5), Vector2(10, 5), Vector2(5, 10), Vector2(-5, 10), Vector2(-10, 5)], at, 0.0), IRON, 0)
	canvas.line(at + Vector2(-6, 1), at + Vector2(5, 3), HOT[1], true)
	canvas.dot(at + Vector2(0, 2), HOT[2], true)


func trudge(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var near := _foot(phase, 11.0, 6.0, 0.66)
		var far := _foot(fposmod(phase + 0.5, 1.0), 11.0, 6.0, 0.66)
		frames.append(pose({near_foot = base.near_foot * 0.6 + Vector2(near.x, near.y), far_foot = base.far_foot * 0.6 + Vector2(far.x, far.y),
				body = base.body + Vector2(0, 2.0 * cos(phase * TAU * 2.0)), tilt = base.tilt + 2.5 * sin(phase * TAU),
				hand = base.hand + Vector2(-3.0 * cos(phase * TAU), 0), far_hand = base.far_hand + Vector2(4.0 * cos(phase * TAU), 0)}, base))
	return frames


func heaves(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var breath := sin(i / float(count) * TAU)
		frames.append(pose({body = base.body + Vector2(0, breath * 1.2), glow = base.glow + breath * 0.3, far_hand = base.far_hand + Vector2(0, -breath)}, base))
	return frames


func animations() -> Dictionary:
	var ready := pose({body = Vector2(1, -45), tilt = 4.0, hand = Vector2(-3, 34), far_hand = Vector2(18, 22), club = Vector2(20, 18)})
	var kneel := pose({body = Vector2(-2, -34), tilt = 14.0, near_foot = Vector2(-20, 0), far_foot = Vector2(17, 0), hand = Vector2(2, 32), far_hand = Vector2(14, 34), club = Vector2(23, 8), glow = 0.1})
	return {
		Idle = {fps = 3.0, loop = true, frames = heaves(rest, 4)},
		Chase = {fps = 4.0, loop = true, frames = heaves(ready, 4)},
		Chase_move = {fps = 6.0, loop = true, frames = trudge(ready, 6)},
		# Omuz: örs omzunu öne verip gövdesiyle yüklenir (parry edilir)
		shove_windup = {fps = 7.0, loop = false, frames = [
			pose({body = Vector2(-6, -43), tilt = -8.0, far_hand = Vector2(4, 24), glow = 0.7}, ready),
			pose({body = Vector2(-12, -40), tilt = -16.0, far_foot = Vector2(12, 0), far_hand = Vector2(-8, 20), hand = Vector2(-14, 28), glow = 1.0}, ready),
			pose({body = Vector2(-14, -39), tilt = -18.0, far_foot = Vector2(12, 0), far_hand = Vector2(-10, 18), hand = Vector2(-16, 26), glow = 1.0}, ready),
		]},
		shove_active = {fps = 9.0, loop = false, frames = [
			pose({body = Vector2(14, -40), tilt = 30.0, far_foot = Vector2(27, 0), near_foot = Vector2(-16, 0), far_hand = Vector2(12, 20), hand = Vector2(-16, 26), club = Vector2(-8, 24), glow = 1.0}, ready),
			pose({body = Vector2(17, -39), tilt = 34.0, far_foot = Vector2(29, 0), near_foot = Vector2(-15, 0), far_hand = Vector2(12, 22), hand = Vector2(-14, 28), club = Vector2(-6, 24), glow = 1.0}, ready),
		]},
		shove_recovery = {fps = 6.0, loop = false, frames = [
			pose({body = Vector2(14, -39), tilt = 26.0, far_foot = Vector2(27, 0), near_foot = Vector2(-14, 0), hand = Vector2(-10, 32), club = Vector2(2, 20)}, ready),
			pose({body = Vector2(7, -42), tilt = 14.0, far_foot = Vector2(21, 0), hand = Vector2(-6, 34)}, ready), ready,
		]},
		# Ayağını kaldırıp yere basar (parry edilmez)
		stomp_windup = {fps = 6.0, loop = false, frames = [
			pose({body = Vector2(-3, -47), tilt = -4.0, far_foot = Vector2(16, -8), far_hand = Vector2(20, 8), glow = 0.8}, ready),
			pose({body = Vector2(-6, -49), tilt = -9.0, far_foot = Vector2(20, -21), far_hand = Vector2(24, -6), glow = 1.0}, ready),
			pose({body = Vector2(-6, -50), tilt = -10.0, far_foot = Vector2(20, -24), far_hand = Vector2(24, -10), glow = 1.0}, ready),
		]},
		stomp_active = {fps = 9.0, loop = false, frames = [
			pose({body = Vector2(8, -39), tilt = 12.0, far_foot = Vector2(26, 0), far_hand = Vector2(22, 20), glow = 1.0}, ready),
		]},
		stomp_recovery = {fps = 6.0, loop = false, frames = [
			pose({body = Vector2(8, -40), tilt = 11.0, far_foot = Vector2(26, 0)}, ready), pose({body = Vector2(5, -43), tilt = 7.0, far_foot = Vector2(20, 0)}, ready), ready,
		]},
		# Çokmarı başının üstünde çevirir, zinciri boşaltır; baş gider, döner (`TemirKan` çizer)
		throw_windup = {fps = 9.0, loop = false, frames = [
			pose({body = Vector2(-3, -46), hand = Vector2(-8, -14), club = Vector2(-22, -4), chain = 0.6, glow = 0.8}, ready),
			pose({body = Vector2(-4, -47), hand = Vector2(-6, -24), club = Vector2(4, -23), chain = 0.8, glow = 1.0}, ready),
			pose({body = Vector2(-4, -47), hand = Vector2(-4, -26), club = Vector2(26, 2), chain = 0.8, glow = 1.0}, ready),
			pose({body = Vector2(-4, -47), hand = Vector2(-6, -24), club = Vector2(-2, 20), chain = 0.8, glow = 1.0}, ready),
			pose({body = Vector2(-6, -46), tilt = -8.0, hand = Vector2(-14, -20), club = Vector2(-25, -3), chain = 0.9, glow = 1.0}, ready),
			pose({body = Vector2(-8, -45), tilt = -12.0, hand = Vector2(-18, -16), club = Vector2(-26, 2), chain = 0.9, glow = 1.0}, ready),
		]},
		throw_active = {fps = 8.0, loop = false, frames = [
			pose({body = Vector2(9, -42), tilt = 18.0, far_foot = Vector2(23, 0), hand = Vector2(36, 2), club = Vector2(0, 0), chain = 2.0, glow = 1.0}, ready),
		]},
		throw_recovery = {fps = 6.0, loop = false, frames = [
			pose({body = Vector2(5, -43), tilt = 10.0, far_foot = Vector2(20, 0), hand = Vector2(24, 18), club = Vector2(20, 14), chain = 0.6}, ready), pose({hand = Vector2(8, 30)}, ready), ready,
		]},
		# İki eliyle göğe kaldırır, yere çakar: iki yana kızgın demir
		slam_windup = {fps = 7.0, loop = false, frames = [
			pose({body = Vector2(-3, -46), tilt = -6.0, hand = Vector2(8, 8), far_hand = Vector2(-4, 8), club = Vector2(22, -6), glow = 0.8}, ready),
			pose({body = Vector2(-5, -48), tilt = -12.0, hand = Vector2(12, -26), far_hand = Vector2(-14, -28), club = Vector2(4, -24), glow = 1.0}, ready),
			pose({body = Vector2(-7, -49), tilt = -16.0, hand = Vector2(10, -32), far_hand = Vector2(-18, -32), club = Vector2(-10, -24), glow = 1.0}, ready),
			pose({body = Vector2(-8, -49), tilt = -18.0, hand = Vector2(9, -33), far_hand = Vector2(-19, -33), club = Vector2(-14, -22), glow = 1.0}, ready),
			pose({body = Vector2(-8, -49), tilt = -18.0, hand = Vector2(9, -33), far_hand = Vector2(-19, -33), club = Vector2(-15, -21), glow = 1.0}, ready),
		]},
		slam_active = {fps = 9.0, loop = false, frames = [
			pose({body = Vector2(10, -34), tilt = 30.0, near_foot = Vector2(-18, 0), far_foot = Vector2(26, 0), hand = Vector2(36, 12), far_hand = Vector2(10, 26), club = Vector2(17, 12), glow = 1.0}, ready),
		]},
		slam_recovery = {fps = 5.0, loop = false, frames = [
			pose({body = Vector2(10, -33), tilt = 30.0, near_foot = Vector2(-18, 0), far_foot = Vector2(26, 0), hand = Vector2(35, 13), far_hand = Vector2(10, 26), club = Vector2(17, 12), glow = 0.7}, ready),
			pose({body = Vector2(8, -35), tilt = 26.0, near_foot = Vector2(-18, 0), far_foot = Vector2(24, 0), hand = Vector2(34, 14), far_hand = Vector2(10, 26), club = Vector2(17, 10), glow = 0.4}, ready), ready,
		]},
		Hurt = {fps = 8.0, loop = false, frames = [
			pose({body = Vector2(-7, -45), tilt = -14.0, hand = Vector2(8, 28), far_hand = Vector2(24, 10), glow = 1.0}), pose({body = Vector2(-4, -45), tilt = -6.0, glow = 0.7}),
		]},
		Stunned = {fps = 4.0, loop = true, frames = [kneel, pose({body = Vector2(-1, -33), tilt = 17.0, glow = 0.3}, kneel)]},
		# Kendi ağırlığının altında çöker
		Dead = {fps = 7.0, loop = false, frames = [
			pose({body = Vector2(-7, -45), tilt = -16.0, hand = Vector2(8, 28), far_hand = Vector2(24, 4), glow = 1.0}), pose({glow = 1.0}, kneel),
			pose({body = Vector2(4, -25), tilt = 34.0, near_foot = Vector2(-22, 0), far_foot = Vector2(22, 0), glow = 1.0}, kneel),
			pose({body = Vector2(6, -20), tilt = 44.0, near_foot = Vector2(-22, 0), far_foot = Vector2(24, 0), hand = Vector2(20, 24), glow = 0.0}, kneel),
		]},
	}
