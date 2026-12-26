extends "res://tools/environment/prop.gd"
## Gök Dilli: "Yedi gök dilliler Erlik hanın kapıcıları, askerleridir" (İnan s. 126, kam duası). Dil gök renginde; Tamu'da
## o renkte başka hiçbir şey yoktur. Beden kapı gibi: enli, kısa, pullu demir. Yüzünü kapalı miğfer örter, gözü yoktur;
## altında sonuna dek açılan bir çene ve yere değen dil durur [SERBEST].
## Dilin biçimi `bend` (orta nokta) ve `tip` ile verilir, ağza göre; `limp` boş sarkar.

const PLATE: Array[Color] = [Color("0d0b13"), Color("2a2430"), Color("4d434f"), Color("85747a")]
const PLATE_FAR: Array[Color] = [Color("0a080f"), Color("1d1822"), Color("352d38"), Color("594d56")]
const FLESH: Array[Color] = [Color("2a1118"), Color("5b2630"), Color("8a4348"), Color("b87a72")]
const TONGUE: Array[Color] = [Color("0c2c78"), Color("1a62e0"), Color("3f9cff"), Color("b4e2ff")]
const TOOTH := Color("e8dcc0")


func _init() -> void:
	super()
	frame_size = Vector2i(248, 104)
	foot = Vector2(72, 96)
	rest = {
		body = Vector2(0, -30), tilt = 0.0, jaw = 0.35, near_foot = Vector2(-10, 0), far_foot = Vector2(11, 0), hand = Vector2(-1, 27), far_hand = Vector2(6, 25),
		bend = Vector2(6, 20), tip = Vector2(3, 37), wave = 0.0, thick = 1.0, airborne = false,
	}
	glow_colors = [TONGUE[3], TONGUE[2], TONGUE[1]] # Kızıl ışıkta da mavi kalsın


func fills_between() -> bool:
	return true


func _at(points: Array, at: Vector2, angle: float) -> PackedVector2Array:
	return PackedVector2Array(points.map(func(point: Vector2) -> Vector2: return at + point.rotated(angle)))


func _scales(canvas: Canvas, at: Vector2, angle: float, width: float, rows: int, ramp: Array[Color]) -> void:
	for row in rows:
		for i in int(width / 4.0) + 1:
			var point := Vector2(-width * 0.5 + i * 4.0 + (row % 2) * 2.0, row * 4.5)
			canvas.line(at + (point + Vector2(-1.5, 0)).rotated(angle), at + (point + Vector2(0, 2.0)).rotated(angle), ramp[3], true)
			canvas.line(at + (point + Vector2(0, 2.0)).rotated(angle), at + (point + Vector2(1.5, 0)).rotated(angle), ramp[0], true)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var tilt := deg_to_rad(p.tilt)
	var body: Vector2 = p.body
	_arm(canvas, body + Vector2(12, -14).rotated(tilt), p.far_hand, PLATE_FAR)
	_leg(canvas, body + Vector2(7, 8).rotated(tilt), p.far_foot, PLATE_FAR)
	_leg(canvas, body + Vector2(-7, 8).rotated(tilt), p.near_foot, PLATE)
	# Gövde: kapı kanadı gibi enli; üstünde demir halka
	canvas.cloth(_at([Vector2(-18, -20), Vector2(15, -21), Vector2(19, -8), Vector2(14, 11), Vector2(-14, 12), Vector2(-20, -6)], body, tilt), PLATE, 0)
	_scales(canvas, body + Vector2(-2, -16).rotated(tilt), tilt, 28.0, 6, PLATE)
	canvas.line(body + Vector2(-17, 6).rotated(tilt), body + Vector2(15, 5).rotated(tilt), BRASS[2], true)
	canvas.line(body + Vector2(-17, 7).rotated(tilt), body + Vector2(15, 6).rotated(tilt), BRASS[1], true)
	for i in 14: # Kapı halkası
		var turn := i / 14.0 * TAU
		canvas.dot(body + (Vector2(-3, -3) + Vector2(cos(turn), sin(turn)) * 5.0).rotated(tilt), BRASS[3 if turn > PI else 2])
		canvas.dot(body + (Vector2(-3, -3) + Vector2(cos(turn), sin(turn)) * 4.2).rotated(tilt), BRASS[1])
	for i in 6: # Parça parça demir etek
		var x := -14.0 + i * 5.4
		canvas.cloth(_at([Vector2(x - 3, 8), Vector2(x + 3, 8), Vector2(x + 3.4, 19 - (i % 2) * 3), Vector2(x - 3.4, 19 - (i % 2) * 3)], body, tilt), PLATE if i % 2 == 0 else PLATE_FAR)
	_head(canvas, p, body + Vector2(8, -25).rotated(tilt), tilt)
	# Omuzluk: iki kat, ucu yukarı kıvrık
	var shoulder := body + Vector2(-13, -17).rotated(tilt)
	_arm(canvas, shoulder + Vector2(0, 2), p.hand, PLATE)
	canvas.cloth(_at([Vector2(-13, -1), Vector2(-15, -9), Vector2(-7, -7), Vector2(5, -8), Vector2(9, 1), Vector2(5, 7), Vector2(-8, 8)], shoulder, tilt), PLATE)
	canvas.line(shoulder + Vector2(-10, 4).rotated(tilt), shoulder + Vector2(6, 3).rotated(tilt), BRASS[2], true)


