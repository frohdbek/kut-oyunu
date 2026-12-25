extends "res://tools/sprites/golge.gd"
## Kulaklı: Er-Töştük'teki yerin dibinin devlerinden (Ay-Kulak, Kan-Kulak). Bir kulağı yerde, bir kulağı gökte,
## üst dudağı buzlu (Ögel M1 s. 540, 544–545). Tepegöz'ün mağarasında kemik tokmaklı bekçi [YORUM].
## Gün görmemiş çiğ et tenli, gözsüz: göz yeri kapanmış deri. Yarasa kanadı gibi iki kulağı başından büyük,
## ağzı kulaktan kulağa diş; sırtında omurlar dışarı fırlamış, kolları yere değer.

const HEAD := [
	".....kkkkk......",
	"...kkSSSSSkk....",
	"..ksSSSSSSSSk...",
	".ksSSSSsssSSSk..",
	".ksSSSsSSSsSSSk.",
	".ksSSSSsssSSSSk.",
	".kssSSSSSSSSkSk.",
	".kstStStStStStk.",
	".krrrrrrrrrrrrk.",
	".krtrtrtrtrtrk..",
	"..kssIIsIsIsk...",
	"...kkIkkIkkk....",
]
const HEAD_COLORS := {
	k = Palette.OUTLINE, s = Palette.BLIND[1], S = Palette.BLIND[2], t = Palette.BONE[3], r = Palette.CRIMSON[0],
	I = Palette.STEEL[3],
}


func _init() -> void:
	super()
	zoom = 1.35
	frame_size = Vector2i(152, 124)
	foot = Vector2(76, 118)
	head_rows = HEAD
	head_colors = HEAD_COLORS
	head_anchor = Vector2(4, 8)
	rest.merge({hip = Vector2(-2, -18.0), lean = 28.0, head = -4.0}, true)


func _cloak(_canvas: Canvas, _p: Dictionary) -> void:
	pass


## Kulaklar başın iki yanından açılır; dinlerken biri yere iner ("ear").
func draw_behind(canvas: Canvas, p: Dictionary) -> void:
	_ear(canvas, p, 1.0, 0.8)


func draw_front(canvas: Canvas, p: Dictionary) -> void:
	_ear(canvas, p, 0.0, 1.0)


func _ear(canvas: Canvas, p: Dictionary, far: float, size: float) -> void:
	var root := shoulder(p) + Vector2(1.0 + far * 5.0, -6.0).rotated(deg_to_rad(p.lean * 0.3 + p.head))
	var droop: float = float(p.get("ear", 0.0)) * (1.0 - far)
	var angle: float = lerpf(-66.0 + far * 34.0, -138.0, droop) + p.sway * -3.0
	var tip := Vector2.UP.rotated(deg_to_rad(angle))
	var side := tip.rotated(PI * 0.5)
	var ramp := Palette.BLIND
	canvas.cloth(PackedVector2Array([
		root - side * 2.5, root + tip * 5.0 * size - side * 8.0 * size, root + tip * 9.0 * size - side * 5.0 * size,
		root + tip * 13.0 * size - side * 7.5 * size, root + tip * 15.0 * size - side * 3.5 * size, root + tip * 22.0 * size - side * 3.0 * size,
		root + tip * 14.0 * size + side * 3.0 * size, root + side * 3.0,
	]), ramp)
	canvas.cloth(PackedVector2Array([
		root + tip * 3.0, root + tip * 6.0 * size - side * 5.0 * size, root + tip * 16.0 * size - side * 2.0 * size, root + tip * 10.0 * size + side * 1.5 * size,
	]), Palette.RAG)
	for i in 3:
		canvas.line(root + tip * 3.0, root + tip * (9.0 + i * 3.0) * size + side * (i - 1.5) * 2.0 * size, Palette.CRIMSON[2], true)


func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var ramp := Palette.BLIND if side == "near" else Palette.RAG
	var bend := knee(p, side)
	var ground := ankle(p, side)
	canvas.capsule(hip_joint(p, side), bend, 3.6, 2.2, ramp)
	canvas.capsule(bend, ground, 2.3, 1.6, ramp)
	canvas.capsule(ground + Vector2(0, 0.6), toe(p, side, 5.0), 2.0, 1.2, ramp)
	for i in 2:
		canvas.dot(toe(p, side, 6.0 + i * 0.6) + Vector2(0, -0.6 + i), Palette.BONE[3])


