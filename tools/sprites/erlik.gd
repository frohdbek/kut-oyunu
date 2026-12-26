extends "res://tools/sprites/golge.gd"
## Erlik Han: yeraltının hakanı (İnan s. 15, 39–40). Kam dualarındaki tasvirle: atlet gövdeli ihtiyar, yüzüne
## kan çalınmış, kara kaşlı; çatal sakalı dizlerine iner, azı dişi gibi bıyığı kulaklarının üstüne dolanır,
## boynuzları ağaç kökü gibidir. Kılıcı yeşil demirden, kamçısı kara yılandır. Demir tacı, pul zırhı, kafatası
## omuzlukları, yere yayılan kürklü pelerini ve göğsündeki ocak [YORUM].
## `erlik_kor.gd` üçüncü formudur: aynı gövde, içindeki ocak dışarı vurmuş.

const COAT: Array[Color] = [Color("0f0c14"), Color("241c29"), Color("3b2e40"), Color("5a485f")]
const FACE: Array[Color] = [Color("2a0f15"), Color("5b2a2c"), Color("8c4a43"), Color("b87a68")]
const GREEN_IRON: Array[Color] = [Color("0c211d"), Color("1d5546"), Color("3a9474"), Color("a4e6bd")]
const SNAKE: Array[Color] = [Color("08080d"), Color("17161f"), Color("2d2c3a"), Color("565468")]

const SCALE_IRON: Array[Color] = [Color("0b0b13"), Color("1f2130"), Color("3a3d52"), Color("7f86a2")]

const EYE_CORE := Color("fff2b8")
const HEAD_SCALE := 1.3

var skin: Array[Color] = [Color("1b1016"), Color("3a232a"), Color("63414a"), Color("94707a")]
var coat := COAT
var lining := Palette.CRIMSON
var crack := Palette.EMBER
var blade := GREEN_IRON
var torn := false ## Üçüncü form: kaftan ve pelerin yırtılmış, göğsü çıplak
var heat := 0.0 ## 0 sönük çatlaklar, 1 gövdesi yarılmış kor


func _init() -> void:
	super()
	zoom = 2.85
	frame_size = Vector2i(400, 248)
	foot = Vector2(176, 240)
	head_rows = []
	cloak_ramp = Palette.CRIMSON
	tunic_ramp = COAT
	shin_ramp = Palette.IRON
	foot_ramp = Palette.IRON
	sleeve_ramp = COAT
	rest.merge({
		hip = Vector2(-1, -19.6), lean = 7.0, head = 0.0, near_foot = Vector2(-7, 0), far_foot = Vector2(6, 0),
		hand = Vector2(4, 11), far_hand = Vector2(7, 9), blade = 118.0, whip = 0.0,
	}, true)


func draw(canvas: Canvas, p: Dictionary) -> void:
	_mantle(canvas, p)
	_whip(canvas, p)
	_arm(canvas, p, "far_hand", Vector2(5.0, 2.5))
	_shoulder_skull(canvas, p, shoulder(p) + Vector2(6.8, 0.8).rotated(deg_to_rad(p.lean)), 0.82, true)
	_leg(canvas, p, "far")
	_leg(canvas, p, "near")
	_tunic(canvas, p)
	_skirt(canvas, p)
	draw_torso(canvas, p)
	_head(canvas, p)
	_arm(canvas, p, "hand", Vector2(-5.0, 2.0))
	_shoulder_skull(canvas, p, shoulder(p) + Vector2(-6.6, 1.4).rotated(deg_to_rad(p.lean)), 1.0, false)


