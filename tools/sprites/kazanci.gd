extends "res://tools/sprites/golge.gd"
## Kazancı: Tepegöz'ün aşçısı. Dede Korkut'ta Oğuz, deve "Yünlü Koca ile Yapağılı Koca"yı
## aşçı olarak verir [YORUM]. Kambur, yapağı kürklü bir ihtiyar; sırtında kaynar kazan, elinde kepçe.

const HEAD := [
	"....kkkk.....",
	"...kSSSSk....",
	"..kSSSSSSk...",
	"..kSSSSSSSk..",
	"..ksSSSSSSk..",
	"..ksSkkSdSk..",
	"..ksSSSEdSSk.",
	"..ksSSSSSSSk.",
	"..kssSSSkSSk.",
	"..nbbbbbbbbn.",
	"..nbBBbBbbn..",
	"..nbbBbbBbn..",
	"...nbbBbbn...",
	"....nbbbn....",
	".....nbn.....",
]

const HEAD_COLORS := {
	k = Palette.SKIN[0], s = Palette.SKIN[1], S = Palette.SKIN[2],
	b = Palette.BONE[2], B = Palette.BONE[3], n = Palette.BONE[1],
	d = Palette.OUTLINE, E = Palette.EMBER[2],
}

## Kazandaki kaynar çorba.
const BROTH: Array[Color] = [Color("2a160f"), Color("5a3418"), Color("8f5a24"), Color("c99447")]


func _init() -> void:
	super()
	head_rows = HEAD
	head_colors = HEAD_COLORS
	cloak_ramp = Palette.FUR
	tunic_ramp = Palette.LEATHER
	shin_ramp = Palette.LEATHER
	foot_ramp = Palette.LEATHER
	sleeve_ramp = Palette.FUR
	rest.merge({hip = Vector2(-2, -17.0), lean = 34.0, head = -6.0}, true)


## Sırtındaki kazan; gövdeyle birlikte eğilir, "spill" verilirse ağzından çorba akar.
func draw_behind(canvas: Canvas, p: Dictionary) -> void:
	var tilt: float = p.get("tilt", 0.0)
	if tilt <= 0.5:
		_pot(canvas, p)


## Devrilen kazan gövdenin önüne, omzun üstüne gelir; çorba ağzından yere akar.
func finish(canvas: Canvas, p: Dictionary) -> void:
	super(canvas, p)
	var tilt: float = p.get("tilt", 0.0)
	if tilt > 0.5:
		_pot(canvas, p)
	var spill: float = p.get("spill", 0.0)
	if spill <= 0.0:
		return
	var frame := _pot_frame(p)
	var lip: Vector2 = frame.mouth + frame.side * 6.0
	var count := int(8 + spill * 12.0)
	for i in count:
		var t := i / float(count)
		var at := lip + Vector2(4.0 + t * 14.0, t * t * 34.0 * spill)
		at.y = minf(at.y, -1.0)
		canvas.capsule(at, at, 1.8 - t * 0.4, 1.8 - t * 0.4, BROTH)
	if spill >= 1.0:
		for i in 5:
			canvas.dot(lip + Vector2(10.0 + i * 3.0, -2.0 - (i % 2) * 3.0), BROTH[3])


## Kazanın merkezi, ağzı ve ağzının yanı. "tilt" 0'da sırtta, 1'de omzun üstünden öne dönük.
func _pot_frame(p: Dictionary) -> Dictionary:
	var tilt: float = p.get("tilt", 0.0)
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var on_back := top - across * 7.5 + down * 3.0
	var over_head := top + Vector2(4, -9)
	var center := on_back.lerp(over_head, tilt)
	var up := (-down).rotated(deg_to_rad(110.0 * tilt))
	return {center = center, mouth = center + up * 6.0, side = up.rotated(PI * 0.5), up = up}


