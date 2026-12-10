extends "res://tools/sprites/rig.gd"
## Tepegöz: çobanla peri kızının oğlu, tepesinde tek gözü olan dev (Dede Korkut, Ergin s.104–105).
## Kambur, kel, koyun postu kuşaklı. Parmağında peri anasının yüzüğü. Göz başın tepesindedir:
## dev eğilince (yumruk, yakalama, sersemleme) göz erişilecek yere iner.
## blind verilirse göz kızgın şişle dağlanmıştır (faz 2, tepegoz_kor).

const OGRE: Array[Color] = [Color("1f1416"), Color("4f3a33"), Color("82644f"), Color("b39272")]
const OGRE_FAR: Array[Color] = [Color("1a1114"), Color("3e2e2b"), Color("664e40"), Color("8d725a")]
const FLEECE: Array[Color] = [Color("2d2826"), Color("6b6158"), Color("a99c86"), Color("dcd0b4")]
const ROCK: Array[Color] = [Color("17151c"), Color("38353f"), Color("5d5a63"), Color("8a8690")]

const THIGH_LENGTH := 22.0
const SHIN_LENGTH := 21.0
const TRUNK := 40.0
const ARM_UPPER := 25.0
const ARM_LOWER := 24.0

var blind := false


func _init() -> void:
	frame_size = Vector2i(216, 176)
	foot = Vector2(96, 170)
	zoom = 1.2
	glow_colors = [Palette.AMBER[1], Palette.AMBER[2]]
	# head: başın gövdeye göre eğimi (derece, + öne eğer). eye: göz açıklığı. grip: elin tuttuğu (rock, eye).
	rest = {
		hip = Vector2(0, -41), lean = 18.0, head = 0.0, eye = 1.0, roar = false,
		near_foot = Vector2(-12, 0), far_foot = Vector2(13, 0), near_toe = 0.0, far_toe = 0.0,
		hand = Vector2(10, 40), far_hand = Vector2(18, 38), grip = "", rock_at = Vector2.ZERO, wave = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	_leg(canvas, p, "far")
	_arm(canvas, p, "far")
	_torso(canvas, p)
	_leg(canvas, p, "near")
	_fleece(canvas, p)
	_head(canvas, p)
	_arm(canvas, p, "near")
	if p.grip == "throw":
		_rock(canvas, p.rock_at)


func _top(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -TRUNK).rotated(deg_to_rad(p.lean))


func _rotated(p: Dictionary, x: float, y: float) -> Vector2:
	return _top(p) + Vector2(x, y).rotated(deg_to_rad(p.lean))


## Gözün karedeki yeri; oyun kodu bölge eşiklerini buna göre seçer.
func eye_point(p: Dictionary) -> Vector2:
	var neck := _rotated(p, 10, -2)
	var turn := deg_to_rad(p.lean * 0.6 + p.head)
	return neck + Vector2(4, -21).rotated(turn)


func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var near := side == "near"
	var skin := OGRE if near else OGRE_FAR
	var start: Vector2 = p.hip + (Vector2(-7, 1) if near else Vector2(7, 1))
	var lift := maxf(sin(deg_to_rad(p[side + "_toe"])), 0.0) * 8.0
	var end := reach(start, p[side + "_foot"] - Vector2(0, 5.0 + lift), THIGH_LENGTH + SHIN_LENGTH)
	var bend := joint(start, end, THIGH_LENGTH, SHIN_LENGTH, 1.0)
	canvas.merged([[start, bend, 11.0, 8.0], [bend, end, 8.0, 6.0]], skin, skin[0])
	canvas.ellipse(bend + Vector2(2, 0), Vector2(5, 4.5), skin)
	var toe_turn := deg_to_rad(p[side + "_toe"])
	canvas.merged([[end + Vector2(-4, 1), end + Vector2(11, 3).rotated(toe_turn), 5.8, 4.2]], skin, skin[0])
	for i in 3:
		var nail := end + Vector2(10.0 + i * 2.5, 5.0 - i * 0.5).rotated(toe_turn)
		canvas.dot(nail, Palette.BONE[1])
	# Ayak bileğinde sarılı post
	var up := (bend - end).normalized()
	for i in 3:
		var at := end + up * (3.0 + i * 2.5)
		canvas.line(at - up.orthogonal() * 6.5, at + up.orthogonal() * 6.5, FLEECE[1 + i % 2], true)


func _torso(canvas: Canvas, p: Dictionary) -> void:
	canvas.merged([
		[p.hip + Vector2(-1, -2), _rotated(p, 2, 24), 15.0, 19.0],
		[_rotated(p, 2, 24), _rotated(p, -1, 7), 19.0, 18.0],
		[_rotated(p, -14, 2), _rotated(p, 12, 4), 12.0, 11.0],
	], OGRE, OGRE[0])
	# Kamburu: sırtta kabaran et ve kıllar
	canvas.ellipse(_rotated(p, -10, 6), Vector2(11, 12), OGRE)
	for i in 9:
		var at := _rotated(p, -20.0 + i * 2.0, 2.0 + fposmod(i * 7.3, 14.0))
		canvas.line(at, at + Vector2(-2, -2), OGRE[0], true)
	# Göbek ve yara izleri
	canvas.ellipse(_rotated(p, 9, 27), Vector2(8, 10), [OGRE[1], OGRE[2], OGRE[3], OGRE[3]])
	for i in 3:
		canvas.line(_rotated(p, -6 + i * 4, 12 + i * 2), _rotated(p, -1 + i * 4, 20 + i * 2), OGRE[0], true)


## Koyun postu kuşak ve kemiklerden dizi.
func _fleece(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var parts := []
	for i in 8:
		var t := i / 7.0
		var root := hip + Vector2(lerpf(-16.0, 16.0, t), 1)
		var swing := sin((p.wave + t * 0.8) * TAU) * 1.4
		parts.append([root, root + Vector2(swing + lerpf(-2.0, 2.0, t), 12.0 + (i % 3) * 3.0), 5.0, 2.0])
	canvas.merged(parts, FLEECE, FLEECE[0])
	for i in 10:
		canvas.dot(hip + Vector2(-15.0 + i * 3.2, 4.0 + (i % 3) * 3.0), FLEECE[3], true)
	canvas.merged([[hip + Vector2(-17, 0), hip + Vector2(17, 0), 3.0, 3.0]], Palette.LEATHER, Palette.LEATHER[0])
	for x: float in [-10.0, -3.0, 5.0, 12.0]:
		canvas.line(hip + Vector2(x, 2), hip + Vector2(x + 1, 8), Palette.BONE[2])


func _head(canvas: Canvas, p: Dictionary) -> void:
	var neck := _rotated(p, 10, -2)
	var turn := deg_to_rad(p.lean * 0.6 + p.head)
	var at := func(x: float, y: float) -> Vector2: return neck + Vector2(x, y).rotated(turn)
	canvas.merged([[neck + Vector2(-2, 4), at.call(2, -6), 9.0, 10.0]], OGRE, OGRE[0])
	# Kel kafa: tepesi yüksek, alnı geniş
	canvas.ellipse(at.call(3, -12), Vector2(12, 11), OGRE)
	canvas.ellipse(at.call(9, -5), Vector2(8, 8), OGRE)
	# Kaba yüz: kaş çıkıntısı, basık burun, dişler
	canvas.line(at.call(6, -9), at.call(15, -8), OGRE[0])
	canvas.line(at.call(6, -10), at.call(14, -9), OGRE[3], true)
	canvas.merged([[at.call(14, -6), at.call(17, -3), 2.6, 2.0]], OGRE, OGRE[0])
	var mouth_open := 4.0 if p.roar else 1.0
	canvas.merged([[at.call(8, 1), at.call(15, 0), 1.0 + mouth_open * 0.5, 1.0]], Palette.CRIMSON, Palette.OUTLINE)
	for i in 3:
		canvas.line(at.call(9 + i * 2.5, 0), at.call(9 + i * 2.5, -1.0 - mouth_open * 0.4), Palette.BONE[3])
	canvas.line(at.call(10, 2.0 + mouth_open * 0.3), at.call(10, -1), Palette.BONE[2])
	canvas.line(at.call(14, 2.0 + mouth_open * 0.3), at.call(14, 0), Palette.BONE[2])
	# Kulak
	canvas.ellipse(at.call(-6, -6), Vector2(3, 4), OGRE_FAR)
	# Tepedeki tek göz: kubbenin üstünde, öne ve yukarı bakar
	var eye_center: Vector2 = at.call(4, -21)
	canvas.ellipse(eye_center, Vector2(7, 5.5), OGRE)
	if blind:
		canvas.line(at.call(-1, -21), at.call(9, -21), Palette.CRIMSON[0])
		canvas.line(at.call(-1, -22), at.call(9, -22), Palette.EMBER[1])
		canvas.dot(at.call(4, -23), Palette.EMBER[2])
		canvas.dot(at.call(2, -20), Palette.CRIMSON[1])
		canvas.dot(at.call(6, -19), Palette.CRIMSON[2])
		canvas.dot(at.call(5, -18), Palette.CRIMSON[1])
		return
	var open: float = p.eye
	if open <= 0.1:
		canvas.line(at.call(-1, -21), at.call(9, -21), OGRE[0])
		return
	canvas.ellipse(eye_center, Vector2(5.5, 4.0 * open), [Palette.BONE[1], Palette.BONE[2], Palette.BONE[3], Palette.BONE[3]])
	canvas.ellipse(at.call(6, -21), Vector2(2.6, 2.6 * open), [Palette.OUTLINE, Palette.AMBER[0], Palette.AMBER[1], Palette.AMBER[1]])
	canvas.dot(at.call(6, -21), Palette.OUTLINE)
	canvas.dot(at.call(7, -22), Palette.AMBER[2])
	canvas.line(at.call(-1, -25.0 + (1.0 - open) * 3.0), at.call(9, -25.0 + (1.0 - open) * 3.0), OGRE[0])


func _arm(canvas: Canvas, p: Dictionary, side: String) -> void:
	var near := side == "near"
	var skin := OGRE if near else OGRE_FAR
	var start := _rotated(p, -1, 9) if near else _rotated(p, 9, 7)
	var hand := reach(start, start + (p.hand if near else p.far_hand), ARM_UPPER + ARM_LOWER)
	var elbow := joint(start, hand, ARM_UPPER, ARM_LOWER, -1.0)
	canvas.merged([[start, elbow, 8.5, 6.6], [elbow, hand, 7.0, 5.8]], skin, skin[0])
	canvas.ellipse(start + Vector2(0, -1), Vector2(8, 7), skin)
	canvas.ellipse(hand, Vector2(7, 6.5), skin)
	for i in 3:
		canvas.line(hand + Vector2(-3 + i * 3, -2), hand + Vector2(-2 + i * 3, 4), skin[1], true)
	if near:
		# Peri anasının yüzüğü: kılıç kesmez, ok batmaz
		canvas.line(hand + Vector2(-1, 2), hand + Vector2(2, 2), Palette.GOLD[2])
		canvas.dot(hand + Vector2(0, 1), Palette.GOLD[3])
	if p.grip == "eye" and near:
		canvas.line(hand + Vector2(-2, -5), hand + Vector2(4, -6), Palette.CRIMSON[2])


func _rock(canvas: Canvas, at: Vector2) -> void:
	canvas.ellipse(at, Vector2(13, 11), ROCK)
	canvas.ellipse(at + Vector2(-4, -3), Vector2(5, 4), [ROCK[2], ROCK[3], ROCK[3], ROCK[3]])
	canvas.line(at + Vector2(-6, 4), at + Vector2(5, 6), ROCK[0], true)


func animations() -> Dictionary:
	var ready := pose({})
	var asleep := pose({hip = Vector2(-6, -22), lean = 58.0, head = 20.0, eye = 0.0, near_foot = Vector2(-24, 0), far_foot = Vector2(14, 0),
			hand = Vector2(26, 14), far_hand = Vector2(30, 10)})
	var roaring := pose({roar = true, hip = Vector2(-3, -42), lean = -6.0, head = -20.0, hand = Vector2(-22, 26), far_hand = Vector2(30, 6)})
	# Ters elle savurma: göz yüksekte kalır, parry edilir.
	var cocked := pose({hip = Vector2(-5, -41), lean = 4.0, head = -6.0, hand = Vector2(-32, 8), far_hand = Vector2(22, 30), near_foot = Vector2(-16, 0)})
	var swept := pose({hip = Vector2(7, -38), lean = 34.0, head = 6.0, hand = Vector2(40, 22), far_hand = Vector2(-4, 38), far_foot = Vector2(22, 0)})
	# İki yumrukla yere vurur: göz yere iner.
	var raised := pose({hip = Vector2(-4, -43), lean = -2.0, head = -14.0, hand = Vector2(4, -34), far_hand = Vector2(16, -36)})
	var pounded := pose({hip = Vector2(8, -30), lean = 74.0, head = 14.0, hand = Vector2(22, 38), far_hand = Vector2(30, 36),
			near_foot = Vector2(-18, 0), far_foot = Vector2(20, 0)})
	# Yakalama: alçalıp kolunu uzatır.
	var crouched := pose({hip = Vector2(-6, -34), lean = 40.0, head = 6.0, hand = Vector2(-14, 30), far_hand = Vector2(6, 34), near_foot = Vector2(-18, 0)})
	var lunged := pose({hip = Vector2(14, -30), lean = 70.0, head = 10.0, hand = Vector2(46, 18), far_hand = Vector2(40, 24),
			near_foot = Vector2(-12, 0), far_foot = Vector2(32, 0)})
	# Kaya fırlatma
	var stooped := pose({hip = Vector2(2, -30), lean = 66.0, head = 10.0, hand = Vector2(24, 34), far_hand = Vector2(32, 32), grip = "throw", rock_at = Vector2(46, -12)})
	var hoisted := pose({hip = Vector2(-5, -43), lean = -8.0, head = -18.0, hand = Vector2(-10, -38), far_hand = Vector2(2, -40), grip = "throw", rock_at = Vector2(-18, -126)})
	var hurled := pose({hip = Vector2(8, -40), lean = 30.0, head = 0.0, hand = Vector2(40, -6), far_hand = Vector2(36, 0), far_foot = Vector2(22, 0)})
	# Ruhu kapma: göz ruhu görünce yukarı uzanır.
	var peering := pose({hip = Vector2(-2, -42), lean = 2.0, head = -22.0, hand = Vector2(10, 20), far_hand = Vector2(20, 22)})
	var snatched := pose({hip = Vector2(4, -43), lean = -4.0, head = -26.0, hand = Vector2(26, -44), far_hand = Vector2(18, 10)})
	# Yaralı göz: dizüstü, avuç gözde, başı gölcüğe eğik.
	var kneeling := pose({hip = Vector2(-2, -24), lean = 62.0, head = 16.0, eye = 0.4, near_foot = Vector2(-26, 0), far_foot = Vector2(16, 0),
			hand = Vector2(24, 26), far_hand = Vector2(30, 30)})
	var clutching := pose({hip = Vector2(-4, -40), lean = -4.0, head = -10.0, eye = 0.2, roar = true, hand = Vector2(18, -26), far_hand = Vector2(26, -22), grip = "eye"})
	var washing := pose({hip = Vector2(2, -22), lean = 76.0, head = 22.0, eye = 0.3, near_foot = Vector2(-24, 0), far_foot = Vector2(16, 0),
			hand = Vector2(30, 32), far_hand = Vector2(36, 30)})
	var struck := pose({hip = Vector2(-8, -41), lean = -8.0, head = -14.0, eye = 0.5, roar = true, hand = Vector2(-16, 30), far_hand = Vector2(30, 12)})
	var fallen := pose({hip = Vector2(4, -16), lean = 84.0, head = 26.0, eye = 0.0, near_foot = Vector2(-30, 0), far_foot = Vector2(8, 0),
			hand = Vector2(30, 12), far_hand = Vector2(36, 10)})
	return {
		Idle = {fps = 3.0, loop = true, frames = _breathe(asleep, 4, 1.0)},
		Rise = _once([asleep] + _tween(asleep, ready, 3) + _tween(ready, roaring, 2) + _waved(roaring, 3), 5.0),
		Chase = {fps = 5.0, loop = true, frames = _breathe(ready, 4, 1.2)},
		Chase_move = {fps = 7.0, loop = true, frames = _walk(ready, 8, 15.0, 8.0)},
		swipe_windup = _once(_tween(ready, cocked, 4)),
		swipe_active = _once([blend(cocked, swept, 0.6), swept]),
		swipe_recovery = _once(_tween(swept, ready, 3)),
		slam_windup = _once(_tween(ready, raised, 4) + [pose({hip = raised.hip + Vector2(-1, -1)}, raised)]),
		slam_active = _once([pounded]),
		slam_recovery = _once(_breathe(pounded, 6, 0.6) + _tween(pounded, ready, 3), 6.0),
		grab_windup = _once(_tween(ready, crouched, 4)),
		grab_active = _once([blend(crouched, lunged, 0.6), lunged]),
		grab_recovery = _once(_breathe(lunged, 4, 0.6) + _tween(lunged, ready, 3), 6.0),
		throw_windup = _once(_tween(ready, stooped, 3) + [stooped] + _tween(stooped, hoisted, 3), 7.0),
		throw_active = _once([hurled]),
		throw_recovery = _once(_tween(hurled, ready, 3)),
		Snatch = _once(_tween(ready, peering, 3) + [snatched, snatched, snatched] + _tween(snatched, ready, 3), 10.0),
		Hurt = _once([struck, pose({hip = struck.hip + Vector2(-2, 1)}, struck)] + _tween(struck, ready, 2), 8.0),
		Stunned = {fps = 4.0, loop = true, frames = _breathe(kneeling, 4, 1.0)},
		Reel = {fps = 6.0, loop = true, frames = _waved(clutching, 4)},
		Wash = {fps = 4.0, loop = true, frames = _breathe(washing, 4, 1.0)},
		PhaseShift = _once([pose({eye = 0.0}, struck)] + _waved(pose({eye = 0.0}, clutching), 4) + _tween(clutching, roaring, 2) + _waved(roaring, 3), 5.0),
		Spent = {fps = 3.0, loop = true, frames = _breathe(pose({eye = 0.0, head = 26.0, lean = 70.0}, kneeling), 4, 0.8)},
		Dead = _once([struck] + _tween(struck, kneeling, 2) + _tween(kneeling, fallen, 2) + [fallen, fallen, fallen], 4.0),
	}


func _once(frames: Array, fps := 8.0) -> Dictionary:
	for i in frames.size():
		frames[i] = pose({wave = frames[i].wave + i * 0.06}, frames[i])
	return {fps = fps, loop = false, frames = frames}


func _tween(from: Dictionary, to: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		frames.append(blend(from, to, ease((i + 1.0) / count, 0.6)))
	return frames


func _waved(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		frames.append(pose({wave = base.wave + i * 0.17, hip = base.hip + Vector2(1.0 if i % 2 else -1.0, 0)}, base))
	return frames


func _breathe(base: Dictionary, count: int, depth: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		frames.append(pose({wave = base.wave + phase, hip = base.hip + Vector2(0, sin(phase * TAU) * depth), lean = base.lean + sin(phase * TAU) * depth}, base))
	return frames


func _walk(base: Dictionary, count: int, stride: float, lift: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var near := _foot(phase, stride, lift, 0.58)
		var far := _foot(fposmod(phase + 0.5, 1.0), stride, lift, 0.58)
		frames.append(pose({
			wave = base.wave + phase, near_foot = Vector2(near.x, near.y), near_toe = near.z * 0.6, far_foot = Vector2(far.x, far.y), far_toe = far.z * 0.6,
			hip = base.hip + Vector2(0, 1.6 * cos(phase * TAU * 2.0)), hand = base.hand + Vector2(-cos(phase * TAU) * 6.0, 0),
			far_hand = base.far_hand + Vector2(cos(phase * TAU) * 6.0, 0),
		}, base))
	return frames
