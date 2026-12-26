extends "res://tools/sprites/golge.gd"
## Sapancı: Tepegöz'ün sürüsünü güden çoban (OT-141). Yıllarca devin mağarasında kalmış, ona benzemiş: koyun postundan
## kukuletasının altında tek sarı göz, kül teni, çıplak uzun bacaklar. Omzunda taş torbası, elinde sapan. [YORUM]
## sling: sapanın eldeki açısı (0 yukarı, 90 ileri). loaded: gözünde taş var.

const HOOD := [
	"...fFfF......",
	"..fFFGFFf....",
	".fFGFFGFFf...",
	"fFFFGFFGFFf..",
	"fGFFFFFFGFFf.",
	"fFFGFdddddFF.",
	"fFFFddssssdF.",
	"fFGFdsaaasSd.",
	"fFFFdsaAWsSd.",
	".fFGdssaasSd.",
	".fFFFdsssSd..",
	"..fFFdtdtd...",
	"..fFGFdsd....",
	"...fFFf......",
]
const HOOD_COLORS := {
	f = Palette.WRAP[0], F = Palette.WRAP[2], G = Palette.WRAP[3], d = Palette.OUTLINE,
	s = Palette.BLIND[1], S = Palette.BLIND[2], a = Palette.AMBER[0], A = Palette.AMBER[1], W = Palette.AMBER[2],
	t = Palette.BONE[2],
}
const CORD := 12.0
const STONE: Array[Color] = [Palette.DUST[0], Palette.DUST[2], Palette.DUST[3], Palette.SALLOW[2]]


func _init() -> void:
	super()
	glow_colors = [Palette.AMBER[1], Palette.AMBER[2]]
	head_rows = HOOD
	head_colors = HOOD_COLORS
	head_anchor = Vector2(5, 12)
	cloak_ramp = Palette.WRAP
	tunic_ramp = Palette.DUST
	shin_ramp = Palette.BLIND
	foot_ramp = Palette.BLIND
	sleeve_ramp = Palette.BLIND
	rest.merge({
		hip = Vector2(-1, -17.5), lean = 28.0, head = -4.0, near_foot = Vector2(-6, 0), far_foot = Vector2(6, 0),
		hand = Vector2(4, 13), far_hand = Vector2(8, 11), sling = 180.0, loaded = true, no_blade = true,
	}, true)


## Kuru, uzun bacak; dizi iri, bileğinde keçe sargı.
func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var bend := knee(p, side)
	var ground := ankle(p, side)
	canvas.capsule(hip_joint(p, side), bend, 2.4, 1.7, Palette.BLIND)
	canvas.capsule(bend, ground, 1.8, 1.3, Palette.BLIND)
	canvas.capsule(bend, bend, 2.3, 2.3, Palette.BLIND)
	canvas.line(ground + Vector2(-1.6, -3.0), ground + Vector2(1.6, -3.4), Palette.WRAP[2], true)
	canvas.line(ground + Vector2(-1.6, -1.6), ground + Vector2(1.6, -2.0), Palette.WRAP[1], true)
	canvas.capsule(ground + Vector2(0, 0.6), toe(p, side, 5.0), 1.7, 0.9, Palette.BLIND)