## Kapalı miğfer, iki yana inen boynuz; altında sonuna dek açılan çene. Dil hep görünür.
func _head(canvas: Canvas, p: Dictionary, at: Vector2, tilt: float) -> void:
	var drop: float = 3.0 + p.jaw * 13.0
	var put := func(point: Vector2) -> Vector2: return at + point.rotated(tilt)
	var mouth: Vector2 = put.call(Vector2(9, 3 + drop * 0.35))
	# Ağzın içi, alt çene
	canvas.cloth(PackedVector2Array([put.call(Vector2(-4, 0)), put.call(Vector2(14, 0)), put.call(Vector2(15, drop)), put.call(Vector2(4, drop + 3)), put.call(Vector2(-5, drop * 0.6))]), [Color("12060a"), Color("2a0c12"), Color("3d141a"), Color("5b2630")] as Array[Color])
	canvas.merged([[put.call(Vector2(-6, 0)), put.call(Vector2(-3, drop * 0.75)), 3.4, 3.4], [put.call(Vector2(-3, drop * 0.75)), put.call(Vector2(13, drop + 2)), 3.4, 2.4]], FLESH, FLESH[0])
	_tongue(canvas, p, mouth)
	for i in 4: # Alt dişler dilin önünde
		var root: Vector2 = put.call(Vector2(3 + i * 3.4, drop + 1.0 - i * 0.1))
		canvas.line(root, root + Vector2(0, -3 - (i % 2)).rotated(tilt), TOOTH)
	# Miğfer: göz yeri yok, ortasında kaş gibi çıkık demir
	canvas.cloth(PackedVector2Array([put.call(Vector2(-11, 3)), put.call(Vector2(-11, -8)), put.call(Vector2(-5, -15)), put.call(Vector2(6, -16)), put.call(Vector2(14, -9)), put.call(Vector2(17, 1)), put.call(Vector2(12, 3))]), PLATE)
	canvas.line(put.call(Vector2(-10, -3)), put.call(Vector2(16, -2)), PLATE[0], true)
	canvas.line(put.call(Vector2(-10, -4)), put.call(Vector2(15, -3)), BRASS[2], true)
	canvas.line(put.call(Vector2(5, -15)), put.call(Vector2(14, 1)), PLATE[3], true)
	for i in 5:
		canvas.dot(put.call(Vector2(-8 + i * 5, 1)), BRASS[3], true)
	for i in 5: # Üst dişler
		canvas.line(put.call(Vector2(0 + i * 3.4, 3)), put.call(Vector2(0 + i * 3.4, 6 + (i % 2) * 2)), TOOTH)
	for side: Array in [[Vector2(-7, -11), Vector2(-17, -15), Vector2(-20, -25)], [Vector2(7, -14), Vector2(13, -22), Vector2(9, -31)]]: # Sığır boynuzu
		canvas.merged([[put.call(side[0]), put.call(side[1]), 3.4, 2.6], [put.call(side[1]), put.call(side[2]), 2.6, 0.6]], Palette.BONE, Palette.BONE[0])


