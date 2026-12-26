extends "res://tools/environment/prop.gd"
## Suyla Kırığı: ayın ve güneşin kırıntısından yaratılmış, gözü at gözüne benzeyen koruyucu ruh (İnan s. 33–34). Gök düzeni
## çözülünce o da kırılmış; parçalarını bir arada tutan yalnızca nöbetidir [YORUM]. Beden birbirine değmeyen ay ve güneş
## kırıklarından; başı at başı biçiminde, gözü bütün yüzünü kaplar. Kolunun biri ayçadan orak.
## `apart` kırıkların dağılması: 0 bir arada, 1 yere saçılmış.

const MOON: Array[Color] = [Color("090b1e"), Color("1a2150"), Color("35427e"), Color("a9c0f0")] ## Gece laciverdi: aydınlık gökte silueti koyu kalsın
const MOON_FAR: Array[Color] = [Color("060816"), Color("111738"), Color("222b5a"), Color("4c5c96")]
const SUN: Array[Color] = [Color("5a1c0a"), Color("b8500f"), Color("f08c14"), Color("ffd84e")]
const EYE := Color("ffd75e")
const EYE_CORE := Color("fff8dc")
const PUPIL := Color("1a1020")


func _init() -> void:
	super()
	frame_size = Vector2i(152, 112)
	foot = Vector2(64, 102)
	rest = {
		hip = Vector2(-2, -27), chest = Vector2(-1, -45), head = Vector2(6, -63), nod = 0.0, near_foot = Vector2(-8, 0), far_foot = Vector2(8, 0),
		hand = Vector2(9, 17), far_hand = Vector2(13, 12), blade = 60.0, glow = 0.5, apart = 0.0, wave = 0.0, airborne = false,
	}
	glow_colors = [EYE, EYE_CORE]


func fills_between() -> bool:
	return true


## Kırığın dağılınca gideceği yer; hepsi yere iner, birbirinden uzaklaşır.
func _drift(p: Dictionary, at: Vector2, id: float) -> Vector2:
	var away: float = p.apart
	if away <= 0.0:
		return at + Vector2(0, sin((p.wave + id * 0.17) * TAU) * 0.7)
	var fall := Vector2((noise(id, 3.0) - 0.5) * 58.0, -3.0 - noise(id, 5.0) * 4.0)
	return at.lerp(fall, away)


## Köşeli kırık: iki ucu sivri, ortası geniş; üstünden bir ışık çizgisi geçer.
func _shard(canvas: Canvas, p: Dictionary, id: float, from: Vector2, to: Vector2, width: float, ramp: Array[Color], belly := 0.4) -> void:
	var middle := (from + to) * 0.5
	var half := (to - from) * 0.5
	middle = _drift(p, middle, id)
	half = half.rotated(p.apart * (noise(id, 9.0) - 0.5) * 3.0)
	var side := half.normalized().orthogonal() * width
	var waist := middle + half * (belly * 2.0 - 1.0)
	canvas.cloth(PackedVector2Array([middle - half, waist - side, middle + half * 0.55 - side * 0.6, middle + half, middle + half * 0.4 + side * 0.7, waist + side]), ramp)
	canvas.line(middle - half * 0.7 + side * 0.1, waist - side * 0.35, ramp[3], true)
	canvas.line(waist + side * 0.5, middle + half * 0.7, ramp[0], true)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var chest: Vector2 = p.chest
	_arm(canvas, p, chest + Vector2(6, -5), p.far_hand, true)
	_leg(canvas, p, hip + Vector2(4, 2), p.far_foot, MOON_FAR, 20.0)
	_leg(canvas, p, hip + Vector2(-3, 2), p.near_foot, MOON, 30.0)
	_torso(canvas, p)
	_head(canvas, p)
	_arm(canvas, p, chest + Vector2(-6, -5), p.hand, false)
	for i in 7: # Çevresinde dönen kırıntılar
		var turn: float = (p.wave + i / 7.0) * TAU
		var at := chest + Vector2(cos(turn) * (17.0 + i % 3 * 4.0), sin(turn) * 7.0 - 14.0 + i * 5.0)
		if p.apart < 0.4:
			canvas.dot(at, SUN[3] if i % 2 == 0 else MOON[3])
			canvas.dot(at + Vector2(0, 1), SUN[1] if i % 2 == 0 else MOON[1])


