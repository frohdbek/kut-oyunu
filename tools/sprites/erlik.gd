extends "res://tools/sprites/golge.gd"
## Erlik Han: yeraltının hakanı (İnan s. 15, 39–40). Kam dualarındaki tasvirle: atlet gövdeli ihtiyar, yüzüne
## kan çalınmış, kara kaşlı; çatal sakalı dizlerine iner, azı dişi gibi bıyığı kulaklarının üstüne dolanır,
## boynuzları ağaç kökü gibidir. Kılıcı yeşil demirden, kamçısı kara yılandır. Demir tacı ve kaftanı [YORUM].
## `erlik_kor.gd` üçüncü formudur: aynı gövde, içindeki ocak dışarı vurmuş.

const COAT: Array[Color] = [Color("0f0c14"), Color("241c29"), Color("3b2e40"), Color("5a485f")]
const FACE: Array[Color] = [Color("2a0f15"), Color("5b2a2c"), Color("8c4a43"), Color("b87a68")]
const GREEN_IRON: Array[Color] = [Color("0c211d"), Color("1d5546"), Color("3a9474"), Color("a4e6bd")]
const SNAKE: Array[Color] = [Color("08080d"), Color("17161f"), Color("2d2c3a"), Color("565468")]

const HEAD_SCALE := 1.18

var coat := COAT
var lining := Palette.CRIMSON
var crack := Palette.EMBER
var blade := GREEN_IRON
var heat := 0.0 ## 0 sönük çatlaklar, 1 gövdesi yarılmış kor


func _init() -> void:
	super()
	zoom = 2.35
	frame_size = Vector2i(336, 208)
	foot = Vector2(150, 200)
	head_rows = []
	cloak_ramp = Palette.CRIMSON
	tunic_ramp = COAT
	shin_ramp = Palette.IRON
	foot_ramp = Palette.IRON
	sleeve_ramp = COAT
	rest.merge({
		hip = Vector2(-1, -19.6), lean = 7.0, head = 0.0, near_foot = Vector2(-7, 0), far_foot = Vector2(6, 0),
		hand = Vector2(4, 11), far_hand = Vector2(7, 9), blade = 118.0, whip = 0.0,
	}, true)


func draw(canvas: Canvas, p: Dictionary) -> void:
	draw_behind(canvas, p)
	_cloak(canvas, p)
	_whip(canvas, p)
	_arm(canvas, p, "far_hand", Vector2(3.5, 2.5))
	_leg(canvas, p, "far")
	_leg(canvas, p, "near")
	_tunic(canvas, p)
	draw_torso(canvas, p)
	_head(canvas, p)
	_arm(canvas, p, "hand", Vector2(-3.4, 2.0))
	_shoulder_plate(canvas, p)


