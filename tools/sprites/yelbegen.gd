extends "res://tools/sprites/rig.gd"
## Yelbegen: yedi yılan boyunlu dev. Sökülmüş bir ağaç gövdesini topuz gibi taşır.
## dead_heads içindeki başlar cansız sarkar; faz 2 sayfası (yelbegen_yarali) bununla üretilir.

const HEAD := [
	".....hH..............",
	"....hHH..hH..........",
	"...dhHH.hHH.dd.......",
	"..ddDDHdHHDDDdd......",
	".dDDDDDDDDDDDDDdd....",
	"dDDLDDDDDDkkkDDDDdd..",
	"dDLLDDDDDkeEEkDDDDDd.",
	"dDDLDDDDDDkkkDDDDnDDd",
	"dDDDDDDDDDDDDDDDDDDDd",
	"dDDDDDDkkkkkkkkkkkkk.",
	".dDDDDkdtDDtDDtDDtd..",
	".ddDDDDDDDDDDDDDDd...",
	"...ddDDDDDDDDDDdd....",
	".....dddddddddd......",
]
const ROAR := [
	".....hH..............",
	"....hHH..hH.....ddd..",
	"...dhHH.hHHdddddDDDd.",
	"..ddDDHdHHDDDDDDDnDDd",
	".dDDDDDDDDDkkkDDDDDDd",
	"dDDLDDDDDDkeEEkDDDDd.",
	"dDLLDDDDDDDkkkDDDDd..",
	"dDDLDDDDDkkkktkktkt..",
	"dDDDDDDDkkmmmmk.k.k..",
	"dDDDDDDkmmmMMmm......",
	".dDDDDDkmmMMmm.......",
	".dDDDDDkkmmmm..t..t..",
	"..dDDDDDkkmmmktDDtd..",
	"..ddDDDDDDkkDDDDDDd..",
	"....ddDDDDDDDDDDd....",
	".......ddddddddd.....",
]
const NAPE := Vector2(5, 8) ## Başın boyna oturan pikseli
const THIGH_LENGTH := 25.0
const SHIN_LENGTH := 24.0
const TRUNK_LENGTH := 38.0
const ARM_UPPER := 25.0
const ARM_LOWER := 25.0
const NECKS := 7
## Arkadan öne çizilme sırası: kenardakiler arkada kalır.
const ORDER: Array[int] = [0, 6, 2, 4, 1, 5, 3]
const LENGTHS: Array[float] = [34.0, 44.0, 38.0, 50.0, 40.0, 46.0, 33.0]

var dead_heads: Array[int] = []
var hide: Array[Color] = Palette.HIDE ## Deri; faz 2'de başka renk
var hide_far: Array[Color] = Palette.HIDE_FAR
var are_severed := false ## Ölü başlar hiç çizilmez, kısa kanlı boyun kalır
var scars := 0 ## Gövdedeki açık, kanayan yaralar (faz 2)

const BLOOD: Array[Color] = [Color("2a0408"), Color("7a0a12"), Color("c4141c"), Color("ff4a3c")]


