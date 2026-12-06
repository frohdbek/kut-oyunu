extends "res://tools/sprites/golge.gd"
## Abası Okçu: geyik boynuzlu kukuleta altında tek göz, çöp gibi uzuvlar, kompozit yay.
## Yay uzaktaki elde durur; yakındaki el kirişi çeker.

const HOOD := [
	"b....b..b...b",
	"bB...bB.bB.bB",
	".bB..Bb..bBb.",
	"..bBbb....Bb.",
	"...bBb...bB..",
	"....nNNNNb...",
	"...nNNNNMML..",
	"..nNNNNNNMML.",
	".nNNNNddddML.",
	".nNNNddddddM.",
	".nNNNdddaaad.",
	".nNNNddaAWAd.",
	".nNNNNddaaad.",
	"..nNNNNddddd.",
	"..nNNNNNddd..",
	"...nNNNNN....",
]
const HOOD_COLORS := {
	b = Palette.BONE[1], B = Palette.BONE[2],
	n = Palette.MOSS[0], N = Palette.MOSS[1], M = Palette.MOSS[2], L = Palette.MOSS[3],
	d = Palette.OUTLINE, a = Palette.GOLD[1], A = Palette.GOLD[3], W = Palette.BONE[3],
}
const BOW_HALF := 14.0


func _init() -> void:
	super()
	head_rows = HOOD
	head_colors = HOOD_COLORS
	head_anchor = Vector2(5, 14)
	cloak_ramp = Palette.MOSS
	tunic_ramp = Palette.MOSS
	shin_ramp = Palette.ASH
	foot_ramp = Palette.ASH
	sleeve_ramp = Palette.MOSS
	rest.merge({
		hip = Vector2(-1, -19.0), lean = 12.0, head = 4.0, near_foot = Vector2(-5, 0), far_foot = Vector2(5, 0),
		hand = Vector2(2, 12), far_hand = Vector2(7, 9), bow = 20.0, no_blade = true,
	}, true)


func draw_behind(canvas: Canvas, p: Dictionary) -> void:
	# Sırttaki sadak
	var top := shoulder(p) + Vector2(-6, 1)
	var bottom: Vector2 = p.hip + Vector2(-6, -1)
	canvas.capsule(top, bottom, 2.6, 2.2, Palette.LEATHER)
	for i in 3:
		var tip := top + (top - bottom).normalized() * (4.5 + i % 2) + Vector2(i * 1.6 - 2.0, 0)
		canvas.line(top, tip, Palette.LEATHER[3])
		canvas.dot(tip, Palette.CRIMSON[3])
		canvas.dot(tip + Vector2(0, 1), Palette.CRIMSON[2])


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.cloth(PackedVector2Array([
		top - across * 5.2 + down, top - across * 2.0 - down * 1.5, top + across * 3.5 - down,
		top + across * 5.0 + down * 2.5, waist + Vector2(4.0, 0.5), waist + Vector2(-4.2, 0.5),
	]), Palette.MOSS, 2)
	# Çapraz sadak kayışı ve kemik tılsımlar
	canvas.line(top - across * 4.0 + down * 1.0, waist + Vector2(3.5, -1), Palette.LEATHER[2], true)
	canvas.line(waist + Vector2(-4, 0), waist + Vector2(4, 0), Palette.LEATHER[1], true)
	for x: float in [-2.0, 1.0, 3.0]:
		canvas.line(waist + Vector2(x, 1), waist + Vector2(x, 3), Palette.BONE[2], true)


	if not p.has("dropped"):
		_held_bow(canvas, p)


# Baştan önce çizilir ki gerilen kiriş gözü örtmesin.
func _held_bow(canvas: Canvas, p: Dictionary) -> void:
	var grip := arm_points(p, "far_hand", Vector2(3.5, 2.5))[2]
	var pull: Variant = arm_points(p, "hand", Vector2(-3.0, 2.0))[2] if p.get("nocked", false) else null
	_bow(canvas, grip, p.bow, pull)


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		_bow(canvas, p.dropped, 78.0, null)


