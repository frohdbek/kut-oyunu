extends "res://tools/sprites/golge.gd"
## Kazancı: Tepegöz'ün aşçısı. Dede Korkut'ta Oğuz, deve "Yünlü Koca ile Yapağılı Koca"yı aşçı olarak verir [YORUM].
## Yüzünde pişirdiği koçun kafatası, sırtında kabuk gibi taşıdığı kazan: altı kor, ağzı kaynar. Çıplak kaburgalı,
## kanlı deri önlüklü, uzun kollu bir kambur. `pots` kazan sayısıdır; kutu koparılınca kazansız sayfaya geçer.

## Koç kafatası: göz çukurunda kor, boynuzu arkaya kıvrılır.
const HEAD := [
	"...hhhh..........",
	"..hHHHHh.........",
	".hHhhhHHh........",
	".hH..hhHHkkk.....",
	".hH...hHBBBBk....",
	".hHh.kbBBBBBBk...",
	"..hHhkbBBkkBBBk..",
	"...hHkbBkeEkBBBk.",
	"....hkbBkEekBBBBk",
	".....kbbBkkBBBBBk",
	"......kbbbBBBdBBk",
	".......kkbbbBBBk.",
	".........ktbtbtk.",
	"..........k.k.k..",
]
const HEAD_COLORS := {
	k = Palette.OUTLINE, b = Palette.BONE[1], B = Palette.BONE[2], t = Palette.BONE[3], d = Palette.BONE[0],
	h = Palette.LEATHER[1], H = Palette.LEATHER[3], e = Palette.EMBER[3], E = Palette.EMBER[2],
}
const BROTH := Palette.BROTH

var pots := 1
var belly := 0.0 ## Göbeğin iriliği (Aşçıbaşı)
var limb := 1.0 ## Uzuv kalınlığı


func _init() -> void:
	super()
	zoom = 1.25
	frame_size = Vector2i(184, 112)
	foot = Vector2(92, 106)
	head_rows = HEAD
	head_colors = HEAD_COLORS
	head_anchor = Vector2(7, 9)
	rest.merge({hip = Vector2(-2, -17.0), lean = 34.0, head = -6.0}, true)


func _cloak(_canvas: Canvas, _p: Dictionary) -> void:
	pass


## Çıplak, sırım gibi bacak; dizde sargı, ayak yalın.
func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var ramp := Palette.SALLOW if side == "near" else Palette.DUST
	var bend := knee(p, side)
	var ground := ankle(p, side)
	canvas.capsule(hip_joint(p, side), bend, 3.2 * limb, 2.2 * limb, ramp)
	canvas.capsule(bend, ground, 2.3 * limb, 1.5 * limb, ramp)
	canvas.line(bend + Vector2(-2.4, 1.5), bend + Vector2(2.4, 1.0), Palette.WRAP[2], true)
	canvas.line(bend + Vector2(-2.4, 3.0), bend + Vector2(2.4, 2.5), Palette.WRAP[1], true)
	canvas.capsule(ground + Vector2(0, 0.6), toe(p, side, 5.0), 1.9, 1.1, ramp)