func _tongue(canvas: Canvas, p: Dictionary, mouth: Vector2) -> void:
	var bend: Vector2 = mouth + p.bend
	var tip: Vector2 = mouth + p.tip
	var chain := PackedVector2Array()
	var count := 22
	for i in count + 1:
		var t := i / float(count)
		var at := mouth.lerp(bend, t).lerp(bend.lerp(tip, t), t)
		at += (tip - mouth).normalized().orthogonal() * sin((t * 1.6 - p.wave) * TAU) * 1.6 * t
		at.y = minf(at.y, -2.0)
		chain.append(at)
	var pieces := []
	for i in count:
		var t := i / float(count)
		pieces.append([chain[i], chain[i + 1], lerpf(4.4, 1.9, t) * p.thick, lerpf(4.4, 1.9, t + 1.0 / count) * p.thick])
	canvas.merged(pieces, TONGUE, TONGUE[0])
	for i in range(1, count, 2): # Dilin sırtındaki kabarcıklar
		canvas.dot(chain[i] + Vector2(0, -1), TONGUE[3], true)
		canvas.dot(chain[i] + Vector2(0, 1), TONGUE[1], true)
	var way := (chain[count] - chain[count - 2]).normalized()
	for fork: float in [-0.5, 0.5]: # Çatal uç
		canvas.capsule(chain[count], (chain[count] + way.rotated(fork) * 8.0).min(Vector2(INF, -1)), 1.7, 0.6, TONGUE)


func _leg(canvas: Canvas, hip: Vector2, at: Vector2, ramp: Array[Color]) -> void:
	var ground := at + Vector2(0, -5)
	var knee := joint(hip, ground, 11.0, 11.0, 1.0)
	canvas.capsule(hip, knee, 6.0, 5.0, ramp)
	canvas.capsule(knee, ground, 5.0, 5.4, ramp)
	canvas.line(knee + Vector2(-4, 0), knee + Vector2(5, 0), BRASS[1], true)
	canvas.cloth(PackedVector2Array([ground + Vector2(-7, -1), ground + Vector2(6, -1), ground + Vector2(12, 5), ground + Vector2(-8, 5)]), ramp)


func _arm(canvas: Canvas, root: Vector2, target: Vector2, ramp: Array[Color]) -> void:
	var hand := reach(root, root + target, 30.0)
	var elbow := joint(root, hand, 15.0, 15.0, -1.0)
	canvas.capsule(root, elbow, 5.0, 4.4, ramp)
	canvas.capsule(elbow, hand, 5.2, 5.6, ramp)
	canvas.line(elbow, hand, ramp[3], true)
	canvas.ellipse(hand + (hand - elbow).normalized() * 3.0, Vector2(6.0, 5.4), ramp)
	for i in 3: # Yumruğun demir dikenleri
		var way := (hand - elbow).normalized().rotated((i - 1) * 0.7)
		canvas.capsule(hand + way * 7.0, hand + way * 11.0, 1.4, 0.4, BRASS)