func _init() -> void:
	zoom = 1.15 # OT-206: şekiller büyük çizilir, başlar bu boya göre çizilmiştir
	frame_size = Vector2i(268, 214)
	foot = Vector2(120, 206)
	surfaces = [[hide, &"scales"], [hide_far, &"scales"], [Palette.HIDE_DEAD, &"scales"], [Palette.FUR, &"hair"], [Palette.BARK, &"bark"]]
	# necks: boyunların ortak yönü (0 yukarı, 90 ileri), fan: yelpaze açıklığı, stretch: boy oranı.
	rest = {
		hip = Vector2(0, -45), lean = 12.0, near_foot = Vector2(-13, 0), far_foot = Vector2(14, 0), near_toe = 0.0, far_toe = 0.0,
		hand = Vector2(6, 40), far_hand = Vector2(24, 34), club = 112.0, wave = 0.0,
		necks = 22.0, fan = 112.0, stretch = 1.0, curl = 1.0, roar = false, asleep = false, shock = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	_leg(canvas, p, "far")
	_arm(canvas, p, "far")
	_neck(canvas, p, 0)
	_neck(canvas, p, 6)
	_torso(canvas, p)
	_leg(canvas, p, "near")
	_loincloth(canvas, p)
	for i: int in ORDER.slice(2):
		_neck(canvas, p, i)
	_shoulders(canvas, p)
	_arm(canvas, p, "near")
	if p.shock > 0.0:
		_rubble(canvas, p)


func _top(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -TRUNK_LENGTH).rotated(deg_to_rad(p.lean))


func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var near := side == "near"
	var skin := hide if near else hide_far
	var start: Vector2 = p.hip + (Vector2(-7, 2) if near else Vector2(8, 2))
	var lift := maxf(sin(deg_to_rad(p[side + "_toe"])), 0.0) * 9.0
	var end := reach(start, p[side + "_foot"] - Vector2(0, 6.0 + lift), THIGH_LENGTH + SHIN_LENGTH)
	var bend := joint(start, end, THIGH_LENGTH, SHIN_LENGTH, 1.0)
	canvas.merged([[start, bend, 12.0, 8.0], [bend, end, 8.2, 6.2]], skin, skin[0])
	canvas.ellipse(bend + Vector2(2, 0), Vector2(5, 5), skin)
	if scars > 0 and near:
		_gash(canvas, start + (bend - start) * 0.35 + Vector2(-6, 0), start + (bend - start) * 0.7 + Vector2(6, 0), 2.2, 7, p.wave)
	# Bilekte deri sargı
	var up := (bend - end).normalized()
	for i in 4:
		var at := end + up * (3.0 + i * 3.0)
		canvas.line(at - up.orthogonal() * 7.0, at + up.orthogonal() * 7.0, Palette.LEATHER[1 + i % 2], true)
	var toe_turn := deg_to_rad(p[side + "_toe"])
	canvas.merged([[end + Vector2(-3, 1), end + Vector2(11, 2.5).rotated(toe_turn), 5.6, 4.2]], skin, skin[0])
	for i in 3:
		var nail := end + Vector2(9.0 + i * 3.0, 4.0 - i * 0.5).rotated(toe_turn)
		canvas.line(nail, nail + Vector2(4, 1).rotated(toe_turn), Palette.BONE[2])


func _torso(canvas: Canvas, p: Dictionary) -> void:
	var top := _top(p)
	var turn := deg_to_rad(p.lean)
	var at := func(x: float, y: float) -> Vector2: return top + Vector2(x, y).rotated(turn)
	canvas.merged([
		[p.hip + Vector2(-1, 0), at.call(2, 22), 16.0, 18.5], [at.call(2, 22), at.call(0, 6), 18.5, 19.0],
		[at.call(-11, 3), at.call(12, 4), 11.0, 11.0],
	], hide, hide[0])
	# Göbek plakaları
	for i in 5:
		var y := 8.0 + i * 6.0
		var width := 8.5 - absf(i - 2.0) * 0.8
		canvas.cloth(PackedVector2Array([at.call(7, y), at.call(7 + width, y - 1), at.call(8 + width, y + 4), at.call(7, y + 5)]), Palette.BELLY)
	# Yara izleri ve benekler
	for i in 16:
		var x := -15.0 + fposmod(i * 7.3, 20.0)
		var y := 2.0 + fposmod(i * 11.7, 34.0)
		canvas.dot(at.call(x, y), hide[1 if i % 3 else 0], true)
		canvas.dot(at.call(x + 1.0, y), hide[1], true)
	for i in 3:
		canvas.line(at.call(-10 + i * 4, 14 + i), at.call(-4 + i * 4, 23 + i), hide[3], true)
	# Faz 2: gövdeyi boydan boya yaran açık yaralar, altlarından akan kan
	for i in scars:
		var y := 1.0 + i * 8.0
		var slant := -5.0 if i % 2 else 6.0
		_gash(canvas, at.call(-15.0 + (i % 3) * 3.0, y), at.call(3.0 + (i % 2) * 5.0, y + slant), 2.6, i, p.wave)


## Açık yara: kararmış kenar, kızıl et, içinde parlayan kan; alt kenarından damlayan ince yollar.
func _gash(canvas: Canvas, from: Vector2, to: Vector2, width: float, key: int, wave := 0.0) -> void:
	var middle := from.lerp(to, 0.5)
	canvas.merged([[from, middle, 0.6, width], [middle, to, width, 0.6]], BLOOD, BLOOD[0])
	canvas.line(from.lerp(to, 0.15), from.lerp(to, 0.85), BLOOD[2])
	canvas.line(from.lerp(to, 0.35) + Vector2(0, -0.6), from.lerp(to, 0.65) + Vector2(0, -0.6), BLOOD[3])
	for i in 4:
		var root := from.lerp(to, 0.2 + i * 0.2) + Vector2(0, width * 0.6)
		var length := 4.0 + fposmod(key * 5.3 + i * 3.9, 9.0)
		canvas.line(root, root + Vector2(0, length), BLOOD[1], true)
		var drop := fposmod(wave + i * 0.27 + key * 0.13, 1.0) * length
		canvas.dot(root + Vector2(0, drop), BLOOD[3], true)
		canvas.dot(root + Vector2(0, drop + 1.0), BLOOD[2], true)


func _loincloth(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var parts := []
	for i in 9:
		var t := i / 8.0
		var root := hip + Vector2(lerpf(-17.0, 17.0, t), 3)
		var swing := sin((p.wave + t * 0.7) * TAU) * 1.6
		parts.append([root, root + Vector2(swing + lerpf(-3.0, 3.0, t), 14.0 + (i % 3) * 4.0), 4.6, 1.2])
	canvas.merged(parts, Palette.FUR, Palette.FUR[0])
	canvas.merged([[hip + Vector2(-17, 2), hip + Vector2(18, 2), 3.4, 3.4]], Palette.LEATHER, Palette.LEATHER[0])
	# Kemerde kafatasları
	for x: float in [-9.0, 2.0, 12.0]:
		canvas.ellipse(hip + Vector2(x, 4), Vector2(3.4, 3.4), Palette.BONE)
		canvas.dot(hip + Vector2(x - 1.0, 4), Palette.OUTLINE)
		canvas.dot(hip + Vector2(x + 1.5, 4), Palette.OUTLINE)


## Boyunların dibini örten kürk.
func _shoulders(canvas: Canvas, p: Dictionary) -> void:
	var top := _top(p)
	var turn := deg_to_rad(p.lean)
	var parts := []
	for i in 11:
		var t := i / 10.0
		var root := top + Vector2(lerpf(-20.0, 19.0, t), -3.0 - sin(t * PI) * 4.0).rotated(turn)
		parts.append([root, root + Vector2(lerpf(-5.0, 4.0, t), 9.0 + (i * 5) % 4).rotated(turn), 5.0, 1.0])
	canvas.merged(parts, Palette.FUR, Palette.FUR[0])


func _neck(canvas: Canvas, p: Dictionary, i: int) -> void:
	var t := i / (NECKS - 1.0)
	var turn := deg_to_rad(p.lean)
	var root := _top(p) + Vector2(lerpf(-14.0, 15.0, t), -4.0 - sin(t * PI) * 3.0).rotated(turn)
	var is_dead := i in dead_heads
	var ripple := sin((p.wave + i * 0.37) * TAU)
	var angle: float = p.necks + lerpf(-0.5, 0.5, t) * p.fan + ripple * 4.0
	var length: float = LENGTHS[i] * p.stretch
	var curl: float = p.curl
	if is_dead:
		angle = 158.0 if t > 0.5 else -150.0
		length = 16.0 if are_severed else 30.0
		curl = 0.2
	var points := PackedVector2Array([root])
	var along := 0.0
	var direction := angle
	for j in 6:
		along = (j + 1.0) / 6.0
		# S kıvrımı: önce geriye, sonra öne.
		direction = angle + sin(along * PI * 1.5) * -34.0 * curl + ripple * 8.0 * along
		var next: Vector2 = points[-1] + blade_direction(direction) * length / 6.0
		if next.y > -7.0:
			next.y = -7.0
		points.append(next)
	var skin := hide if i in [1, 3, 5] else hide_far
	if is_dead:
		skin = Palette.HIDE_DEAD
	canvas.merged(chain_capsules(points, 6.4, 4.2), skin, skin[0])
	if scars > 0:
		if is_dead:
			# Cansız boynun kökü kesik; kan boyun boyunca süzülür.
			_gash(canvas, points[1] + Vector2(-5, -1), points[1] + Vector2(5, 1), 2.4, i, p.wave)
			canvas.line(points[2], points[5], BLOOD[2], true)
		elif i % 2 == 1:
			_gash(canvas, points[3] + Vector2(-4, -2), points[3] + Vector2(4, 2), 1.6, i, p.wave)
	if is_dead and are_severed:
		canvas.ellipse(points[-1], Vector2(5, 4), BLOOD)
		for drop in 3:
			canvas.line(points[-1] + Vector2(drop * 3 - 3, 2), points[-1] + Vector2(drop * 3 - 3, 8 + fposmod(p.wave * 8.0 + drop * 3.0, 7.0)), BLOOD[2])
		return
	for j in range(1, points.size() - 1):
		var side := (points[j + 1] - points[j]).normalized().orthogonal()
		var back := points[j] - side * -5.0
		canvas.line(back, back + side * 3.5 + Vector2(0, -1.5), Palette.BONE[1])
		canvas.line(points[j] - side * 3.0, points[j] - side * 1.0, Palette.BELLY[1], true)
	_head(canvas, p, points[-1], i, is_dead)


func _head(canvas: Canvas, p: Dictionary, at: Vector2, i: int, is_dead: bool) -> void:
	var skin := hide if i in [1, 3, 5] else hide_far
	var tilt: float = (p.necks - 22.0) * 0.45 + (i - 3) * 5.0 + sin((p.wave * 2.0 + i * 0.3) * TAU) * 3.0
	if is_dead:
		skin = Palette.HIDE_DEAD
		tilt = 78.0
	elif p.asleep:
		tilt = 14.0 + i * 3.0
	var open: bool = p.roar and not is_dead
	var eye: Color = Palette.AMBER[1]
	if is_dead or p.asleep:
		eye = skin[0]
	canvas.stamp(ROAR if open else HEAD, {
		d = skin[1], D = skin[2], L = skin[3], h = Palette.BONE[1], H = Palette.BONE[2], k = Palette.OUTLINE,
		e = eye, E = Palette.AMBER[2] if eye == Palette.AMBER[1] else eye, n = Palette.OUTLINE, t = Palette.BONE[3],
		m = Palette.CRIMSON[1], M = Palette.CRIMSON[2],
	}, at, NAPE, tilt)


func _arm(canvas: Canvas, p: Dictionary, side: String) -> void:
	var near := side == "near"
	var skin := hide if near else hide_far
	var start := _top(p) + (Vector2(-17, 7) if near else Vector2(17, 6)).rotated(deg_to_rad(p.lean))
	var hand := reach(start, start + (p.hand if near else p.far_hand), ARM_UPPER + ARM_LOWER)
	var elbow := joint(start, hand, ARM_UPPER, ARM_LOWER, -1.0)
	if near:
		_club(canvas, hand, p.club)
	canvas.merged([[start, elbow, 10.0, 7.0], [elbow, hand, 7.6, 5.2]], skin, skin[0])
	if scars > 0 and near:
		_gash(canvas, start.lerp(elbow, 0.45) + Vector2(-6, -2), start.lerp(elbow, 0.75) + Vector2(5, 2), 2.0, 11, p.wave)
	var down := (hand - elbow).normalized()
	for i in 3:
		var at := hand - down * (5.0 + i * 3.0)
		canvas.line(at - down.orthogonal() * 7.0, at + down.orthogonal() * 7.0, Palette.BRASS[2 - i % 2], true)
	canvas.ellipse(hand, Vector2(6, 6), skin)
	for i in 3:
		canvas.line(hand + Vector2(-3 + i * 3, -2), hand + Vector2(-2 + i * 3, 3), skin[1], true)


## Kökleriyle sökülmüş ağaç gövdesi; kökler vuran uçtadır.
func _club(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.orthogonal()
	var end := hand + direction * 50.0
	for i in 7:
		var root := end + direction * 5.0 + side * (-6.0 + i * 2.0)
		canvas.capsule(root, root + direction.rotated((i - 3) * 0.42) * (12.0 + (i * 3) % 5), 2.6, 0.7, Palette.BARK)
	canvas.merged([[hand - direction * 14.0, hand, 4.0, 4.6], [hand, end, 4.6, 9.5]], Palette.BARK, Palette.BARK[0])
	for i in 5:
		var offset := side * (-4.0 + i * 2.0)
		canvas.line(hand + direction * (6.0 + i * 3) + offset * 0.7, end + offset * 1.4, Palette.BARK[1 if i % 2 else 0], true)
	for i in 10:
		canvas.dot(hand + direction * (18.0 + i * 3.0) - side * (5.0 + i * 0.25), Palette.FOREST[2 + i % 2], true)


## Topuzun indiği yerde kalkan toprak.
func _rubble(canvas: Canvas, p: Dictionary) -> void:
	var middle := 76.0
	for i in 9:
		var side := (i - 4.0) / 4.0
		var height: float = (16.0 - absf(side) * 8.0) * (1.6 - p.shock * 0.6) + (i % 3) * 3.0
		if height > 2.0:
			var root := Vector2(middle + side * 22.0 * p.shock, 0)
			canvas.capsule(root, root + Vector2(side * 7.0, -height), 3.4, 1.0, Palette.BARK)


func animations() -> Dictionary:
	var ready := pose({})
	var asleep := pose({asleep = true, hip = Vector2(-6, -24), lean = 42.0, near_foot = Vector2(-18, 0), far_foot = Vector2(12, 0),
			hand = Vector2(6, 30), far_hand = Vector2(16, 24), club = 96.0, necks = 112.0, fan = 70.0, stretch = 0.8, curl = 0.5})
	var roaring := pose({roar = true, hip = Vector2(-3, -47), lean = -4.0, hand = Vector2(-24, 32), club = 205.0, far_hand = Vector2(36, 8),
			necks = 14.0, fan = 150.0, stretch = 1.02})
	# Isırık: önce geri çekilen, sonra hep birden uzanan boyunlar.
	var coiled := pose({hip = Vector2(-7, -44), lean = -2.0, hand = Vector2(-18, 36), club = 200.0, necks = -22.0, fan = 100.0, stretch = 0.82, curl = 1.8})
	var snap := pose({roar = true, hip = Vector2(9, -40), lean = 33.0, far_foot = Vector2(24, 0), hand = Vector2(-22, 34), club = 215.0, far_hand = Vector2(4, 42),
			necks = 120.0, fan = 46.0, stretch = 1.35, curl = 0.25})
	var shut := pose({roar = false, stretch = 1.22, necks = 116.0}, snap)
	var low_coil := pose({hip = Vector2(0, -40), lean = 20.0, far_foot = Vector2(20, 0), hand = Vector2(-18, 36), club = 205.0, necks = 30.0, fan = 80.0, stretch = 0.75, curl = 1.9})
	# Topuz
	var lifted := pose({hip = Vector2(-6, -46), lean = -10.0, hand = Vector2(-6, -40), club = -38.0, far_hand = Vector2(-18, -36), necks = 52.0, fan = 84.0, stretch = 0.85})
	var smash := pose({roar = true, hip = Vector2(9, -35), lean = 44.0, far_foot = Vector2(26, 0), near_foot = Vector2(-18, 0), hand = Vector2(40, 34), club = 118.0,
			far_hand = Vector2(20, 34), necks = 40.0, fan = 120.0, stretch = 0.9})
	var stuck := pose({roar = false, necks = 70.0, fan = 90.0, stretch = 0.85, hip = Vector2(9, -34)}, smash)
	# Savurma: topuz geride alçalır, yere yakın bir yay çizer (üstünden zıplanır).
	var cocked := pose({hip = Vector2(-8, -40), lean = 6.0, near_foot = Vector2(-20, 0), far_foot = Vector2(16, 0), hand = Vector2(-26, 22), club = 228.0,
			far_hand = Vector2(22, 22), necks = 40.0, fan = 84.0, stretch = 0.85, curl = 1.5})
	var swung := pose({roar = true, hip = Vector2(9, -33), lean = 42.0, near_foot = Vector2(-18, 0), far_foot = Vector2(26, 0), hand = Vector2(34, 36), club = 104.0,
			far_hand = Vector2(-10, 34), necks = 44.0, fan = 100.0, stretch = 0.95})
	# Koşu
	var lowered := pose({hip = Vector2(-4, -38), lean = 40.0, hand = Vector2(-26, 28), club = 235.0, far_hand = Vector2(20, 26), necks = 64.0, fan = 66.0, stretch = 0.8, curl = 1.4})
	var running := pose({roar = true, hip = Vector2(4, -41), lean = 42.0, hand = Vector2(-28, 22), club = 245.0, far_hand = Vector2(26, 20), necks = 78.0, fan = 60.0, stretch = 1.0})
	var crashed := pose({hip = Vector2(-8, -36), lean = -16.0, hand = Vector2(-14, 40), club = 170.0, far_hand = Vector2(26, 24), necks = -20.0, fan = 130.0, stretch = 0.8})
	# Ay yutma ve yara
	var gulping := pose({roar = true, hip = Vector2(-4, -48), lean = -14.0, hand = Vector2(-26, 26), club = 203.0, far_hand = Vector2(38, -8), necks = 4.0, fan = 88.0, stretch = 1.12, curl = 0.35})
	var struck := pose({roar = true, hip = Vector2(-9, -43), lean = -16.0, hand = Vector2(-20, 34), club = 190.0, far_hand = Vector2(30, 6), necks = -30.0, fan = 150.0, stretch = 0.9})
	var kneeling := pose({hip = Vector2(-4, -25), lean = 34.0, near_foot = Vector2(-26, 0), far_foot = Vector2(18, 0), hand = Vector2(14, 38), club = 92.0, far_hand = Vector2(22, 40),
			necks = 108.0, fan = 84.0, stretch = 0.85, curl = 0.4})
	var fallen := pose({asleep = true, lean = 56.0, hip = Vector2(-4, -20), necks = 120.0, stretch = 0.9}, kneeling)
	# Yer yaran: topuz iki elle göğe; boyun yağmuru: boyunlar yukarı uzanır; ay soluğu: başlar öne gerilir
	var heaved := pose({hip = Vector2(-5, -45), lean = -18.0, hand = Vector2(-4, -36), club = -34.0, far_hand = Vector2(-16, -36), necks = -18.0, fan = 150.0, stretch = 0.95, roar = true})
	var split := pose({shock = 1.6, hip = Vector2(12, -29), lean = 54.0, hand = Vector2(36, 36), far_hand = Vector2(24, 38), necks = 34.0, fan = 130.0}, smash)
	var raised := pose({hip = Vector2(-2, -44), lean = 4.0, hand = Vector2(-20, 34), club = 200.0, far_hand = Vector2(26, 34), necks = 0.0, fan = 40.0, stretch = 1.5, curl = 0.5})
	var spewing := pose({roar = true, hip = Vector2(2, -40), lean = 24.0, far_foot = Vector2(20, 0), hand = Vector2(-20, 32), club = 210.0, far_hand = Vector2(26, 30), necks = 62.0, fan = 40.0, stretch = 0.95, curl = 0.6})
	return {
		crush_windup = _once(_tween(ready, kneeling, 1) + _tween(ready, heaved, 4) + _waved(heaved, 4)),
		crush_active = _once([split]),
		crush_recovery = _once([pose({shock = 1.8}, split), pose({shock = 0.0, roar = false}, split)] + _breathe(pose({shock = 0.0, roar = false}, split), 3, 1.0) + _tween(split, ready, 2)),
		Strike = _once(_tween(ready, raised, 3) + _breathe(raised, 10, 1.6) + _tween(raised, kneeling, 3) + _breathe(kneeling, 6, 1.0), 6.5),
		MoonBreath = _once(_tween(ready, gulping, 4) + _waved(gulping, 2) + _tween(gulping, spewing, 2), 7.5),
		MoonSpew = {fps = 9.0, loop = true, frames = _waved(spewing, 6)},
		Idle = {fps = 4.0, loop = true, frames = _breathe(asleep, 6, 1.0)},
		Rise = _once([asleep] + _tween(asleep, ready, 3) + _tween(ready, roaring, 2) + _waved(roaring, 2), 5.5),
		Chase = {fps = 6.0, loop = true, frames = _breathe(ready, 6, 1.2)},
		Chase_move = {fps = 8.0, loop = true, frames = _walk(ready, 8, 17.0, 9.0)},
		bite_1_windup = _once(_tween(ready, coiled, 4)),
		bite_1_active = _once([snap, shut]),
		bite_1_recovery = _once(_tween(shut, low_coil, 2)),
		bite_2_windup = _once(_tween(low_coil, pose({curl = 2.2, stretch = 0.7, hip = Vector2(-2, -41)}, low_coil), 3)),
		bite_2_active = _once([pose({necks = 130.0, fan = 36.0}, snap), pose({necks = 126.0, fan = 36.0}, shut)]),
		bite_2_recovery = _once(_tween(shut, ready, 4)),
		pound_windup = _once(_tween(ready, lifted, 4) + [pose({hip = lifted.hip + Vector2(-1, -1), club = -48.0}, lifted)]),
		pound_active = _once([pose({shock = 1.0}, smash)]),
		pound_recovery = _once([pose({shock = 1.5}, smash), pose({shock = 1.8}, stuck)] + _breathe(stuck, 2, 1.0) + _tween(stuck, ready, 2)),
		sweep_windup = _once(_tween(ready, cocked, 4) + [pose({hip = cocked.hip + Vector2(-1, 1)}, cocked)]),
		sweep_active = _once([pose({hand = Vector2(6, 42), club = 120.0, lean = 20.0}, swung), swung]),
		sweep_recovery = _once([pose({roar = false, hand = Vector2(30, 26), club = 96.0}, swung)] + _tween(swung, ready, 4)),
		charge_windup = _once(_tween(ready, lowered, 3) + [pose({near_foot = Vector2(-20, -5), near_toe = 30.0}, lowered), lowered]),
		charge_active = {fps = 11.0, loop = true, frames = _walk(running, 6, 25.0, 13.0)},
		charge_recovery = _once(_tween(running, crashed, 1) + _waved(crashed, 3) + _tween(crashed, ready, 2)),
		Devour = {fps = 7.0, loop = true, frames = _breathe(gulping, 6, 2.0)},
		PhaseShift = _once([struck] + _tween(struck, kneeling, 3) + _waved(kneeling, 2) + _tween(kneeling, roaring, 2) + _waved(roaring, 14), 5.2),
		Breathless = {fps = 5.0, loop = true, frames = _breathe(kneeling, 6, 1.0)},
		Hurt = _once([struck, pose({hip = struck.hip + Vector2(-2, 1)}, struck)] + _tween(struck, ready, 3), 7.0),
		Stunned = {fps = 5.0, loop = true, frames = _breathe(kneeling, 6, 1.0)},
		Dead = _once([struck] + _tween(struck, kneeling, 2) + _tween(kneeling, fallen, 2) + [fallen, fallen, fallen], 3.2),
	}


func _once(frames: Array, fps := 8.0) -> Dictionary:
	for i in frames.size():
		frames[i] = pose({wave = frames[i].wave + i * 0.06}, frames[i])
	return {fps = fps, loop = false, frames = frames}


func _tween(from: Dictionary, to: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		frames.append(blend(from, to, ease((i + 1.0) / count, 0.6)))
	return frames


func _waved(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		frames.append(pose({wave = base.wave + i * 0.17, hip = base.hip + Vector2(1.0 if i % 2 else -1.0, 0)}, base))
	return frames


func _breathe(base: Dictionary, count: int, depth: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		frames.append(pose({wave = base.wave + phase, hip = base.hip + Vector2(0, sin(phase * TAU) * depth), lean = base.lean + sin(phase * TAU) * depth}, base))
	return frames


func _walk(base: Dictionary, count: int, stride: float, lift: float) -> Array:
	var frames := []
	for i in count:
		var phase := i / float(count)
		var near := _foot(phase, stride, lift, 0.58)
		var far := _foot(fposmod(phase + 0.5, 1.0), stride, lift, 0.58)
		frames.append(pose({
			wave = base.wave + phase, near_foot = Vector2(near.x, near.y), near_toe = near.z * 0.6, far_foot = Vector2(far.x, far.y), far_toe = far.z * 0.6,
			hip = base.hip + Vector2(0, 1.8 * cos(phase * TAU * 2.0)), hand = base.hand + Vector2(-cos(phase * TAU) * 6.0, 0),
			far_hand = base.far_hand + Vector2(cos(phase * TAU) * 7.0, 0),
		}, base))
	return frames