## Bel bezi: parça parça post.
func _tunic(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var points := PackedVector2Array([hip + Vector2(-5.0, -3), hip + Vector2(5.5, -3)])
	for i in 7:
		points.append(hip + Vector2(6.0 - i * 2.0, 7.0 - (4.0 if i % 2 else 0.0) + (i % 3)))
	canvas.cloth(points, Palette.FUR, 2)


func _arm(canvas: Canvas, p: Dictionary, key: String, offset: Vector2) -> void:
	var points := arm_points(p, key, offset)
	var ramp := Palette.BLIND if key == "hand" else Palette.RAG
	var armed: bool = key == "hand" and not p.get("no_blade", false)
	if armed:
		draw_weapon(canvas, points[2], p.blade)
	canvas.capsule(points[0], points[1], 3.6, 2.1, ramp)
	canvas.capsule(points[1], points[2], 2.5, 1.9, ramp)
	canvas.capsule(points[2], points[2], 2.3, 2.3, ramp)
	if not armed:
		for spread: float in [-0.7, -0.1, 0.5]:
			var finger := (points[2] - points[1]).normalized().rotated(spread)
			canvas.line(points[2] + finger * 2.0, points[2] + finger * 5.0, ramp[2])
			canvas.dot(points[2] + finger * 5.8, Palette.BONE[3])


## Çıplak kambur sırt; omurlar derinin dışında, kaburgalar sayılır.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.capsule(top - across * 2.0 + down * 2.5, waist, 6.6, 3.8, Palette.BLIND)
	for i in 5:
		var spine := top - across * (7.4 - i * 0.5) + down * (0.5 + i * 2.4)
		canvas.capsule(spine, spine - across * 1.8 - down * 0.8, 1.2, 0.5, Palette.BONE)
	for i in 4:
		var rib := top + down * (4.0 + i * 2.0)
		canvas.line(rib - across * 2.0, rib + across * 3.6 + down, Palette.BLIND[1], true)


## Uyluk kemiğinden tokmak: ucunda kalın eklem topuzu.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.capsule(hand - direction * 2.0, hand + direction * 16.0, 1.6, 2.2, Palette.BONE)
	var knob := hand + direction * 19.0
	canvas.capsule(knob - side * 2.5, knob + side * 2.5, 3.6, 3.6, Palette.BONE)
	canvas.dot(knob + side * 1.0 - direction, Palette.BONE[3], true)


func animations() -> Dictionary:
	var ready := pose({hip = Vector2(-1, -17.0), lean = 30.0, head = -8.0, near_foot = Vector2(-9, 0), far_foot = Vector2(7, 0),
			hand = Vector2(5, 10), far_hand = Vector2(8, 9), blade = 120.0})
	# Dinlerken başını yana yatırır, kulağını yere verir
	var listen := pose({hip = Vector2(-2, -17.5), lean = 40.0, head = 14.0, hand = Vector2(4, 12), far_hand = Vector2(6, 12), blade = 150.0, ear = 1.0})
	return {
		Idle = {fps = 3.0, loop = true, frames = breathe(listen, 1.0)},
		Chase = {fps = 5.0, loop = true, frames = breathe(ready, 0.8)},
		Chase_move = {fps = 6.0, loop = true, frames = gait(
				pose({hip = Vector2(-1, -17.5), hand = Vector2(5, 11), far_hand = Vector2(7, 10), sway = 2.0}, ready),
				8, 9.0, 3.0, 0.7, 1.0, 2.0)},
		# İki eliyle tokmağı başının üstüne dikip dosdoğru yere çakar; ardından kulağını yere verir
		pound_windup = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(-1, -16), lean = 34.0, hand = Vector2(8, 4), far_hand = Vector2(9, 3), blade = 20.0}, ready),
			pose({hip = Vector2(-2, -19), lean = 2.0, head = -12.0, hand = Vector2(2, -13), far_hand = Vector2(2, -13), blade = 0.0, near_foot = Vector2(-9, 0), far_foot = Vector2(9, 0), sway = -1.0}, ready),
			pose({hip = Vector2(-2, -20), lean = -10.0, head = -18.0, hand = Vector2(3, -14), far_hand = Vector2(1, -14), blade = -8.0, near_foot = Vector2(-9, 0), far_foot = Vector2(9, 0), sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-2, -20.5), lean = -14.0, head = -20.0, hand = Vector2(3, -14), far_hand = Vector2(1, -14), blade = -12.0, near_foot = Vector2(-9, 0), far_foot = Vector2(9, 0), sway = -2.0, glow = 1.0}, ready),
		]},
		pound_active = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(1, -11), lean = 66.0, head = -34.0, hand = Vector2(8, 9), far_hand = Vector2(8, 9), blade = 172.0, near_foot = Vector2(-13, 0), far_foot = Vector2(12, 0), sway = 5.0, glow = 1.0}, ready),
		]},
		pound_recovery = {fps = 5.0, loop = false, frames = [
			pose({hip = Vector2(1, -11), lean = 68.0, head = -30.0, hand = Vector2(8, 9), far_hand = Vector2(8, 9), blade = 174.0, near_foot = Vector2(-13, 0), far_foot = Vector2(12, 0), sway = 2.0}, ready),
			pose({hip = Vector2(0, -12), lean = 72.0, head = 20.0, hand = Vector2(8, 9), far_hand = Vector2(9, 9), blade = 172.0, near_foot = Vector2(-13, 0), far_foot = Vector2(12, 0), ear = 1.0}, ready),
			pose({hip = Vector2(0, -13), lean = 64.0, head = 22.0, hand = Vector2(8, 9), far_hand = Vector2(9, 9), blade = 170.0, near_foot = Vector2(-13, 0), far_foot = Vector2(12, 0), ear = 1.0}, ready),
		]},
		# Kulaklarını sese diker, dört ayak üstüne çöker; başı önde, tokmağı ardında sürükleyerek körlemesine koşar
		charge_windup = {fps = 7.0, loop = false, frames = [
			pose({lean = 14.0, head = -22.0, hand = Vector2(-4, 12), far_hand = Vector2(10, 4), blade = 215.0}, ready),
			pose({hip = Vector2(-4, -13), lean = 56.0, head = -30.0, hand = Vector2(-9, 8), far_hand = Vector2(8, 11), blade = 250.0, near_foot = Vector2(-13, 0), far_foot = Vector2(5, 0), glow = 1.0}, ready),
			pose({hip = Vector2(-7, -12), lean = 62.0, head = -34.0, hand = Vector2(-11, 5), far_hand = Vector2(6, 12), blade = 262.0, near_foot = Vector2(-16, 0), far_foot = Vector2(2, 0), sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-8, -11.5), lean = 64.0, head = -34.0, hand = Vector2(-11, 5), far_hand = Vector2(5, 12), blade = 264.0, near_foot = Vector2(-16, 0), far_foot = Vector2(1, 0), sway = -2.0, glow = 1.0}, ready),
		]},
		charge_active = {fps = 13.0, loop = true, frames = gait(
				pose({hip = Vector2(2, -14), lean = 68.0, head = -36.0, hand = Vector2(-12, 3), far_hand = Vector2(12, -2), blade = 262.0, sway = -3.0, glow = 1.0}, ready),
				6, 13.0, 6.0, 0.5, 1.6, 2.0)},
		charge_recovery = {fps = 6.0, loop = false, frames = [
			pose({hip = Vector2(4, -14), lean = 48.0, head = -10.0, near_foot = Vector2(-10, 0), far_foot = Vector2(15, 0), hand = Vector2(-8, 9), far_hand = Vector2(10, 6), blade = 230.0, sway = 4.0}, ready),
			pose({hip = Vector2(2, -16), lean = 36.0, head = 10.0, far_foot = Vector2(11, 0), hand = Vector2(2, 12), blade = 160.0, ear = 0.6}, ready), ready,
		]},
		Hurt = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(-3, -17), lean = -4.0, head = -16.0, hand = Vector2(7, 6), far_hand = Vector2(10, 2), blade = 95.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-4, -16), lean = 8.0, head = -8.0, hand = Vector2(5, 9), far_hand = Vector2(9, 6), blade = 112.0, sway = -3.0}),
			pose({hip = Vector2(-3, -16.5), lean = 26.0, head = 0.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(
				pose({hand = Vector2(10, 6), blade = 176.0, grounded = false}, knees()))},
		Dead = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17), lean = -4.0, head = -20.0, hand = Vector2(8, 4), far_hand = Vector2(10, 0), blade = 90.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-3, -14), lean = 14.0, head = 0.0, hand = Vector2(6, 10), blade = 130.0, glow = 1.0}),
		] + crumble(pose({no_blade = true, dropped = Vector2(6, -1)}, knees()))},
	}