func breathes(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var t := i / float(count)
		var rise := sin(t * TAU)
		frames.append(pose({wave = t, body = base.body + Vector2(0, rise * 0.9), jaw = base.jaw + rise * 0.06, bend = base.bend + Vector2(cos(t * TAU) * 3.0, 0), tip = base.tip + Vector2(sin(t * TAU - 1.0) * 4.0, 0)}, base))
	return frames


func trudge(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var near := _foot(phase, 10.0, 5.0, 0.62)
		var far := _foot(fposmod(phase + 0.5, 1.0), 10.0, 5.0, 0.62)
		var swing := cos(phase * TAU)
		frames.append(pose({wave = phase, near_foot = Vector2(near.x - 3, near.y), far_foot = Vector2(far.x + 3, far.y), body = base.body + Vector2(0, 1.6 * cos(phase * TAU * 2.0)), tilt = base.tilt + 3.0 * sin(phase * TAU),
				hand = base.hand + Vector2(-5.0 * swing, 0), far_hand = base.far_hand + Vector2(5.0 * swing, 0), tip = base.tip + Vector2(-6.0 + 6.0 * swing, 0), bend = base.bend + Vector2(-3.0 * swing, 0)}, base))
	return frames


func animations() -> Dictionary:
	var ready := pose({body = Vector2(1, -29), tilt = 5.0, jaw = 0.5, bend = Vector2(16, 10), tip = Vector2(20, 26), hand = Vector2(2, 25), far_hand = Vector2(12, 20)})
	var coil := pose({body = Vector2(-7, -30), tilt = -12.0, jaw = 1.0, bend = Vector2(20, -16), tip = Vector2(-2, -16), hand = Vector2(-12, 22), far_hand = Vector2(4, 24), thick = 1.35}, ready)
	var limp := pose({body = Vector2(-1, -23), tilt = 20.0, jaw = 1.0, bend = Vector2(10, 14), tip = Vector2(34, 16), hand = Vector2(8, 24), far_hand = Vector2(12, 23), near_foot = Vector2(-14, 0), far_foot = Vector2(12, 0)})
	var flat := pose({body = Vector2(-6, -13), tilt = -70.0, jaw = 1.0, bend = Vector2(-10, 6), tip = Vector2(-26, 10), hand = Vector2(-12, 14), far_hand = Vector2(12, 12), near_foot = Vector2(12, -2), far_foot = Vector2(20, 0)})
	return {
		Idle = {fps = 5.0, loop = true, frames = breathes(rest, 6)},
		Chase = {fps = 6.0, loop = true, frames = breathes(ready, 6)},
		Chase_move = {fps = 8.0, loop = true, frames = trudge(ready, 8)},
		# Dil: ağzında toplanır, sonra dümdüz fırlar (parry edilir, değdiğini çeker)
		spear_windup = {fps = 8.0, loop = false, frames = [
			pose({tilt = -4.0, jaw = 0.8, bend = Vector2(18, -4), tip = Vector2(12, 8)}, ready), pose({wave = 0.3}, coil), pose({wave = 0.6, tip = Vector2(-4, -12), bend = Vector2(16, -18)}, coil), pose({wave = 0.8, body = Vector2(-9, -29), tip = Vector2(-5, -10), bend = Vector2(14, -18)}, coil),
		]},
		spear_active = {fps = 16.0, loop = false, frames = [
			pose({body = Vector2(8, -28), tilt = 14.0, jaw = 1.0, bend = Vector2(40, -5), tip = Vector2(84, -1), far_foot = Vector2(20, 0), hand = Vector2(-12, 22), thick = 1.1}, ready),
			pose({body = Vector2(10, -27), tilt = 16.0, jaw = 1.0, bend = Vector2(56, -6), tip = Vector2(118, 0), far_foot = Vector2(20, 0), hand = Vector2(-13, 20), thick = 0.95}, ready),
		]},
		spear_recovery = {fps = 7.0, loop = false, frames = [
			pose({body = Vector2(8, -27), tilt = 14.0, jaw = 1.0, bend = Vector2(48, 6), tip = Vector2(106, 22), far_foot = Vector2(20, 0)}, ready), pose({tilt = 9.0, jaw = 0.9, bend = Vector2(34, 14), tip = Vector2(66, 26), wave = 0.4}, ready), pose({bend = Vector2(22, 12), tip = Vector2(34, 27), wave = 0.7}, ready),
		]},
		# Dil başının üstünden savrulur, yere iner ve toprağı süpürür (zıplanır)
		lash_windup = {fps = 7.0, loop = false, frames = [
			pose({tilt = -6.0, jaw = 0.9, bend = Vector2(10, -14), tip = Vector2(-10, -26)}, ready), pose({body = Vector2(-5, -31), tilt = -16.0, jaw = 1.0, bend = Vector2(8, -40), tip = Vector2(-46, -34), wave = 0.3}, ready),
			pose({body = Vector2(-7, -31), tilt = -20.0, jaw = 1.0, bend = Vector2(0, -44), tip = Vector2(-56, -26), wave = 0.6}, ready), pose({body = Vector2(-7, -31), tilt = -20.0, jaw = 1.0, bend = Vector2(-2, -44), tip = Vector2(-58, -22), wave = 0.9}, ready),
		]},
		lash_active = {fps = 14.0, loop = false, frames = [
			pose({body = Vector2(6, -26), tilt = 20.0, jaw = 1.0, bend = Vector2(60, -28), tip = Vector2(100, 24), far_foot = Vector2(18, 0)}, ready), pose({body = Vector2(9, -24), tilt = 26.0, jaw = 1.0, bend = Vector2(46, 26), tip = Vector2(116, 24), far_foot = Vector2(20, 0)}, ready),
		]},
		lash_recovery = {fps = 6.0, loop = false, frames = [
			pose({body = Vector2(9, -24), tilt = 26.0, jaw = 1.0, bend = Vector2(46, 26), tip = Vector2(112, 24), far_foot = Vector2(20, 0), wave = 0.2}, ready), pose({body = Vector2(7, -25), tilt = 20.0, jaw = 0.9, bend = Vector2(40, 26), tip = Vector2(84, 25), wave = 0.5, far_foot = Vector2(18, 0)}, ready), pose({bend = Vector2(24, 16), tip = Vector2(40, 27), wave = 0.8}, ready),
		]},
		# Demir yumruk (parry edilir)
		fist_windup = {fps = 8.0, loop = false, frames = [
			pose({tilt = -6.0, hand = Vector2(-16, 14)}, ready), pose({body = Vector2(-5, -29), tilt = -16.0, hand = Vector2(-26, 0), far_hand = Vector2(18, 14), jaw = 0.3}, ready), pose({body = Vector2(-6, -29), tilt = -18.0, hand = Vector2(-27, -4), far_hand = Vector2(18, 14), jaw = 0.2}, ready),
		]},
		fist_active = {fps = 14.0, loop = false, frames = [
			pose({body = Vector2(11, -27), tilt = 20.0, far_foot = Vector2(22, 0), hand = Vector2(30, 2), far_hand = Vector2(-8, 20), jaw = 0.8, bend = Vector2(-2, 14), tip = Vector2(-14, 26)}, ready),
		]},
		fist_recovery = {fps = 7.0, loop = false, frames = [
			pose({body = Vector2(10, -26), tilt = 18.0, far_foot = Vector2(22, 0), hand = Vector2(26, 12), jaw = 0.6}, ready), pose({tilt = 8.0, hand = Vector2(12, 22)}, ready),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({body = Vector2(-6, -29), tilt = -20.0, jaw = 1.0, bend = Vector2(22, -10), tip = Vector2(36, 6), hand = Vector2(10, 18), far_hand = Vector2(20, 6)}), pose({body = Vector2(-3, -29), tilt = -8.0, jaw = 0.7, bend = Vector2(14, 6), tip = Vector2(20, 24)}),
		]},
		Stunned = {fps = 4.0, loop = true, frames = [limp, pose({wave = 0.5, body = Vector2(0, -22), tilt = 23.0}, limp)]},
		Fallen = {fps = 12.0, loop = false, frames = [pose({body = Vector2(-8, -24), tilt = -40.0, jaw = 1.0, bend = Vector2(16, -18), tip = Vector2(28, -30), near_foot = Vector2(4, -8), far_foot = Vector2(16, -10)}), flat]},
		Fallen_up = {fps = 8.0, loop = false, frames = [flat, pose({body = Vector2(-4, -20), tilt = -26.0}, limp), ready]},
		Dead = {fps = 8.0, loop = false, frames = [
			pose({body = Vector2(-6, -29), tilt = -22.0, jaw = 1.0, bend = Vector2(24, -20), tip = Vector2(30, -34), hand = Vector2(12, 8), far_hand = Vector2(22, -4)}), limp, pose({body = Vector2(5, -17), tilt = 48.0, bend = Vector2(16, 6), tip = Vector2(46, 9)}, limp), pose({body = Vector2(7, -13), tilt = 62.0, bend = Vector2(18, 4), tip = Vector2(50, 6), wave = 0.5}, limp),
		]},
	}
