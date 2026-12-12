extends "res://tools/sprites/kara_golge.gd"
## Kalkanlı Gölge: yüz maskeli miğfer, at kılı sorguç, boyunca kalkan ve mızrak.
## Kalkan yalnızca savunması açıkken (sersemleme, yaralanma) iner.

const MASK := [
	"...rR.........",
	"..rRRp........",
	".rRRpgG.......",
	".rRp.iIJ......",
	"rRp..iIJ......",
	"rR..iIIJJ.....",
	"rp.iIIIJJK....",
	"r..iIIIIJJK...",
	"..gGGGGGGGGH..",
	"..mMIJJJJJJK..",
	"..mMMdEdJdEK..",
	"..mMmIJJJKJJ..",
	"..mMMIJgGgJ...",
	"..mMmMIJJJJ...",
	"...mMMmIJJ....",
	"...mMmMmM.....",
	"....mMmM......",
]
const MASK_COLORS := {
	i = Palette.IRON[0], I = Palette.IRON[1], J = Palette.IRON[2], K = Palette.IRON[3],
	g = Palette.GOLD[1], G = Palette.GOLD[2], H = Palette.GOLD[3],
	m = Palette.IRON[0], M = Palette.IRON[1], d = Palette.OUTLINE, E = Palette.EMBER[2],
	r = Palette.CRIMSON[1], R = Palette.CRIMSON[2], p = Palette.CRIMSON[0],
}
const SHIELD_RADIUS := Vector2(5.2, 15.0)


func _init() -> void:
	super()
	head_rows = MASK
	head_colors = MASK_COLORS
	head_anchor = Vector2(6, 14)
	tunic_ramp = Palette.IRON
	foot_ramp = Palette.IRON
	rest.merge({
		hip = Vector2(-2, -18.5), lean = 12.0, head = 2.0, near_foot = Vector2(-8, 0), far_foot = Vector2(5, 0),
		hand = Vector2(-7, 8), far_hand = Vector2(10, 7), blade = -6.0, guard = true,
	}, true)


func draw_behind(canvas: Canvas, p: Dictionary) -> void:
	if not p.guard and not p.has("fallen_shield"):
		_shield(canvas, arm_points(p, "far_hand", Vector2(3.5, 2.5))[2] + Vector2(2, 2))


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	super(canvas, p)
	var top := shoulder(p)
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	canvas.capsule(top - across * 6.0 + Vector2(0, 1.5), top - across * 2.0, 4.2, 3.4, Palette.IRON)
	canvas.line(top - across * 9.5 + Vector2(0, 4), top - across * 2.5 + Vector2(0, 3.4), Palette.GOLD[1], true)


func draw_front(canvas: Canvas, p: Dictionary) -> void:
	if p.guard:
		_shield(canvas, arm_points(p, "far_hand", Vector2(3.5, 2.5))[2] + Vector2(2, 1))


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("fallen_shield"):
		canvas.ellipse(p.fallen_shield, Vector2(13, 2.4), Palette.LEATHER)
		canvas.ellipse(p.fallen_shield + Vector2(0, -0.4), Vector2(4, 1.4), Palette.GOLD)
	super(canvas, p)


## Hasır örgü halkalı kalkan; ortasında koçboynuzu.
func _shield(canvas: Canvas, at: Vector2) -> void:
	canvas.ellipse(at, SHIELD_RADIUS, Palette.IRON)
	canvas.ellipse(at + Vector2(0.4, 0), SHIELD_RADIUS - Vector2(1.3, 1.6), Palette.LEATHER)
	for ring: float in [0.45, 0.72]:
		for i in 40:
			var angle := TAU * i / 40.0
			canvas.dot(at + Vector2(0.4, 0) + Vector2.from_angle(angle) * (SHIELD_RADIUS - Vector2(1.3, 1.6)) * ring,
					Palette.LEATHER[1 if i % 2 == 0 else 2], true)
	for side: float in [-1.0, 1.0]:
		canvas.line(at + Vector2(0.4, side * 1.0), at + Vector2(0.4, side * 5.5), Palette.GOLD[2], true)
		canvas.line(at + Vector2(1.4, side * 6.0), at + Vector2(3.0, side * 5.0), Palette.GOLD[2], true)
		canvas.line(at + Vector2(-0.6, side * 6.0), at + Vector2(-2.2, side * 5.0), Palette.GOLD[1], true)
	canvas.ellipse(at + Vector2(0.6, 0), Vector2(2.0, 2.2), Palette.GOLD)


func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.line(hand - direction * 15.0, hand + direction * 23.0, Palette.LEATHER[2])
	canvas.line(hand - direction * 15.0 - side * 0.9, hand + direction * 23.0 - side * 0.9, Palette.LEATHER[1])
	# Uç altındaki at kılı püskül
	for i in 5:
		canvas.line(hand + direction * (20.5 + i * 0.4), hand + direction * (18.0 + i * 0.5) + Vector2(0, 2.0 + i % 3), Palette.CRIMSON[2])
	for i in 33:
		var t := i / 32.0
		var at := hand + direction * lerpf(22.5, 30.0, t)
		var width := 2.0 * sin(clampf(t * 1.25 + 0.2, 0.0, 1.0) * PI)
		for step: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			canvas.dot(at + side * width * step, Palette.STEEL[2 if step > 0.0 else 1])
	canvas.line(hand + direction * 24.0, hand + direction * 29.0, Palette.STEEL[3])