## Kara kaftan; önü açık, kızıl astarı görünür. Altın kemer, göğsünde ocağının çatlakları.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.cloth(PackedVector2Array([
		top - across * 8.0 + down, top - across * 3.0 - down * 1.5, top + across * 5.5 - down,
		top + across * 8.2 + down * 3.0, waist + Vector2(6.2, 0.5), waist + Vector2(-6.2, 0.5),
	]), coat)
	canvas.cloth(PackedVector2Array([
		top + across * 1.0 - down * 0.5, top + across * 5.6 + down * 0.5, waist + Vector2(4.2, 0), waist + Vector2(1.2, 0),
	]), lining)
	for side: float in [0.8, 5.4]:
		canvas.line(top + across * side, waist + Vector2(side * 0.75 + 0.5, 0), Palette.GOLD[1], true)
	var glow: float = p.get("glow", 0.5)
	var bright: int = 3 if heat > 0.5 else (2 if glow > 0.7 else 1)
	for mark: Array in [[Vector2(2.6, 3.0), Vector2(3.6, 5.2)], [Vector2(3.6, 5.2), Vector2(2.4, 7.4)], [Vector2(3.6, 5.2), Vector2(4.8, 6.4)]]:
		canvas.line(top + across * mark[0].x + down * mark[0].y, top + across * mark[1].x + down * mark[1].y, crack[bright], true)
	if heat > 0.5:
		for mark: Array in [[Vector2(-5.5, 3), Vector2(-3.5, 6)], [Vector2(-3.5, 6), Vector2(-4.5, 9)], [Vector2(-3.5, 6), Vector2(-1.2, 7.5)],
				[Vector2(6.4, 3.5), Vector2(5.6, 8)], [Vector2(-1.5, 1.5), Vector2(-3.2, 3.6)]]:
			canvas.line(top + across * mark[0].x + down * mark[0].y, top + across * mark[1].x + down * mark[1].y, crack[2], true)
			canvas.dot(top + across * mark[1].x + down * mark[1].y, crack[3], true)
	canvas.line(waist + Vector2(-6.4, -0.4), waist + Vector2(6.4, -0.4), Palette.GOLD[0], true)
	canvas.line(waist + Vector2(-6.4, 0.3), waist + Vector2(6.4, 0.3), Palette.GOLD[2], true)
	canvas.capsule(waist + Vector2(2.4, 0), waist + Vector2(3.4, 0), 1.3, 1.3, Palette.GOLD)
	# Kürk yaka
	for i in 6:
		var at := top + across * lerpf(-7.0, 5.0, i / 5.0) - down * (0.6 - absf(i - 2.5) * 0.35)
		canvas.ellipse(at, Vector2(2.3, 2.0), Palette.FUR)