## Kanlı deri önlük: yalnızca önde, ucu parça parça.
func _tunic(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var front: float = maxf(maxf(knee(p, "near").x, knee(p, "far").x), hip.x + 3.0) + 2.5 + belly * 0.4
	var hem: float = maxf(knee(p, "near").y, knee(p, "far").y) + 3.0
	var points := PackedVector2Array([hip + Vector2(-4.0, -3), hip + Vector2(5.5 + belly * 0.5, -4)])
	for i in 6:
		points.append(Vector2(lerpf(front, hip.x - 3.5, i / 5.0), hem - (3.0 if i % 2 == 1 else 0.0)))
	canvas.cloth(points, Palette.LEATHER, 2)
	for i in 5:
		var drip := Vector2(lerpf(hip.x, front - 1.0, i / 4.0), hip.y + 1.0 + (i * 3) % 5)
		canvas.line(drip, drip + Vector2(0, 2.0 + i % 3), Palette.CRIMSON[2 if i % 2 else 1], true)


func _arm(canvas: Canvas, p: Dictionary, key: String, offset: Vector2) -> void:
	var points := arm_points(p, key, offset)
	var ramp := Palette.SALLOW if key == "hand" else Palette.DUST
	var armed: bool = key == "hand" and not p.get("no_blade", false)
	if armed:
		draw_weapon(canvas, points[2] + blade_direction(p.blade) * p.get("slide", 0.0), p.blade)
	canvas.capsule(points[0], points[1], 2.9 * limb, 1.9 * limb, ramp)
	canvas.capsule(points[1], points[2], 2.1 * limb, 1.6 * limb, ramp)
	var wrist := points[1].lerp(points[2], 0.7)
	canvas.capsule(wrist, points[1].lerp(points[2], 0.85), 2.1 * limb, 2.0 * limb, Palette.WRAP)
	canvas.capsule(points[2], points[2], 1.9 * limb, 1.9 * limb, ramp)


func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	canvas.capsule(top + down * 2.5, waist, 5.2, 4.2, Palette.SALLOW)
	# Kaburgalar ve önlüğün askısı
	for i in 4:
		var rib := top + down * (3.5 + i * 2.2)
		canvas.line(rib - across * 1.0, rib + across * 4.6 + down * 0.8, Palette.SALLOW[1], true)
	canvas.line(top - across * 1.0, waist + across * 5.0, Palette.LEATHER[1], true)
	canvas.line(top - across * 0.2, waist + across * 5.8, Palette.LEATHER[2], true)
	# Kazanı tutan zincir göğsü dolanır
	if pots > 0:
		for i in 7:
			canvas.dot(top - across * 4.0 + (across * 9.0 + down * 6.0) * (i / 6.0), Palette.IRON[3 if i % 2 else 1], true)


func draw_behind(canvas: Canvas, p: Dictionary) -> void:
	if p.get("tilt", 0.0) <= 0.5:
		_pots(canvas, p)


## Devrilen kazan gövdenin önüne, omzun üstüne gelir; çorba ağzından yere akar.
func finish(canvas: Canvas, p: Dictionary) -> void:
	super(canvas, p)
	if p.get("tilt", 0.0) > 0.5:
		_pots(canvas, p)
	var fan: float = p.get("fan", 0.0)
	if fan > 0.0:
		_fan(canvas, shoulder(p) + Vector2(8, 0), fan)
	var spill: float = p.get("spill", 0.0)
	if spill <= 0.0 or pots == 0:
		return
	var frame := _pot_frame(p, 0)
	var lip: Vector2 = frame.mouth + frame.side * frame.size * 0.85
	var count := int(10 + spill * 14.0)
	for i in count:
		var t := i / float(count)
		var at := lip + Vector2(4.0 + t * 14.0, t * t * 34.0 * spill)
		at.y = minf(at.y, -1.0)
		canvas.capsule(at, at, 2.4 - t * 0.5, 2.4 - t * 0.5, BROTH)
	if spill >= 1.0:
		for i in 6:
			canvas.dot(lip + Vector2(8.0 + i * 3.0, -2.0 - (i % 2) * 3.0), BROTH[3])


## Savrulan çorba: çanaktan açılan, uçta damlalara dağılan yelpaze.
func _fan(canvas: Canvas, from: Vector2, open: float) -> void:
	var count := 13
	var far := 14.0 + 22.0 * minf(open, 1.1)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for ray in count:
		var t := ray / float(count - 1)
		var direction := Vector2.RIGHT.rotated(deg_to_rad(lerpf(-48.0, 40.0, t)))
		var wobble := sin(ray * 2.4) * 2.2
		var sag := Vector2(0, open * open * 6.0)
		var belly_out := sin(t * PI)
		var edge := from + direction * (far + wobble * belly_out) + sag
		outer.append(edge)
		# İç kenar: geride kalan diller
		inner.append(from + direction * (far - (4.0 + (9.0 if ray % 3 == 1 else 3.0) * (1.4 - open)) * belly_out - 1.0) + sag * 0.7)
		if ray % 2 == 0 or open >= 1.0:
			var drop := from + direction * (far + 4.0 + absf(wobble) * 1.5 - (7.0 if ray % 2 else 0.0)) + sag * 1.7
			drop.y = minf(drop.y, -1.0)
			canvas.capsule(drop, drop, 1.0, 0.9, BROTH)
	if open >= 1.0:
		return
	inner.reverse()
	outer.append_array(inner)
	canvas.cloth(outer, BROTH, 2)
	for i in range(2, count - 2, 2): # Parlayan kabarcıklar
		canvas.dot(outer[i].lerp(from, 0.08), BROTH[3], true)


## Kaynar ağzın ve altındaki korun ışığı; buhar.
func draw_light(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dissolve"):
		return
	for index in pots:
		var frame := _pot_frame(p, index)
		var mouth: Vector2 = frame.mouth
		var side: Vector2 = frame.side
		var beat: float = p.get("glow", 0.5)
		for i in 5:
			var x := (i - 2.0) / 2.0
			canvas.dot(mouth + side * x * frame.size * 0.7 + frame.up * (1.2 + absf(sin(i * 2.3 + beat * 4.0)) * 1.6), BROTH[3 if i % 2 else 2])
		for i in 4:
			var drift := Vector2(sin(i * 1.7 + beat * 3.0 + index) * 2.0 - i * 0.8, -4.0 - i * 3.0)
			canvas.dot(mouth + drift, Color(0.85, 0.78, 0.7, 0.5 - i * 0.1))


## Kazanın merkezi, ağzı ve ağzının yanı. "tilt" 0'da sırtta, 1'de omzun üstünden öne dönük.
func _pot_frame(p: Dictionary, index: int) -> Dictionary:
	var tilt: float = p.get("tilt", 0.0)
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var size := 8.0
	var center := (top - across * 9.0 + down * 3.5).lerp(top + Vector2(4, -10), tilt)
	# Sırttaki kazan gövdeyle yatmaz, dik durur ki çorbası dökülmesin
	var up := Vector2.UP.rotated(deg_to_rad(p.lean * 0.35 - 12.0)).rotated(deg_to_rad(120.0 * tilt))
	return {center = center, size = size, mouth = center + up * size * 0.75, side = up.rotated(PI * 0.5), up = up}


func _pots(canvas: Canvas, p: Dictionary) -> void:
	for index in range(pots - 1, -1, -1):
		_pot(canvas, _pot_frame(p, index))


func _pot(canvas: Canvas, frame: Dictionary) -> void:
	var center: Vector2 = frame.center
	var side: Vector2 = frame.side
	var up: Vector2 = frame.up
	var size: float = frame.size
	canvas.capsule(center - side * size * 0.25, center + side * size * 0.25, size, size, Palette.IRON)
	# Altı kor gibi kızgın
	for i in 7:
		var x := (i - 3.0) / 3.0
		var low := center + side * x * size * 0.75 - up * size * sqrt(maxf(1.0 - x * x * 0.5, 0.0)) * 0.86
		canvas.dot(low, Palette.EMBER[2 if absf(x) < 0.6 else 1], true)
		canvas.dot(low + up, Palette.EMBER[1], true)
	# Kalın ağız, içinde kaynar çorba; kulplar ve perçinler
	var mouth: Vector2 = frame.mouth
	canvas.line(mouth - side * size * 1.05, mouth + side * size * 1.05, Palette.IRON[3])
	canvas.line(mouth - side * size * 1.05 - up, mouth + side * size * 1.05 - up, Palette.IRON[1])
	canvas.line(mouth - side * size * 0.8 + up, mouth + side * size * 0.8 + up, BROTH[2])
	for i in 3:
		canvas.dot(center + side * (i - 1.0) * size * 0.55 + up * size * 0.3, Palette.IRON[3], true)
	for hand: float in [-1.0, 1.0]:
		canvas.capsule(mouth + side * size * 1.2 * hand - up * 1.5, mouth + side * size * 1.2 * hand - up * 3.0, 1.0, 1.0, Palette.BRASS)


## Uzun saplı kepçe: çanağı kaynar çorba dolu, kenarı bilenmiş.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	canvas.line(hand - direction * 5.0, hand + direction * 20.0, Palette.BONE[2])
	canvas.line(hand - direction * 5.0 + side * 0.8, hand + direction * 20.0 + side * 0.8, Palette.BONE[1])
	var cup := hand + direction * 23.0 - side * 1.5
	canvas.capsule(cup - side * 1.5, cup + side * 2.0, 3.8, 3.4, Palette.IRON)
	canvas.capsule(cup - side * 1.8, cup - side * 0.6, 1.7, 1.7, BROTH)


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
		# Kepçeyi mızrak gibi uzatıp çanağını alp'in ardına takar, kendine çeker
		ladle_hook_windup = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(-3, -15.5), lean = 28.0, head = -12.0, near_foot = Vector2(-13, 0), hand = Vector2(-4, 5), far_hand = Vector2(5, 7), blade = 96.0}, ready),
			pose({hip = Vector2(-6, -14.5), lean = 22.0, head = -12.0, near_foot = Vector2(-15, 0), hand = Vector2(-9, 3), far_hand = Vector2(3, 6), blade = 92.0, slide = -4.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-7, -14), lean = 20.0, head = -12.0, near_foot = Vector2(-16, 0), hand = Vector2(-10, 3), far_hand = Vector2(3, 6), blade = 92.0, slide = -5.0, sway = -2.0, glow = 1.0}, ready),
		]},
		ladle_hook_active = {fps = 14.0, loop = false, frames = [
			pose({hip = Vector2(5, -14.5), lean = 50.0, head = -26.0, near_foot = Vector2(-12, 0), far_foot = Vector2(14, 0), hand = Vector2(13, 1), far_hand = Vector2(9, 3), blade = 88.0, slide = 10.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(5, -14.5), lean = 52.0, head = -28.0, near_foot = Vector2(-12, 0), far_foot = Vector2(14, 0), hand = Vector2(13, 3), far_hand = Vector2(9, 4), blade = 96.0, slide = 10.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -15), lean = 28.0, head = -14.0, near_foot = Vector2(-12, 0), far_foot = Vector2(11, 0), hand = Vector2(6, 5), far_hand = Vector2(8, 7), blade = 98.0, slide = 2.0, sway = -3.0, glow = 1.0}, ready),
		]},
		ladle_hook_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(-5, -15), lean = 18.0, head = -8.0, near_foot = Vector2(-14, 0), hand = Vector2(-5, 7), far_hand = Vector2(5, 8), blade = 100.0, slide = -3.0, sway = -3.0}, ready),
			ready,
		]},
		# Kepçeyi sırtındaki kazana daldırır, kaynar çorbayı yelpaze gibi yüze savurur
		ladle_splash_windup = {fps = 7.0, loop = false, frames = [
			pose({lean = 26.0, head = 0.0, hand = Vector2(1, -8), blade = -30.0}, ready),
			pose({hip = Vector2(-1, -15.5), lean = 36.0, head = -8.0, hand = Vector2(-1, -12), blade = -128.0, slide = -11.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -15), lean = 38.0, head = -10.0, hand = Vector2(-1, -12), blade = -134.0, slide = -9.0, glow = 1.0}, ready),
			pose({hip = Vector2(-4, -17), lean = 10.0, head = 0.0, hand = Vector2(-5, -12), blade = -70.0, sway = -2.0, glow = 1.0}, ready),
		]},
		ladle_splash_active = {fps = 14.0, loop = false, frames = [
			pose({hip = Vector2(2, -16), lean = 28.0, head = -8.0, far_foot = Vector2(12, 0), hand = Vector2(9, -8), blade = 55.0, fan = 0.45, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -15.5), lean = 38.0, head = -14.0, far_foot = Vector2(13, 0), hand = Vector2(12, 1), blade = 94.0, fan = 0.85, sway = 5.0, glow = 1.0}, ready),
		]},
		ladle_splash_recovery = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(4, -15.5), lean = 40.0, head = -14.0, far_foot = Vector2(13, 0), hand = Vector2(11, 5), blade = 108.0, fan = 1.3, sway = 2.0}, ready),
			pose({hip = Vector2(3, -15.5), lean = 38.0, head = -12.0, far_foot = Vector2(12, 0), hand = Vector2(8, 9), blade = 116.0}, ready),
			ready,
		]},
		# Kazansız kalınca koç gibi tos vurur
		butt_windup = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(-2, -16), lean = 18.0, head = -10.0, hand = Vector2(-6, 9), far_hand = Vector2(-3, 10), blade = 230.0}, ready),
			pose({hip = Vector2(-6, -15.5), lean = -8.0, head = -26.0, near_foot = Vector2(-13, 0), hand = Vector2(-9, 6), far_hand = Vector2(-7, 7), blade = 245.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-7, -15), lean = -12.0, head = -30.0, near_foot = Vector2(-14, 0), hand = Vector2(-10, 5), far_hand = Vector2(-8, 6), blade = 250.0, sway = -2.0, glow = 1.0}, ready),
		]},
		butt_active = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(6, -14.5), lean = 72.0, head = 22.0, far_foot = Vector2(15, 0), near_foot = Vector2(-10, 0), hand = Vector2(-10, 1), far_hand = Vector2(-9, 3), blade = 262.0, sway = 5.0, glow = 1.0}, ready),
		]},
		butt_recovery = {fps = 7.0, loop = false, frames = [
			pose({hip = Vector2(6, -14), lean = 74.0, head = 26.0, far_foot = Vector2(15, 0), hand = Vector2(-8, 5), far_hand = Vector2(-6, 6), blade = 240.0}, ready),
			pose({hip = Vector2(3, -15), lean = 50.0, head = 6.0, far_foot = Vector2(12, 0), hand = Vector2(2, 11), blade = 160.0}, ready),
			ready,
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