func _leg(canvas: Canvas, p: Dictionary, root: Vector2, to: Vector2, ramp: Array[Color], id: float) -> void:
	var knee := joint(root, to, 14.0, 14.0, 1.0)
	_shard(canvas, p, id, root + Vector2(0, -2), knee + Vector2(0, -1), 4.2, ramp)
	_shard(canvas, p, id + 1.0, knee + Vector2(0, 1), to, 3.4, ramp, 0.25)


func _torso(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var chest: Vector2 = p.chest
	# Göğsünde kırık güneş: çatlağından ışık sızar
	var core := _drift(p, chest + Vector2(1, -1), 40.0)
	canvas.ellipse(core, Vector2(7.5, 8.5), SUN)
	canvas.dot(core, EYE_CORE)
	_shard(canvas, p, 41.0, chest + Vector2(-10, -11), chest + Vector2(-5, 13), 4.6, MOON)
	_shard(canvas, p, 42.0, chest + Vector2(12, -10), chest + Vector2(5, 11), 4.0, MOON_FAR)
	_shard(canvas, p, 43.0, chest + Vector2(-11, -11), chest + Vector2(12, -12), 3.2, MOON, 0.6)
	_shard(canvas, p, 44.0, chest + Vector2(0, 9), hip + Vector2(1, 4), 5.0, SUN)
	_shard(canvas, p, 45.0, hip + Vector2(-10, -1), hip + Vector2(10, 1), 3.0, MOON)
	for i in 4: # Belinden sarkan ince dilimler
		_shard(canvas, p, 46.0 + i, hip + Vector2(-9 + i * 5.5, 2), hip + Vector2(-11 + i * 6.0, 14 - (i % 2) * 3), 1.8, SUN if i % 2 == 0 else MOON_FAR)


## At başı: uzun yüz, dik kulak, yanda kocaman göz.
func _head(canvas: Canvas, p: Dictionary) -> void:
	var at := _drift(p, p.head, 60.0)
	var turn := deg_to_rad(p.nod + p.apart * 40.0)
	var put := func(point: Vector2) -> Vector2: return at + point.rotated(turn)
	for i in 5: # Yele: arkaya savrulan kırıklar
		_shard(canvas, p, 61.0 + i, p.head + Vector2(-5 - i * 0.6, -9 + i * 4.2).rotated(turn), p.head + Vector2(-15 - (i % 2) * 4, -10 + i * 5.6 + sin((p.wave + i * 0.2) * TAU) * 1.4).rotated(turn), 1.9, SUN if i % 2 else MOON)
	canvas.cloth(PackedVector2Array([put.call(Vector2(-3, -8)), put.call(Vector2(-3, -18)), put.call(Vector2(2, -9))]), MOON)
	canvas.cloth(PackedVector2Array([put.call(Vector2(2, -9)), put.call(Vector2(5, -17)), put.call(Vector2(6, -8))]), MOON_FAR)
	canvas.cloth(PackedVector2Array([put.call(Vector2(-8, -5)), put.call(Vector2(-2, -10)), put.call(Vector2(6, -9)), put.call(Vector2(12, -2)), put.call(Vector2(20, 9)),
			put.call(Vector2(19, 13)), put.call(Vector2(13, 13)), put.call(Vector2(5, 7)), put.call(Vector2(-4, 8))]), MOON)
	canvas.line(put.call(Vector2(7, 3)), put.call(Vector2(15, 11)), MOON[1], true) # Yanak çatlağı
	canvas.line(put.call(Vector2(-6, 2)), put.call(Vector2(0, 6)), MOON[1], true)
	canvas.dot(put.call(Vector2(17, 10)), MOON[0], true)
	var eye: Vector2 = put.call(Vector2(3, -2))
	var wide: float = 0.75 + p.glow * 0.45
	canvas.ellipse(eye, Vector2(5.2, 4.6), [MOON[0], MOON[0], MOON[1], MOON[1]] as Array[Color])
	for y in range(-4, 5):
		for x in range(-5, 6):
			var d := Vector2(x / 4.2, y / (3.6 * wide)).length()
			if d < 1.0:
				canvas.dot(eye + Vector2(x, y), EYE_CORE if d < 0.45 * p.glow + 0.1 else EYE)
	if p.glow < 0.95: # Atın yatık gözbebeği; bakarken ışıkta erir
		canvas.line(eye + Vector2(-2, 0), eye + Vector2(2, 0), PUPIL)


func _arm(canvas: Canvas, p: Dictionary, root: Vector2, target: Vector2, is_far: bool) -> void:
	var hand := reach(root, root + target, 26.0)
	var elbow := joint(root, hand, 13.0, 13.0, -1.0)
	var id := 80.0 if is_far else 90.0
	_shard(canvas, p, id, root, elbow, 3.4, MOON_FAR if is_far else MOON)
	_shard(canvas, p, id + 1.0, elbow, hand, 2.8, SUN)
	if is_far: # Uzak eli üç ince dilim
		for i in 3:
			var way := (hand - elbow).normalized().rotated((i - 1) * 0.5)
			_shard(canvas, p, id + 2.0 + i, hand + way, hand + way * 8.0, 1.2, MOON_FAR)
		return
	_sickle(canvas, p, hand)


## Ayçadan orak: sırtı kalın, içi parlak ağız.
func _sickle(canvas: Canvas, p: Dictionary, hand: Vector2) -> void:
	hand = _drift(p, hand, 97.0)
	var way := Vector2.from_angle(deg_to_rad(p.blade + p.apart * 30.0))
	var side := way.orthogonal()
	var last := hand - way * 8.0
	var pieces := []
	for i in range(1, 12):
		var t := i / 11.0
		var at := hand - way * 8.0 + way * 44.0 * t + side * sin(t * PI) * 10.0
		pieces.append([last, at, 3.6 * sin(minf(t + 0.05, 1.0) * PI) + 0.6, 3.6 * sin(minf(t + 0.14, 1.0) * PI) + 0.5])
		last = at
	canvas.merged(pieces, MOON, MOON[0])
	for i in range(2, 11):
		var t := i / 11.0
		canvas.dot(hand - way * 8.0 + way * 44.0 * t + side * (sin(t * PI) * 10.0 - 2.0), Color.WHITE)


func hovers(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var t := i / float(count)
		var rise := Vector2(0, sin(t * TAU) * 1.0)
		frames.append(pose({wave = t, chest = base.chest + rise, head = base.head + rise * 1.4, glow = base.glow + sin(t * TAU) * 0.15}, base))
	return frames


func strides(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var near := _foot(phase, 11.0, 6.0, 0.6)
		var far := _foot(fposmod(phase + 0.5, 1.0), 11.0, 6.0, 0.6)
		var bob := Vector2(0, cos(phase * TAU * 2.0) * 1.4)
		frames.append(pose({wave = phase, near_foot = Vector2(near.x, near.y), far_foot = Vector2(far.x, far.y), hip = base.hip + bob, chest = base.chest + bob, head = base.head + bob * 1.4,
				far_hand = base.far_hand + Vector2(4.0 * cos(phase * TAU), 0)}, base))
	return frames


func animations() -> Dictionary:
	var ready := pose({chest = Vector2(2, -44), head = Vector2(10, -60), hand = Vector2(2, 19), blade = 20.0, far_hand = Vector2(16, 6), glow = 0.7, near_foot = Vector2(-11, 0), far_foot = Vector2(10, 0)})
	var raised := pose({hip = Vector2(-5, -26), chest = Vector2(-7, -44), head = Vector2(-1, -61), nod = -8.0, hand = Vector2(-13, -20), blade = -120.0, far_hand = Vector2(18, 0), glow = 0.9}, ready)
	var bowed := pose({hip = Vector2(-7, -25), chest = Vector2(3, -36), head = Vector2(17, -33), nod = -38.0, hand = Vector2(-15, 14), blade = 150.0, far_hand = Vector2(-10, 16), glow = 1.0, near_foot = Vector2(-16, 0), far_foot = Vector2(13, 0)}, ready)
	var gaze := pose({hip = Vector2(-3, -28), chest = Vector2(-2, -47), head = Vector2(6, -64), nod = -28.0, hand = Vector2(-10, 20), blade = 100.0, far_hand = Vector2(-4, 20), glow = 1.0}, ready)
	var heap := pose({apart = 1.0, glow = 0.1, nod = 10.0})
	return {
		Idle = {fps = 5.0, loop = true, frames = hovers(rest, 6)},
		Chase = {fps = 6.0, loop = true, frames = hovers(ready, 6)},
		Chase_move = {fps = 9.0, loop = true, frames = strides(ready, 8)},
		# Orak: arkaya kalkar, yarım ay çizer
		reap_windup = {fps = 8.0, loop = false, frames = [
			pose({chest = Vector2(-2, -44), head = Vector2(5, -61), hand = Vector2(-6, 6), blade = -40.0, wave = 0.2}, ready), pose({wave = 0.4, blade = -95.0}, raised), pose({wave = 0.6}, raised), pose({wave = 0.8, blade = -126.0}, raised),
		]},
		reap_active = {fps = 14.0, loop = false, frames = [
			pose({chest = Vector2(8, -42), head = Vector2(16, -57), hip = Vector2(3, -25), far_foot = Vector2(19, 0), hand = Vector2(20, -8), blade = -30.0, far_hand = Vector2(-6, 12), glow = 1.0}, ready),
			pose({chest = Vector2(11, -39), head = Vector2(19, -52), hip = Vector2(4, -24), far_foot = Vector2(19, 0), hand = Vector2(20, 14), blade = 45.0, far_hand = Vector2(-9, 10), glow = 1.0}, ready),
		]},
		reap_recovery = {fps = 7.0, loop = false, frames = [
			pose({chest = Vector2(9, -39), head = Vector2(17, -52), hip = Vector2(3, -24), far_foot = Vector2(18, 0), hand = Vector2(8, 22), blade = 95.0}, ready), pose({hand = Vector2(4, 20), blade = 60.0}, ready),
		]},
		# İkinci biçiş: alttan yukarı
		rise_windup = {fps = 9.0, loop = false, frames = [
			pose({chest = Vector2(5, -40), head = Vector2(12, -55), hip = Vector2(0, -24), hand = Vector2(-14, 18), blade = 140.0}, ready), pose({chest = Vector2(2, -39), head = Vector2(9, -54), hip = Vector2(-2, -23), hand = Vector2(-18, 12), blade = 165.0, glow = 1.0}, ready),
		]},
		rise_active = {fps = 14.0, loop = false, frames = [
			pose({chest = Vector2(10, -43), head = Vector2(18, -58), hip = Vector2(4, -26), far_foot = Vector2(20, 0), hand = Vector2(21, 8), blade = 20.0, glow = 1.0}, ready),
			pose({chest = Vector2(10, -46), head = Vector2(17, -63), hip = Vector2(4, -27), far_foot = Vector2(20, 0), hand = Vector2(17, -17), blade = -60.0, nod = -10.0, glow = 1.0}, ready),
		]},
		rise_recovery = {fps = 6.0, loop = false, frames = [
			pose({chest = Vector2(6, -46), head = Vector2(12, -63), hand = Vector2(4, -20), blade = -105.0}, ready), pose({hand = Vector2(-6, 2), blade = -20.0}, ready), ready,
		]},
		# Bakış: şaha kalkar gibi doğrulur, sonra başını alp'in göğüs hizasına indirir; gözü dolar
		gaze_windup = {fps = 8.0, loop = false, frames = [
			pose({nod = -10.0, glow = 0.7}, gaze), pose({nod = -34.0, glow = 0.85, wave = 0.25, chest = Vector2(-4, -48), head = Vector2(3, -66)}, gaze), pose({wave = 0.5}, bowed), pose({wave = 0.75, head = Vector2(16, -33)}, bowed), pose({wave = 1.0}, bowed),
		]},
		gaze_active = {fps = 10.0, loop = false, frames = [
			pose({chest = Vector2(0, -37), head = Vector2(13, -34), hip = Vector2(-9, -25)}, bowed),
		]},
		gaze_recovery = {fps = 6.0, loop = false, frames = [
			pose({nod = -10.0, glow = 0.3, head = Vector2(15, -35), wave = 0.3}, bowed), pose({nod = 14.0, glow = 0.2, chest = Vector2(1, -42), head = Vector2(10, -55), wave = 0.6}, gaze), pose({glow = 0.5}, ready),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({chest = Vector2(-7, -44), head = Vector2(-6, -60), nod = -24.0, hand = Vector2(10, 12), far_hand = Vector2(16, -4), apart = 0.12, glow = 1.0}), pose({chest = Vector2(-4, -44), head = Vector2(0, -61), nod = -10.0, apart = 0.04}),
		]},
		# Kutu koparılınca nöbet biter: kırıklar yere saçılır, titreşir
		Stunned = {fps = 5.0, loop = true, frames = [heap, pose({wave = 0.5, apart = 0.96, glow = 0.25}, heap)]},
		Fallen = {fps = 12.0, loop = false, frames = [pose({chest = Vector2(-10, -40), head = Vector2(-16, -54), nod = -50.0, apart = 0.35}), heap]},
		Fallen_up = {fps = 9.0, loop = false, frames = [heap, pose({apart = 0.5}, heap), pose({apart = 0.15}), rest]},
		Dead = {fps = 9.0, loop = false, frames = [
			pose({chest = Vector2(-6, -46), head = Vector2(-4, -64), nod = -30.0, apart = 0.15, glow = 1.0}), pose({apart = 0.6, glow = 0.6}), heap, pose({glow = 0.0}, heap),
		]},
	}