func _pot(canvas: Canvas, p: Dictionary) -> void:
	var frame := _pot_frame(p)
	var center: Vector2 = frame.center
	var side: Vector2 = frame.side
	var up: Vector2 = frame.up
	canvas.capsule(center - side * 1.5, center + side * 1.5, 7.0, 7.0, Palette.IRON)
	var mouth: Vector2 = frame.mouth
	canvas.line(mouth - side * 6.5, mouth + side * 6.5, Palette.IRON[3])
	canvas.line(mouth - side * 5.5 - up, mouth + side * 5.5 - up, BROTH[2])
	for i in 3:
		canvas.dot(mouth - side * (4.0 - i * 4.0) + up * (1.0 + (i % 2)), BROTH[3], true)
	canvas.dot(center - side * 9.0, Palette.IRON[2])
	canvas.dot(center + side * 9.0 + up, Palette.IRON[2])
	canvas.line(center - up * 4.0 - side * 4.0, center - up * 4.0 + side * 4.0, Palette.IRON[0], true)


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	# Yapağı kürk: kabarık, kenarı püsküllü
	canvas.cloth(PackedVector2Array([
		top - across * 6.5 + down, top - across * 3.0 - down * 1.5, top + across * 4.5 - down,
		top + across * 7.0 + down * 3.5, waist + Vector2(6.0, 1.0), waist + Vector2(-6.0, 1.0),
	]), Palette.FUR, 2)
	for i in 6:
		var tuft := top - across * 5.0 + across * i * 2.2 + down * (1.0 + (i % 2))
		canvas.dot(tuft, Palette.FUR[3], true)
	# Önlük ve kuşak
	canvas.cloth(PackedVector2Array([
		top + across * 3.0 + down * 3.0, top + across * 6.5 + down * 5.0,
		waist + Vector2(6.0, 3.0), waist + Vector2(1.0, 3.0),
	]), Palette.LEATHER)
	canvas.line(waist + Vector2(-5.5, 0), waist + Vector2(5.5, 0), Palette.LEATHER[1], true)
	canvas.line(waist + Vector2(-5.5, 1), waist + Vector2(5.5, 1), Palette.BONE[1], true)


## Uzun saplı demir kepçe.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.line(hand - direction * 3.0, hand + direction * 20.0, Palette.LEATHER[3])
	canvas.line(hand - direction * 3.0 + side * 0.7, hand + direction * 20.0 + side * 0.7, Palette.LEATHER[2])
	var cup := hand + direction * 23.0 - side * 1.5
	canvas.capsule(cup - side * 1.5, cup + side * 2.0, 3.4, 3.0, Palette.IRON)
	canvas.dot(cup - side * 2.0 - direction, BROTH[2], true)