func _shoulder_plate(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	canvas.capsule(top - across * 6.6 + down * 2.6, top - across * 3.4 + down * 1.4, 3.2, 2.9, Palette.IRON)
	canvas.line(top - across * 8.6 + down * 4.4, top - across * 2.4 + down * 3.6, Palette.GOLD[1], true)


func _head(canvas: Canvas, p: Dictionary) -> void:
	var turn := deg_to_rad(p.lean * 0.3 + p.head)
	var base: Vector2 = shoulder(p) + Vector2(2.2, -0.8).rotated(deg_to_rad(p.lean))
	var at := func(x: float, y: float) -> Vector2: return base + Vector2(x, y).rotated(turn) * HEAD_SCALE
	var sway: float = p.sway
	_horn(canvas, at.call(-3.4, -9.4), turn - 0.62, 0.95)
	# Sırta dökülen kara saç
	canvas.merged([
		[at.call(-2.4, -7.4), at.call(-4.4, -3.4), 3.6, 3.2],
		[at.call(-4.4, -3.4), at.call(-5.4 - sway * 0.3, 1.6), 3.2, 2.2],
		[at.call(-5.4 - sway * 0.3, 1.6), at.call(-6.4 - sway * 0.6, 4.6), 2.2, 0.8],
	], Palette.HAIR, Palette.OUTLINE)
	# Yüz: kemikli, kan çalınmış
	canvas.ellipse(at.call(0.6, -5.8), Vector2(4.3, 4.4) * HEAD_SCALE, FACE)
	canvas.line(at.call(4.6, -6.6), at.call(5.5, -4.4), FACE[2]) # Kemerli burun
	canvas.line(at.call(5.0, -6.4), at.call(5.7, -4.4), FACE[3])
	for y: float in [-7.5, -7.1]:
		canvas.line(at.call(0.8, y - 0.5), at.call(4.8, y + 0.2), Palette.HAIR[0]) # Kara kaş
	for i in 4:
		canvas.dot(at.call(2.5 + i * 0.4, -6.2), crack[3])
		canvas.dot(at.call(2.5 + i * 0.4, -5.8), crack[2])
	canvas.line(at.call(-0.4, -4.8), at.call(0.8, -3.2), FACE[0]) # Çökük yanak
	# Dizlere inen çatal sakal
	var knee_y: float = minf(p.hip.y + 5.0, -5.0)
	for fork: Array in [[-0.4, 0.86, 1.0], [1.9, 1.0, 1.6]]:
		var root: Vector2 = at.call(1.8 + fork[0] * 0.6, -1.8)
		var parts := []
		var last := root
		for i in range(1, 8):
			var t := i / 7.0
			var point := Vector2(root.x + fork[0] * 1.4 * t - sway * 0.55 * t * t + sin(t * 5.0 + fork[2]) * 0.7, lerpf(root.y, knee_y, t * fork[1]))
			parts.append([last, point, lerpf(2.5, 0.5, (i - 1) / 7.0), lerpf(2.5, 0.5, t)])
			last = point
		canvas.merged(parts, Palette.HAIR, Palette.OUTLINE)
		canvas.line(root + Vector2(0.4, 2), last + Vector2(0, -3), Palette.HAIR[3], true)
		canvas.capsule(last + Vector2(0, -3.0), last + Vector2(0, -2.2), 1.0, 1.0, Palette.GOLD) # Sakal halkası
	# Azı dişi gibi yukarı kıvrılıp kulağa dolanan bıyık
	canvas.merged([
		[at.call(4.8, -2.4), at.call(2.0, -1.8), 0.7, 1.1], [at.call(2.0, -1.8), at.call(-1.2, -2.8), 1.1, 0.9],
		[at.call(-1.2, -2.8), at.call(-3.0, -6.8), 0.9, 0.35],
	], Palette.HAIR, Palette.OUTLINE)
	# Demir taç, alçak dilimli; ortasında kızıl taş
	canvas.cloth(PackedVector2Array([
		at.call(-4.2, -8.4), at.call(-4.6, -10.8), at.call(-2.8, -9.9), at.call(-1.2, -11.8), at.call(0.6, -10.2),
		at.call(2.6, -12.4), at.call(3.8, -10.0), at.call(5.4, -11.0), at.call(5.0, -8.0),
	]), Palette.IRON)
	canvas.line(at.call(-4.3, -8.7), at.call(5.0, -8.2), Palette.GOLD[2], true)
	canvas.dot(at.call(2.5, -9.6), crack[3])
	canvas.dot(at.call(2.5, -10.0), crack[2])
	canvas.dot(at.call(2.2, -9.6), crack[2])
	_horn(canvas, at.call(-1.6, -10.0), turn - 0.15, 1.1)


## Ağaç kökü gibi çatallanan boynuz: yukarı ve geriye kıvrılır.
func _horn(canvas: Canvas, root: Vector2, turn: float, scale: float) -> void:
	var angle := -2.0 + turn
	var at := root
	var width := 1.7 * scale
	var stem := []
	var tips: Array[Vector2] = []
	for i in 7:
		var next := at + Vector2.from_angle(angle) * 2.6 * scale
		stem.append([at, next, width, width * 0.84])
		if i in [1, 3, 4]:
			var side := angle + (0.95 if i % 2 == 1 else -0.9)
			var twig := next + Vector2.from_angle(side) * 3.4 * scale
			var tip := twig + Vector2.from_angle(side - 0.6) * 1.9 * scale
			stem.append([next, twig, width * 0.7, 0.5])
			stem.append([twig, tip, 0.5, 0.25])
			tips.append(tip)
		at = next
		angle += 0.16 if i < 4 else 0.3
		width *= 0.84
	canvas.merged(stem, Palette.BARK, Palette.OUTLINE)
	if heat > 0.5:
		for tip: Vector2 in tips + ([at] as Array[Vector2]):
			canvas.dot(tip, crack[3])
			canvas.dot(tip + Vector2(0, 0.45), crack[2])


## Yeşil demirden, ucu geniş, sırtı çentikli kılıç.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	for i in range(0, 150):
		var t := i / 149.0
		var at := hand + direction * lerpf(2.0, 31.0, t) - side * (t * t * 2.4)
		var width := lerpf(1.5, 2.7, smoothstep(0.2, 0.8, t)) * (1.0 - smoothstep(0.88, 1.0, t))
		var notched := i % 30 > 25 and t < 0.8
		canvas.line(at - side * width * (0.5 if notched else 1.0), at, blade[1])
		canvas.line(at, at + side * width, blade[2])
		canvas.dot(at + side * width, blade[3])
		if heat > 0.5 and i % 5 < 3:
			canvas.dot(at - side * width * 0.3, crack[3 if i % 2 else 2])
	canvas.line(hand + direction * 3.0, hand + direction * 24.0, blade[0], true)
	canvas.capsule(hand - direction * 4.5, hand + direction * 1.0, 1.0, 1.0, Palette.LEATHER)
	canvas.capsule(hand + direction * 2.0 - side * 3.4, hand + direction * 2.0 + side * 3.4, 1.0, 1.0, Palette.GOLD)
	canvas.capsule(hand - direction * 5.4, hand - direction * 5.0, 1.4, 1.4, crack)


## Öbür eldeki kara yılan kamçı. whip: 0 yok, 0–1 arası kıvrık, 1 boylu boyunca uzanmış.
func _whip(canvas: Canvas, p: Dictionary) -> void:
	var reach_out: float = p.whip
	if reach_out <= 0.0:
		return
	var hand: Vector2 = arm_points(p, "far_hand", Vector2(3.5, 2.5))[2]
	var end := Vector2(lerpf(hand.x - 16.0, 70.0, reach_out), lerpf(hand.y - 12.0, -5.0, reach_out))
	var lift := lerpf(-16.0, -3.0, reach_out)
	var last := hand
	var parts := []
	var marks: Array[Vector2] = []
	for i in range(1, 25):
		var t := i / 24.0
		var at := hand.lerp(end, t) + Vector2(0, lift * sin(t * PI) + sin(t * 13.0 + reach_out * 5.0) * 2.2 * t)
		at.y = minf(at.y, -1.6)
		parts.append([last, at, lerpf(0.9, 1.6, t), lerpf(0.9, 1.6, t)])
		if i % 4 == 0:
			marks.append(at)
		last = at
	canvas.merged(parts, SNAKE, Palette.OUTLINE)
	for mark in marks:
		canvas.line(mark + Vector2(-0.4, -0.8), mark + Vector2(0.4, 0.4), crack[1], true)
	# Yılanın başı: açık ağız, kızıl göz
	canvas.ellipse(end + Vector2(1.6, -0.8), Vector2(3.0, 1.9), SNAKE)
	canvas.capsule(end + Vector2(2.6, -1.6), end + Vector2(5.4, -2.6), 1.0, 0.5, SNAKE)
	canvas.capsule(end + Vector2(2.4, 0.4), end + Vector2(5.0, 0.9), 0.8, 0.4, SNAKE)
	canvas.dot(end + Vector2(1.8, -1.6), Palette.EYE[0])
	canvas.dot(end + Vector2(5.2, -1.8), Palette.BONE[3])
	canvas.line(end + Vector2(3.4, -0.4), end + Vector2(6.6, -0.2), Palette.CRIMSON[3])


func animations() -> Dictionary:
	var ready := pose({hip = Vector2(-1, -18.6), lean = 10.0, near_foot = Vector2(-9, 0), far_foot = Vector2(7, 0),
			hand = Vector2(3, 11), far_hand = Vector2(9, 7), blade = 106.0})
	var raised := pose({hip = Vector2(-4, -19.0), lean = -10.0, head = -4.0, hand = Vector2(-3, -13), far_hand = Vector2(2, -12), blade = -34.0, sway = -2.0, glow = 1.0}, ready)
	var planted := pose({hip = Vector2(5, -15.5), lean = 34.0, head = -6.0, near_foot = Vector2(-11, 0), near_toe = 30.0, far_foot = Vector2(13, 0),
			hand = Vector2(12, 4), far_hand = Vector2(11, 3), blade = 148.0, sway = 3.0, glow = 1.0}, ready)
	var pulling := pose({hip = Vector2(-4, -18.0), lean = -8.0, head = 2.0, near_foot = Vector2(-12, 0), far_foot = Vector2(6, 0),
			hand = Vector2(-5, 9), far_hand = Vector2(13, -3), blade = 150.0, sway = -2.0, glow = 1.0}, ready)
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(rest, 0.7)},
		Chase = {fps = 5.0, loop = true, frames = breathe(ready, 0.7)},
		Chase_move = {fps = 7.0, loop = true, frames = gait(
				pose({hip = Vector2(0, -19.0), sway = 2.0}, ready), 8, 9.0, 4.0, 0.58, 0.7, 2.0)},
		slash_1_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 5.0, hand = Vector2(3, 2), blade = 46.0}, ready),
			pose({hip = Vector2(-3, -18.5), lean = -4.0, hand = Vector2(-3, -9), blade = -14.0, sway = -1.0}, ready),
			pose({hip = Vector2(-4, -18), lean = -9.0, hand = Vector2(-7, -10), far_hand = Vector2(11, 2), blade = -56.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-5, -17.5), lean = -12.0, hand = Vector2(-8, -9), far_hand = Vector2(11, 1), blade = -70.0, sway = -2.0, glow = 1.0}, ready),
		]},
		slash_1_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(3, -18), lean = 14.0, far_foot = Vector2(13, 0), hand = Vector2(12, -3), far_hand = Vector2(0, 10), blade = 66.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -17), lean = 22.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(11, 7), far_hand = Vector2(-4, 9), blade = 114.0, sway = 5.0, glow = 1.0}, ready),
		]},
		slash_1_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(4, -17), lean = 24.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(4, 12), far_hand = Vector2(-3, 10), blade = 160.0, sway = 2.5}, ready),
			pose({hip = Vector2(4, -17), lean = 22.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(-2, 12), far_hand = Vector2(2, 11), blade = 192.0, sway = 1.0}, ready),
		]},
		slash_2_windup = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -17), lean = 20.0, head = -6.0, far_foot = Vector2(11, 0), hand = Vector2(-6, 11), blade = 222.0}, ready),
			pose({hip = Vector2(0, -16.5), lean = 17.0, head = -4.0, far_foot = Vector2(10, 0), hand = Vector2(-10, 8), far_hand = Vector2(10, 7), blade = 246.0, sway = -1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -16), lean = 15.0, head = -4.0, far_foot = Vector2(10, 0), hand = Vector2(-11, 6), far_hand = Vector2(11, 6), blade = 258.0, sway = -2.0, glow = 1.0}, ready),
		]},
		slash_2_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(5, -18), lean = 14.0, far_foot = Vector2(15, 0), hand = Vector2(12, 6), far_hand = Vector2(-3, 9), blade = 104.0, sway = 5.0, glow = 1.0}, ready),
			pose({hip = Vector2(6, -19), lean = 4.0, far_foot = Vector2(16, 0), hand = Vector2(11, -7), far_hand = Vector2(-6, 7), blade = 38.0, sway = 5.0, glow = 1.0}, ready),
		]},
		slash_2_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(6, -18.5), lean = 6.0, far_foot = Vector2(16, 0), hand = Vector2(5, -10), far_hand = Vector2(-4, 8), blade = -6.0, sway = 2.0}, ready),
			pose({hip = Vector2(5, -17), lean = 20.0, head = 4.0, far_foot = Vector2(15, 0), hand = Vector2(11, 5), far_hand = Vector2(2, 11), blade = 110.0}, ready),
			pose({hip = Vector2(1, -18), lean = 16.0, far_foot = Vector2(10, 0), hand = Vector2(3, 12), far_hand = Vector2(7, 10), blade = 112.0}, ready),
		]},
		slam_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 2.0, hand = Vector2(5, 0), far_hand = Vector2(8, 1), blade = 30.0}, ready),
			pose({hip = Vector2(-3, -19.0), lean = -6.0, hand = Vector2(0, -12), far_hand = Vector2(4, -11), blade = -12.0, sway = -1.0}, ready),
			raised, pose({lean = -14.0, blade = -44.0, sway = -3.0}, raised),
		]},
		slam_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -18.0), lean = 16.0, far_foot = Vector2(13, 0), hand = Vector2(12, -5), far_hand = Vector2(11, -5), blade = 74.0, sway = 5.0, glow = 1.0}, ready),
			planted,
		]},
		slam_recovery = {fps = 8.0, loop = false, frames = [
			planted, pose({lean = 36.0, sway = 1.0}, planted), pose({lean = 33.0, glow = 0.5}, planted), pose({lean = 36.0, sway = 0.5}, planted),
			pose({hip = Vector2(2, -17.5), lean = 20.0, hand = Vector2(8, 8), blade = 130.0}, ready),
		]},
		lash_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 4.0, far_hand = Vector2(6, 2), whip = 0.12}, ready),
			pose({hip = Vector2(-3, -18.4), lean = -5.0, far_hand = Vector2(-2, -10), whip = 0.06, sway = -1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-4, -18.0), lean = -9.0, far_hand = Vector2(-7, -10), whip = 0.02, sway = -2.0, glow = 1.0}, ready),
		]},
		lash_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(3, -18.0), lean = 14.0, far_foot = Vector2(13, 0), far_hand = Vector2(12, -5), hand = Vector2(-4, 11), blade = 150.0, whip = 0.7, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -17.5), lean = 20.0, far_foot = Vector2(14, 0), far_hand = Vector2(13, 2), hand = Vector2(-5, 11), blade = 160.0, whip = 1.0, sway = 5.0, glow = 1.0}, ready),
		]},
		lash_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(4, -17.5), lean = 18.0, far_foot = Vector2(14, 0), far_hand = Vector2(12, 4), blade = 150.0, whip = 0.8, sway = 2.0}, ready),
			pose({hip = Vector2(2, -18.0), lean = 14.0, far_foot = Vector2(11, 0), far_hand = Vector2(9, 6), blade = 130.0, whip = 0.35}, ready),
			ready,
		]},
		call_windup = {fps = 8.0, loop = false, frames = [
			pose({far_hand = Vector2(10, -2)}, ready),
			pose({hip = Vector2(-1, -19.4), lean = -2.0, head = -6.0, far_hand = Vector2(8, -11), sway = 1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -19.8), lean = -6.0, head = -10.0, far_hand = Vector2(6, -13), hand = Vector2(-3, 11), blade = 140.0, sway = 2.0, glow = 1.0}, ready),
		]},
		call_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(1, -18.4), lean = 14.0, far_hand = Vector2(13, 0), hand = Vector2(-3, 11), blade = 140.0, sway = 3.0, glow = 1.0}, ready),
			pose({hip = Vector2(2, -17.6), lean = 22.0, far_hand = Vector2(10, 9), hand = Vector2(-4, 11), blade = 150.0, sway = 4.0, glow = 1.0}, ready),
		]},
		call_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -17.6), lean = 20.0, far_hand = Vector2(9, 10), blade = 140.0, sway = 1.0}, ready), ready,
		]},
		PhaseShift = {fps = 6.0, loop = true, frames = [
			pulling, pose({lean = -10.0, head = 0.0, far_hand = Vector2(12, -2), sway = -3.0}, pulling),
			pose({lean = -12.0, head = -2.0, far_hand = Vector2(12, -4), sway = -1.0}, pulling), pose({lean = -9.0, sway = 0.0}, pulling),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-4, -19), lean = -20.0, head = -16.0, hand = Vector2(7, 5), far_hand = Vector2(10, -2), blade = 92.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-5, -18), lean = -12.0, head = -8.0, hand = Vector2(5, 9), far_hand = Vector2(9, 5), blade = 110.0, sway = -3.0}),
			pose({hip = Vector2(-3, -18), lean = 8.0, head = 6.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(
				pose({hand = Vector2(10, 5), blade = 176.0, grounded = false}, knees()))},
		Dead = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(-5, -18.5), lean = -18.0, head = -20.0, hand = Vector2(8, 4), far_hand = Vector2(10, -4), blade = 90.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-3, -14), lean = 4.0, head = 0.0, hand = Vector2(6, 10), blade = 130.0, glow = 1.0}),
		] + crumble(pose({no_blade = true, dropped = Vector2(9, -1)}, knees()))},
	}