## Uçları öne kıvrık yay. bow: yayın dikeyden sapması, derece. pull: kirişi çeken el.
func _bow(canvas: Canvas, grip: Vector2, angle: float, pull: Variant) -> void:
	var turn := deg_to_rad(angle)
	var bent := 0.0 if pull == null else clampf((grip.distance_to(pull) - 6.0) / 12.0, 0.0, 1.0)
	var tips: Array[Vector2] = []
	for side: float in [-1.0, 1.0]:
		for i in 33:
			var t := i / 32.0
			var curve := -sin(t * PI * 0.5) * (3.0 + bent * 4.0) + maxf(t - 0.78, 0.0) * 14.0
			var at := grip + Vector2(curve, side * t * (BOW_HALF - bent * 2.0)).rotated(turn)
			canvas.dot(at, Palette.LEATHER[3 if t < 0.75 else 2])
			canvas.dot(at + Vector2(-0.9, 0).rotated(turn), Palette.LEATHER[2 if t < 0.75 else 1])
			if t > 0.86 and tips.size() < (1 if side < 0.0 else 2):
				tips.append(at)
	var nock: Vector2 = (tips[0] + tips[1]) * 0.5 if pull == null else pull
	for tip in tips:
		canvas.line(tip, nock, Palette.BONE[1])
	canvas.line(grip + Vector2(0, -1.5).rotated(turn), grip + Vector2(0, 1.5).rotated(turn), Palette.GOLD[2])
	if pull != null:
		var direction := (grip - nock).normalized()
		canvas.line(nock, nock + direction * 20.0, Palette.BONE[2])
		canvas.line(nock + direction * 20.0, nock + direction * 22.5, Palette.EMBER[3])
		canvas.line(nock + direction * 19.0, nock + direction * 20.0, Palette.EMBER[2])


func animations() -> Dictionary:
	var alert := pose({hip = Vector2(-1, -18.0), lean = 8.0, head = 0.0, near_foot = Vector2(-7, 0), far_foot = Vector2(6, 0),
			hand = Vector2(5, 9), far_hand = Vector2(10, 5), bow = 12.0})
	var aim := pose({hip = Vector2(-2, -18.0), lean = -2.0, near_foot = Vector2(-9, 0), far_foot = Vector2(6, 0),
			far_hand = Vector2(13, 0.5), bow = 0.0, nocked = true})
	var limp := pose({hand = Vector2(3, 12), far_hand = Vector2(5, 12), bow = 40.0}, knees())
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(pose({head = 10.0}), 1.0)},
		Chase = {fps = 5.0, loop = true, frames = breathe(alert, 0.7)},
		Chase_move = {fps = 10.0, loop = true, frames = gait(alert, 8, 9.5, 4.5, 0.54, 0.8, 1.5)},
		shot_windup = {fps = 8.0, loop = false, frames = [
			pose({hand = Vector2(-5, -1), far_hand = Vector2(10, 4), bow = 10.0}, alert),
			pose({hand = Vector2(10, 2), far_hand = Vector2(13, 2)}, aim),
			pose({hand = Vector2(6, 1.5)}, aim),
			pose({hand = Vector2(2, 1), lean = -4.0}, aim),
			pose({hand = Vector2(-1, 0.5), lean = -6.0}, aim),
			pose({hand = Vector2(-2, 0.5), lean = -6.0, sway = -1.0}, aim),
		]},
		shot_active = {fps = 8.0, loop = false, frames = [
			pose({hand = Vector2(-7, 0), lean = -4.0, nocked = false, bow = 6.0, sway = 2.0}, aim),
		]},
		shot_recovery = {fps = 8.0, loop = false, frames = [
			pose({hand = Vector2(-8, 3), lean = 0.0, nocked = false, bow = 14.0, sway = 1.0}, aim),
			pose({hand = Vector2(-3, 8), far_hand = Vector2(12, 4), lean = 4.0, nocked = false, bow = 16.0}, aim),
			alert,
		]},
		Retreat = {fps = 15.0, loop = true, frames = gait(
				pose({hip = Vector2(-1, -18.0), lean = 24.0, head = -8.0, hand = Vector2(3, 8), far_hand = Vector2(6, 8), bow = 60.0, sway = 4.0}),
				8, 9.5, 7.0, 0.42, 1.0, 5.0)},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-3, -18), lean = -18.0, head = -18.0, hand = Vector2(8, 4), far_hand = Vector2(10, -1), bow = 30.0, sway = -4.0}),
			pose({hip = Vector2(-4, -17.5), lean = -8.0, head = -8.0, hand = Vector2(6, 8), far_hand = Vector2(9, 4), bow = 26.0, sway = -3.0}),
			pose({hip = Vector2(-3, -17.5), lean = 14.0, head = 10.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(pose({grounded = false}, limp))},
		Dead = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17.5), lean = -18.0, head = -22.0, hand = Vector2(8, 2), far_hand = Vector2(10, -3), bow = 40.0, sway = -4.0}),
			pose({hip = Vector2(-3, -14), lean = 8.0, hand = Vector2(6, 9), far_hand = Vector2(8, 8), bow = 60.0}),
		] + crumble(pose({dropped = Vector2(14, -3)}, limp))},
	}