func animations() -> Dictionary:
	var ready := pose({hip = Vector2(-1, -16.5), lean = 32.0, head = -10.0, near_foot = Vector2(-9, 0), far_foot = Vector2(7, 0),
			hand = Vector2(4, 10), far_hand = Vector2(8, 9), blade = 112.0})
	var reach_back := Vector2(-5, -6) # Kazanın kulpuna uzanan el
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(pose({head = 4.0, lean = 38.0}), 1.0)},
		Chase = {fps = 5.0, loop = true, frames = breathe(ready, 0.8)},
		Chase_move = {fps = 7.0, loop = true, frames = gait(
				pose({hip = Vector2(-1, -17.0), hand = Vector2(4, 11), far_hand = Vector2(6, 10), sway = 2.0}, ready),
				8, 8.0, 3.0, 0.6, 1.0, 2.0)},
		# Kepçeyi tepeden indirir
		ladle_1_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 24.0, hand = Vector2(2, 2), blade = 40.0}, ready),
			pose({hip = Vector2(-3, -17), lean = 12.0, hand = Vector2(-3, -9), blade = -20.0, sway = -1.0}, ready),
			pose({hip = Vector2(-4, -17), lean = 6.0, hand = Vector2(-6, -11), blade = -60.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-4, -16.5), lean = 4.0, hand = Vector2(-7, -10), blade = -72.0, sway = -2.0, glow = 1.0}, ready),
		]},
		ladle_1_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(3, -16), lean = 34.0, far_foot = Vector2(12, 0), hand = Vector2(11, -2), blade = 70.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -15), lean = 44.0, head = -14.0, far_foot = Vector2(13, 0), hand = Vector2(11, 8), blade = 140.0, sway = 5.0, glow = 1.0}, ready),
		]},
		ladle_1_recovery = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(4, -15), lean = 46.0, head = -14.0, far_foot = Vector2(13, 0), hand = Vector2(8, 12), blade = 170.0, sway = 2.0}, ready),
			pose({hip = Vector2(3, -15), lean = 42.0, head = -12.0, far_foot = Vector2(12, 0), hand = Vector2(4, 12), blade = 180.0}, ready),
		]},
		# Yerden yukarı savurur
		ladle_2_windup = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -15), lean = 40.0, head = -12.0, far_foot = Vector2(11, 0), hand = Vector2(-5, 11), blade = 215.0}, ready),
			pose({hip = Vector2(0, -15), lean = 38.0, head = -10.0, far_foot = Vector2(10, 0), hand = Vector2(-10, 8), blade = 240.0, sway = -1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -14.5), lean = 36.0, head = -10.0, far_foot = Vector2(10, 0), hand = Vector2(-11, 6), blade = 252.0, sway = -2.0, glow = 1.0}, ready),
		]},
		ladle_2_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(5, -16), lean = 30.0, far_foot = Vector2(14, 0), hand = Vector2(12, 5), blade = 100.0, sway = 5.0, glow = 1.0}, ready),
			pose({hip = Vector2(6, -17), lean = 22.0, far_foot = Vector2(15, 0), hand = Vector2(10, -7), blade = 34.0, sway = 5.0, glow = 1.0}, ready),
		]},
		ladle_2_recovery = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(5, -16.5), lean = 26.0, far_foot = Vector2(14, 0), hand = Vector2(5, -8), blade = 0.0, sway = 2.0}, ready),
			pose({hip = Vector2(3, -16), lean = 34.0, far_foot = Vector2(11, 0), hand = Vector2(8, 6), blade = 100.0}, ready),
			pose({hip = Vector2(1, -16.5), lean = 32.0, far_foot = Vector2(8, 0), hand = Vector2(4, 10), blade = 112.0}, ready),
		]},
		# Kazanı omzunun üstünden öne devirir
		pour_windup = {fps = 6.0, loop = false, frames = [
			pose({lean = 26.0, head = -4.0, far_hand = reach_back + Vector2(3, 4), hand = Vector2(2, 12), blade = 150.0}, ready),
			pose({hip = Vector2(-3, -17.5), lean = 16.0, head = 4.0, far_hand = reach_back, hand = Vector2(0, 12), blade = 160.0, sway = -1.0, tilt = 0.25, glow = 1.0}, ready),
			pose({hip = Vector2(-4, -18), lean = 10.0, head = 8.0, far_hand = reach_back + Vector2(-1, -2), hand = Vector2(-1, 12), blade = 165.0, sway = -2.0, tilt = 0.45, glow = 1.0}, ready),
		]},
		pour_active = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(2, -16), lean = 36.0, head = -14.0, far_foot = Vector2(12, 0), far_hand = Vector2(3, -11), hand = Vector2(6, 12), blade = 150.0, tilt = 0.85, spill = 0.5, glow = 1.0}, ready),
			pose({hip = Vector2(3, -15), lean = 42.0, head = -16.0, far_foot = Vector2(13, 0), far_hand = Vector2(4, -11), hand = Vector2(7, 12), blade = 150.0, tilt = 1.0, spill = 1.0, glow = 1.0}, ready),
		]},
		pour_recovery = {fps = 6.0, loop = false, frames = [
			pose({hip = Vector2(3, -15), lean = 42.0, head = -16.0, far_foot = Vector2(13, 0), far_hand = Vector2(4, -11), hand = Vector2(7, 12), blade = 150.0, tilt = 0.95, spill = 0.4}, ready),
			pose({hip = Vector2(2, -15.5), lean = 36.0, head = -12.0, far_foot = Vector2(11, 0), far_hand = reach_back, hand = Vector2(5, 11), blade = 130.0, tilt = 0.4}, ready),
			pose({hip = Vector2(0, -16), lean = 34.0, head = -10.0, far_foot = Vector2(8, 0), hand = Vector2(4, 10), blade = 115.0}, ready),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-3, -17), lean = -6.0, head = -16.0, hand = Vector2(7, 6), far_hand = Vector2(10, 2), blade = 95.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-4, -16), lean = 6.0, head = -8.0, hand = Vector2(5, 9), far_hand = Vector2(9, 6), blade = 112.0, sway = -3.0}),
			pose({hip = Vector2(-3, -16.5), lean = 28.0, head = 4.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(
				pose({hand = Vector2(10, 6), blade = 176.0, grounded = false}, knees()))},
		Dead = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17), lean = -4.0, head = -20.0, hand = Vector2(8, 4), far_hand = Vector2(10, 0), blade = 90.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-3, -14), lean = 14.0, head = 0.0, hand = Vector2(6, 10), blade = 130.0, glow = 1.0}),
		] + crumble(pose({no_blade = true, dropped = Vector2(6, -1)}, knees()))},
	}
