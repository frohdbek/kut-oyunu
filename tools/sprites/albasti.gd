extends "res://tools/sprites/rig.gd"
## Albastı: yere kadar uzanan saçlar, dikenli uzun kollar, uçları gölgeye karışan elbise.
## Ayakları yoktur; süzülür. Saç ve etek, dalgalanan tutamlardan kurulur.

const FACE := [
	"....hhhhhhh......",
	"..hhHHHHHHHhh....",
	".hHHHIIHHHHHHh...",
	".hHoOoOoOoOoOoh..",
	"hHHcgcGcgcGcgcGh.",
	"hHHhfcFFcFFcFFc..",
	"hHHhfFFFFFFFFWWh.",
	"hHIhfFFFFFFFFFWW.",
	"hHIhfkkkFFFFkkkW.",
	"hHHhkkkkkFFkkkkW.",
	"hHHhfkkrRkFkrRkW.",
	"hHHhffkkkFFFkkFW.",
	"hHHhhfFrFFFFWFFW.",
	".hHHhfFrFFFfkFWW.",
	".hHHhffFFFFFFFW..",
	".hHHhfkkkkkkkkk..",
	".hhHHhfktktktkW..",
	"..hHHhffFkkkFF...",
	"..hhHHhffFFFF....",
	"...hHHh.fffF.....",
]
const SCREAM := [
	"....hhhhhhh......",
	"..hhHHHHHHHhh....",
	".hHHHIIHHHHHHh...",
	".hHoOoOoOoOoOoh..",
	"hHHcgcGcgcGcgcGh.",
	"hHHhfcFFcFFcFFc..",
	"hHHhfFFFFFFFFWWh.",
	"hHIhfkFFFFFFFFkW.",
	"hHIhfkkkFFFFkkkW.",
	"hHHhkkrRkFFkrRkW.",
	"hHHhfkrrkFFkrrkW.",
	"hHHhffkkkFFFkkFW.",
	"hHHhhfFrFFFfkFFW.",
	".hHHhfkkkkkkkkkW.",
	".hHHhfktktktktk..",
	".hHHhfkkdddddkk..",
	".hhHHhkkdDDDdkk..",
	"..hHHhfkkdddkk...",
	"..hhHHfktktktk...",
	"..hhHHhfkkkkkF...",
	"...hHHhffFFFF....",
	"...hHHh.fffF.....",
]
const SPIKES: Array[float] = [15.0, 22.0, 12.0, 17.0, 8.0]
const TORSO_LENGTH := 23.0
const ARM_UPPER := 17.0
const ARM_LOWER := 17.0

var face_rows := FACE
var scream_rows := SCREAM
var face_anchor := Vector2(7, 18)
var scream_drop := 2.0 ## Açık ağız yüzü bu kadar uzatır
var hair := Palette.VEIL
var gown := Palette.GOWN
var skin := Palette.PALE
var sash := Palette.CRIMSON
var claw: Array[Color] = [Palette.BONE[0], Palette.BONE[1], Palette.BONE[2], Palette.BONE[3]]


