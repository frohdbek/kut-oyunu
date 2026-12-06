extends "res://tools/sprites/golge.gd"
## Kara Gölge: kutu çalınmış savaşçı. Kambur, yırtık pelerinli; göğsünde kor gibi yanan bir boşluk.

const HEAD := [
	"....iI.......",
	"....iIJ......",
	"....iIJ......",
	"...iIIJJ.....",
	"..iIIIJJK....",
	".iIIIIIJJK...",
	".iIIIIIIJJK..",
	"rRRRRRRRRRRR.",
	"mMMdddddJdd..",
	"mMmMdEedJEd..",
	"mMMmddddJdd..",
	"mMmMMddddd...",
	"mMMmMmMmM....",
	".mMmMMmMm....",
	"..mMmMm......",
]

## Dışı kor, içi karanlık.
const HOLLOW: Array[Color] = [Palette.EMBER[0], Palette.EMBER[2], Palette.OUTLINE, Palette.EMBER[1]]

const HEAD_COLORS := {
	i = Palette.IRON[0], I = Palette.IRON[1], J = Palette.IRON[2], K = Palette.IRON[3],
	r = Palette.GOLD[0], R = Palette.GOLD[1], m = Palette.IRON[0], M = Palette.IRON[1],
	d = Palette.OUTLINE, E = Palette.EMBER[2], e = Palette.EMBER[3],
}


func _init() -> void:
	super()
	head_rows = HEAD
	head_colors = HEAD_COLORS


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.cloth(PackedVector2Array([
		top - across * 6.5 + down, top - across * 3.0 - down * 1.5, top + across * 4.5 - down,
		top + across * 6.8 + down * 3.0, waist + Vector2(5.4, 0.5), waist + Vector2(-5.4, 0.5),
	]), Palette.IRON)
	# Zırh pulları
	for row in 4:
		var left := top - across * 6.0 + down * (2.5 + row * 2.6)
		canvas.line(left, left + across * 12.0, Palette.IRON[0], true)
		for i in 4:
			var plate := left + across * (1.5 + i * 3.0 + (row % 2) * 1.5) - down
			canvas.dot(plate, Palette.IRON[0], true)
	canvas.line(waist + Vector2(-5, 0), waist + Vector2(5, 0), Palette.LEATHER[2], true)
	canvas.line(waist + Vector2(-5, 1), waist + Vector2(5, 1), Palette.LEATHER[1], true)
	# Kutun söküldüğü yer
	var heart := top + down * 6.0 + across * 2.6
	var glow: float = p.get("glow", 0.5)
	canvas.capsule(heart, heart + down * 1.2, 1.9, 1.6, HOLLOW)
	for crack: Vector2 in [Vector2(-2.2, -0.6), Vector2(0.4, 3.0), Vector2(1.6, -1.4)]:
		canvas.dot(heart + crack.rotated(deg_to_rad(p.lean)), Palette.EMBER[2 if glow > 0.5 else 1], true)
	if glow > 0.5:
		canvas.dot(heart + down * 0.5, Palette.EMBER[3], true)
	# Omuzluk
	canvas.capsule(top - across * 5.4 + down * 1.2, top - across * 2.2 + down * 0.4, 3.2, 2.8, Palette.IRON)


## Ağzı çentikli, geniş, paslı pala.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	for i in range(0, 97):
		var t := i / 96.0
		var at := hand + direction * lerpf(2.0, 26.0, t) - side * (t * t * 2.0)
		var notched := i % 22 > 17 and t < 0.9
		canvas.dot(at - side * 0.8, Palette.IRON[1])
		canvas.dot(at, Palette.IRON[2])
		if t < 0.94 and not notched:
			canvas.dot(at + side * 0.9, Palette.IRON[3])
		if t > 0.45 and t < 0.86 and not notched:
			canvas.dot(at + side * 1.8, Palette.IRON[3])
	canvas.line(hand - direction * 3.5, hand + direction * 1.0, Palette.LEATHER[1])
	canvas.line(hand + direction * 2.0 - side * 2.2, hand + direction * 2.0 + side * 2.2, Palette.GOLD[1])