## Sırtı boydan boya postla kaplı: tutam tutam, kirli yün; omzundan taş torbası sarkar.
func _cloak(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var parts := []
	for i in 7:
		var t := i / 6.0
		var root: Vector2 = (top + Vector2(-3, -1)).lerp(p.hip + Vector2(-5, 1), t)
		parts.append([root, root + Vector2(-4.0 - p.sway * 0.4, 4.0 + (i % 2) * 2.0), 4.2, 1.6])
	canvas.merged(parts, Palette.WRAP, Palette.WRAP[0])
	for i in 9:
		var t := i / 8.0
		var curl: Vector2 = (top + Vector2(-5, 0)).lerp(p.hip + Vector2(-7, 2), t) + Vector2(sin(i * 2.4) * 2.0, 0)
		canvas.line(curl, curl + Vector2(-1.5, 1.5), Palette.WRAP[3 if i % 2 else 1], true)


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.capsule(top + down * 2.0, waist, 4.6, 3.4, Palette.BLIND)
	for i in 4: # Sayılan kaburgalar
		canvas.line(top + down * (4.0 + i * 2.0) + across * 0.5, top + down * (4.8 + i * 2.0) + across * 4.0, Palette.BLIND[1], true)
	canvas.line(top - across * 4.0, waist + Vector2(4, 0), Palette.LEATHER[2], true)
	canvas.line(waist + Vector2(-4, 0.5), waist + Vector2(4, 0.5), Palette.LEATHER[1], true)


func draw_front(canvas: Canvas, p: Dictionary) -> void:
	var bag: Vector2 = p.hip + Vector2(4.5 + p.sway * 0.3, 2.5)
	canvas.ellipse(bag, Vector2(4.0, 3.6), Palette.LEATHER)
	for spot: Vector2 in [Vector2(-1.8, -2.8), Vector2(1.0, -3.2)]:
		canvas.ellipse(bag + spot, Vector2(1.7, 1.5), STONE)


func _arm(canvas: Canvas, p: Dictionary, key: String, offset: Vector2) -> void:
	var points := arm_points(p, key, offset)
	if key == "hand" and not p.has("dropped"):
		_sling(canvas, points[2], p.sling, p.loaded)
	canvas.capsule(points[0], points[1], 2.2, 1.7, Palette.BLIND)
	canvas.capsule(points[1], points[2], 1.7, 1.4, Palette.BLIND)
	canvas.capsule(points[2], points[2], 1.9, 1.9, Palette.BLIND)
	if key == "hand":
		canvas.capsule(points[0] + Vector2(-1, -1), points[0].lerp(points[1], 0.3), 3.2, 2.2, Palette.WRAP) # Omuzda post


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		_sling(canvas, p.dropped, 88.0, false)


## Çift kayış ve ucundaki deri göz.
func _sling(canvas: Canvas, hand: Vector2, angle: float, loaded: bool) -> void:
	var way := Vector2.UP.rotated(deg_to_rad(angle))
	var side := way.orthogonal()
	var pouch := hand + way * CORD
	canvas.line(hand, pouch + side * 1.6, Palette.LEATHER[3])
	canvas.line(hand, pouch - side * 1.6, Palette.LEATHER[2])
	canvas.line(pouch - side * 2.4, pouch + side * 2.4, Palette.LEATHER[2])
	if loaded:
		canvas.ellipse(pouch + way * 1.2, Vector2(2.6, 2.6), STONE)


func animations() -> Dictionary:
	var alert := pose({hip = Vector2(-1, -17.0), lean = 22.0, head = -10.0, near_foot = Vector2(-8, 0), far_foot = Vector2(7, 0),
			hand = Vector2(3, 11), far_hand = Vector2(11, 5), sling = 200.0})
	# Kol tepede: sapan başının üstünde üç tur atar, her tur hızlanır.
	var whirl := pose({hip = Vector2(-3, -17.5), lean = 4.0, head = -4.0, near_foot = Vector2(-10, 0), far_foot = Vector2(7, 0),
			hand = Vector2(-3, -11), far_hand = Vector2(12, 0)}, alert)
	var thrown := pose({hip = Vector2(4, -16.5), lean = 34.0, head = -14.0, near_foot = Vector2(-11, 0), near_toe = 35.0, far_foot = Vector2(12, 0),
			hand = Vector2(12, 1), far_hand = Vector2(-5, 8), sling = 78.0, loaded = false, sway = 4.0}, alert)
	var limp := pose({hand = Vector2(4, 12), far_hand = Vector2(5, 12), sling = 150.0}, knees())
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(pose({head = 12.0, lean = 34.0}), 1.0)},
		Chase = {fps = 5.0, loop = true, frames = breathe(alert, 0.8)},
		Chase_move = {fps = 10.0, loop = true, frames = gait(alert, 8, 9.5, 5.0, 0.54, 0.8, 1.5)},
		shot_windup = {fps = 8.0, loop = false, frames = [
			pose({hand = Vector2(0, 4), sling = 215.0, lean = 14.0}, alert),
			pose({sling = 300.0}, whirl),
			pose({sling = 430.0, hand = Vector2(-1, -12), lean = 2.0}, whirl),
			pose({sling = 575.0, hand = Vector2(-4, -11), lean = 0.0}, whirl),
			pose({sling = 735.0, hand = Vector2(-1, -12), lean = -3.0}, whirl),
			pose({sling = 905.0, hand = Vector2(-5, -10), lean = -8.0, sway = -2.0}, whirl),
			pose({sling = 990.0, hand = Vector2(-7, -9), lean = -10.0, sway = -2.0}, whirl),
		]},
		shot_active = {fps = 8.0, loop = false, frames = [thrown]},
		shot_recovery = {fps = 8.0, loop = false, frames = [
			pose({hand = Vector2(8, 9), sling = 130.0, sway = 2.0}, thrown),
			pose({hip = Vector2(2, -16.0), hand = Vector2(3, 12), sling = 185.0, lean = 38.0, sway = 0.0}, thrown),
			pose({hand = Vector2(7, 11), lean = 34.0, sling = 175.0}, alert), # Torbadan yeni taş alır
			alert,
		]},
		Retreat = {fps = 15.0, loop = true, frames = gait(
				pose({hip = Vector2(-1, -16.5), lean = 40.0, head = -20.0, hand = Vector2(3, 9), far_hand = Vector2(9, 8), sling = 235.0, sway = 4.0}, alert),
				8, 9.5, 7.0, 0.42, 1.0, 5.0)},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-3, -17.5), lean = -14.0, head = -18.0, hand = Vector2(8, 3), far_hand = Vector2(10, -2), sling = 140.0, sway = -4.0}),
			pose({hip = Vector2(-4, -17), lean = -4.0, head = -8.0, hand = Vector2(6, 8), far_hand = Vector2(9, 4), sling = 160.0, sway = -3.0}),
			pose({hip = Vector2(-3, -17), lean = 22.0, head = 10.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(pose({grounded = false, loaded = false}, limp))},
		Dead = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17), lean = -16.0, head = -22.0, hand = Vector2(8, 2), far_hand = Vector2(10, -3), sling = 130.0, loaded = false, sway = -4.0}),
			pose({hip = Vector2(-3, -14), lean = 8.0, hand = Vector2(6, 9), far_hand = Vector2(8, 8), sling = 160.0, loaded = false}),
		] + crumble(pose({dropped = Vector2(8, -2)}, limp))},
	}