func animations() -> Dictionary:
	var ready := pose({hip = Vector2(-2, -17.5), lean = 14.0, near_foot = Vector2(-10, 0), far_foot = Vector2(6, 0),
			hand = Vector2(-3, 5), blade = 80.0})
	var open := pose({guard = false, far_hand = Vector2(-2, 11)}, ready)
	var kneel := pose({guard = false, fallen_shield = Vector2(14, -2.0), hand = Vector2(8, 6), blade = 174.0,
			grounded = false}, knees())
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(rest, 0.7)},
		Chase = {fps = 4.0, loop = true, frames = breathe(ready, 0.6)},
		Chase_move = {fps = 8.0, loop = true, frames = gait(ready, 8, 8.5, 3.0, 0.6, 0.7, 0.0)},
		thrust_windup = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(-3, -17), lean = 10.0, hand = Vector2(-7, 4), blade = 84.0}, ready),
			pose({hip = Vector2(-4, -16.5), lean = 6.0, hand = Vector2(-10, 3), blade = 88.0, sway = -1.0}, ready),
			pose({hip = Vector2(-5, -16), lean = 4.0, hand = Vector2(-12, 2), blade = 90.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-6, -15.5), lean = 4.0, hand = Vector2(-12.5, 2), blade = 90.0, sway = -2.0, glow = 1.0}, ready),
		]},
		thrust_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(-1, -16.5), lean = 18.0, far_foot = Vector2(10, 0), hand = Vector2(8, 3), far_hand = Vector2(5, 8), blade = 90.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -15.5), lean = 24.0, head = -6.0, far_foot = Vector2(11, 0), hand = Vector2(13, 3), far_hand = Vector2(2, 9), blade = 91.0, sway = 5.0, glow = 1.0}, ready),
		]},
		thrust_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(-1, -15), lean = 26.0, head = -4.0, far_foot = Vector2(11, 0), hand = Vector2(12, 5), far_hand = Vector2(3, 9), blade = 96.0, sway = 2.0}, ready),
			pose({hip = Vector2(-1, -15), lean = 28.0, head = 4.0, far_foot = Vector2(11, 0), hand = Vector2(10, 8), far_hand = Vector2(4, 9), blade = 102.0}, ready),
			pose({hip = Vector2(-1, -15), lean = 28.0, head = 6.0, far_foot = Vector2(11, 0), hand = Vector2(9, 8), far_hand = Vector2(4, 9), blade = 102.0}, ready),
			pose({hip = Vector2(-1, -16.5), lean = 20.0, far_foot = Vector2(10, 0), hand = Vector2(3, 7), far_hand = Vector2(7, 8), blade = 90.0}, ready),
			pose({hip = Vector2(-1, -17.5), lean = 15.0, hand = Vector2(-2, 5), blade = 82.0}, ready),
		]},
		# Kalkanla savurma: takla atıp geçmeye çalışana
		Shove = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(2, -16.0), lean = 24.0, far_foot = Vector2(12, 0), hand = Vector2(-8, 4), far_hand = Vector2(15, 4), blade = 84.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(3, -15.5), lean = 28.0, far_foot = Vector2(13, 0), hand = Vector2(-9, 4), far_hand = Vector2(16, 3), blade = 86.0, sway = 5.0, glow = 1.0}, ready),
			pose({hip = Vector2(2, -16.0), lean = 22.0, far_foot = Vector2(12, 0), hand = Vector2(-7, 5), far_hand = Vector2(13, 5), blade = 82.0, sway = 2.0}, ready),
			pose({hip = Vector2(0, -17.0), lean = 17.0, far_foot = Vector2(9, 0), hand = Vector2(-4, 5)}, ready),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-3, -18), lean = -14.0, head = -16.0, hand = Vector2(4, 8), far_hand = Vector2(-6, 9), blade = 60.0, sway = -4.0, glow = 1.0}, open),
			pose({hip = Vector2(-4, -17), lean = -6.0, head = -6.0, hand = Vector2(2, 9), far_hand = Vector2(-5, 10), blade = 70.0, sway = -3.0}, open),
			pose({lean = 18.0, head = 10.0}, open),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(kneel)},
		Dead = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17.5), lean = -14.0, head = -20.0, hand = Vector2(6, 5), blade = 60.0, sway = -4.0, glow = 1.0}, open),
			pose({hip = Vector2(-3, -14), lean = 8.0, hand = Vector2(6, 9), blade = 110.0, glow = 1.0}, open),
		] + crumble(pose({no_blade = true, dropped = Vector2(4, -1), grounded = true}, kneel))},
	}
