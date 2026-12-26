extends "res://tools/sprites/rig.gd"
## Tepegöz: çobanla peri kızının oğlu, tepesinde tek gözü olan dev (Dede Korkut, Ergin s.104–105).
## Ceset tenli, kambur, omuzları başından yüksek; kolları yere değer. Alnını baştan başa kaplayan tek göz kanlıdır.
## Sırtında yediği koyunların postu, boynunda insan kafatasları, parmağında peri anasının yüzüğü (OT-23).
## Göz ayaktayken yüksektedir: dev eğilince (yumruk, yakalama, sıçrayış, sersemleme) erişilecek yere iner.
## blind verilirse kızgın şiş gözünde kırılıp kalmıştır (faz 2, tepegoz_kor).

const OGRE: Array[Color] = [Color("17131a"), Color("433e45"), Color("757070"), Color("b0a898")]
const OGRE_FAR: Array[Color] = [Color("110e15"), Color("2e2a33"), Color("4e494f"), Color("736c6b")]
const SCAR := Color("7c3436")
const FLEECE: Array[Color] = [Color("231c18"), Color("574a3c"), Color("93826a"), Color("cdbd9b")]
const MANE: Array[Color] = [Color("08070b"), Color("17131a"), Color("2a222a"), Color("463a3f")]
const IRON: Array[Color] = [Color("101118"), Color("2b2d38"), Color("4d505e"), Color("868b98")]
const ROCK: Array[Color] = [Color("120d0a"), Color("443423"), Color("7a6140"), Color("b89a68")]

const THIGH_LENGTH := 22.0
const SHIN_LENGTH := 21.0
const TRUNK := 42.0
const ARM_UPPER := 30.0
const ARM_LOWER := 31.0

var blind := false


