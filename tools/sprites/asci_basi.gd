extends "res://tools/sprites/kazanci.gd"
## Aşçıbaşı: kazancıların ulusu [UYDURMA]. Dağ gibi göbekli; omzundaki kemik boyunduruğun iki ucunda iki kazan asılı.
## Ağzı dikişli, tek gözü efendisininki gibi oyuk; belinde kurbanlarının kafatasları, elinde satır ağızlı kepçe.

const BIG_HEAD := [
	"......kkkkkk....",
	"....kkSSSSSSk...",
	"...ksSSSSSSSSk..",
	"..ksSSSSSSSSSSk.",
	"..ksSSkkkSSkkkk.",
	".kksSSSSkkSkEekk",
	"kSksSSSSSSSkEESk",
	"kskssSSSSSSSkkSk",
	".kkssSSSSSSSSSSk",
	"..kssscccccccck.",
	"..ksssktktktktk.",
	"..kssscccccccck.",
	"...ksssSSSSSSk..",
	"....kkkssSSkk...",
	".......kkkk.....",
]
const BIG_COLORS := {
	k = Palette.OUTLINE, s = Palette.SALLOW[1], S = Palette.SALLOW[2], t = Palette.BONE[3], c = Palette.CRIMSON[1],
	e = Palette.EMBER[3], E = Palette.EMBER[2],
}


func _init() -> void:
	super()
	zoom = 1.6
	frame_size = Vector2i(200, 160)
	foot = Vector2(100, 152)
	head_rows = BIG_HEAD
	head_colors = BIG_COLORS
	head_anchor = Vector2(6, 11)
	pots = 2
	belly = 7.0
	limb = 1.35


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.capsule(top + down * 2.0, waist, 7.0, 6.5, Palette.SALLOW)
	# Göbek: önlüğün üstünden taşar, dikiş izli
	var gut := waist + Vector2(4.0, -2.5)
	canvas.ellipse(gut, Vector2(9.0, 8.0), Palette.SALLOW)
	canvas.line(gut + Vector2(0, -6), gut + Vector2(5, 4), Palette.CRIMSON[1], true)
	for i in 4:
		var stitch := gut + Vector2(1.0 + i * 1.3, -4.0 + i * 2.4)
		canvas.line(stitch - Vector2(1.6, -0.8), stitch + Vector2(1.6, -0.8), Palette.CRIMSON[0], true)
	# Bel kuşağında kafatasları
	canvas.line(waist + Vector2(-6.0, 3.5), waist + Vector2(12.0, 4.5), Palette.LEATHER[0], true)
	for i in 3:
		var skull := waist + Vector2(-2.0 + i * 5.0, 5.5)
		canvas.capsule(skull, skull + Vector2(0, 1.0), 1.9, 1.4, Palette.BONE)
		canvas.dot(skull + Vector2(0.7, 0), Palette.OUTLINE)
	# Omuz postu
	canvas.capsule(top - across * 5.0 + down * 1.5, top + across * 2.0 + down * 0.5, 4.2, 3.4, Palette.FUR)
	for i in 6:
		canvas.line(top - across * (6.0 - i * 1.7) + down * 3.0, top - across * (6.6 - i * 1.7) + down * (5.5 + i % 2), Palette.FUR[2], true)


## Kazanlar omuzdaki kemik boyunduruğun iki ucundan sarkar: ilki önde, ikincisi arkada. "whirl" boyunduruğun dönüşü,
## "out" zincirlerin savrulup açılması; "tilt" ikisini birden öne devirir.
func _pot_frame(p: Dictionary, index: int) -> Dictionary:
	var tilt: float = p.get("tilt", 0.0)
	var out: float = p.get("out", 0.0)
	var turn := cos(deg_to_rad(p.get("whirl", 0.0) + index * 180.0))
	var end := _yoke_end(p, index)
	var swing := deg_to_rad(p.sway * 4.0 * (1.0 - out))
	var hang := Vector2(sin(swing) + turn * out * 1.15, cos(swing) * (1.0 - out * 0.75)) * 12.0
	var center := end + hang
	var up := (Vector2.UP * (1.2 - out) + Vector2(-turn * out, 0)).normalized()
	center = center.lerp(shoulder(p) + (Vector2(20, -5) if index == 0 else Vector2(9, -19)), tilt)
	up = up.rotated(deg_to_rad(125.0 * tilt))
	var size := 8.0 if index == 0 else 7.5
	center.y = minf(center.y, -size - 0.5)
	return {center = center, size = size, mouth = center + up * size * 0.75, side = up.rotated(PI * 0.5), up = up}


