extends "res://tools/sprites/golge.gd"
## Kulaklı: Er-Töştük'teki yerin dibinin devlerinden (Ay-Kulak, Kan-Kulak). Bir kulağı yerde, bir kulağı gökte,
## üst dudağı buzlu (Ögel M1 s. 540, 544–545). Tepegöz'ün mağarasında kemik tokmaklı bekçi [YORUM].
## Kül tenli, kambur; kocaman kulağı başının ardında dikilir, dinlerken titrer.

const HEAD := [
	"........kkkkk....",
	".......kSSSSSk...",
	"kkk...kSSSSSSSk..",
	"kEEk..ksSSSSSSk..",
	"kEeEk.ksSSdSSSSk.",
	"kEeEkkksSSSSSSSk.",
	"kEeEEkssSSSSSSSSk",
	"kEeEEkssSSSSSkkk.",
	"kEeEkkssSSSSSSk..",
	"kEEk..ksIIIIIIk..",
	".kk...kIiIiIIk...",
	"......kkkkkkk....",
]

const HEAD_COLORS := {
	k = Palette.ASH[0], s = Palette.ASH[1], S = Palette.ASH[2], E = Palette.ASH[3], e = Palette.CRIMSON[1],
	d = Palette.EYE[0], I = Palette.PALE[2], i = Palette.PALE[3],
}


func _init() -> void:
	super()
	zoom = 1.35
	frame_size = Vector2i(128, 104)
	foot = Vector2(64, 100)
	head_rows = HEAD
	head_colors = HEAD_COLORS
	head_anchor = Vector2(9, 11)
	cloak_ramp = Palette.FUR
	tunic_ramp = Palette.LEATHER
	shin_ramp = Palette.ASH
	foot_ramp = Palette.ASH
	sleeve_ramp = Palette.ASH
	rest.merge({hip = Vector2(-2, -18.0), lean = 28.0, head = -4.0}, true)


## Omuzlara atılmış post; kürkü kabarık, kenarına kemik boncuklar dizili.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.cloth(PackedVector2Array([
		top - across * 7.0 + down, top - across * 3.0 - down * 2.0, top + across * 5.0 - down,
		top + across * 7.0 + down * 4.0, waist + Vector2(6.0, 1.0), waist + Vector2(-7.0, 1.0),
	]), Palette.FUR, 2)
	for i in 5:
		canvas.dot(top - across * 5.0 + across * i * 2.6 + down * (2.0 + (i % 2)), Palette.BONE[2], true)
	canvas.line(waist + Vector2(-6.0, 0), waist + Vector2(6.0, 0), Palette.LEATHER[0], true)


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
	var listen := pose({hip = Vector2(-2, -17.5), lean = 40.0, head = 14.0, hand = Vector2(4, 12), far_hand = Vector2(6, 12), blade = 150.0})
	return {
		Idle = {fps = 3.0, loop = true, frames = breathe(listen, 1.0)},
		Chase = {fps = 5.0, loop = true, frames = breathe(ready, 0.8)},
		Chase_move = {fps = 6.0, loop = true, frames = gait(
				pose({hip = Vector2(-1, -17.5), hand = Vector2(5, 11), far_hand = Vector2(7, 10), sway = 2.0}, ready),
				8, 9.0, 3.0, 0.7, 1.0, 2.0)},
		# Tokmağı başının üstünden yere indirir
		kulakli_1_windup = {fps = 7.0, loop = false, frames = [
			pose({lean = 20.0, hand = Vector2(2, 2), blade = 40.0}, ready),
			pose({hip = Vector2(-3, -18), lean = 8.0, head = 6.0, hand = Vector2(-4, -10), blade = -30.0, sway = -1.0}, ready),
			pose({hip = Vector2(-4, -18.5), lean = 2.0, head = 8.0, hand = Vector2(-7, -13), blade = -70.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-4, -18), lean = 0.0, head = 8.0, hand = Vector2(-8, -12), blade = -80.0, sway = -2.0, glow = 1.0}, ready),
		]},
		kulakli_1_active = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(3, -16), lean = 36.0, far_foot = Vector2(12, 0), hand = Vector2(12, -1), blade = 70.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -14), lean = 50.0, head = -16.0, far_foot = Vector2(13, 0), hand = Vector2(12, 10), blade = 150.0, sway = 5.0, glow = 1.0}, ready),
		]},
		kulakli_1_recovery = {fps = 5.0, loop = false, frames = [
			pose({hip = Vector2(4, -14), lean = 52.0, head = -16.0, far_foot = Vector2(13, 0), hand = Vector2(11, 13), blade = 172.0, sway = 2.0}, ready),
			pose({hip = Vector2(4, -14.5), lean = 50.0, head = -14.0, far_foot = Vector2(13, 0), hand = Vector2(10, 13), blade = 176.0}, ready),
			pose({hip = Vector2(2, -15.5), lean = 40.0, head = -10.0, far_foot = Vector2(10, 0), hand = Vector2(6, 11), blade = 140.0}, ready),
		]},
		# Yerden yana süpürür
		kulakli_2_windup = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(1, -15), lean = 44.0, head = -12.0, far_foot = Vector2(10, 0), hand = Vector2(-6, 11), blade = 220.0}, ready),
			pose({hip = Vector2(-1, -15), lean = 40.0, head = -10.0, far_foot = Vector2(10, 0), hand = Vector2(-11, 8), blade = 244.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-2, -14.5), lean = 38.0, head = -10.0, far_foot = Vector2(10, 0), hand = Vector2(-12, 6), blade = 254.0, sway = -2.0, glow = 1.0}, ready),
		]},
		kulakli_2_active = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(5, -16), lean = 30.0, far_foot = Vector2(14, 0), hand = Vector2(13, 5), blade = 100.0, sway = 5.0, glow = 1.0}, ready),
			pose({hip = Vector2(6, -17), lean = 22.0, far_foot = Vector2(15, 0), hand = Vector2(11, -7), blade = 30.0, sway = 5.0, glow = 1.0}, ready),
		]},
		kulakli_2_recovery = {fps = 6.0, loop = false, frames = [
			pose({hip = Vector2(5, -16.5), lean = 26.0, far_foot = Vector2(14, 0), hand = Vector2(6, -8), blade = 0.0, sway = 2.0}, ready),
			pose({hip = Vector2(3, -16), lean = 32.0, far_foot = Vector2(11, 0), hand = Vector2(8, 6), blade = 100.0}, ready),
			pose({hip = Vector2(1, -16.5), lean = 30.0, far_foot = Vector2(8, 0), hand = Vector2(5, 10), blade = 120.0}, ready),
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