func _init() -> void:
	frame_size = Vector2i(360, 264)
	foot = Vector2(156, 256)
	zoom = 1.65
	surfaces = [[[OGRE[0], OGRE[1], OGRE[1], OGRE[2]], &"flesh"], [OGRE, &"flesh"], [OGRE_FAR, &"flesh"], [FLEECE, &"hair"], [MANE, &"hair"], [ROCK, &"bark"]]
	glow_colors = [Palette.AMBER[1], Palette.AMBER[2], Color("fff0b0")]
	# head: başın gövdeye göre eğimi (derece, + öne eğer). eye: göz açıklığı. grip: elin tuttuğu (throw, eye).
	# jaw: çenenin açıklığı. stake: göze saplı şiş (faz geçişi). prey: ağzına götürdüğü elde av.
	rest = {
		hip = Vector2(-4, -42), lean = 40.0, head = -34.0, eye = 1.0, jaw = 0.15, look = 0.0,
		near_foot = Vector2(-16, 0), far_foot = Vector2(13, 0), near_toe = 0.0, far_toe = 0.0,
		hand = Vector2(-2, 56), far_hand = Vector2(12, 50), grip = "", rock_at = Vector2.ZERO, wave = 0.0, stake = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	_arm(canvas, p, "far")
	_leg(canvas, p, "far")
	_cloak(canvas, p)
	_torso(canvas, p)
	_leg(canvas, p, "near")
	_belt(canvas, p)
	_head(canvas, p)
	_arm(canvas, p, "near")
	_shoulder_pelt(canvas, p)
	if p.grip == "throw":
		_rock(canvas, p.rock_at)


func _top(p: Dictionary) -> Vector2:
	return p.hip + Vector2(0, -TRUNK).rotated(deg_to_rad(p.lean))


func _rotated(p: Dictionary, x: float, y: float) -> Vector2:
	return _top(p) + Vector2(x, y).rotated(deg_to_rad(p.lean))


func _neck(p: Dictionary) -> Vector2:
	return _rotated(p, 13, 1)


func _turn(p: Dictionary) -> float:
	return deg_to_rad(p.lean + p.head)


func noise(x: float, salt: float) -> float:
	return fposmod(sin(x * 127.1 + salt * 311.7) * 43758.5453, 1.0)


## Gözün karedeki yeri; oyun kodu bölge eşiklerini buna göre seçer.
func eye_point(p: Dictionary) -> Vector2:
	return _neck(p) + Vector2(11, -14).rotated(_turn(p))


func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var near := side == "near"
	var skin := OGRE if near else OGRE_FAR
	var start: Vector2 = p.hip + (Vector2(-6, 2) if near else Vector2(8, 2))
	var lift := maxf(sin(deg_to_rad(p[side + "_toe"])), 0.0) * 8.0
	var end := reach(start, p[side + "_foot"] - Vector2(0, 5.0 + lift), THIGH_LENGTH + SHIN_LENGTH)
	var bend := joint(start, end, THIGH_LENGTH, SHIN_LENGTH, 1.0)
	canvas.merged([[start, bend, 12.5, 8.0], [bend, end, 8.6, 6.4]], skin, skin[0])
	canvas.ellipse(bend + Vector2(2, 0), Vector2(5, 5), skin)
	canvas.line(start + Vector2(4, 6), bend + Vector2(3, -5), skin[1], true)
	var toe_turn := deg_to_rad(p[side + "_toe"])
	canvas.merged([[end + Vector2(-6, 1), end + Vector2(12, 3).rotated(toe_turn), 6.2, 4.4]], skin, skin[0])
	for i in 4:
		var nail := end + Vector2(9.0 + i * 2.6, 5.0 - i * 0.6).rotated(toe_turn)
		canvas.capsule(nail, nail + Vector2(3, 1).rotated(toe_turn), 1.3, 0.5, Palette.BONE)
	# Bileğinde kopmuş demir bukağı
	var up := (bend - end).normalized()
	canvas.capsule(end + up * 5.0 - up.orthogonal() * 6.0, end + up * 5.0 + up.orthogonal() * 6.0, 2.2, 2.2, IRON)
	if near:
		for i in 4:
			canvas.ellipse(end + Vector2(-8.0 - i * 3.0, -1.0 + i * 1.6), Vector2(1.6, 1.2), IRON)


## Sırtından sarkan is karası yele ve postlar; gövdenin gerisinde dalgalanır.
func _cloak(canvas: Canvas, p: Dictionary) -> void:
	var parts := []
	for i in 9:
		var t := i / 8.0
		var root := _rotated(p, -18.0 + t * 8.0, 4.0 + t * 30.0)
		var swing := sin((p.wave + t * 0.7) * TAU) * 2.0
		parts.append([root, root + Vector2(-13.0 + swing - t * 2.0, 15.0 + (i % 3) * 5.0), 7.0, 1.4])
	canvas.merged(parts, MANE, MANE[0])


func _torso(canvas: Canvas, p: Dictionary) -> void:
	canvas.merged([
		[p.hip + Vector2(-1, -3), _rotated(p, 3, 25), 16.0, 18.0],
		[_rotated(p, 3, 25), _rotated(p, 0, 8), 18.0, 21.0],
		[_rotated(p, -13, 3), _rotated(p, 9, 7), 15.0, 13.0],
	], OGRE, OGRE[0])
	# Kamburu: sırt omurunun dişleri deriyi yarmış
	canvas.ellipse(_rotated(p, -11, 3), Vector2(14, 13), OGRE)
	for i in 6:
		var at := _rotated(p, -23.0 + i * 1.4, -6.0 + i * 7.0)
		canvas.capsule(at + Vector2(3, 1), at + Vector2(-5, -4).rotated(deg_to_rad(p.lean - 30.0)), 2.6, 0.6, Palette.BONE)
	# Çıkık kaburgalar ve çökük karın
	for i in 5:
		canvas.line(_rotated(p, 5, 9 + i * 5), _rotated(p, 15 - i, 12 + i * 5), OGRE[1], true)
		canvas.line(_rotated(p, 5, 10 + i * 5), _rotated(p, 15 - i, 13 + i * 5), OGRE[0], true)
	canvas.ellipse(_rotated(p, 10, 33), Vector2(6, 7), [OGRE[0], OGRE[1], OGRE[1], OGRE[2]])
	for i in 22:
		canvas.dot(_rotated(p, -22.0 + noise(i, 5.0) * 34.0, -4.0 + noise(i, 6.0) * 38.0), OGRE[3 if i % 3 == 0 else 1], true)
	# Dikilmiş eski yara
	canvas.line(_rotated(p, -8, 12), _rotated(p, 2, 30), SCAR, true)
	for i in 5:
		canvas.line(_rotated(p, -9 + i * 2, 14 + i * 4), _rotated(p, -4 + i * 2, 12 + i * 4), OGRE[0], true)


func _belt(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var parts := []
	for i in 9:
		var t := i / 8.0
		var root := hip + Vector2(lerpf(-18.0, 18.0, t), 1)
		var swing := sin((p.wave + t * 0.8) * TAU) * 1.4
		parts.append([root, root + Vector2(swing + lerpf(-3.0, 3.0, t), 13.0 + (i * 5 % 4) * 3.0), 5.0, 1.6])
	canvas.merged(parts, FLEECE, FLEECE[0])
	for i in 14:
		canvas.dot(hip + Vector2(-17.0 + i * 2.6, 4.0 + (i * 7 % 5) * 2.6), FLEECE[3 if i % 3 else 1], true)
	canvas.merged([[hip + Vector2(-19, 0), hip + Vector2(19, 0), 3.0, 3.0]], Palette.LEATHER, Palette.LEATHER[0])
	# Kuşağında insan kafatasları
	for i in 3:
		var at := hip + Vector2(-10.0 + i * 11.0, 6.0 + sin((p.wave + i * 0.3) * TAU) * 0.8)
		canvas.ellipse(at, Vector2(4.2, 4.0), Palette.BONE)
		canvas.ellipse(at + Vector2(1, 4), Vector2(2.6, 1.8), Palette.BONE)
		canvas.dot(at + Vector2(-1, 0), Palette.OUTLINE)
		canvas.dot(at + Vector2(2, 0), Palette.OUTLINE)


## Omzunda ve ensesinde yün yün post, aralarında koç boynuzu.
func _shoulder_pelt(canvas: Canvas, p: Dictionary) -> void:
	var parts := []
	for i in 8:
		var t := i / 7.0
		var root := _rotated(p, -22.0 + t * 27.0, -8.0 + absf(t - 0.4) * 8.0)
		parts.append([root, root + Vector2(-4.0 + t * 4.0 + sin((p.wave + t) * TAU), 11.0 + (i * 5 % 3) * 5.0), 6.6, 1.6])
	canvas.merged(parts, FLEECE, FLEECE[0])
	for i in 14:
		canvas.dot(_rotated(p, -20.0 + i * 2.0, -10.0 + (i * 5 % 4) * 3.0), FLEECE[3 if i % 2 else 1], true)
	# Omzuna geçirdiği koç kafatası, iki kıvrık boynuzuyla
	for side: float in [1.0, -1.0]:
		var from := _rotated(p, -19.0 + side * 3.0, -12)
		for i in 13 if side < 0.0 else 9:
			var to := from + Vector2(side * (3.6 if side < 0.0 else 2.9), -3.2).rotated(side * i * 0.5)
			canvas.capsule(from, to, 4.0 - i * 0.22, 3.8 - i * 0.22, Palette.BONE)
			from = to
	var skull := _rotated(p, -18, -9)
	canvas.ellipse(skull, Vector2(6, 5.5), Palette.BONE)
	canvas.merged([[skull + Vector2(1, 3), skull + Vector2(4, 11), 4.0, 2.4]], Palette.BONE, Palette.BONE[0])
	canvas.dot(skull + Vector2(-2, 1), Palette.OUTLINE)
	canvas.dot(skull + Vector2(4, 1), Palette.OUTLINE)


func _head(canvas: Canvas, p: Dictionary) -> void:
	var neck := _neck(p)
	var turn := _turn(p)
	var at := func(x: float, y: float) -> Vector2: return neck + Vector2(x, y).rotated(turn)
	# Yele: enseden dökülür
	var strands := []
	for i in 6:
		var sway := sin((p.wave + i * 0.15) * TAU) * 1.6
		strands.append([at.call(-3.0 - i * 1.2, -17.0 + i * 4.0), at.call(-14.0 - i + sway, -8.0 + i * 5.0), 5.0, 1.4])
	canvas.merged(strands, MANE, MANE[0])
	canvas.merged([[_rotated(p, 4, 6), at.call(2, -4), 12.0, 11.0]], OGRE, OGRE[0])
	# Alt çene: koca, öne çıkık, dişlek
	var drop: float = p.jaw * 9.0
	canvas.merged([[at.call(2, 3 + drop * 0.5), at.call(15, 6 + drop), 6.0, 5.0]], OGRE, OGRE[0])
	if drop > 2.0:
		canvas.merged([[at.call(6, 1 + drop * 0.3), at.call(17, 1 + drop * 0.5), drop * 0.55, drop * 0.5]], [Color("1a0508"), Color("3d0a10"), Color("5c1218"), Color("7d1c20")], Palette.OUTLINE)
	# Kafatası: alnı öne taşan koca kubbe
	canvas.ellipse(at.call(4, -14), Vector2(15, 14), OGRE)
	canvas.ellipse(at.call(11, -3), Vector2(9, 6), OGRE)
	# Yırtık burun
	canvas.ellipse(at.call(18, -4), Vector2(2.6, 3.0), [OGRE[0], OGRE[0], OGRE[1], OGRE[1]])
	# Üst dişler ve alttan çıkan yaban domuzu azıları
	for i in 5:
		canvas.capsule(at.call(6 + i * 2.8, 1), at.call(6.4 + i * 2.8, 4.0 + (i % 2) * 1.6), 1.3, 0.5, Palette.BONE)
	for x: float in [7.0, 17.0]:
		canvas.capsule(at.call(x, 4 + drop), at.call(x + 2.0, -5 + drop * 0.7), 2.0, 0.6, Palette.BONE)
	# Salya ve kan
	for i in 3:
		canvas.line(at.call(9 + i * 3, 6 + drop), at.call(9 + i * 3, 6 + drop) + Vector2(0, 4 + (i * 3 + int(p.wave * 6.0)) % 4), Palette.CRIMSON[1 + i % 2])
	# Yarılmış kulak
	canvas.merged([[at.call(-7, -8), at.call(-15, -13), 3.4, 1.2]], OGRE_FAR, OGRE[0])
	_eye(canvas, p, at, turn)


func _eye(canvas: Canvas, p: Dictionary, at: Callable, _turned: float) -> void:
	var center: Vector2 = at.call(11, -14)
	if blind:
		_scarred_lid(canvas, p, at)
		return
	canvas.ellipse(center, Vector2(10.5, 9.5), [OGRE[0], OGRE[1], OGRE[1], OGRE[2]])
	var open: float = p.eye
	if open <= 0.1:
		canvas.line(at.call(2, -13), at.call(20, -13), OGRE[0])
		canvas.line(at.call(3, -12), at.call(19, -12), OGRE[0])
		return
	canvas.ellipse(center, Vector2(9.0, 8.0 * open), [Palette.BONE[1], Palette.BONE[2], Palette.BONE[3], Palette.BONE[3]])
	# Kanlı damarlar
	for i in 8:
		var way := Vector2.from_angle(i * TAU / 8.0 + 0.3)
		canvas.line(center + way * Vector2(8.0, 7.0 * open), center + way.rotated(0.25) * Vector2(5.0, 4.4 * open), Palette.CRIMSON[2], true)
	var iris: Vector2 = center + Vector2(2.4, p.look).rotated(0.0)
	canvas.ellipse(iris, Vector2(4.8, 4.8 * minf(open * 1.1, 1.0)), [Palette.AMBER[0], Palette.AMBER[1], Palette.AMBER[1], Palette.AMBER[2]])
	canvas.line(iris + Vector2(0, -3.4 * open), iris + Vector2(0, 3.4 * open), Palette.OUTLINE)
	canvas.line(iris + Vector2(1, -2.0 * open), iris + Vector2(1, 2.0 * open), Palette.OUTLINE)
	canvas.dot(iris + Vector2(-2, -2), Color("fff0b0"))
	# Ağır kaş: öfkeyle çatık
	var lid := 9.0 * open
	canvas.merged([[at.call(1, -15.0 - lid * 0.75), at.call(20, -12.5 - lid * 0.7), 3.0, 2.4]], OGRE, OGRE[0])
	if p.stake > 0.0:
		canvas.ellipse(center, Vector2(5, 4), [Palette.EMBER[0], Palette.EMBER[1], Palette.EMBER[2], Palette.EMBER[2]])
		for i in 4:
			canvas.line(center + Vector2(-4 + i * 3, 5), center + Vector2(-5 + i * 3, 14 + i % 2 * 5), Palette.CRIMSON[2])


## Dağlanmış göz: kapak bir daha açılmaz, üstünden çapraz kızıl bir çizik iner (OT-143).
func _scarred_lid(canvas: Canvas, p: Dictionary, at: Callable) -> void:
	canvas.ellipse(at.call(11, -14), Vector2(10.5, 9.5), [OGRE[0], OGRE[1], OGRE[1], OGRE[2]])
	canvas.ellipse(at.call(11, -14.5), Vector2(8.6, 7.4), OGRE)
	# Kapalı kapağın kıvrımı, büzülmüş derisi
	for i in 17:
		var t := i / 16.0
		var fold: float = sin(t * PI) * 3.4
		canvas.dot(at.call(3.0 + t * 16.0, -13.0 + fold), Palette.OUTLINE)
		canvas.dot(at.call(3.0 + t * 16.0, -12.0 + fold), OGRE[0])
	for x: float in [6.0, 10.0, 14.0]:
		canvas.line(at.call(x, -9.0), at.call(x - 1.0, -6.4), OGRE[0], true)
	canvas.merged([[at.call(0, -21.0), at.call(20, -19.5), 3.0, 2.4]], OGRE, OGRE[0])
	# Çizik: kaşı da yarar; ortası taze, kenarı yanık
	var from_brow: Vector2 = at.call(15.5, -21.5)
	var to_cheek: Vector2 = at.call(5.5, -6.5)
	var across := (to_cheek - from_brow).normalized().orthogonal()
	for i in 45:
		var t := i / 44.0
		var on := from_brow.lerp(to_cheek, t) + across * sin(t * PI) * 1.2
		var width := sin(t * PI) * 0.9
		canvas.line(on - across * (width + 0.7), on + across * (width + 0.7), Color("3d0a10"))
		canvas.line(on - across * width * 0.6, on + across * width * 0.6, Palette.CRIMSON[3 if t > 0.25 and t < 0.75 else 2])
	# Altından süzülen kan
	for i in 3:
		var drip: Vector2 = at.call(4.0 + i * 3.0, -5.0)
		canvas.line(drip, drip + Vector2(0, 5 + (i * 3 + int(p.wave * 6.0)) % 4), Palette.CRIMSON[1 + i % 2], true)


func _arm(canvas: Canvas, p: Dictionary, side: String) -> void:
	var near := side == "near"
	var skin := OGRE if near else OGRE_FAR
	var start := _rotated(p, -4, 8) if near else _rotated(p, 10, 8)
	var hand := reach(start, start + (p.hand if near else p.far_hand), ARM_UPPER + ARM_LOWER)
	var elbow := joint(start, hand, ARM_UPPER, ARM_LOWER, -1.0)
	canvas.merged([[start, elbow, 10.5, 7.0], [elbow, elbow.lerp(hand, 0.45), 8.0, 9.0], [elbow.lerp(hand, 0.45), hand, 9.0, 6.0]], skin, skin[0])
	canvas.line(start + Vector2(3, 5), start.lerp(elbow, 0.8) + Vector2(3, 0), skin[1], true)
	# Omuz başı ve pazı: kasın altına düşen gölge
	var across := (elbow - start).normalized().orthogonal()
	for i in 9:
		var t := i / 8.0
		canvas.dot(start.lerp(elbow, 0.42 + sin(t * PI) * 0.12) + across * lerpf(-8.0, 7.0, t), skin[0], true)
		canvas.dot(start.lerp(elbow, 0.46 + sin(t * PI) * 0.12) + across * lerpf(-8.0, 7.0, t), skin[1], true)
	# Siğil, damar ve eski kesikler
	for i in 9:
		var spot := start.lerp(elbow, noise(i, 1.0)) if i < 5 else elbow.lerp(hand, noise(i, 1.0) * 0.8)
		canvas.dot(spot + Vector2((noise(i, 2.0) - 0.5) * 11.0, (noise(i, 3.0) - 0.5) * 9.0), skin[3 if i % 3 == 0 else 1], true)
	canvas.line(elbow + Vector2(-4, 3), elbow.lerp(hand, 0.6) + Vector2(-3, 0), skin[0], true)
	canvas.line(elbow.lerp(hand, 0.2) + Vector2(1, -5), elbow.lerp(hand, 0.35) + Vector2(5, 4), SCAR, true)
	# Bileğinde koparılmış zincir
	var along := (hand - elbow).normalized()
	var wrist := hand - along * 8.0
	canvas.capsule(wrist - along.orthogonal() * 7.0, wrist + along.orthogonal() * 7.0, 2.6, 2.6, IRON)
	for i in 4:
		canvas.ellipse(wrist + Vector2(-5.0 + sin((p.wave + i * 0.2) * TAU), 4.0 + i * 3.0), Vector2(1.2, 1.7), IRON)
	# Koca el: kalın parmaklar, kara tırnaklar
	canvas.ellipse(hand, Vector2(8.5, 8), skin)
	for i in 4:
		var finger := hand + along.rotated(-0.9 + i * 0.5) * 7.0
		var tip := finger + along.rotated(-0.5 + i * 0.35) * 5.5
		canvas.capsule(finger, tip, 2.6, 2.0, skin)
		canvas.capsule(tip, tip + along.rotated(-0.3 + i * 0.3) * 2.6, 1.3, 0.5, MANE)
	if near:
		# Peri anasının yüzüğü: kılıç kesmez, ok batmaz
		var band := hand + along.rotated(0.1) * 8.0
		canvas.line(band - along.orthogonal() * 3.0, band + along.orthogonal() * 3.0, Palette.GOLD[2])
		canvas.line(band - along.orthogonal() * 2.0 + along, band + along.orthogonal() * 2.0 + along, Palette.GOLD[3])


func _rock(canvas: Canvas, at: Vector2) -> void:
	canvas.ellipse(at, Vector2(15, 13), ROCK)
	canvas.ellipse(at + Vector2(-4, -4), Vector2(6, 5), [ROCK[2], ROCK[3], ROCK[3], ROCK[3]])
	canvas.line(at + Vector2(-8, 4), at + Vector2(6, 8), ROCK[0], true)
	canvas.line(at + Vector2(3, -9), at + Vector2(7, 1), ROCK[0], true)


func animations() -> Dictionary:
	var ready := pose({})
	var asleep := pose({hip = Vector2(-12, -20), lean = 66.0, head = -18.0, eye = 0.0, near_foot = Vector2(-34, 0), far_foot = Vector2(16, 0),
			hand = Vector2(24, 22), far_hand = Vector2(34, 18)})
	var roaring := pose({jaw = 1.0, hip = Vector2(-6, -43), lean = 14.0, head = -34.0, hand = Vector2(-30, 34), far_hand = Vector2(40, 18)})
	# Pençeyle savurma: göz yüksekte kalır, parry edilir. Geri savurma aynı koldan döner.
	var cocked := pose({hip = Vector2(-10, -42), lean = 26.0, head = -30.0, hand = Vector2(-50, -6), far_hand = Vector2(22, 40), near_foot = Vector2(-22, 0), jaw = 0.5})
	var swept := pose({hip = Vector2(8, -39), lean = 50.0, head = -36.0, hand = Vector2(56, 18), far_hand = Vector2(-14, 46), far_foot = Vector2(24, 0), jaw = 0.8})
	# İki yumrukla yere vurur: göz yere iner.
	var raised := pose({hip = Vector2(-6, -44), lean = 12.0, head = -26.0, hand = Vector2(-2, -50), far_hand = Vector2(16, -52), jaw = 0.8})
	var pounded := pose({hip = Vector2(6, -29), lean = 78.0, head = -22.0, hand = Vector2(22, 44), far_hand = Vector2(36, 40),
			near_foot = Vector2(-24, 0), far_foot = Vector2(20, 0)})
	# Yakalama: alçalıp kolunu uzatır.
	var crouched := pose({hip = Vector2(-10, -33), lean = 54.0, head = -34.0, hand = Vector2(-26, 34), far_hand = Vector2(6, 44), near_foot = Vector2(-24, 0), jaw = 0.4})
	var lunged := pose({hip = Vector2(12, -29), lean = 76.0, head = -26.0, hand = Vector2(58, 20), far_hand = Vector2(50, 28),
			near_foot = Vector2(-16, 0), far_foot = Vector2(34, 0), jaw = 1.0})
	# Yakaladığını yer: avucu ağzında, göz kısık.
	var eating := pose({hip = Vector2(-8, -34), lean = 48.0, head = -18.0, eye = 0.55, jaw = 0.9, hand = Vector2(30, 12), far_hand = Vector2(22, 16), near_foot = Vector2(-22, 0)})
	# Ezme: bacağının dibine gireni ayağıyla çiğner.
	var lifted := pose({hip = Vector2(-7, -45), lean = 32.0, head = -10.0, near_foot = Vector2(8, -26), near_toe = -14.0, far_foot = Vector2(-4, 0), hand = Vector2(-34, 30), far_hand = Vector2(34, 22), look = 2.0})
	var stomped := pose({hip = Vector2(0, -35), lean = 50.0, head = -12.0, near_foot = Vector2(10, 0), far_foot = Vector2(-10, 0), hand = Vector2(-30, 38), far_hand = Vector2(34, 34), look = 2.0, jaw = 0.7})
	# Sıçrayış: çömelir, havada yumruklarını kaldırır, iki yumrukla çakılır.
	var coiled := pose({hip = Vector2(-10, -24), lean = 62.0, head = -44.0, hand = Vector2(-6, 34), far_hand = Vector2(16, 32), near_foot = Vector2(-20, 0), far_foot = Vector2(14, 0)})
	var airborne := pose({hip = Vector2(-2, -48), lean = 22.0, head = -10.0, hand = Vector2(8, -50), far_hand = Vector2(24, -46), near_foot = Vector2(-20, -18), far_foot = Vector2(10, -24), near_toe = 40.0, jaw = 1.0})
	# Kaya fırlatma
	var stooped := pose({hip = Vector2(0, -29), lean = 72.0, head = -24.0, hand = Vector2(26, 40), far_hand = Vector2(36, 36), grip = "throw", rock_at = Vector2(58, -14)})
	var hoisted := pose({hip = Vector2(-8, -44), lean = 10.0, head = -30.0, hand = Vector2(-12, -46), far_hand = Vector2(6, -48), grip = "throw", rock_at = Vector2(-8, -126), jaw = 0.7})
	var hurled := pose({hip = Vector2(8, -40), lean = 46.0, head = -30.0, hand = Vector2(52, -10), far_hand = Vector2(46, 0), far_foot = Vector2(24, 0), jaw = 0.9})
	# Ruhu kapma: göz ruhu görünce yukarı uzanır.
	var peering := pose({hip = Vector2(-4, -43), lean = 24.0, head = -44.0, look = -2.0, hand = Vector2(8, 30), far_hand = Vector2(24, 30)})
	var snatched := pose({hip = Vector2(4, -44), lean = 18.0, head = -44.0, look = -2.0, hand = Vector2(38, -44), far_hand = Vector2(22, 20), jaw = 0.8})
	# Yaralı göz: dizüstü, avuç gözde, başı gölcüğe eğik.
	var kneeling := pose({hip = Vector2(-6, -23), lean = 68.0, head = -20.0, eye = 0.5, near_foot = Vector2(-32, 0), far_foot = Vector2(16, 0),
			hand = Vector2(26, 34), far_hand = Vector2(36, 32)})
	var clutching := pose({hip = Vector2(-4, -41), lean = 24.0, head = -20.0, eye = 0.25, jaw = 1.0, hand = Vector2(36, -16), far_hand = Vector2(30, -10), grip = "eye"})
	var washing := pose({hip = Vector2(0, -22), lean = 82.0, head = -24.0, eye = 0.75, near_foot = Vector2(-30, 0), far_foot = Vector2(16, 0),
			hand = Vector2(40, 32), far_hand = Vector2(46, 30), jaw = 0.4})
	var struck := pose({hip = Vector2(-12, -42), lean = 12.0, head = -34.0, eye = 0.4, jaw = 1.0, hand = Vector2(-26, 36), far_hand = Vector2(38, 14)})
	var impaled := pose({hip = Vector2(-10, -42), lean = 6.0, head = -30.0, eye = 0.8, jaw = 1.0, stake = 1.0, hand = Vector2(-34, 20), far_hand = Vector2(42, -8)})
	var fallen := pose({hip = Vector2(2, -15), lean = 88.0, head = -8.0, eye = 0.0, near_foot = Vector2(-40, 0), far_foot = Vector2(-18, 0),
			hand = Vector2(34, 14), far_hand = Vector2(44, 12), jaw = 0.5})
	var begging := pose({eye = 0.0, hip = Vector2(-6, -23), lean = 74.0, head = -6.0, jaw = 0.5}, kneeling)
	return {
		Idle = {fps = 3.0, loop = true, frames = _breathe(asleep, 4, 1.0)},
		Rise = _once([asleep] + _tween(asleep, ready, 3) + _tween(ready, roaring, 2) + _waved(roaring, 3), 5.0),
		Chase = {fps = 5.0, loop = true, frames = _breathe(ready, 4, 1.4)},
		Chase_move = {fps = 7.0, loop = true, frames = _walk(ready, 8, 18.0, 10.0)},
		swipe_windup = _once(_tween(ready, cocked, 4)),
		swipe_active = _once([blend(cocked, swept, 0.6), swept]),
		swipe_recovery = _once(_tween(swept, ready, 3)),
		back_windup = _once([swept] + _waved(pose({hip = Vector2(4, -40), lean = 44.0, jaw = 1.0}, swept), 2)),
		back_active = _once([blend(swept, cocked, 0.6), cocked]),
		back_recovery = _once(_tween(cocked, ready, 3)),
		slam_windup = _once(_tween(ready, raised, 4) + [pose({hip = raised.hip + Vector2(-1, -1)}, raised)]),
		slam_active = _once([pounded]),
		slam_recovery = _once(_breathe(pounded, 6, 0.6) + _tween(pounded, ready, 3), 6.0),
		stomp_windup = _once(_tween(ready, lifted, 4)),
		stomp_active = _once([stomped]),
		stomp_recovery = _once([stomped, stomped] + _tween(stomped, ready, 3)),
		grab_windup = _once(_tween(ready, crouched, 4)),
		grab_active = _once([blend(crouched, lunged, 0.6), lunged]),
		grab_recovery = _once(_breathe(lunged, 4, 0.6) + _tween(lunged, ready, 3), 6.0),
		Eat = _once(_tween(lunged, eating, 2) + [eating, pose({jaw = 0.1, head = -12.0}, eating), eating, pose({jaw = 0.1, head = -12.0}, eating), eating, pose({jaw = 0.1, head = -12.0}, eating)] + _tween(eating, ready, 2), 7.0),
		leap_windup = _once(_tween(ready, coiled, 4) + [coiled]),
		leap_active = _once([pounded]),
		leap_recovery = _once(_breathe(pounded, 6, 0.6) + _tween(pounded, ready, 3), 6.0),
		Airborne = _once([blend(coiled, airborne, 0.6)] + _waved(airborne, 3), 8.0),
		throw_windup = _once(_tween(ready, stooped, 3) + [stooped] + _tween(stooped, hoisted, 3), 7.0),
		throw_active = _once([hurled]),
		throw_recovery = _once(_tween(hurled, ready, 3)),
		Snatch = _once(_tween(ready, peering, 3) + [snatched, snatched, snatched] + _tween(snatched, ready, 3), 10.0),
		Hurt = _once([struck, pose({hip = struck.hip + Vector2(-2, 1)}, struck)] + _tween(struck, ready, 2), 8.0),
		Stunned = {fps = 4.0, loop = true, frames = _breathe(kneeling, 4, 1.0)},
		Reel = {fps = 6.0, loop = true, frames = _waved(clutching, 4)},
		Wash = {fps = 4.0, loop = true, frames = _breathe(washing, 4, 1.0)},
		PhaseShift = _once([impaled] + _waved(impaled, 1) + _tween(impaled, clutching, 2) + _waved(clutching, 4) + _tween(clutching, roaring, 2) + _waved(roaring, 4), 5.0),
		Spent = {fps = 3.0, loop = true, frames = _breathe(begging, 4, 0.8)},
		Dead = _once([struck] + _tween(struck, kneeling, 2) + _tween(kneeling, fallen, 2) + [fallen, fallen, fallen], 4.0),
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
			hip = base.hip + Vector2(0, 1.6 * cos(phase * TAU * 2.0)), hand = base.hand + Vector2(-cos(phase * TAU) * 6.0, 0),
			far_hand = base.far_hand + Vector2(cos(phase * TAU) * 6.0, 0),
		}, base))
	return frames