func _yoke_end(p: Dictionary, index: int) -> Vector2:
	var turn := cos(deg_to_rad(p.get("whirl", 0.0) + index * 180.0))
	var weigh := 14.0 if pots == 1 else 0.0 # Tek kazan kalınca boyunduruk öne yatar
	return shoulder(p) + Vector2(-1, -2) + Vector2(20.0 * turn, 1.5).rotated(deg_to_rad(p.lean * 0.25 + weigh))


func draw_behind(canvas: Canvas, p: Dictionary) -> void:
	if pots > 0:
		var middle := shoulder(p) + Vector2(-1, -3.0)
		canvas.capsule(_yoke_end(p, 1), middle, 1.5, 1.9, Palette.BONE)
		canvas.capsule(middle, _yoke_end(p, 0), 1.9, 1.5, Palette.BONE)
	if pots > 1 and not p.has("whirl") and p.get("tilt", 0.0) <= 0.5:
		_hung(canvas, p, 1)


## Boyunduruk ensenin üstünden geçer; öndeki kazan göbeğin önünde sallanır.
func draw_front(canvas: Canvas, p: Dictionary) -> void:
	if pots == 0 or p.get("tilt", 0.0) > 0.5:
		return
	if not p.has("whirl"):
		_hung(canvas, p, 0)
		return
	for index in pots:
		_hung(canvas, p, index)


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		draw_weapon(canvas, p.dropped, 88.0)
	if pots == 0:
		return
	if p.get("tilt", 0.0) > 0.5:
		for index in range(pots - 1, -1, -1):
			_hung(canvas, p, index)
	var spill: float = p.get("spill", 0.0)
	if spill <= 0.0:
		return
	for index in pots:
		var frame := _pot_frame(p, index)
		var lip: Vector2 = frame.mouth + frame.side * frame.size * 0.6
		for i in int(12 + spill * 14.0):
			var t := i / (12.0 + spill * 14.0)
			var at := lip + Vector2(2.0 + t * (12.0 + index * 9.0), t * t * (36.0 + index * 14.0) * spill)
			at.y = minf(at.y, -1.0)
			canvas.capsule(at, at, 2.4 - t * 0.5, 2.4 - t * 0.5, BROTH)


func _hung(canvas: Canvas, p: Dictionary, index: int) -> void:
	var frame := _pot_frame(p, index)
	var end := _yoke_end(p, index)
	for hand: float in [-1.0, 1.0]:
		var ear: Vector2 = frame.mouth + frame.side * frame.size * 1.1 * hand
		var links := maxi(int(end.distance_to(ear) / 1.6), 2)
		for i in links:
			canvas.dot(end.lerp(ear, i / float(links)), Palette.IRON[3 if i % 2 else 1])
	_pot(canvas, frame)


## Kepçenin çanağı satır gibi yassı ve geniş.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.capsule(hand - direction * 5.0, hand + direction * 15.0, 1.3, 1.3, Palette.BONE)
	canvas.cloth(PackedVector2Array([
		hand + direction * 13.0 - side * 2.0, hand + direction * 26.0 - side * 2.5,
		hand + direction * 27.0 + side * 5.5, hand + direction * 20.0 + side * 7.0, hand + direction * 14.0 + side * 5.0,
	]), Palette.IRON)
	canvas.line(hand + direction * 14.5 + side * 5.0, hand + direction * 27.0 + side * 5.5, Palette.STEEL[3], true)
	canvas.line(hand + direction * 17.0 + side * 3.0, hand + direction * 24.0 + side * 4.0, Palette.CRIMSON[2], true)