func animations() -> Dictionary:
	var ready := pose({hip = Vector2(-1, -17.5), lean = 22.0, head = -4.0, near_foot = Vector2(-9, 0), far_foot = Vector2(7, 0),
			hand = Vector2(2, 11), far_hand = Vector2(9, 8), blade = 118.0})
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(pose({head = 14.0, lean = 24.0}), 1.0)},
		Chase = {fps = 5.0, loop = true, frames = breathe(ready, 0.8)},
		Chase_move = {fps = 8.0, loop = true, frames = gait(
				pose({hip = Vector2(-1, -18.0), hand = Vector2(2, 12), far_hand = Vector2(7, 9), sway = 2.0}, ready),
				8, 10.0, 4.0, 0.56, 0.8, 2.5)},
		slash_1_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 16.0, hand = Vector2(3, 3), far_hand = Vector2(9, 6), blade = 50.0}, ready),
			pose({hip = Vector2(-3, -17.5), lean = 6.0, hand = Vector2(-3, -8), far_hand = Vector2(10, 4), blade = -10.0, sway = -1.0}, ready),
			pose({hip = Vector2(-4, -17), lean = 0.0, hand = Vector2(-7, -10), far_hand = Vector2(11, 2), blade = -52.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-5, -16.5), lean = -4.0, hand = Vector2(-8, -9), far_hand = Vector2(11, 1), blade = -66.0, sway = -2.0, glow = 1.0}, ready),
		]},
		slash_1_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(3, -17), lean = 24.0, far_foot = Vector2(13, 0), hand = Vector2(12, -3), far_hand = Vector2(0, 10), blade = 66.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -16), lean = 32.0, head = -8.0, far_foot = Vector2(14, 0), hand = Vector2(11, 7), far_hand = Vector2(-4, 9), blade = 116.0, sway = 5.0, glow = 1.0}, ready),
		]},
		slash_1_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(4, -16), lean = 34.0, head = -8.0, far_foot = Vector2(14, 0), hand = Vector2(4, 12), far_hand = Vector2(-3, 10), blade = 165.0, sway = 2.5}, ready),
			pose({hip = Vector2(4, -16), lean = 32.0, head = -8.0, far_foot = Vector2(14, 0), hand = Vector2(-2, 12), far_hand = Vector2(2, 11), blade = 195.0, sway = 1.0}, ready),
		]},
		slash_2_windup = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -16), lean = 30.0, head = -8.0, far_foot = Vector2(11, 0), hand = Vector2(-6, 11), far_hand = Vector2(7, 9), blade = 222.0}, ready),
			pose({hip = Vector2(0, -15.5), lean = 26.0, head = -6.0, far_foot = Vector2(10, 0), hand = Vector2(-10, 8), far_hand = Vector2(10, 7), blade = 246.0, sway = -1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -15), lean = 24.0, head = -6.0, far_foot = Vector2(10, 0), hand = Vector2(-11, 6), far_hand = Vector2(11, 6), blade = 258.0, sway = -2.0, glow = 1.0}, ready),
		]},
		slash_2_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(5, -17), lean = 24.0, far_foot = Vector2(15, 0), hand = Vector2(12, 6), far_hand = Vector2(-3, 9), blade = 104.0, sway = 5.0, glow = 1.0}, ready),
			pose({hip = Vector2(6, -18), lean = 14.0, far_foot = Vector2(16, 0), hand = Vector2(11, -7), far_hand = Vector2(-6, 7), blade = 38.0, sway = 5.0, glow = 1.0}, ready),
		]},
		slash_2_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(6, -17.5), lean = 16.0, far_foot = Vector2(16, 0), hand = Vector2(5, -10), far_hand = Vector2(-4, 8), blade = -6.0, sway = 2.0}, ready),
			pose({hip = Vector2(5, -16), lean = 30.0, head = 6.0, far_foot = Vector2(15, 0), hand = Vector2(11, 5), far_hand = Vector2(2, 11), blade = 110.0}, ready),
			pose({hip = Vector2(4, -15), lean = 40.0, head = 8.0, far_foot = Vector2(14, 0), hand = Vector2(6, 12), far_hand = Vector2(3, 13), blade = 128.0}, ready),
			pose({hip = Vector2(4, -15), lean = 41.0, head = 12.0, far_foot = Vector2(14, 0), hand = Vector2(6, 12), far_hand = Vector2(3, 13), blade = 128.0, sway = 0.5}, ready),
			pose({hip = Vector2(1, -17), lean = 28.0, far_foot = Vector2(10, 0), hand = Vector2(3, 12), far_hand = Vector2(7, 10), blade = 122.0}, ready),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-3, -18), lean = -16.0, head = -18.0, hand = Vector2(7, 6), far_hand = Vector2(10, 2), blade = 95.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-4, -17), lean = -8.0, head = -8.0, hand = Vector2(5, 9), far_hand = Vector2(9, 6), blade = 112.0, sway = -3.0}),
			pose({hip = Vector2(-3, -17), lean = 18.0, head = 12.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(
				pose({hand = Vector2(10, 6), blade = 176.0, grounded = false}, knees()))},
		Dead = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17.5), lean = -14.0, head = -20.0, hand = Vector2(8, 4), far_hand = Vector2(10, 0), blade = 90.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-3, -14), lean = 8.0, head = 0.0, hand = Vector2(6, 10), blade = 130.0, glow = 1.0}),
		] + crumble(pose({no_blade = true, dropped = Vector2(6, -1)}, knees()))},
	}