func _init() -> void:
	frame_size = Vector2i(184, 168) # Havadayken saçı ve eteği ayak noktasının altına sarkar.
	foot = Vector2(92, 140)
	glow_colors = Palette.EYE.duplicate()
	# hair_flow: saçın aktığı yön ve boy oranı. wave: dalganın döngüdeki yeri (0–1), hem: eteğin ucu.
	rest = {
		hip = Vector2(0, -45), lean = 6.0, head = 0.0, wave = 0.0, scream = false,
		hand = Vector2(5, 31), far_hand = Vector2(13, 29), claws = 160.0, far_claws = 145.0, spread = 0.2,
		hair_flow = Vector2(-0.16, 1.0), hem = Vector2(-5, -1), flare = 1.0, shock = 0.0, airborne = false,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.shock > 0.0:
		_shockwave(canvas, p.shock)
	_back_hair(canvas, p)
	_arm(canvas, p, "far")
	_gown(canvas, p)
	_torso(canvas, p)
	_head(canvas, p)
	_front_hair(canvas, p)
	_arm(canvas, p, "near")


## Çakılmanın yerden kaldırdığı gölge dikenleri; shock büyüdükçe dışa yayılıp söner.
func _shockwave(canvas: Canvas, shock: float) -> void:
	var spikes := []
	for i in SPIKES.size():
		var height: float = SPIKES[i] * (1.55 - shock * 0.55)
		if height < 3.0:
			continue
		for side: float in [-1.0, 1.0]:
			var x := side * (15.0 + i * 7.0 * shock)
			spikes.append([Vector2(x, 0), Vector2(x + side * height * 0.55, -height), 3.2, 0.5])
	if not spikes.is_empty():
		canvas.merged(spikes, gown, gown[0])


func top_of(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -TORSO_LENGTH).rotated(deg_to_rad(p.lean))


func _head_place(p: Dictionary) -> Vector2:
	return top_of(p) + Vector2(2.5, -4.0).rotated(deg_to_rad(p.lean))


func _head(canvas: Canvas, p: Dictionary) -> void:
	canvas.capsule(top_of(p) + Vector2(0.5, 1), _head_place(p), 2.6, 2.4, skin)
	canvas.stamp(scream_rows if p.scream else face_rows, _face_colors(), _head_place(p),
			face_anchor + Vector2(0, scream_drop if p.scream else 0.0), p.lean * 0.4 + p.head)


func _face_colors() -> Dictionary:
	return {
		h = hair[0], H = hair[1], I = hair[3], f = skin[1], F = skin[2], W = skin[3], k = Palette.OUTLINE,
		r = Palette.EYE[0], R = Palette.EYE[1], t = Palette.BONE[3], d = Palette.CRIMSON[1], D = Palette.CRIMSON[2],
		o = Palette.GOLD[1], O = Palette.GOLD[2], c = Palette.GOLD[0], g = Palette.GOLD[2], G = Palette.GOLD[3],
	}


func _torso(canvas: Canvas, p: Dictionary) -> void:
	var top := top_of(p)
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var down := across.orthogonal() * -1.0
	var waist: Vector2 = p.hip + Vector2(0, -1)
	canvas.cloth(PackedVector2Array([
		top - across * 7.5 + down * 1.5, top - across * 3.0 - down * 1.0, top + across * 4.5 - down * 1.0,
		top + across * 8.0 + down * 2.5, top + across * 6.5 + down * 10.0, waist + Vector2(5.0, 0), waist + Vector2(-5.0, 0),
		top - across * 6.0 + down * 10.0,
	]), gown, 2)
	# Açık yaka: köprücük kemikleri ve kaburgalar
	canvas.cloth(PackedVector2Array([
		top - across * 2.5 - down * 0.5, top + across * 5.5 - down * 0.5, top + across * 3.0 + down * 9.0,
	]), skin)
	for i in 3:
		var y := 2.0 + i * 2.2
		canvas.line(top + across * (0.2 + i * 0.4) + down * y, top + across * (4.2 - i * 0.7) + down * (y + 0.6), skin[1], true)
	_sash(canvas, p, waist)


func _sash(canvas: Canvas, p: Dictionary, waist: Vector2) -> void:
	canvas.merged([[waist + Vector2(-5.0, -0.5), waist + Vector2(5.2, 0.5), 1.9, 1.9]], sash, sash[0])
	var knot := waist + Vector2(4, 1)
	for i in 2:
		var chain := strand(knot, Vector2(0.15 - i * 0.3 + p.hair_flow.x * 0.5, 1.0), 20.0 - i * 5.0, 5, p.wave + i * 0.3, 2.0)
		canvas.merged(chain_capsules(chain, 1.6, 0.9), sash, sash[0])


func _gown(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var hem: Vector2 = p.hem
	var flare: float = p.flare
	var bottom := Vector2(hip.x + hem.x, hem.y)
	var middle := hip.lerp(bottom, 0.55)
	# Uçları tutam tutam gölgeye karışan etek
	var parts := []
	for i in 7:
		var t := i / 6.0
		var ripple := sin((p.wave + t * 0.8) * TAU) * 2.0
		var root := middle + Vector2(lerpf(-8.0, 8.5, t) * flare, -2.0)
		var tip := bottom + Vector2(lerpf(-18.0, 14.0, t) * flare + ripple, -absf(t - 0.5) * 3.0 - (i % 2) * 3.5)
		parts.append([root, root.lerp(tip, 0.55) + Vector2(ripple * 0.4, 0), 4.4, 3.2])
		parts.append([root.lerp(tip, 0.55) + Vector2(ripple * 0.4, 0), tip, 3.2, 0.5])
	canvas.merged(parts, gown, gown[0])
	var upper := PackedVector2Array([
		hip + Vector2(-5.0, -2), hip + Vector2(5.2, -2), hip + Vector2(8.0 * flare, 8),
		middle + Vector2(11.0 * flare, 2), middle + Vector2(5.0 * flare, 6), middle + Vector2(0, 2),
		middle + Vector2(-5.0 * flare, 7), middle + Vector2(-11.0 * flare, 2), hip + Vector2(-7.5 * flare, 8),
	])
	canvas.cloth(upper, gown, 4)
	for i in 3:
		var x := lerpf(-5.0, 6.0, i / 2.0) * flare
		canvas.line(middle + Vector2(x, 2), middle.lerp(bottom, 0.7) + Vector2(x * 1.6, 0), gown[1], true)


func _back_hair(canvas: Canvas, p: Dictionary) -> void:
	var crown := _head_place(p) + Vector2(-3, -13).rotated(deg_to_rad(p.lean * 0.4 + p.head))
	var parts := []
	var chains := []
	for i in 8:
		var t := i / 7.0
		var root := crown + Vector2(lerpf(-5.5, 3.0, t), lerpf(5.0, -2.0, t))
		var flow: Vector2 = p.hair_flow + Vector2(lerpf(-0.24, 0.12, t), 0)
		var chain := strand(root, flow, 92.0 - (i % 3) * 9.0, 10, p.wave + t * 0.45, 6.5, p.airborne)
		chains.append(chain)
		parts.append_array(chain_capsules(chain, 4.4, 1.0))
	canvas.merged(parts, [hair[0], hair[1], hair[1], hair[2]], hair[0])
	# Ay ışığı vuran teller
	for i in chains.size():
		var chain: PackedVector2Array = chains[i]
		for j in range(1 + i % 2, chain.size() - 2):
			if (i + j) % 3 != 0:
				canvas.line(chain[j] + Vector2(-1, 0), chain[j + 1] + Vector2(-1, 0), hair[2 if i % 2 == 0 else 3], true)


func _front_hair(canvas: Canvas, p: Dictionary) -> void:
	var crown := _head_place(p) + Vector2(-5, -8).rotated(deg_to_rad(p.lean * 0.4 + p.head))
	for i in 3:
		var chain := strand(crown + Vector2(i * 1.2, i * 2.0), p.hair_flow + Vector2(0.10 + i * 0.09, 0.0), 50.0 - i * 8.0, 7, p.wave + 0.2 + i * 0.2, 2.4)
		canvas.merged(chain_capsules(chain, 2.6, 0.5), [hair[0], hair[1], hair[1], hair[2]], hair[0])
		for j in range(1, chain.size() - 2):
			canvas.line(chain[j], chain[j + 1], hair[2 if j % 2 == 0 else 3], true)


func _arm(canvas: Canvas, p: Dictionary, side: String) -> void:
	var near := side == "near"
	var start := top_of(p) + (Vector2(-5, 3) if near else Vector2(6, 3)).rotated(deg_to_rad(p.lean))
	var target: Vector2 = p.hand if near else p.far_hand
	var hand := reach(start, start + target, ARM_UPPER + ARM_LOWER)
	var elbow := joint(start, hand, ARM_UPPER, ARM_LOWER, -1.0)
	# Dirsekten sarkan yırtık yen
	var cuff := elbow.lerp(hand, 0.35)
	for i in 3:
		var chain := strand(elbow.lerp(cuff, i / 2.0), Vector2(-0.15 + p.hair_flow.x * 0.4, maxf(p.hair_flow.y, -0.6)), 13.0 - i * 2.5, 4, p.wave + i * 0.25, 1.5)
		canvas.merged(chain_capsules(chain, 2.0, 0.6), gown, gown[0])
	canvas.capsule(start, elbow, 3.4, 2.3, gown)
	canvas.capsule(elbow, cuff, 2.3, 2.0, gown)
	canvas.capsule(cuff, hand, 1.7, 1.4, skin)
	_claws(canvas, hand, p.claws if near else p.far_claws, p.spread)


## Dört uzun pençe: parmak boğumu, ardından içe kıvrılan tırnak. angle: 0 yukarı, 90 ileri, 180 aşağı.
func _claws(canvas: Canvas, hand: Vector2, angle: float, spread: float) -> void:
	canvas.capsule(hand, hand + blade_direction(angle) * 2.5, 2.3, 2.0, skin)
	for i in 4:
		var turn := angle + (i - 1.5) * rad_to_deg(spread)
		var length := 10.0 - absf(i - 1.5) * 1.5
		var knuckle := hand + blade_direction(turn) * 6.5
		var bend := knuckle + blade_direction(turn + 14.0) * length * 0.55
		canvas.line(hand + blade_direction(turn) * 2.5, knuckle, skin[1 if i % 2 == 0 else 2])
		canvas.line(knuckle + Vector2(0, 1), bend + Vector2(0, 1), claw[1])
		canvas.line(knuckle, bend, claw[2])
		canvas.line(bend, bend + blade_direction(turn + 38.0) * length * 0.5, claw[3])


func animations() -> Dictionary:
	var stalk := pose({lean = 14.0, hip = Vector2(-1, -44), hand = Vector2(14, 24), far_hand = Vector2(21, 19),
			claws = 120.0, far_claws = 100.0, spread = 0.3})
	var glide := pose({lean = 23.0, hip = Vector2(2, -43), hem = Vector2(-18, -2), hair_flow = Vector2(-0.55, 0.85)}, stalk)

	# Kombo: sağ pençe yukarıdan, ters el aşağıdan, son vuruş iki elle.
	var high := pose({lean = -9.0, head = 6.0, hip = Vector2(-5, -45), hand = Vector2(-15, -25), claws = -20.0, spread = 0.42,
			far_hand = Vector2(20, 12), far_claws = 110.0, hair_flow = Vector2(-0.12, 1.0), hem = Vector2(4, -1)})
	var cut := pose({lean = 30.0, hip = Vector2(11, -41), hand = Vector2(30, 13), claws = 125.0, spread = 0.3,
			far_hand = Vector2(-8, 26), far_claws = 210.0, hair_flow = Vector2(-0.75, 0.7), hem = Vector2(-20, -1)})
	var low := pose({lean = 20.0, head = -6.0, hip = Vector2(2, -41), hand = Vector2(-20, 24), claws = 235.0, spread = 0.4,
			far_hand = Vector2(14, 22), far_claws = 130.0, hair_flow = Vector2(-0.45, 0.9), hem = Vector2(-10, -1)})
	var rake := pose({lean = 10.0, hip = Vector2(12, -45), hand = Vector2(29, -15), claws = 48.0, spread = 0.36,
			far_hand = Vector2(-10, 24), far_claws = 215.0, hair_flow = Vector2(-0.65, 0.75), hem = Vector2(-18, -1)})
	var looming := pose({lean = -12.0, head = 4.0, hip = Vector2(-6, -48), scream = true, spread = 0.45,
			hand = Vector2(-9, -31), claws = -14.0, far_hand = Vector2(9, -32), far_claws = 14.0,
			hair_flow = Vector2(-0.35, 0.95), hem = Vector2(6, -1), flare = 1.15})
	var rend := pose({lean = 38.0, head = -8.0, hip = Vector2(13, -38), scream = true, spread = 0.34,
			hand = Vector2(28, 17), claws = 138.0, far_hand = Vector2(31, 8), far_claws = 112.0,
			hair_flow = Vector2(-0.8, 0.55), hem = Vector2(-24, -1), flare = 1.1})

	# Yere çakılma
	var crouch := pose({lean = 30.0, hip = Vector2(-2, -29), hand = Vector2(10, 22), claws = 175.0, far_hand = Vector2(20, 20), far_claws = 160.0,
			hair_flow = Vector2(-0.3, 0.8), hem = Vector2(-4, -1), flare = 1.3})
	var rising := pose({airborne = true, lean = 4.0, head = -10.0, hip = Vector2(0, -50), hand = Vector2(-8, 32), claws = 190.0,
			far_hand = Vector2(8, 32), far_claws = 170.0, spread = 0.15, hair_flow = Vector2(-0.12, 1.12), hem = Vector2(-3, 14), flare = 0.55})
	var hovering := pose({airborne = true, scream = true, lean = 6.0, head = 14.0, hip = Vector2(0, -48), hand = Vector2(-27, -16), claws = -50.0,
			far_hand = Vector2(27, -16), far_claws = 50.0, spread = 0.45, hair_flow = Vector2(-0.58, -0.3), hem = Vector2(-4, 6), flare = 1.0})
	var diving := pose({airborne = true, scream = true, lean = 26.0, head = 22.0, hip = Vector2(-4, -42), hand = Vector2(12, 31), claws = 172.0,
			far_hand = Vector2(20, 27), far_claws = 160.0, spread = 0.2, hair_flow = Vector2(-0.5, -0.46), hem = Vector2(-16, -6), flare = 0.6})
	var impact := pose({scream = true, lean = 46.0, head = -14.0, hip = Vector2(-8, -27), hand = Vector2(10, 26), claws = 130.0,
			far_hand = Vector2(27, 20), far_claws = 110.0, spread = 0.5, hair_flow = Vector2(-0.6, -0.5), hem = Vector2(-5, -1), flare = 1.5})
	var spent := pose({lean = 48.0, head = 18.0, hip = Vector2(-8, -27), hand = Vector2(8, 27), claws = 120.0,
			far_hand = Vector2(22, 23), far_claws = 105.0, hair_flow = Vector2(-0.35, 0.75), hem = Vector2(-5, -1), flare = 1.35})

	# Saç kamçısı: başını geriye atar, saçını öne savurup yere vurur
	var reared := pose({scream = true, lean = -26.0, head = -22.0, hip = Vector2(-4, -46), hand = Vector2(-14, 18), claws = 200.0,
			far_hand = Vector2(18, 16), far_claws = 100.0, spread = 0.42, hair_flow = Vector2(-0.3, 0.3), hem = Vector2(8, -1), flare = 1.1})
	var whip := pose({scream = true, lean = 54.0, head = 26.0, hip = Vector2(-2, -34), hand = Vector2(14, 24), claws = 150.0,
			far_hand = Vector2(24, 18), far_claws = 130.0, spread = 0.4, hair_flow = Vector2(0.34, 0.45), hem = Vector2(-14, -1), flare = 1.35})
	# Hayalet atılışı: yere koşut süzülür, saçı ve eteği ardında uzar
	var coiled := pose({lean = -14.0, head = 8.0, hip = Vector2(-9, -42), hand = Vector2(-22, 2), claws = 250.0, far_hand = Vector2(-6, 10), far_claws = 220.0,
			spread = 0.35, hair_flow = Vector2(-0.3, 0.85), hem = Vector2(4, -1), flare = 0.9})
	var soaring := pose({scream = true, lean = 66.0, head = -34.0, hip = Vector2(-4, -44), hand = Vector2(30, 2), claws = 92.0, far_hand = Vector2(32, -6), far_claws = 84.0,
			spread = 0.4, hair_flow = Vector2(-0.7, 0.1), hem = Vector2(-36, -14), flare = 0.8})

	# Büyü, yara ve ölüm
	var curled := pose({lean = 40.0, head = 24.0, hip = Vector2(-5, -38), hand = Vector2(16, -2), claws = 30.0, far_hand = Vector2(17, -6), far_claws = -10.0,
			hair_flow = Vector2(-0.1, 1.0), hem = Vector2(-2, -1)})
	var calling := pose({scream = true, lean = -8.0, head = -14.0, hip = Vector2(-2, -48), hand = Vector2(-24, -20), claws = -40.0,
			far_hand = Vector2(25, -20), far_claws = 40.0, spread = 0.45, hair_flow = Vector2(-0.4, 0.72), hem = Vector2(0, -1), flare = 1.25})
	var struck := pose({scream = true, lean = -24.0, head = -18.0, hip = Vector2(-7, -43), hand = Vector2(17, 14), claws = 60.0,
			far_hand = Vector2(25, 4), far_claws = 50.0, spread = 0.45, hair_flow = Vector2(0.15, 0.95), hem = Vector2(9, -1)})
	var slumped := pose({lean = 44.0, head = 30.0, hip = Vector2(-6, -35), hand = Vector2(2, 33), claws = 185.0, far_hand = Vector2(8, 32), far_claws = 175.0,
			spread = 0.18, hair_flow = Vector2(0.06, 0.95), hem = Vector2(-2, -1), flare = 1.15})

	return {
		Idle = {fps = 7.0, loop = true, frames = waving(rest, 8, 1.5)},
		Chase = {fps = 8.0, loop = true, frames = waving(stalk, 8, 1.5)},
		Chase_move = {fps = 10.0, loop = true, frames = waving(glide, 8, 1.5)},
		claw_1_windup = _once(_tween([stalk, high], 5) + [pose({hand = high.hand + Vector2(-2, -1)}, high)]),
		claw_1_active = _once([cut, pose({hand = cut.hand + Vector2(-5, 6), claws = 145.0}, cut)]),
		claw_1_recovery = _once(_tween([pose({hand = Vector2(20, 22), claws = 160.0}, cut), low], 3)),
		claw_2_windup = _once(_tween([low, pose({hand = low.hand + Vector2(-3, -4), lean = 24.0}, low)], 4)),
		claw_2_active = _once([rake, pose({hand = rake.hand + Vector2(-6, -8), claws = 20.0}, rake)]),
		claw_2_recovery = _once(_tween([pose({hand = Vector2(18, -22), claws = 10.0}, rake), stalk], 5)),
		claw_3_windup = _once(_tween([rake, looming], 4) + [pose({hip = looming.hip + Vector2(-1, -1)}, looming)]),
		claw_3_active = _once([rend, pose({hand = rend.hand + Vector2(-5, 5), far_hand = rend.far_hand + Vector2(-5, 6)}, rend)]),
		claw_3_recovery = _once(_tween([pose({scream = false, hand = Vector2(18, 26), far_hand = Vector2(24, 20)}, rend), stalk], 6)),
		slam_windup = _once(_tween([stalk, crouch], 4)),
		slam_active = _once([pose({shock = 1.0}, impact)]),
		slam_recovery = _once([pose({shock = 1.5}, blend(impact, spent, 0.3)), pose({shock = 2.1}, blend(impact, spent, 0.7))]
				+ _tween([spent, pose({hip = spent.hip + Vector2(0, 1)}, spent)], 2) + _tween([spent, stalk], 4)),
		lash_windup = _once(_tween([stalk, reared], 5) + [pose({hip = reared.hip + Vector2(-1, -1)}, reared)]),
		lash_active = _once([pose({shock = 0.8}, whip)]),
		lash_recovery = _once(_tween([whip, pose({hip = whip.hip + Vector2(0, 1)}, whip)], 3) + _tween([whip, stalk], 4)),
		dash_windup = _once(_tween([stalk, coiled], 5) + [pose({hip = coiled.hip + Vector2(-1, 0)}, coiled)]),
		dash_active = _once(waving(soaring, 4, 1.0)),
		dash_recovery = _once(_tween([soaring, spent], 3) + _tween([spent, pose({hip = spent.hip + Vector2(0, 1)}, spent)], 3) + _tween([spent, stalk], 3)),
		Fade = _once(_tween([stalk, curled], 4) + _tween([curled, stalk], 4), 8.5),
		Slam_rise = {fps = 10.0, loop = true, frames = waving(rising, 4, 0.0)},
		Slam_hover = {fps = 12.0, loop = true, frames = waving(hovering, 6, 1.0)},
		Slam_drop = {fps = 14.0, loop = true, frames = waving(diving, 4, 0.0)},
		Teleport = _once(_tween([stalk, curled], 4) + _tween([curled, stalk], 4), 16.0),
		Summon = _once(_tween([curled, calling], 3) + _waved(calling, 5), 10.0),
		PhaseShift = _once(_tween([struck, curled], 3) + _tween([curled, curled], 5) + _tween([curled, curled], 2)
				+ _tween([curled, calling], 2) + _waved(calling, 4), 7.3),
		Hurt = _once([struck, pose({hip = struck.hip + Vector2(-2, 1)}, struck)] + _tween([struck, slumped], 3) + _tween([slumped, stalk], 2), 8.0),
		Stunned = {fps = 6.0, loop = true, frames = waving(slumped, 6, 1.0)},
		Dead = _once(_tween([struck, calling], 3) + _waved(calling, 3) + _tween([calling, slumped], 10), 7.0),
	}


func _once(frames: Array, fps := 8.0) -> Dictionary:
	for i in frames.size():
		frames[i] = pose({wave = frames[i].wave + i * 0.09}, frames[i])
	return {fps = fps, loop = false, frames = frames}


## İki poz arasını count kareye böler; ilk kare yoldadır, son kare hedefin kendisidir.
func _tween(ends: Array, count: int) -> Array:
	var frames := []
	for i in count:
		frames.append(blend(ends[0], ends[1], ease((i + 1.0) / count, 0.6)))
	return frames


func _waved(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var shake := 1.0 if i % 2 == 0 else -1.0
		frames.append(pose({wave = base.wave + i * 0.08, head = base.head + shake * 3.0, hip = base.hip + Vector2(shake * 0.5, 0)}, base))
	return frames


## Pozu yerinde tutup saçı ve eteği bir tam dalga boyunca oynatır; gövde hafifçe süzülür.
func waving(base: Dictionary, count: int, bob: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var rise := sin(phase * TAU) * bob
		frames.append(pose({
			wave = base.wave + phase, hip = base.hip + Vector2(0, rise),
			hand = base.hand + Vector2(0, -rise * 0.4), far_hand = base.far_hand + Vector2(0, rise * 0.4),
		}, base))
	return frames