func animations() -> Dictionary:
	# Dimdik, göbeği önde; satırı yukarıda, öbür eli boyunduruğun ucunda
	var up_hand := Vector2(6, 5)
	var carry := Vector2(9, -1)
	if pots == 0:
		up_hand = Vector2(9, 3)
		carry = Vector2(11, 6)
	var ready := pose({hip = Vector2(-1, -17.0), lean = 8.0, head = 4.0, near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0),
			hand = up_hand, far_hand = carry, blade = 18.0})
	var hunched := pose({lean = 34.0, head = -14.0, hip = Vector2(-1, -15.5), far_foot = Vector2(12, 0), near_foot = Vector2(-11, 0)}, ready)
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(pose({head = 10.0, hand = Vector2(3, 12), blade = 150.0}, ready), 1.0)},
		Chase = {fps = 5.0, loop = true, frames = breathe(ready if pots > 0 else hunched, 0.8)},
		Chase_move = {fps = 7.0 if pots > 0 else 10.0, loop = true, frames = gait(
				pose({sway = 1.0}, ready if pots > 0 else hunched), 8, 7.0, 2.5, 0.62, 1.6, 1.0)},
		# Göbeğini geri çeker, bütün ağırlığıyla toslar
		belly_windup = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(-4, -16), lean = 20.0, hand = Vector2(2, 4), sway = -1.0}, ready),
			pose({hip = Vector2(-9, -15), lean = 36.0, head = -20.0, near_foot = Vector2(-15, 0), hand = Vector2(-2, 2), blade = -20.0, sway = -3.0, glow = 1.0}, ready),
			pose({hip = Vector2(-10, -14.5), lean = 40.0, head = -24.0, near_foot = Vector2(-16, 0), hand = Vector2(-3, 1), blade = -28.0, sway = -3.0, glow = 1.0}, ready),
		]},
		belly_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(8, -17), lean = -22.0, head = 16.0, near_foot = Vector2(-10, 0), far_foot = Vector2(14, 0), hand = Vector2(-6, 2), far_hand = Vector2(-3, 6), blade = -60.0, sway = 5.0, glow = 1.0}, ready),
		]},
		belly_recovery = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(7, -16.5), lean = -14.0, head = 10.0, far_foot = Vector2(14, 0), hand = Vector2(-3, 4), far_hand = Vector2(4, 4), blade = -30.0, sway = 3.0}, ready),
			ready,
		]},
		# Boyunduruğu omzunda çevirir: iki kazan iki yanda savrulur
		whirl_windup = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(0, -15.5), lean = 10.0, near_foot = Vector2(-12, 0), far_foot = Vector2(12, 0), hand = Vector2(-6, 1), far_hand = Vector2(8, 0), blade = 0.0, whirl = 0.0, out = 0.0}, ready),
			pose({hip = Vector2(-1, -14), lean = 4.0, head = -8.0, near_foot = Vector2(-13, 0), far_foot = Vector2(13, 0), hand = Vector2(-7, 0), far_hand = Vector2(8, 0), blade = -10.0, whirl = -50.0, out = 0.12, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -13.5), lean = 2.0, head = -10.0, near_foot = Vector2(-14, 0), far_foot = Vector2(13, 0), hand = Vector2(-7, 0), far_hand = Vector2(8, 0), blade = -12.0, whirl = -62.0, out = 0.16, glow = 1.0}, ready),
		]},
		whirl_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(0, -16), lean = 6.0, near_foot = Vector2(-13, 0), far_foot = Vector2(13, 0), hand = Vector2(-6, 0), far_hand = Vector2(8, 0), blade = 0.0, whirl = 20.0, out = 0.9, glow = 1.0}, ready),
			pose({hip = Vector2(1, -16), lean = 0.0, near_foot = Vector2(-13, 0), far_foot = Vector2(13, 0), hand = Vector2(6, 0), far_hand = Vector2(-6, 0), blade = 0.0, whirl = 160.0, out = 1.0, glow = 1.0}, ready),
			pose({hip = Vector2(0, -16), lean = 6.0, near_foot = Vector2(-13, 0), far_foot = Vector2(13, 0), hand = Vector2(-6, 0), far_hand = Vector2(8, 0), blade = 0.0, whirl = 330.0, out = 0.9, glow = 1.0}, ready),
		]},
		whirl_recovery = {fps = 5.0, loop = false, frames = [
			pose({hip = Vector2(2, -15), lean = 16.0, head = 10.0, near_foot = Vector2(-12, 0), far_foot = Vector2(13, 0), hand = Vector2(0, 6), blade = 40.0, whirl = 360.0, out = 0.4}, ready),
			pose({hip = Vector2(3, -14.5), lean = 28.0, head = 14.0, far_foot = Vector2(13, 0), hand = Vector2(5, 11), blade = 150.0, whirl = 360.0, out = 0.0, sway = -4.0}, ready),
			pose({hip = Vector2(1, -16), lean = 16.0, head = 8.0, hand = Vector2(5, 8), blade = 70.0, whirl = 360.0, out = 0.0, sway = 3.0}, ready),
		]},
		# Kazansız: öne kapanıp önündekini tezgâhta et gibi doğrar, her vuruşta bir adım
		chop_1_windup = {fps = 8.0, loop = false, frames = [
			pose({hand = Vector2(8, -2), far_hand = Vector2(11, 9), blade = 20.0}, hunched),
			pose({hip = Vector2(-2, -15.5), lean = 28.0, hand = Vector2(8, -9), far_hand = Vector2(12, 8), blade = 4.0, sway = -1.0, glow = 1.0}, hunched),
			pose({hip = Vector2(-3, -15), lean = 26.0, hand = Vector2(8, -11), far_hand = Vector2(12, 8), blade = -2.0, sway = -2.0, glow = 1.0}, hunched),
		]},
		chop_1_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(2, -14.5), lean = 40.0, hand = Vector2(12, 5), far_hand = Vector2(7, 8), blade = 104.0, sway = 3.0, glow = 1.0}, hunched),
		]},
		chop_1_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(2, -14.5), lean = 40.0, hand = Vector2(12, 6), far_hand = Vector2(8, 8), blade = 108.0}, hunched),
		]},
		chop_2_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -15.5), lean = 32.0, near_foot = Vector2(-5, -2), hand = Vector2(10, -4), far_hand = Vector2(12, 8), blade = 40.0}, hunched),
			pose({hip = Vector2(0, -15.5), lean = 28.0, near_foot = Vector2(-3, 0), hand = Vector2(9, -10), far_hand = Vector2(12, 8), blade = 8.0, sway = -2.0, glow = 1.0}, hunched),
		]},
		chop_2_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -14), lean = 42.0, near_foot = Vector2(-7, 0), far_foot = Vector2(14, 0), hand = Vector2(12, 7), far_hand = Vector2(7, 8), blade = 112.0, sway = 3.0, glow = 1.0}, hunched),
		]},
		chop_2_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -14), lean = 42.0, far_foot = Vector2(14, 0), hand = Vector2(12, 8), far_hand = Vector2(8, 8), blade = 114.0}, hunched),
		]},
		chop_3_windup = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(-1, -16), lean = 18.0, hand = Vector2(3, -8), far_hand = Vector2(5, -6), blade = -30.0}, hunched),
			pose({hip = Vector2(-4, -17.5), lean = -6.0, head = -8.0, hand = Vector2(-2, -14), far_hand = Vector2(2, -13), blade = -72.0, sway = -3.0, glow = 1.0}, hunched),
			pose({hip = Vector2(-5, -17.5), lean = -10.0, head = -10.0, hand = Vector2(-3, -14), far_hand = Vector2(1, -13), blade = -80.0, sway = -3.0, glow = 1.0}, hunched),
		]},
		chop_3_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(5, -12), lean = 56.0, head = -24.0, far_foot = Vector2(16, 0), hand = Vector2(10, 9), far_hand = Vector2(11, 8), blade = 130.0, sway = 6.0, glow = 1.0}, hunched),
		]},
		chop_3_recovery = {fps = 5.0, loop = false, frames = [
			pose({hip = Vector2(5, -11.5), lean = 58.0, head = -22.0, far_foot = Vector2(16, 0), hand = Vector2(10, 10), far_hand = Vector2(11, 9), blade = 134.0, sway = 2.0}, hunched),
			pose({hip = Vector2(4, -13), lean = 48.0, head = -10.0, far_foot = Vector2(14, 0), hand = Vector2(9, 9), far_hand = Vector2(10, 9), blade = 120.0}, hunched), hunched,
		]},
		# Boyunduruğu öne devirir: iki kazan birden boşalır
		pour_windup = {fps = 6.0, loop = false, frames = [
			pose({hip = Vector2(-2, -16), lean = 2.0, hand = Vector2(-2, 4), far_hand = Vector2(8, -3), blade = 200.0}, ready),
			pose({hip = Vector2(-5, -15), lean = -10.0, head = 8.0, near_foot = Vector2(-13, 0), hand = Vector2(-8, -4), far_hand = Vector2(7, -7), blade = 200.0, sway = -3.0, tilt = 0.15, glow = 1.0}, ready),
			pose({hip = Vector2(-6, -15), lean = -14.0, head = 8.0, near_foot = Vector2(-14, 0), hand = Vector2(-8, -5), far_hand = Vector2(7, -8), blade = 200.0, sway = -4.0, tilt = 0.3, glow = 1.0}, ready),
		]},
		pour_active = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(3, -15.5), lean = 30.0, head = -14.0, far_foot = Vector2(13, 0), hand = Vector2(2, -9), far_hand = Vector2(11, -5), blade = 200.0, tilt = 0.85, spill = 0.5, glow = 1.0}, ready),
			pose({hip = Vector2(4, -14.5), lean = 36.0, head = -16.0, far_foot = Vector2(14, 0), hand = Vector2(3, -9), far_hand = Vector2(12, -4), blade = 200.0, tilt = 1.0, spill = 1.0, glow = 1.0}, ready),
		]},
		pour_recovery = {fps = 6.0, loop = false, frames = [
			pose({hip = Vector2(4, -14.5), lean = 36.0, head = -16.0, far_foot = Vector2(14, 0), hand = Vector2(3, -9), far_hand = Vector2(12, -4), blade = 200.0, tilt = 0.95, spill = 0.4}, ready),
			pose({hip = Vector2(2, -15.5), lean = 22.0, head = -6.0, far_foot = Vector2(11, 0), hand = Vector2(2, 0), blade = 120.0, tilt = 0.4}, ready), ready,
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-3, -17), lean = -14.0, head = -16.0, hand = Vector2(7, 6), blade = 60.0, sway = -4.0, glow = 1.0}, ready),
			pose({hip = Vector2(-4, -16), lean = -4.0, head = -8.0, hand = Vector2(6, 7), blade = 50.0, sway = -3.0}, ready), ready,
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(
				pose({hand = Vector2(10, 6), blade = 176.0, grounded = false}, knees()))},
		Dead = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(-4, -17), lean = -4.0, head = -20.0, hand = Vector2(8, 4), far_hand = Vector2(10, 0), blade = 90.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-3, -14), lean = 14.0, head = 0.0, hand = Vector2(6, 10), blade = 130.0, glow = 1.0}),
		] + crumble(pose({no_blade = true, dropped = Vector2(6, -1)}, knees()))},
	}