## Yere yayılan ağır pelerin: dışı kan kızılı, omuzunda kürk, ucu lime lime. Yırtılınca birkaç yanan şerit kalır.
func _mantle(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var sway: float = p.sway
	if torn:
		for i in 5:
			var root := top + Vector2(-7.0 + i * 1.6, 1.0 + i * 0.6)
			var chain := strand(root, Vector2(-0.35 - i * 0.05, 1.0), 17.0 + (i * 7) % 11, 7, 0.15 * i + p.get("glow", 0.5) * 0.3, 2.0 + sway * 0.5)
			canvas.merged(chain_capsules(chain, 1.9, 0.5), cloak_ramp, Palette.OUTLINE)
			canvas.dot(chain[chain.size() - 1], crack[3])
			canvas.dot(chain[chain.size() - 1] + Vector2(0.4, -0.4), crack[2])
		return
	var floor_y := -0.5
	var back: float = p.hip.x - 19.0 - sway * 1.3
	var shape := PackedVector2Array([top + Vector2(6, -2), top + Vector2(-8, -1), top + Vector2(-11.5 - sway * 0.3, 8), Vector2(p.hip.x - 13.0 - sway * 0.8, p.hip.y + 4.0)])
	for i in 11:
		var t := i / 10.0
		shape.append(Vector2(lerpf(back - 3.0, p.hip.x + 6.0, t), floor_y - (4.5 if i % 2 == 1 else 0.0) - (i * 5 % 3) * 0.7 - t * 1.5))
	shape.append(p.hip + Vector2(7, 0))
	canvas.cloth(shape, cloak_ramp, 6)
	# İç kıvrımlar ve altın şerit
	for i in 4:
		var x := lerpf(-7.0, 2.0, i / 3.0)
		canvas.line(top + Vector2(x, 4), Vector2(lerpf(back + 2.0, p.hip.x, i / 3.0), -5.0), cloak_ramp[0], true)
	canvas.line(top + Vector2(-9.0, 1.5), Vector2(back - 1.0, -4.0), Palette.GOLD[1], true)
	# Başın ardında yükselen kürk yaka
	for i in 9:
		var angle := lerpf(-2.9, -0.7, i / 8.0)
		var root := top + Vector2(0.5, 1.0) + Vector2(cos(angle) * 8.0, sin(angle) * 4.4)
		canvas.capsule(root, root + Vector2(cos(angle) * 2.4 - 0.8, sin(angle) * 3.0), 2.2, 0.7, Palette.FUR)


## Omuzluk: demir levhaların üstünde boynuzlu kafatası. Yırtılan formda kopmuştur.
func _shoulder_skull(canvas: Canvas, p: Dictionary, at: Vector2, size: float, is_far: bool) -> void:
	var turn := deg_to_rad(p.lean * 0.6)
	var on := func(x: float, y: float) -> Vector2: return at + Vector2(x, y).rotated(turn) * size
	if torn: # Omuzluklar koptu: tek kırık demir ve kor
		if not is_far:
			canvas.capsule(on.call(-3.0, 1.0), on.call(0.6, 0.0), 2.2, 1.5, SCALE_IRON)
			canvas.capsule(on.call(-3.4, 0.4), on.call(-5.6, -3.4), 0.9, 0.3, SCALE_IRON)
			canvas.line(on.call(-3.6, 2.6), on.call(1.0, 1.4), crack[2], true)
		return
	for i in 3: # Kat kat demir
		canvas.capsule(on.call(-3.4 + i * 0.3, 1.6 + i * 1.7), on.call(3.2 - i * 0.2, 1.4 + i * 1.7), 1.5 * size, 1.4 * size, SCALE_IRON)
	if not is_far:
		canvas.line(on.call(-4.4, 6.0), on.call(4.0, 5.6), Palette.GOLD[2], true)
	canvas.merged([[on.call(-3.0, -1.4), on.call(-6.6, -3.6), 1.2 * size, 0.8 * size], [on.call(-6.6, -3.6), on.call(-7.8, -7.4), 0.8 * size, 0.3]], Palette.BONE, Palette.OUTLINE)
	canvas.merged([[on.call(2.8, -1.6), on.call(5.6, -4.2), 1.1 * size, 0.7 * size], [on.call(5.6, -4.2), on.call(5.8, -7.6), 0.7 * size, 0.3]], Palette.BONE, Palette.OUTLINE)
	canvas.merged([[on.call(-1.4, -0.6), on.call(1.2, -0.6), 3.2 * size, 3.1 * size], [on.call(0.6, 1.4), on.call(1.6, 2.8), 2.0 * size, 1.6 * size]], Palette.BONE, Palette.OUTLINE)
	for x: float in [-1.0, 2.2]:
		canvas.ellipse(on.call(x, -0.2), Vector2(1.0, 1.1) * size, Palette.HAIR)
		canvas.dot(on.call(x, 0.0), crack[2 if heat < 0.5 else 3])
	for i in 4:
		canvas.line(on.call(-0.2 + i * 0.9, 2.9), on.call(-0.2 + i * 0.9, 3.9), Palette.BONE[0], true)


func _arm(canvas: Canvas, p: Dictionary, key: String, offset: Vector2) -> void:
	var points := arm_points(p, key, offset)
	var start := points[0]
	var elbow := points[1]
	var hand := points[2]
	var armed: bool = key == "hand" and not p.get("no_blade", false)
	if armed:
		draw_weapon(canvas, hand, p.blade)
	var upper: Array[Color] = skin if torn else sleeve_ramp
	canvas.capsule(start, elbow, 3.0 if torn else 3.5, 2.4 if torn else 2.6, upper)
	if torn:
		canvas.line(start + Vector2(0.4, 1.0), elbow, crack[2], true)
	# Dirseğe kadar demir kolçak, dirseğinde diken
	canvas.capsule(elbow, hand, 2.7, 2.1, SCALE_IRON)
	var along := (hand - elbow).normalized()
	canvas.capsule(elbow, elbow - along * 3.4, 1.5, 0.3, SCALE_IRON)
	for i in 3:
		var at := elbow.lerp(hand, 0.2 + i * 0.28)
		canvas.line(at - along.orthogonal() * 2.4, at + along.orthogonal() * 2.4, Palette.GOLD[1] if i == 0 else SCALE_IRON[0], true)
	canvas.capsule(hand, hand, 2.2, 2.2, Palette.ASH)
	if not armed: # Uzun pençeli parmaklar
		for spread: float in [-0.6, -0.15, 0.3]:
			var finger := along.rotated(spread)
			canvas.capsule(hand + finger * 1.6, hand + finger * 4.4, 0.7, 0.5, Palette.ASH)
			canvas.line(hand + finger * 4.4, hand + finger * 6.2, Palette.HAIR[0])


## Dizlere inen pullu etek; yırtılan formda yanık şeritler.
func _skirt(canvas: Canvas, p: Dictionary) -> void:
	var waist: Vector2 = p.hip + Vector2(0, -2)
	var hem: float = maxf(knee(p, "near").y, knee(p, "far").y) + 2.0
	if torn:
		for i in 6:
			var x := -6.0 + i * 2.3
			var length: float = [9.0, 13.0, 6.0, 11.0, 8.0, 14.0][i]
			canvas.capsule(waist + Vector2(x, 1), waist + Vector2(x * 1.35 - p.sway * 0.5, minf(1.0 + length, -waist.y - 1.0)), 1.5, 0.5, coat)
			canvas.dot(waist + Vector2(x * 1.35 - p.sway * 0.5, minf(length, -waist.y - 1.5)), crack[2])
		return
	for side: Array in [[-6.6, -1.6, -1.8], [-1.2, 3.4, 0.2], [3.8, 7.0, 1.6]]:
		var drop: float = hem - (0.0 if side[2] < 1.0 else 1.5)
		canvas.cloth(PackedVector2Array([waist + Vector2(side[0], 0), waist + Vector2(side[1], 0),
				Vector2(waist.x + side[1] * 1.25 + side[2], drop - 1.0), Vector2(waist.x + (side[0] + side[1]) * 0.62 + side[2], drop + 1.2), Vector2(waist.x + side[0] * 1.25 + side[2], drop - 1.0)]), SCALE_IRON)
		for row in 4:
			var y := lerpf(waist.y + 1.6, drop - 1.6, row / 3.0)
			var grow := lerpf(1.0, 1.25, row / 3.0)
			canvas.line(Vector2(waist.x + side[0] * grow + side[2] * row / 3.0, y), Vector2(waist.x + side[1] * grow + side[2] * row / 3.0, y), SCALE_IRON[0], true)
			canvas.line(Vector2(waist.x + side[0] * grow + side[2] * row / 3.0, y + 0.4), Vector2(waist.x + side[1] * grow + side[2] * row / 3.0, y + 0.4), SCALE_IRON[3] if row == 0 else SCALE_IRON[2], true)
		canvas.line(Vector2(waist.x + side[0] * 1.25 + side[2], drop - 0.8), Vector2(waist.x + (side[0] + side[1]) * 0.62 + side[2], drop + 0.8), Palette.GOLD[2], true)
		canvas.line(Vector2(waist.x + (side[0] + side[1]) * 0.62 + side[2], drop + 0.8), Vector2(waist.x + side[1] * 1.25 + side[2], drop - 0.8), Palette.GOLD[1], true)


## Pul zırhlı geniş gövde; göğsünün ortasında demir parmaklığın ardında yanan ocak.
## Yırtılan formda zırh yoktur: kaburgalar ve aralarından vuran kor görünür.
func draw_torso(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var down := Vector2.DOWN.rotated(deg_to_rad(p.lean))
	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	var waist: Vector2 = p.hip + Vector2(0, -2)
	var glow: float = p.get("glow", 0.5)
	var bright: int = 3 if heat > 0.5 or glow > 0.7 else 2
	var length := top.distance_to(waist)
	canvas.cloth(PackedVector2Array([
		top - across * 9.0 + down * 1.2, top - across * 4.0 - down * 1.8, top + across * 6.0 - down * 1.4,
		top + across * 9.4 + down * 2.6, top + across * 8.6 + down * 6.0, waist + Vector2(6.6, 0.5), waist + Vector2(-6.6, 0.5), top - across * 8.4 + down * 6.0,
	]), skin if torn else SCALE_IRON)
	var heart := top + across * 2.4 + down * length * 0.42
	if torn:
		canvas.ellipse(heart, Vector2(3.0, 3.4), crack)
		canvas.ellipse(heart, Vector2(1.7, 2.0), [crack[2], crack[3], crack[3], Color("fff6d0")] as Array[Color])
		for i in 4: # Kaburgalar korun önünden geçer
			var y := length * (0.16 + i * 0.17)
			var reach_x := 7.4 - i * 0.7
			canvas.line(top + across * 2.6 + down * (y + 0.4), top + across * (2.6 + reach_x * 0.62) + down * (y - 1.0), skin[3], true)
			canvas.line(top + across * 2.2 + down * (y + 0.4), top + across * (2.2 - reach_x) + down * (y - 1.2), skin[3], true)
			canvas.line(top + across * 2.6 + down * (y + 1.0), top + across * (2.6 + reach_x * 0.62) + down * (y - 0.4), skin[0], true)
			canvas.line(top + across * 2.2 + down * (y + 1.0), top + across * (2.2 - reach_x) + down * (y - 0.6), crack[1 + i % 2], true)
		for mark: Array in [[Vector2(-6, 2), Vector2(-3.4, 5)], [Vector2(-3.4, 5), Vector2(-5, 9)], [Vector2(-3.4, 5), Vector2(-0.8, 6.4)], [Vector2(7, 3), Vector2(5.4, 6.4)], [Vector2(5.4, 6.4), Vector2(6.0, 9)]]:
			canvas.line(top + across * mark[0].x + down * mark[0].y, top + across * mark[1].x + down * mark[1].y, crack[2], true)
			canvas.dot(top + across * mark[1].x + down * mark[1].y, crack[3], true)
		# Omuzda kalan kaftan parçası
		canvas.cloth(PackedVector2Array([top - across * 9.6 + down * 0.6, top - across * 4.0 - down * 2.0, top - across * 2.6 + down * 3.0,
				top - across * 4.6 + down * 2.2, top - across * 5.4 + down * 7.0, top - across * 7.4 + down * 4.4, top - across * 8.6 + down * 9.0]), coat)
	else:
		for row in 5: # Pullar
			var y := length * (0.12 + row * 0.19)
			for i in 7:
				var x := lerpf(-8.0, 8.2, (i + (0.5 if row % 2 else 0.0)) / 6.5)
				var at := top + across * x + down * y
				canvas.line(at - across * 1.0, at + down * 1.3, SCALE_IRON[0], true)
				canvas.line(at + across * 1.0, at + down * 1.3, SCALE_IRON[0], true)
				canvas.dot(at + down * 0.4, SCALE_IRON[3], true)
		canvas.ellipse(heart, Vector2(3.6, 3.9), Palette.GOLD)
		canvas.ellipse(heart, Vector2(2.7, 3.0), crack)
		canvas.ellipse(heart + down * 0.4, Vector2(1.4 + glow * 0.4, 1.5 + glow * 0.4), [crack[2], crack[bright], crack[3], crack[3]] as Array[Color])
		for x: float in [-1.4, 0.0, 1.4]:
			canvas.line(heart + across * x - down * 2.8, heart + across * x + down * 2.8, Palette.HAIR[0], true)
		for side: float in [-1.0, 1.0]: # Ocağı tutan altın kuşaklar
			canvas.line(heart + across * side * 3.4 - down * 1.0, top + across * (2.4 + side * 6.4) + down * 0.4, Palette.GOLD[2], true)
			canvas.line(heart + across * side * 3.0 + down * 2.0, waist + Vector2(side * 5.8 + 0.6, -0.6), Palette.GOLD[1], true)
	# Kemer: altın toka, asılı küçük kafatasları
	canvas.capsule(waist + Vector2(-6.4, 0), waist + Vector2(6.4, 0), 1.3, 1.3, Palette.LEATHER)
	canvas.line(waist + Vector2(-6.6, -0.9), waist + Vector2(6.6, -0.9), Palette.GOLD[2], true)
	canvas.line(waist + Vector2(-6.6, 1.0), waist + Vector2(6.6, 1.0), Palette.GOLD[0], true)
	for x: float in [-4.8, 5.2]:
		canvas.line(waist + Vector2(x, 1), waist + Vector2(x - p.sway * 0.2, 3), Palette.GOLD[1])
		canvas.ellipse(waist + Vector2(x - p.sway * 0.2, 4.2), Vector2(1.6, 1.8), Palette.BONE)
		canvas.dot(waist + Vector2(x - 0.5 - p.sway * 0.2, 4.1), Palette.HAIR[0])
		canvas.dot(waist + Vector2(x + 0.6 - p.sway * 0.2, 4.1), Palette.HAIR[0])
	canvas.ellipse(waist + Vector2(1.6, 0.2), Vector2(2.5, 2.1), Palette.GOLD)
	canvas.dot(waist + Vector2(1.6, 0.2), crack[3])


func _head(canvas: Canvas, p: Dictionary) -> void:
	var turn := deg_to_rad(p.lean * 0.3 + p.head)
	var base: Vector2 = shoulder(p) + Vector2(2.2, -0.8).rotated(deg_to_rad(p.lean))
	var at := func(x: float, y: float) -> Vector2: return base + Vector2(x, y).rotated(turn) * HEAD_SCALE
	var sway: float = p.sway
	_horn(canvas, at.call(-3.0, -9.0), turn - 0.72, 1.28)
	# Sırta dökülen kara saç
	canvas.merged([
		[at.call(-2.4, -7.4), at.call(-4.4, -3.4), 3.6, 3.2],
		[at.call(-4.4, -3.4), at.call(-5.4 - sway * 0.3, 1.6), 3.2, 2.2],
		[at.call(-5.4 - sway * 0.3, 1.6), at.call(-6.4 - sway * 0.6, 4.6), 2.2, 0.8],
	], Palette.HAIR, Palette.OUTLINE)
	# Yüz: kemikli, kan çalınmış
	canvas.ellipse(at.call(0.6, -5.8), Vector2(4.3, 4.4) * HEAD_SCALE, FACE)
	canvas.line(at.call(4.6, -6.6), at.call(5.5, -4.4), FACE[2]) # Kemerli burun
	canvas.line(at.call(5.0, -6.4), at.call(5.7, -4.4), FACE[3])
	for y: float in [-7.5, -7.1]:
		canvas.line(at.call(0.8, y - 0.5), at.call(4.8, y + 0.2), Palette.HAIR[0]) # Kara kaş
	# Göz çukuru ve yanan göz; ardında kor bir iz
	canvas.ellipse(at.call(3.0, -5.9), Vector2(1.9, 1.3) * HEAD_SCALE, Palette.HAIR)
	canvas.line(at.call(1.9, -6.4), at.call(4.2, -5.4), crack[3])
	canvas.line(at.call(2.1, -5.9), at.call(4.0, -5.1), crack[2])
	canvas.line(at.call(2.6, -6.1), at.call(3.7, -5.6), EYE_CORE)
	canvas.line(at.call(1.4, -6.7), at.call(-1.8, -7.6), crack[2], true)
	for i in 3: # Alnından çeneye inen kan boyası
		canvas.line(at.call(0.2 + i * 1.5, -8.2), at.call(0.0 + i * 1.4, -2.8 + i * 0.4), Palette.CRIMSON[1 + i % 2], true)
	canvas.line(at.call(-0.4, -4.8), at.call(0.8, -3.2), FACE[0]) # Çökük yanak
	# Dizlere inen çatal sakal
	var knee_y: float = minf(p.hip.y + 5.0, -5.0)
	for fork: Array in [[-0.4, 0.86, 1.0], [1.9, 1.0, 1.6]]:
		var root: Vector2 = at.call(1.8 + fork[0] * 0.6, -1.8)
		var parts := []
		var last := root
		for i in range(1, 8):
			var t := i / 7.0
			var point := Vector2(root.x + fork[0] * 1.4 * t - sway * 0.55 * t * t + sin(t * 5.0 + fork[2]) * 0.7, lerpf(root.y, knee_y, t * fork[1]))
			parts.append([last, point, lerpf(2.5, 0.5, (i - 1) / 7.0), lerpf(2.5, 0.5, t)])
			last = point
		canvas.merged(parts, Palette.HAIR, Palette.OUTLINE)
		canvas.line(root + Vector2(0.4, 2), last + Vector2(0, -3), Palette.HAIR[3], true)
		canvas.capsule(last + Vector2(0, -3.0), last + Vector2(0, -2.2), 1.0, 1.0, Palette.GOLD) # Sakal halkası
	# Azı dişi gibi yukarı kıvrılıp kulağa dolanan bıyık
	canvas.merged([
		[at.call(4.8, -2.4), at.call(2.0, -1.8), 0.7, 1.1], [at.call(2.0, -1.8), at.call(-1.2, -2.8), 1.1, 0.9],
		[at.call(-1.2, -2.8), at.call(-3.0, -6.8), 0.9, 0.35],
	], Palette.HAIR, Palette.OUTLINE)
	# Demir taç, alçak dilimli; ortasında kızıl taş
	canvas.cloth(PackedVector2Array([
		at.call(-4.4, -8.0), at.call(-5.4, -12.0), at.call(-3.0, -10.0), at.call(-1.8, -13.6), at.call(0.4, -10.4),
		at.call(2.6, -15.2), at.call(3.9, -10.2), at.call(6.2, -12.6), at.call(5.2, -7.6),
	]), Palette.IRON)
	canvas.line(at.call(-4.3, -8.7), at.call(5.0, -8.2), Palette.GOLD[2], true)
	canvas.dot(at.call(2.5, -9.6), crack[3])
	canvas.dot(at.call(2.5, -10.0), crack[2])
	canvas.dot(at.call(2.2, -9.6), crack[2])
	_horn(canvas, at.call(0.4, -10.0), turn + 0.12, 1.46)


## Ağaç kökü gibi çatallanan boynuz: yukarı ve geriye kıvrılır.
func _horn(canvas: Canvas, root: Vector2, turn: float, scale: float) -> void:
	var angle := -2.0 + turn
	var at := root
	var width := 1.7 * scale
	var stem := []
	var tips: Array[Vector2] = []
	for i in 7:
		var next := at + Vector2.from_angle(angle) * 2.6 * scale
		stem.append([at, next, width, width * 0.84])
		if i in [1, 3, 4]:
			var side := angle + (0.95 if i % 2 == 1 else -0.9)
			var twig := next + Vector2.from_angle(side) * 3.4 * scale
			var tip := twig + Vector2.from_angle(side - 0.6) * 1.9 * scale
			stem.append([next, twig, width * 0.7, 0.5])
			stem.append([twig, tip, 0.5, 0.25])
			tips.append(tip)
		at = next
		angle += 0.16 if i < 4 else 0.3
		width *= 0.84
	canvas.merged(stem, Palette.BARK, Palette.OUTLINE)
	if heat > 0.5:
		for tip: Vector2 in tips + ([at] as Array[Vector2]):
			canvas.dot(tip, crack[3])
			canvas.dot(tip + Vector2(0, 0.45), crack[2])


## Yeşil demirden, ucu geniş, sırtı çentikli kılıç.
func draw_weapon(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	for i in range(0, 150):
		var t := i / 149.0
		var at := hand + direction * lerpf(2.0, 31.0, t) - side * (t * t * 2.4)
		var width := lerpf(1.5, 2.7, smoothstep(0.2, 0.8, t)) * (1.0 - smoothstep(0.88, 1.0, t))
		var notched := i % 30 > 25 and t < 0.8
		canvas.line(at - side * width * (0.5 if notched else 1.0), at, blade[1])
		canvas.line(at, at + side * width, blade[2])
		canvas.dot(at + side * width, blade[3])
		if heat > 0.5 and i % 5 < 3:
			canvas.dot(at - side * width * 0.3, crack[3 if i % 2 else 2])
	canvas.line(hand + direction * 3.0, hand + direction * 24.0, blade[0], true)
	canvas.capsule(hand - direction * 4.5, hand + direction * 1.0, 1.0, 1.0, Palette.LEATHER)
	canvas.capsule(hand + direction * 2.0 - side * 3.4, hand + direction * 2.0 + side * 3.4, 1.0, 1.0, Palette.GOLD)
	canvas.capsule(hand - direction * 5.4, hand - direction * 5.0, 1.4, 1.4, crack)


## Öbür eldeki kara yılan kamçı. whip: 0 yok, 0–1 arası kıvrık, 1 boylu boyunca uzanmış.
func _whip(canvas: Canvas, p: Dictionary) -> void:
	var reach_out: float = p.whip
	if reach_out <= 0.0:
		return
	var hand: Vector2 = arm_points(p, "far_hand", Vector2(3.5, 2.5))[2]
	var end := Vector2(lerpf(hand.x - 16.0, 70.0, reach_out), lerpf(hand.y - 12.0, -5.0, reach_out))
	var lift := lerpf(-16.0, -3.0, reach_out)
	var last := hand
	var parts := []
	var marks: Array[Vector2] = []
	for i in range(1, 25):
		var t := i / 24.0
		var at := hand.lerp(end, t) + Vector2(0, lift * sin(t * PI) + sin(t * 13.0 + reach_out * 5.0) * 2.2 * t)
		at.y = minf(at.y, -1.6)
		parts.append([last, at, lerpf(0.9, 1.6, t), lerpf(0.9, 1.6, t)])
		if i % 4 == 0:
			marks.append(at)
		last = at
	canvas.merged(parts, SNAKE, Palette.OUTLINE)
	for mark in marks:
		canvas.line(mark + Vector2(-0.4, -0.8), mark + Vector2(0.4, 0.4), crack[1], true)
	# Yılanın başı: açık ağız, kızıl göz
	canvas.ellipse(end + Vector2(1.6, -0.8), Vector2(3.0, 1.9), SNAKE)
	canvas.capsule(end + Vector2(2.6, -1.6), end + Vector2(5.4, -2.6), 1.0, 0.5, SNAKE)
	canvas.capsule(end + Vector2(2.4, 0.4), end + Vector2(5.0, 0.9), 0.8, 0.4, SNAKE)
	canvas.dot(end + Vector2(1.8, -1.6), Palette.EYE[0])
	canvas.dot(end + Vector2(5.2, -1.8), Palette.BONE[3])
	canvas.line(end + Vector2(3.4, -0.4), end + Vector2(6.6, -0.2), Palette.CRIMSON[3])


func animations() -> Dictionary:
	var ready := pose({hip = Vector2(-1, -18.6), lean = 10.0, near_foot = Vector2(-9, 0), far_foot = Vector2(7, 0),
			hand = Vector2(3, 11), far_hand = Vector2(9, 7), blade = 106.0})
	var raised := pose({hip = Vector2(-4, -19.0), lean = -10.0, head = -4.0, hand = Vector2(-3, -13), far_hand = Vector2(2, -12), blade = -34.0, sway = -2.0, glow = 1.0}, ready)
	var planted := pose({hip = Vector2(5, -15.5), lean = 34.0, head = -6.0, near_foot = Vector2(-11, 0), near_toe = 30.0, far_foot = Vector2(13, 0),
			hand = Vector2(12, 4), far_hand = Vector2(11, 3), blade = 148.0, sway = 3.0, glow = 1.0}, ready)
	var pulling := pose({hip = Vector2(-4, -18.0), lean = -8.0, head = 2.0, near_foot = Vector2(-12, 0), far_foot = Vector2(6, 0),
			hand = Vector2(-5, 9), far_hand = Vector2(13, -3), blade = 150.0, sway = -2.0, glow = 1.0}, ready)
	return {
		Idle = {fps = 4.0, loop = true, frames = breathe(rest, 0.7)},
		Chase = {fps = 5.0, loop = true, frames = breathe(ready, 0.7)},
		Chase_move = {fps = 7.0, loop = true, frames = gait(
				pose({hip = Vector2(0, -19.0), sway = 2.0}, ready), 8, 9.0, 4.0, 0.58, 0.7, 2.0)},
		slash_1_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 5.0, hand = Vector2(3, 2), blade = 46.0}, ready),
			pose({hip = Vector2(-3, -18.5), lean = -4.0, hand = Vector2(-3, -9), blade = -14.0, sway = -1.0}, ready),
			pose({hip = Vector2(-4, -18), lean = -9.0, hand = Vector2(-7, -10), far_hand = Vector2(11, 2), blade = -56.0, sway = -2.0, glow = 1.0}, ready),
			pose({hip = Vector2(-5, -17.5), lean = -12.0, hand = Vector2(-8, -9), far_hand = Vector2(11, 1), blade = -70.0, sway = -2.0, glow = 1.0}, ready),
		]},
		slash_1_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(3, -18), lean = 14.0, far_foot = Vector2(13, 0), hand = Vector2(12, -3), far_hand = Vector2(0, 10), blade = 66.0, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -17), lean = 22.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(11, 7), far_hand = Vector2(-4, 9), blade = 114.0, sway = 5.0, glow = 1.0}, ready),
		]},
		slash_1_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(4, -17), lean = 24.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(4, 12), far_hand = Vector2(-3, 10), blade = 160.0, sway = 2.5}, ready),
			pose({hip = Vector2(4, -17), lean = 22.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(-2, 12), far_hand = Vector2(2, 11), blade = 192.0, sway = 1.0}, ready),
		]},
		slash_2_windup = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -17), lean = 20.0, head = -6.0, far_foot = Vector2(11, 0), hand = Vector2(-6, 11), blade = 222.0}, ready),
			pose({hip = Vector2(0, -16.5), lean = 17.0, head = -4.0, far_foot = Vector2(10, 0), hand = Vector2(-10, 8), far_hand = Vector2(10, 7), blade = 246.0, sway = -1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -16), lean = 15.0, head = -4.0, far_foot = Vector2(10, 0), hand = Vector2(-11, 6), far_hand = Vector2(11, 6), blade = 258.0, sway = -2.0, glow = 1.0}, ready),
		]},
		slash_2_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(5, -18), lean = 14.0, far_foot = Vector2(15, 0), hand = Vector2(12, 6), far_hand = Vector2(-3, 9), blade = 104.0, sway = 5.0, glow = 1.0}, ready),
			pose({hip = Vector2(6, -19), lean = 4.0, far_foot = Vector2(16, 0), hand = Vector2(11, -7), far_hand = Vector2(-6, 7), blade = 38.0, sway = 5.0, glow = 1.0}, ready),
		]},
		slash_2_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(6, -18.5), lean = 6.0, far_foot = Vector2(16, 0), hand = Vector2(5, -10), far_hand = Vector2(-4, 8), blade = -6.0, sway = 2.0}, ready),
			pose({hip = Vector2(5, -17), lean = 20.0, head = 4.0, far_foot = Vector2(15, 0), hand = Vector2(11, 5), far_hand = Vector2(2, 11), blade = 110.0}, ready),
			pose({hip = Vector2(1, -18), lean = 16.0, far_foot = Vector2(10, 0), hand = Vector2(3, 12), far_hand = Vector2(7, 10), blade = 112.0}, ready),
		]},
		slam_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 2.0, hand = Vector2(5, 0), far_hand = Vector2(8, 1), blade = 30.0}, ready),
			pose({hip = Vector2(-3, -19.0), lean = -6.0, hand = Vector2(0, -12), far_hand = Vector2(4, -11), blade = -12.0, sway = -1.0}, ready),
			raised, pose({lean = -14.0, blade = -44.0, sway = -3.0}, raised),
		]},
		slam_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -18.0), lean = 16.0, far_foot = Vector2(13, 0), hand = Vector2(12, -5), far_hand = Vector2(11, -5), blade = 74.0, sway = 5.0, glow = 1.0}, ready),
			planted,
		]},
		slam_recovery = {fps = 8.0, loop = false, frames = [
			planted, pose({lean = 36.0, sway = 1.0}, planted), pose({lean = 33.0, glow = 0.5}, planted), pose({lean = 36.0, sway = 0.5}, planted),
			pose({hip = Vector2(2, -17.5), lean = 20.0, hand = Vector2(8, 8), blade = 130.0}, ready),
		]},
		lash_windup = {fps = 8.0, loop = false, frames = [
			pose({lean = 4.0, far_hand = Vector2(6, 2), whip = 0.12}, ready),
			pose({hip = Vector2(-3, -18.4), lean = -5.0, far_hand = Vector2(-2, -10), whip = 0.06, sway = -1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-4, -18.0), lean = -9.0, far_hand = Vector2(-7, -10), whip = 0.02, sway = -2.0, glow = 1.0}, ready),
		]},
		lash_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(3, -18.0), lean = 14.0, far_foot = Vector2(13, 0), far_hand = Vector2(12, -5), hand = Vector2(-4, 11), blade = 150.0, whip = 0.7, sway = 4.0, glow = 1.0}, ready),
			pose({hip = Vector2(4, -17.5), lean = 20.0, far_foot = Vector2(14, 0), far_hand = Vector2(13, 2), hand = Vector2(-5, 11), blade = 160.0, whip = 1.0, sway = 5.0, glow = 1.0}, ready),
		]},
		lash_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(4, -17.5), lean = 18.0, far_foot = Vector2(14, 0), far_hand = Vector2(12, 4), blade = 150.0, whip = 0.8, sway = 2.0}, ready),
			pose({hip = Vector2(2, -18.0), lean = 14.0, far_foot = Vector2(11, 0), far_hand = Vector2(9, 6), blade = 130.0, whip = 0.35}, ready),
			ready,
		]},
		call_windup = {fps = 8.0, loop = false, frames = [
			pose({far_hand = Vector2(10, -2)}, ready),
			pose({hip = Vector2(-1, -19.4), lean = -2.0, head = -6.0, far_hand = Vector2(8, -11), sway = 1.0, glow = 1.0}, ready),
			pose({hip = Vector2(-1, -19.8), lean = -6.0, head = -10.0, far_hand = Vector2(6, -13), hand = Vector2(-3, 11), blade = 140.0, sway = 2.0, glow = 1.0}, ready),
		]},
		call_active = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(1, -18.4), lean = 14.0, far_hand = Vector2(13, 0), hand = Vector2(-3, 11), blade = 140.0, sway = 3.0, glow = 1.0}, ready),
			pose({hip = Vector2(2, -17.6), lean = 22.0, far_hand = Vector2(10, 9), hand = Vector2(-4, 11), blade = 150.0, sway = 4.0, glow = 1.0}, ready),
		]},
		call_recovery = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(2, -17.6), lean = 20.0, far_hand = Vector2(9, 10), blade = 140.0, sway = 1.0}, ready), ready,
		]},
		PhaseShift = {fps = 6.0, loop = true, frames = [
			pulling, pose({lean = -10.0, head = 0.0, far_hand = Vector2(12, -2), sway = -3.0}, pulling),
			pose({lean = -12.0, head = -2.0, far_hand = Vector2(12, -4), sway = -1.0}, pulling), pose({lean = -9.0, sway = 0.0}, pulling),
		]},
		Hurt = {fps = 9.0, loop = false, frames = [
			pose({hip = Vector2(-4, -19), lean = -20.0, head = -16.0, hand = Vector2(7, 5), far_hand = Vector2(10, -2), blade = 92.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-5, -18), lean = -12.0, head = -8.0, hand = Vector2(5, 9), far_hand = Vector2(9, 5), blade = 110.0, sway = -3.0}),
			pose({hip = Vector2(-3, -18), lean = 8.0, head = 6.0}),
		]},
		Stunned = {fps = 5.0, loop = true, frames = rocking(
				pose({hand = Vector2(10, 5), blade = 176.0, grounded = false}, knees()))},
		Yield = {fps = 5.0, loop = false, frames = [ # Yenildi: kılıcı düşer, dizleri çözülür, eli yere varır
			pose({hip = Vector2(-5, -18.5), lean = -18.0, head = -20.0, hand = Vector2(8, 4), far_hand = Vector2(10, -4), blade = 90.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-4, -17.5), lean = -8.0, head = -10.0, hand = Vector2(8, 6), far_hand = Vector2(9, 3), blade = 112.0, sway = -3.0, glow = 1.0}),
			pose({hip = Vector2(-3, -14), lean = 6.0, head = 4.0, hand = Vector2(7, 10), far_hand = Vector2(7, 9), no_blade = true, dropped = Vector2(11, -1), sway = 2.0, glow = 0.8}),
			pose({no_blade = true, dropped = Vector2(11, -1), lean = 30.0, head = 26.0, sway = 2.0, glow = 0.6}, knees()),
			pose({no_blade = true, dropped = Vector2(11, -1), lean = 23.0, head = 22.0, glow = 0.5}, knees()),
		]},
		Yielded = {fps = 2.4, loop = true, frames = [0.0, 0.6, 1.0, 0.6].map(func(breath: float) -> Dictionary: # Ağır ağır solur
			return pose({no_blade = true, dropped = Vector2(11, -1), lean = 23.0 - breath * 2.5, head = 22.0 - breath * 2.0, glow = 0.35 + breath * 0.35}, knees()))},
		Dead = {fps = 8.0, loop = false, frames = [
			pose({hip = Vector2(-5, -18.5), lean = -18.0, head = -20.0, hand = Vector2(8, 4), far_hand = Vector2(10, -4), blade = 90.0, sway = -4.0, glow = 1.0}),
			pose({hip = Vector2(-3, -14), lean = 4.0, head = 0.0, hand = Vector2(6, 10), blade = 130.0, glow = 1.0}),
		] + crumble(pose({no_blade = true, dropped = Vector2(9, -1)}, knees()))},
	}
