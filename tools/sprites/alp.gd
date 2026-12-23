extends "res://tools/sprites/rig.gd"
## Alp: kutu kopmuş savaşçı. Ak tenli, dağınık uzun saçlı, gözlerinin çevresi kızıl boyalı; göğsü sargılı, eteği parçalanmış,
## sırtında yırtık pelerin. Zırh (armor) başını, omuzlarını ve giysisini değiştirir.

const HEADS := {
	"": [
		"......hh........", "...hhhhlh.......", "..hhlhhlhhh.....", ".hhlhhhhhlhh....", "hhlhhhhhhhhhh...",
		"hlhhhhhhshhh....", "hhhhhhsTTTT.....", "hlhhsrrrrrrr....", "hhhhsrErrEr.....", "hhhhsSrTTrTS....",
		".hlhsSTTTTS.....", ".hhhhsSkkS......", "h.hlhhsSS.......", "..h.hhdd........",
	],
	# Keçe abanın kukuletası
	"abasi": [
		"....xxx.........", "..xxXXXx........", ".xXXXYYXx.......", ".xXXYXXXXx......", "xXXYXXXXXXx.....",
		"xXXXXkkkkkx.....", "xXXXkhhTTTT.....", "xXXXkrrrrrrr....", "xXXkhrErrEr.....", "xXXkhSrTTrTS....",
		"xXXXkSTTTTS.....", ".xXXXkSkkS......", ".xXXXXkkk.......", "..xxXXx.........",
	],
	# Gölge zırhının yarım yüzlüğü
	"golge": [
		"......hh........", "...hhhhlh.......", "..hhlhhlhhh.....", ".hhlhhhhhlhh....", "hhlhhhhhhhhhh...",
		"hlhhhhhhshhh....", "hhhhhhsTTTT.....", "hlhhsrrrrrrr....", "hhhhsrErrEr.....", "hhhhiIIJJIJi....",
		".hlhiIkIkIkJ....", ".hhhhIIIIJ......", "h.hlhhiIJ.......", "..h.hhdd........",
	],
	# Demir kuyağın tulgası
	"kuyak": [
		".......g........", ".......g........", "......iIi.......", "....iiIIJi......", "...iIIIIIJi.....",
		"..iIIIIIIJJi....", "..iIIIIIIJJi....", ".hggggggggggH...", "hlhhsrrrrkrr....", "hhhhsrErrkEr....",
		"hhhhsSrTTkTS....", ".hlhsSTTTTS.....", ".hhhhsSkkS......", "h.hlhhsSS.......", "..h.hhdd........",
	],
	# Kam elbisesinin tüylü başlığı
	"elbise": [
		"..W...W.........", "..WW..WW..W.....", "..bW..bW..bW....", "...bW.bWb.bW....", "...kW.kWk.kW....",
		"..rrhrrhrrrh....", ".hlhhhhhhlhh....", "hlhhhhhhshhh....", "hhhhhhsTTTT.....", "hlhhsrrrrrrr....",
		"hhhhsrErrEr.....", "hhhhsSrTTrTS....", ".hlhsSTTTTS.....", ".hhhhsSkkS......", "h.hlhhsSS.......", "..h.hhdd........",
	],
}
const FIRE: Array[Color] = [Color("5e1512"), Color("d4581c"), Color("f59a2e"), Color("ffe08a")]
const STOOP := 7.0 ## Bütün pozlara eklenen kamburluk, derece

## Giyilen zırh: "" parçalanmış kaftan, "kuyak" demir pullu zırh, "abasi" keçe aba, "golge" gölge zırhı.
## Silah sayfaları zırh başına ayrı üretilir.
var armor := ""

var _head_colors := {
	h = Palette.HAIR[1], l = Palette.HAIR[3], s = Palette.ASHEN[1], S = Palette.ASHEN[2], T = Palette.ASHEN[3], d = Palette.ASHEN[0],
	r = Palette.CRIMSON[2], E = Palette.EMBER[3], k = Palette.OUTLINE, b = Palette.BONE[1], W = Palette.BONE[3],
	i = Palette.IRON[0], I = Palette.IRON[1], J = Palette.IRON[3], g = Palette.GOLD[1], H = Palette.GOLD[2],
	x = Palette.DUST[0], X = Palette.DUST[1], Y = Palette.DUST[2],
}


## Pozun kambur hali: avına eğilmiş gövde. Dönen karelerde (takla, serilme) poz olduğu gibi kalır.
func stance(p: Dictionary) -> Dictionary:
	var stoop := STOOP * clampf(1.0 - p.lean / 24.0, 0.0, 1.0) # Zaten öne atılmış gövde daha eğilmez
	return p if p.has("spin") else pose({lean = p.lean + stoop, hip = p.hip + Vector2(0, 0.8)}, p)


func draw(canvas: Canvas, raw: Dictionary) -> void:
	var p := stance(raw)
	_back(canvas, p)
	var guard: bool = p.get("guard", false)
	if not guard:
		_far_arm(canvas, p)
	_leg(canvas, p, "far")
	_leg(canvas, p, "near")
	_kaftan(canvas, p)
	_head(canvas, p)
	_near_arm(canvas, p)
	if guard:
		_far_arm(canvas, p)


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		_blade(canvas, p.dropped, 88.0)


## Yırtık pelerin ve savrulan saç: siluetin arkaya taşan parçası.
func _back(canvas: Canvas, p: Dictionary) -> void:
	if p.has("spin") and p.get("no_blade", false):
		return # Taklada gövdeye sarılır
	var top := shoulder(p)
	var sway: float = p.sway
	var low: float = minf(p.hip.y + (15.0 if armor == "abasi" else 13.0), -4.0)
	var points := PackedVector2Array([top + Vector2(3, -2), top + Vector2(-8, 1), p.hip + Vector2(-10 - sway * 0.6, -3)])
	for i in 8:
		points.append(Vector2(p.hip.x - 14.0 - sway + i * 2.2 + _hem_wave(p, i * 0.16), low - (5.0 if i % 2 == 1 else 0.0) + (i * 7 % 3)))
	points.append(p.hip + Vector2(2, -2))
	canvas.cloth(points, {"": Palette.COAL, "abasi": Palette.DUST, "golge": Palette.SHADE, "kuyak": Palette.WINE, "elbise": Palette.PELT}[armor], 4)
	if armor == "abasi":
		return # Saç kukuletanın içinde
	var flow := maxf(sway, 0.0)
	for k in 3:
		var lock := strand(top + Vector2(-3, -9 + k * 3), Vector2(-0.3 - k * 0.08 - flow * 0.12, 0.9 - flow * 0.1), 12.0, 5, sway * 0.1 + k * 0.3, 2.0, true)
		for part: Array in chain_capsules(lock, 1.8, 0.5):
			canvas.capsule(part[0], part[1], part[2], part[3], Palette.HAIR)


## Kumaşın ucunda dolaşan dalga; kumaş ne kadar savruluyorsa o kadar büyür.
func _hem_wave(p: Dictionary, along: float) -> float:
	return sin((p.get("flutter", 0.0) - along) * TAU) * (0.5 + absf(p.sway) * 0.3)


func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var bend := knee(p, side)
	var foot := ankle(p, side)
	var is_iron := armor == "kuyak"
	canvas.capsule(hip_joint(p, side), bend, 3.4, 2.6, Palette.COAL)
	canvas.capsule(bend, foot, 2.7, 2.1, Palette.IRON if is_iron else Palette.DUST)
	canvas.capsule(foot + Vector2(0, 0.6), toe(p, side, 4.4), 2.1, 1.5, Palette.COAL)
	for t: float in [0.25, 0.5, 0.75]:
		var at := bend.lerp(foot, t)
		canvas.line(at + Vector2(-2.4, 0.6), at + Vector2(2.4, -0.4), Palette.IRON[0] if is_iron else Palette.WRAP[1], true)


func _kaftan(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var top := shoulder(p)
	var near := knee(p, "near")
	var far := knee(p, "far")
	var back: float = minf(minf(near.x, far.x), hip.x - 3.0) - 3.6 - p.sway
	var front: float = maxf(maxf(near.x, far.x), hip.x + 3.0) + 2.6
	var hem: float = maxf(near.y, far.y) + 2.0
	var waist := hip + Vector2(0, -2)
	var ramp := _coat()
	# Dizlerle birlikte açılan, ucu parçalanmış etek
	var skirt := PackedVector2Array([waist + Vector2(-5.2, 0), waist + Vector2(5.6, 0)])
	for i in 9:
		skirt.append(Vector2(lerpf(front, back, i / 8.0) + _hem_wave(p, i * 0.2 + 0.4) * i / 8.0, hem - (5.0 if i % 2 == 1 else 0.0) - (i * 5 % 3)))
	canvas.cloth(skirt, ramp, 4)
	canvas.line(waist + Vector2(2.5, 0), Vector2(lerpf(hip.x + 2.0, front, 0.4), hem - 4), ramp[0], true)
	if armor == "kuyak":
		_kuyak_skirt(canvas, waist, front, back, hem)
	elif armor == "elbise":
		_elbise_skirt(canvas, front, back, hem)

	var across := Vector2.RIGHT.rotated(deg_to_rad(p.lean))
	canvas.cloth(PackedVector2Array([
		top - across * 7.0 + Vector2(0, 1), top - across * 3.0 + Vector2(0, -1.5),
		top + across * 4.0 + Vector2(0, -1.5), top + across * 7.0 + Vector2(0, 2),
		waist + Vector2(5.4, 0.5), waist + Vector2(-5.0, 0.5),
	]), ramp)
	if armor in ["kuyak", "golge"]:
		_kuyak_body(canvas, top, across, waist)
	elif armor == "elbise":
		_elbise_body(canvas, top, across, waist)
	else:
		_bare_chest(canvas, top, across, waist)
	# Çapraz kayış, geniş kemer ve kemere asılı kemikler
	canvas.line(top - across * 4.0 + Vector2(0, 2), waist + Vector2(4, -1), Palette.LEATHER[0], true)
	canvas.line(top - across * 5.0 + Vector2(0, 2), waist + Vector2(3, -1), Palette.LEATHER[3], true)
	for row in 4:
		canvas.line(waist + Vector2(-5.4, row - 1.5), waist + Vector2(5.6, row - 1.5), Palette.LEATHER[2 if row == 0 else 1], true)
	canvas.line(waist + Vector2(3, -1), waist + Vector2(3, 1), Palette.GOLD[1], true)
	canvas.dot(waist + Vector2(4, 0), Palette.GOLD[2], true)
	for i in 3:
		canvas.line(waist + Vector2(-3 + i * 2.4, 2), waist + Vector2(-3.4 + i * 2.4 - p.sway * 0.3, 4.5 + i % 2), Palette.BONE[1 + i % 2], true)
	# Omuz postu ve diş kolye
	canvas.capsule(top - across * 6.0 + Vector2(0, 1.6), top - across * 1.0 + Vector2(0, 0.6), 3.4, 2.4, Palette.PELT)
	for i in 5:
		canvas.dot(top + across * (i * 2.0 - 1.0) + Vector2(0, [3.0, 4.0, 4.6, 4.0, 3.0][i]), Palette.BONE[3])


## Açık göğüs, kirli sargı ve kapanmamış yara.
func _bare_chest(canvas: Canvas, top: Vector2, across: Vector2, waist: Vector2) -> void:
	canvas.cloth(PackedVector2Array([
		top + across * 0.5 + Vector2(0, 1), top + across * 5.8 + Vector2(0, 2), waist + Vector2(4.4, -1), waist + Vector2(1.0, -1),
	]), Palette.ASHEN)
	for t: float in [0.5, 0.7, 0.9]:
		var at := top.lerp(waist, t)
		canvas.line(at + Vector2(0, 1), at + Vector2(6, -0.5), Palette.WRAP[2], true)
	canvas.line(top + Vector2(2, 3), top + Vector2(5, 8), Palette.CRIMSON[2], true)


## Giysinin rengi: zırhsızken eski kızıl, keçe abada toprak, gölge zırhında gece moru, kuyağın altında is karası.
func _coat() -> Array[Color]:
	match armor:
		"abasi":
			return Palette.DUST
		"golge":
			return Palette.SHADE
		"kuyak":
			return Palette.COAL
		"elbise":
			return Palette.LEATHER
	return Palette.WINE


## Kam elbisesi: göğüste bakır çıngıraklar, bel üstünde dokuz kukla.
func _elbise_body(canvas: Canvas, top: Vector2, across: Vector2, waist: Vector2) -> void:
	for i in 9:
		var at := waist + Vector2(-4.5 + i * 1.2, -3.0)
		canvas.dot(at, Palette.CRIMSON[2], true)
		canvas.dot(at + Vector2(0, 1), Palette.BONE[3], true)
	for at: Vector2 in [top - across * 2.5 + Vector2(0, 5), top + across * 2.5 + Vector2(0, 5), top + Vector2(0.5, 8)]:
		canvas.ellipse(at, Vector2(1.5, 1.5), Palette.BRASS)


## Etekten sarkan kızıl, gök ve deri şeritler.
func _elbise_skirt(canvas: Canvas, front: float, back: float, hem: float) -> void:
	for i in 8:
		var x := lerpf(back, front, i / 7.0)
		var ramp: Array[Color] = [Palette.CRIMSON, Palette.SKY, Palette.LEATHER][i % 3]
		canvas.line(Vector2(x, hem - 5.0), Vector2(x - 0.8, hem + 2.5 + i % 2), ramp[2])


## Göktürk tipi pullu zırh: sıra sıra demir pullar, kenarı deri bağlı.
func _kuyak_body(canvas: Canvas, top: Vector2, across: Vector2, waist: Vector2) -> void:
	var plates := PackedVector2Array([
		top - across * 5.4 + Vector2(0, 2.5), top + across * 5.6 + Vector2(0, 2.5),
		waist + Vector2(5.2, -0.5), waist + Vector2(-4.8, -0.5),
	])
	canvas.cloth(plates, Palette.IRON)
	_plate_rows(canvas, top.y + 4.0, waist.y - 1.0, waist.x - 5.0, waist.x + 5.5)


func _kuyak_skirt(canvas: Canvas, waist: Vector2, front: float, back: float, hem: float) -> void:
	var low := lerpf(waist.y, hem, 0.62)
	var near := lerpf(waist.x + 5.5, front, 0.8)
	var far := lerpf(waist.x - 5.0, back, 0.8)
	var skirt := PackedVector2Array([
		waist + Vector2(-5.0, 0), waist + Vector2(5.5, 0), Vector2(near, low), Vector2(far, low + 0.5),
	])
	canvas.cloth(skirt, Palette.IRON)
	_plate_rows(canvas, waist.y + 2.0, low, back, front)
	canvas.line(Vector2(far, low + 0.5), Vector2(near, low), Palette.LEATHER[2], true)


## Pulların alt kenarları: iki pikselde bir koyu çizgi, sıralar arasında kaydırılmış dikiş noktaları.
func _plate_rows(canvas: Canvas, from_y: float, to_y: float, left: float, right: float) -> void:
	var row := 0
	var y := from_y
	while y < to_y:
		canvas.line(Vector2(left, y), Vector2(right, y), Palette.IRON[0], true)
		var x := left + (1.0 if row % 2 == 0 else 2.5)
		while x < right:
			canvas.dot(Vector2(x, y - 1.0), Palette.IRON[3], true)
			x += 3.0
		y += 2.0
		row += 1


func _head(canvas: Canvas, p: Dictionary) -> void:
	var rows: Array = HEADS[armor]
	var neck := shoulder(p) + Vector2(1.5, -0.5).rotated(deg_to_rad(p.lean))
	canvas.stamp(rows, _head_colors, neck, Vector2(5.5, rows.size() - 1.0), p.lean * 0.35 + p.head)


func _near_arm(canvas: Canvas, p: Dictionary) -> void:
	var start := shoulder(p) + Vector2(-2.5, 2.0)
	var hand := reach(start, start + p.hand, UPPER_ARM + FOREARM)
	var elbow := joint(start, hand, UPPER_ARM, FOREARM, -1.0)
	if p.get("stick", false):
		_stick(canvas, hand, p.blade, p.get("fire", false))
	elif p.get("flask", false):
		_flask(canvas, hand, p.blade)
	elif not p.get("no_blade", false):
		_blade(canvas, hand, p.blade)
	_sleeve(canvas, start, elbow, hand)


func _far_arm(canvas: Canvas, p: Dictionary) -> void:
	var start := shoulder(p) + Vector2(3.0, 2.0)
	var hand := reach(start, start + p.far_hand, UPPER_ARM + FOREARM)
	var elbow := joint(start, hand, UPPER_ARM, FOREARM, -1.0)
	_sleeve(canvas, start, elbow, hand)
	if p.get("drum", false):
		_drum(canvas, hand)
	elif not p.get("no_shield", false):
		_shield(canvas, hand, p.get("shield_width", 3.6))


func _sleeve(canvas: Canvas, start: Vector2, elbow: Vector2, hand: Vector2) -> void:
	var is_bare := armor == ""
	canvas.capsule(start, elbow, 3.2, 2.5, Palette.ASHEN if is_bare else _coat())
	canvas.capsule(elbow, hand, 2.5, 2.1, Palette.WRAP if is_bare else Palette.DUST)
	if armor in ["kuyak", "golge"]:
		# Omuzluk ve demir kolluk
		canvas.capsule(start + Vector2(0, -1), start.lerp(elbow, 0.6), 4.2 if armor == "kuyak" else 3.6, 3.1, Palette.IRON)
		canvas.line(start + Vector2(-3, 2), start + Vector2(3, 2), Palette.IRON[0], true)
		canvas.capsule(elbow.lerp(hand, 0.2), elbow.lerp(hand, 0.8), 2.8, 2.5, Palette.IRON)
	for t: float in [0.3, 0.55, 0.8]:
		var at := elbow.lerp(hand, t)
		canvas.line(at + Vector2(-1.5, -1.5), at + Vector2(1.5, 1.5), Palette.WRAP[1], true)
	canvas.capsule(hand, hand, 2.0, 2.0, Palette.ASHEN)


## Pençe izli demir kalkan
func _shield(canvas: Canvas, at: Vector2, width: float) -> void:
	canvas.ellipse(at, Vector2(width, 8.8), Palette.IRON)
	canvas.ellipse(at + Vector2(0.4, 0), Vector2(width - 1.1, 7.2), Palette.DUST)
	canvas.ellipse(at + Vector2(0.6, 0), Vector2(maxf(width * 0.4, 1.2), 2.4), Palette.IRON)
	for k in 3:
		canvas.line(at + Vector2(-1.5 + k * 1.4, -5.5), at + Vector2(-0.5 + k * 1.4, -1.5), Palette.OUTLINE, true)


## Kılıç hafif geriye eğridir; ağzı açık ve çentikli, sırtı koyu.
func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	var side := direction.rotated(PI * 0.5)
	for i in range(0, 89):
		var t := i / 88.0
		var at := hand + direction * lerpf(2.0, 24.0, t) - side * (t * t * 3.2)
		canvas.dot(at, Palette.STEEL[1])
		if t < 0.93:
			canvas.dot(at + side * 0.9, Palette.STEEL[2 if t < 0.55 else 3])
	for i: float in [9.0, 14.0, 15.0, 19.0]:
		canvas.dot(hand + direction * i + side * 0.6, Palette.STEEL[0], true)
	canvas.line(hand - direction * 3.5, hand + direction * 1.0, Palette.WRAP[1])
	canvas.line(hand + direction * 2.0 - side * 2.4, hand + direction * 2.0 + side * 2.4, Palette.GOLD[2])
	canvas.dot(hand - direction * 4.0, Palette.GOLD[3])


func _flask(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var direction := blade_direction(angle)
	canvas.capsule(hand + direction * 1.0, hand - direction * 3.5, 2.2, 3.4, Palette.BONE)
	canvas.line(hand + direction * 2.5, hand + direction * 5.0, Palette.LEATHER[3])


## Kam davulu: tek yüzlü, kasnağı yuvarlak; kenarında çıngıraklar.
func _drum(canvas: Canvas, at: Vector2) -> void:
	canvas.ellipse(at + Vector2(1, 0), Vector2(4.2, 8.0), Palette.LEATHER)
	canvas.ellipse(at + Vector2(1.6, 0), Vector2(3.0, 6.6), Palette.BONE)
	canvas.line(at + Vector2(1.6, -5), at + Vector2(1.6, 5), Palette.CRIMSON[2], true)
	canvas.line(at + Vector2(0, 0), at + Vector2(3, 0), Palette.CRIMSON[2], true)
	for y: float in [-6.0, 0.0, 6.0]:
		canvas.dot(at + Vector2(-2.6, y), Palette.GOLD[3], true)


## Davul tokmağı: kısa, ucu keçe sarılı.
func _stick(canvas: Canvas, hand: Vector2, angle: float, burning := false) -> void:
	var direction := blade_direction(angle)
	canvas.line(hand - direction * 2.0, hand + direction * 7.0, Palette.BARK[2])
	canvas.capsule(hand + direction * 7.0, hand + direction * 8.5, 1.5, 1.5, Palette.FUR)
	if burning: # Alazlamanın yağlı paçavrası
		for i in 5:
			var at := hand + direction * 8.0 + Vector2(0, -i * 1.7)
			canvas.ellipse(at, Vector2(2.6 - i * 0.45, 1.6), FIRE)


func animations() -> Dictionary:
	var stand := rest
	var ready := pose({hip = Vector2(0, -18.5), lean = 8.0, near_foot = Vector2(-8, 0), far_foot = Vector2(7, 0)})
	return {
		Idle = {fps = 5.0, loop = true, frames = _idle(stand)},
		Run = {fps = 14.0, loop = true, frames = gait(
				pose({hip = Vector2(0, -19.0), lean = 12.0, hand = Vector2(1, 11), far_hand = Vector2(2, 10), blade = 112.0, sway = 2.0}),
				8, 11.0, 7.0, 0.42, 0.9, 5.0)},
		Sprint = {fps = 18.0, loop = true, frames = gait(
				pose({hip = Vector2(0, -18.5), lean = 24.0, head = -6.0, hand = Vector2(-5, 9), far_hand = Vector2(2, 9), blade = 250.0, sway = 4.5}),
				8, 12.5, 9.0, 0.36, 1.2, 6.0)},
		Jump = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -20.5), lean = 6.0, near_foot = Vector2(-7, -1), near_toe = 45.0, far_foot = Vector2(6, -7), hand = Vector2(-4, 10), far_hand = Vector2(7, 4), blade = 140.0, sway = -1.0}),
			pose({hip = Vector2(0, -21.5), lean = 8.0, near_foot = Vector2(-6, -4), near_toe = 40.0, far_foot = Vector2(6, -9), hand = Vector2(-5, 9), far_hand = Vector2(8, 3), blade = 145.0, sway = -0.5}),
		]},
		Fall = {fps = 8.0, loop = true, frames = [
			pose({hip = Vector2(0, -21.0), lean = 4.0, near_foot = Vector2(-6, -6), near_toe = 25.0, far_foot = Vector2(6, -3), far_toe = 10.0, hand = Vector2(-9, 3), far_hand = Vector2(9, 1), blade = -62.0, sway = 2.5}),
			pose({hip = Vector2(0, -21.0), lean = 4.0, near_foot = Vector2(-6, -7), near_toe = 25.0, far_foot = Vector2(6, -3), far_toe = 10.0, hand = Vector2(-9, 2), far_hand = Vector2(9, 0), blade = -56.0, sway = 3.5}),
		]},
		Roll = {fps = 18.0, loop = false, frames = _roll()},
		light_1_windup = {fps = 10.0, loop = false, frames = _windup_1(ready)},
		light_1_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(2, -18), lean = 14.0, far_foot = Vector2(12, 0), hand = Vector2(12, -2), far_hand = Vector2(-1, 8), blade = 70.0, sway = 3.0}, ready),
			pose({hip = Vector2(3, -17.5), lean = 18.0, far_foot = Vector2(13, 0), hand = Vector2(12, 6), far_hand = Vector2(-3, 7), blade = 112.0, sway = 3.5}, ready),
		]},
		light_1_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -17.5), lean = 18.0, far_foot = Vector2(13, 0), hand = Vector2(8, 10), far_hand = Vector2(-2, 8), blade = 138.0, sway = 1.5}, ready),
			pose({hip = Vector2(2, -18), lean = 13.0, far_foot = Vector2(11, 0), hand = Vector2(6, 11), far_hand = Vector2(1, 10), blade = 138.0}, ready),
			pose({hip = Vector2(1, -19), lean = 8.0, far_foot = Vector2(7, 0), hand = Vector2(5, 11), far_hand = Vector2(3, 11), blade = 128.0}, ready),
		]},
		light_2_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -18), lean = 14.0, far_foot = Vector2(10, 0), hand = Vector2(2, 12), blade = 170.0, far_hand = Vector2(4, 9)}, ready),
			pose({hip = Vector2(0, -17.5), lean = 10.0, far_foot = Vector2(9, 0), hand = Vector2(-6, 11), blade = 215.0, far_hand = Vector2(7, 7)}, ready),
			pose({hip = Vector2(-1, -17.5), lean = 8.0, far_foot = Vector2(9, 0), hand = Vector2(-9, 9), blade = 235.0, far_hand = Vector2(8, 6)}, ready),
		]},
		light_2_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -18), lean = 14.0, far_foot = Vector2(13, 0), hand = Vector2(11, 6), blade = 110.0, far_hand = Vector2(-2, 8), sway = 3.0}, ready),
			pose({hip = Vector2(4, -18.5), lean = 10.0, far_foot = Vector2(14, 0), hand = Vector2(11, -6), blade = 45.0, far_hand = Vector2(-5, 7), sway = 3.5}, ready),
		]},
		light_2_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -18.5), lean = 6.0, far_foot = Vector2(14, 0), hand = Vector2(6, -10), blade = 5.0, far_hand = Vector2(-4, 8), sway = 1.5}, ready),
			pose({hip = Vector2(3, -18.5), lean = 6.0, far_foot = Vector2(11, 0), hand = Vector2(9, 1), blade = 55.0, far_hand = Vector2(0, 10)}, ready),
			pose({hip = Vector2(1, -19), lean = 6.0, far_foot = Vector2(7, 0), hand = Vector2(6, 9), blade = 105.0, far_hand = Vector2(3, 11)}, ready),
		]},
		light_3_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -18), lean = 4.0, far_foot = Vector2(10, 0), hand = Vector2(2, -8), blade = -10.0, far_hand = Vector2(8, 4)}, ready),
			pose({hip = Vector2(-2, -16.5), lean = -10.0, hand = Vector2(-9, -5), blade = -80.0, far_hand = Vector2(10, 1), sway = -2.0}, ready),
			pose({hip = Vector2(-4, -15.5), lean = -14.0, hand = Vector2(-11, 0), blade = -105.0, far_hand = Vector2(11, 0), sway = -3.0}, ready),
		]},
		light_3_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -16), lean = 20.0, far_foot = Vector2(15, 0), near_foot = Vector2(-12, 0), hand = Vector2(13, -3), blade = 60.0, far_hand = Vector2(-6, 6), sway = 5.0}, ready),
			pose({hip = Vector2(4, -14.5), lean = 26.0, head = -10.0, far_foot = Vector2(16, 0), near_foot = Vector2(-12, 0), hand = Vector2(13, 4), blade = 98.0, far_hand = Vector2(-9, 5), sway = 6.0}, ready),
		]},
		light_3_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(5, -14), lean = 30.0, head = -10.0, far_foot = Vector2(18, 0), near_foot = Vector2(-11, 0), hand = Vector2(7, 11), blade = 150.0, far_hand = Vector2(-6, 8), sway = 3.0}, ready),
			pose({hip = Vector2(6, -15), lean = 26.0, head = -8.0, far_foot = Vector2(16, 0), hand = Vector2(4, 12), blade = 160.0, far_hand = Vector2(-2, 10)}, ready),
			pose({hip = Vector2(2, -18), lean = 12.0, far_foot = Vector2(9, 0), hand = Vector2(5, 11), blade = 132.0, far_hand = Vector2(3, 11)}, ready),
		]},
		air_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -22), lean = -4.0, near_foot = Vector2(-6, -7), far_foot = Vector2(7, -9), near_toe = 30.0, hand = Vector2(-3, -10), blade = -35.0, far_hand = Vector2(8, 4), sway = 2.0}),
			pose({hip = Vector2(0, -22), lean = -10.0, near_foot = Vector2(-7, -7), far_foot = Vector2(7, -10), near_toe = 30.0, hand = Vector2(-6, -10), blade = -65.0, far_hand = Vector2(9, 2), sway = 3.0}),
		]},
		air_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -22), lean = 20.0, near_foot = Vector2(-9, -8), far_foot = Vector2(5, -9), near_toe = 40.0, hand = Vector2(13, 0), blade = 75.0, far_hand = Vector2(-3, 7), sway = 4.0}),
			pose({hip = Vector2(1, -22), lean = 28.0, near_foot = Vector2(-10, -9), far_foot = Vector2(4, -8), near_toe = 40.0, hand = Vector2(10, 9), blade = 130.0, far_hand = Vector2(-5, 6), sway = 5.0}),
		]},
		air_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -21), lean = 22.0, near_foot = Vector2(-8, -6), far_foot = Vector2(5, -5), near_toe = 30.0, hand = Vector2(4, 12), blade = 165.0, far_hand = Vector2(0, 9), sway = 3.0}),
			pose({hip = Vector2(0, -20), lean = 10.0, near_foot = Vector2(-6, -3), far_foot = Vector2(6, -2), hand = Vector2(3, 12), blade = 145.0, far_hand = Vector2(4, 9), sway = 2.0}),
		]},
		dash_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(1, -17), lean = 26.0, head = -10.0, near_foot = Vector2(-11, 0), far_foot = Vector2(9, 0), hand = Vector2(-9, 8), blade = 245.0, far_hand = Vector2(8, 6), sway = 4.0}),
			pose({hip = Vector2(2, -15.5), lean = 30.0, head = -14.0, near_foot = Vector2(-13, 0), far_foot = Vector2(11, 0), hand = Vector2(-11, 6), blade = 262.0, far_hand = Vector2(9, 5), sway = 5.0}),
		]},
		dash_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(5, -14), lean = 30.0, head = -14.0, near_foot = Vector2(-13, 0), far_foot = Vector2(17, 0), hand = Vector2(12, 6), blade = 100.0, far_hand = Vector2(-8, 4), sway = 6.0}),
			pose({hip = Vector2(6, -14.5), lean = 24.0, head = -10.0, near_foot = Vector2(-13, 0), far_foot = Vector2(18, 0), hand = Vector2(12, -4), blade = 48.0, far_hand = Vector2(-9, 4), sway = 6.0}),
		]},
		dash_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(6, -14.5), lean = 12.0, near_foot = Vector2(-11, 0), far_foot = Vector2(17, 0), hand = Vector2(7, -9), blade = 10.0, far_hand = Vector2(-6, 7), sway = 3.0}),
			pose({hip = Vector2(5, -15.5), lean = 10.0, near_foot = Vector2(-9, 0), far_foot = Vector2(14, 0), hand = Vector2(10, 2), blade = 70.0, far_hand = Vector2(-2, 9)}),
			pose({hip = Vector2(1, -18.5), lean = 8.0, near_foot = Vector2(-7, 0), far_foot = Vector2(8, 0), hand = Vector2(6, 10), blade = 115.0, far_hand = Vector2(3, 11)}),
		]},
		roll_cut_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -12.5), lean = 30.0, near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0), hand = Vector2(-5, 10), blade = 225.0, far_hand = Vector2(7, 7), sway = 2.0}),
		]},
		roll_cut_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -14), lean = 20.0, near_foot = Vector2(-10, 0), far_foot = Vector2(12, 0), hand = Vector2(12, 5), blade = 100.0, far_hand = Vector2(-4, 7), sway = 3.0}),
			pose({hip = Vector2(3, -17), lean = 6.0, near_foot = Vector2(-9, 0), far_foot = Vector2(12, 0), hand = Vector2(10, -8), blade = 30.0, far_hand = Vector2(-6, 6), sway = 4.0}),
		]},
		roll_cut_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(3, -17.5), lean = 4.0, near_foot = Vector2(-8, 0), far_foot = Vector2(11, 0), hand = Vector2(7, -7), blade = 25.0, far_hand = Vector2(-3, 8), sway = 1.5}),
			pose({hip = Vector2(1, -18.5), lean = 6.0, near_foot = Vector2(-7, 0), far_foot = Vector2(8, 0), hand = Vector2(8, 6), blade = 85.0, far_hand = Vector2(2, 10)}),
		]},
		execute_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(0, -18), lean = 4.0, hand = Vector2(2, 4), blade = 60.0, far_hand = Vector2(8, 4)}, ready),
			pose({hip = Vector2(-3, -16), lean = -6.0, hand = Vector2(-8, 2), blade = 82.0, far_hand = Vector2(11, 2), sway = -2.0}, ready),
			pose({hip = Vector2(-5, -15), lean = -8.0, hand = Vector2(-12, 1), blade = 88.0, far_hand = Vector2(12, 1), sway = -3.0}, ready),
		]},
		execute_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -14.5), lean = 20.0, head = -8.0, near_foot = Vector2(-13, 0), far_foot = Vector2(15, 0), hand = Vector2(12, 1), blade = 92.0, far_hand = Vector2(-9, 4), sway = 6.0}, ready),
		]},
		execute_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -14.5), lean = 20.0, head = -8.0, near_foot = Vector2(-13, 0), far_foot = Vector2(15, 0), hand = Vector2(12, 1), blade = 92.0, far_hand = Vector2(-9, 4), sway = 2.0}, ready),
			pose({hip = Vector2(5, -15.5), lean = 10.0, far_foot = Vector2(15, 0), hand = Vector2(2, 5), blade = 88.0, far_hand = Vector2(8, 6)}, ready),
			pose({hip = Vector2(2, -18), lean = 6.0, far_foot = Vector2(9, 0), hand = Vector2(10, 9), blade = 160.0, far_hand = Vector2(3, 11), sway = 2.0}, ready),
		]},
		heavy_windup = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(-1, -18), lean = 2.0, hand = Vector2(6, 2), blade = 60.0, far_hand = Vector2(7, 4)}, ready),
			pose({hip = Vector2(-2, -17.5), lean = -4.0, hand = Vector2(2, -9), blade = 0.0, far_hand = Vector2(5, -5)}, ready),
			pose({hip = Vector2(-3, -17), lean = -9.0, hand = Vector2(-4, -12), blade = -50.0, far_hand = Vector2(2, -9)}, ready),
			pose({hip = Vector2(-4, -16.5), lean = -12.0, hand = Vector2(-6, -11), blade = -75.0, far_hand = Vector2(0, -9)}, ready),
		]},
		heavy_active = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(4, -17), lean = 18.0, far_foot = Vector2(15, 0), hand = Vector2(13, -4), blade = 62.0, far_hand = Vector2(8, 2), sway = 4.0}, ready),
			pose({hip = Vector2(6, -14.5), lean = 32.0, head = -10.0, far_foot = Vector2(17, 0), hand = Vector2(10, 9), blade = 118.0, far_hand = Vector2(5, 10), sway = 5.0}, ready),
		]},
		heavy_recovery = {fps = 10.0, loop = false, frames = [
			pose({hip = Vector2(6, -14), lean = 34.0, head = -8.0, far_foot = Vector2(17, 0), hand = Vector2(8, 11), blade = 124.0, far_hand = Vector2(4, 11), sway = 2.0}, ready),
			pose({hip = Vector2(6, -14), lean = 33.0, head = -10.0, far_foot = Vector2(17, 0), hand = Vector2(8, 11), blade = 124.0, far_hand = Vector2(4, 11)}, ready),
			pose({hip = Vector2(4, -16), lean = 22.0, head = -6.0, far_foot = Vector2(13, 0), hand = Vector2(6, 11), blade = 130.0, far_hand = Vector2(3, 11)}, ready),
			pose({hip = Vector2(1, -18.5), lean = 10.0, far_foot = Vector2(8, 0), hand = Vector2(5, 11), blade = 125.0, far_hand = Vector2(3, 11)}, ready),
		]},
		Block = {fps = 4.0, loop = true, frames = _block_frames()},
		Block_move = {fps = 8.0, loop = true, frames = _block_walk()},
		Heal = {fps = 7.3, loop = false, frames = _heal()},
		Cast = {fps = 10.0, loop = false, frames = _cast()},
		Cast_davul = {fps = 12.0, loop = false, frames = _cast_drum()},
		Cast_alazlama = {fps = 12.0, loop = false, frames = _cast_fire()},
		Cast_aba_toz = {fps = 10.0, loop = false, frames = _cast_bear()},
		Cast_kut_cekme = {fps = 10.0, loop = false, frames = _cast_draw()},
		Cast_yel_solugu = {fps = 10.0, loop = false, frames = _cast_breath()},
		Cast_bori_cagrisi = {fps = 10.0, loop = false, frames = _cast_howl()},
		Spirit = {fps = 10.0, loop = false, frames = _kneel()},
		Hurt = {fps = 12.0, loop = false, frames = [
			pose({hip = Vector2(-2, -18.5), lean = -20.0, head = -14.0, near_foot = Vector2(-8, 0), far_foot = Vector2(6, 0), hand = Vector2(5, 8), far_hand = Vector2(9, 4), blade = 100.0, sway = -3.0}),
			pose({hip = Vector2(-3, -17.5), lean = -14.0, head = -4.0, near_foot = Vector2(-9, 0), far_foot = Vector2(6, 0), hand = Vector2(4, 10), far_hand = Vector2(8, 7), blade = 120.0, sway = -2.0}),
			pose({hip = Vector2(-2, -17.0), lean = 10.0, head = 14.0, near_foot = Vector2(-9, 0), far_foot = Vector2(6, 0), hand = Vector2(3, 12), far_hand = Vector2(3, 11), blade = 135.0}),
		]},
		Dead = {fps = 9.0, loop = false, frames = _dead()},
		Ride = {fps = 4.0, loop = true, frames = _ride_idle()},
		Ride_move = {fps = 14.0, loop = true, frames = _ride_gallop()},
		ride_windup = {fps = 10.0, loop = false, frames = [
			pose({lean = 2.0, hand = Vector2(-1, -3), blade = -35.0, far_hand = Vector2(9, 5)}, _seat()),
			pose({lean = -4.0, hand = Vector2(-6, -6), blade = -78.0, far_hand = Vector2(9, 4)}, _seat()),
		]},
		ride_active = {fps = 10.0, loop = false, frames = [
			pose({lean = 18.0, hand = Vector2(13, 0), blade = 95.0, far_hand = Vector2(8, 6), sway = 3.0}, _seat()),
			pose({lean = 24.0, head = -8.0, hand = Vector2(10, 11), blade = 150.0, far_hand = Vector2(8, 6), sway = 4.0}, _seat()),
		]},
		ride_recovery = {fps = 10.0, loop = false, frames = [
			pose({lean = 16.0, hand = Vector2(7, 10), blade = 140.0, far_hand = Vector2(8, 6)}, _seat()),
			_seat(),
		]},
	}


## Eyerde oturuş: kalça atın sırtında (at.gd SADDLE), ayak üzengide, sol el dizginde.
func _seat() -> Dictionary:
	return pose({
		hip = Vector2(-1, -34.0), lean = 8.0, head = 0.0, near_foot = Vector2(3, -19), far_foot = Vector2(4, -19),
		near_toe = 10.0, far_toe = 10.0, hand = Vector2(7, 8), far_hand = Vector2(9, 6), blade = 120.0, airborne = true,
	})


func _ride_idle() -> Array:
	var seat := _seat()
	var frames := []
	for breath: float in [0.0, 0.5, 1.0, 0.5]:
		frames.append(pose({hip = seat.hip + Vector2(0, breath * 0.5), lean = seat.lean + breath}, seat))
	return frames


## Dörtnalda alp atın adımıyla iner kalkar; kare sayısı atın "Gallop" satırıyla aynıdır.
func _ride_gallop() -> Array:
	var seat := pose({lean = 16.0, head = -4.0, hand = Vector2(9, 6), far_hand = Vector2(10, 5)}, _seat())
	var frames := []
	for i in 8:
		var phase := i / 8.0
		frames.append(pose({
			hip = seat.hip + Vector2(sin(phase * TAU) * 0.6, -absf(sin(phase * TAU)) * 1.5),
			lean = seat.lean + cos(phase * TAU) * 3.0, sway = 2.0 + sin(phase * TAU) * 1.5,
		}, seat))
	return frames


func _idle(stand: Dictionary) -> Array:
	var frames := []
	for breath: float in [0.0, 0.5, 1.0, 0.5]:
		frames.append(pose({
			hip = stand.hip + Vector2(0, breath * 0.6), lean = stand.lean + breath * 1.5,
			hand = stand.hand + Vector2(0, -breath * 0.5), far_hand = stand.far_hand + Vector2(0, -breath * 0.5),
			blade = stand.blade + breath * 2.0, sway = breath * 0.8,
		}, stand))
	return frames


func _windup_1(ready: Dictionary) -> Array:
	return [
		pose({lean = 4.0, hand = Vector2(3, 4), far_hand = Vector2(6, 8), blade = 40.0}, ready),
		pose({hip = Vector2(-1, -18), lean = 0.0, hand = Vector2(-3, -7), far_hand = Vector2(8, 6), blade = -25.0}, ready),
		pose({hip = Vector2(-2, -18), lean = -4.0, hand = Vector2(-6, -8), far_hand = Vector2(9, 5), blade = -60.0}, ready),
	]


func _roll() -> Array:
	var tuck := pose({
		hip = Vector2(-2, -9.5), lean = 62.0, head = 34.0, near_foot = Vector2(3, -2), far_foot = Vector2(5, -3),
		hand = Vector2(-2, 9), far_hand = Vector2(3, 9), no_blade = true, no_shield = true, pivot = Vector2(2, -11), grounded = true,
	})
	var frames := [pose({hip = Vector2(0, -14), lean = 40.0, head = 10.0, near_foot = Vector2(-7, 0), far_foot = Vector2(6, 0), hand = Vector2(4, 11), far_hand = Vector2(7, 10), no_blade = true, no_shield = true, sway = 2.0})]
	for i in 6:
		frames.append(pose({spin = 30.0 + i * 60.0}, tuck))
	frames.append(pose({hip = Vector2(0, -14), lean = 30.0, near_foot = Vector2(-6, 0), far_foot = Vector2(7, 0), hand = Vector2(4, 11), far_hand = Vector2(5, 10), blade = 130.0, sway = 1.0}))
	return frames


func _guard() -> Dictionary:
	return pose({
		hip = Vector2(-1, -17.5), lean = 8.0, head = 2.0, near_foot = Vector2(-8, 0), far_foot = Vector2(6, 0),
		hand = Vector2(-6, 9), far_hand = Vector2(10, 5), blade = 222.0, guard = true, shield_width = 4.6,
	})


func _block_frames() -> Array:
	var guard := _guard()
	return [guard, pose({hip = guard.hip + Vector2(0, 0.6), far_hand = guard.far_hand + Vector2(0, 0.5)}, guard)]


func _block_walk() -> Array:
	var frames := gait(_guard(), 6, 6.0, 3.0, 0.55, 0.5, 0.0)
	return frames


func _heal() -> Array:
	var down := pose({flask = true, hand = Vector2(3, 10), blade = 20.0})
	var drink := pose({flask = true, lean = -6.0, head = -22.0, hand = Vector2(10, -3), blade = -115.0})
	return [
		down, blend(down, drink, 0.5), blend(down, drink, 0.85), drink,
		pose({hip = Vector2(0, -19), hand = Vector2(10, -4)}, drink), drink,
		blend(down, drink, 0.5), down,
	]


## Kam davulu: davul kalkar, tokmak iki kez iner. Büyü dördüncü karede (0.4 sn) çıkar.
func _cast() -> Array:
	var base := {drum = true, stick = true, no_blade = true, no_shield = true, far_hand = Vector2(9, -5), head = -10.0}
	var lifted := pose(base.merged({lean = -4.0, hand = Vector2(-3, -9), blade = -80.0}))
	var struck := pose(base.merged({lean = 6.0, hand = Vector2(6, -3), blade = 20.0, sway = 1.0}))
	var low := pose(base.merged({far_hand = Vector2(6, 2), hand = Vector2(2, 6), blade = 60.0, head = 0.0}))
	return [low, blend(low, lifted, 0.5), lifted, struck, struck, lifted, struck, blend(struck, low, 0.5), low]


## Davul: tokmak geriye kalkar, dördüncü karede deriye iner. Tuş basılıysa ikinci kareden yeniden oynar.
func _cast_drum() -> Array:
	var base := {drum = true, stick = true, no_blade = true, no_shield = true, far_hand = Vector2(10, -6), head = -8.0}
	var lifted := pose(base.merged({lean = -8.0, hand = Vector2(-9, -8), blade = -70.0, far_foot = Vector2(8, 0)}, true))
	var struck := pose(base.merged({hip = Vector2(2, -17.5), lean = 10.0, hand = Vector2(8, -3), blade = 62.0, far_foot = Vector2(11, 0), near_foot = Vector2(-9, 0), sway = 2.0}, true))
	var low := pose(base.merged({far_hand = Vector2(7, 1), hand = Vector2(0, 7), blade = 60.0, head = 0.0}, true))
	return [low, lifted, lifted, struck, struck, blend(struck, lifted, 0.4), low]


## Alazlama: tokmağı yere sürtüp tutuşturur, ateşi çevresinde dolandırır, başının üstüne kaldırır.
func _cast_fire() -> Array:
	var base := {stick = true, fire = true, no_blade = true, no_shield = true, hip = Vector2(0, -14.0), near_foot = Vector2(-10, 0), far_foot = Vector2(11, 0)}
	var scrape := pose(base.merged({lean = 30.0, hand = Vector2(-7, 12), blade = 205.0, far_hand = Vector2(8, 6), fire = false}, true))
	var drag := pose(base.merged({lean = 32.0, hand = Vector2(4, 13), blade = 150.0, far_hand = Vector2(-4, 7), sway = 2.0}, true))
	var sweep := pose(base.merged({hip = Vector2(2, -15.5), lean = 18.0, hand = Vector2(13, 5), blade = 100.0, far_hand = Vector2(-8, 4), sway = 4.0}, true))
	var around := pose(base.merged({hip = Vector2(0, -17.0), lean = -4.0, hand = Vector2(-11, 1), blade = 265.0, far_hand = Vector2(9, 3), sway = -4.0}, true))
	var raised := pose(base.merged({hip = Vector2(0, -19.0), lean = -6.0, head = -14.0, hand = Vector2(2, -13), blade = 5.0, far_hand = Vector2(7, 6), near_foot = Vector2(-7, 0), far_foot = Vector2(7, 0), sway = 2.0}, true))
	return [scrape, drag, sweep, around, sweep, raised, raised, raised, blend(raised, pose({stick = true, no_blade = true, no_shield = true}), 0.5), pose({stick = true, no_blade = true, no_shield = true})]


## Aba Töz: davulu iki eliyle göğsüne basar, başını eğer, sonra omuzlarını gerip doğrulur.
func _cast_bear() -> Array:
	var base := {drum = true, no_blade = true, no_shield = true}
	var offered := pose(base.merged({lean = 0.0, far_hand = Vector2(11, -1), hand = Vector2(9, 1), head = -6.0}, true))
	var pressed := pose(base.merged({hip = Vector2(-1, -16.5), lean = 16.0, head = 16.0, far_hand = Vector2(4, 4), hand = Vector2(6, 5), near_foot = Vector2(-8, 0), far_foot = Vector2(8, 0)}, true))
	var broad := pose(base.merged({hip = Vector2(0, -18.5), lean = -8.0, head = -12.0, far_hand = Vector2(9, 6), hand = Vector2(-9, 8), near_foot = Vector2(-10, 0), far_foot = Vector2(10, 0), sway = 2.0}, true))
	return [offered, blend(offered, pressed, 0.6), pressed, pressed, broad, broad, broad, blend(broad, rest, 0.6)]


## Kut Çekme: boş elini uzatır, yumruğunu kapayıp kendine çeker; son kare tuş bırakılana kadar kalır.
func _cast_draw() -> Array:
	var base := {no_blade = true, no_shield = true, near_foot = Vector2(-10, 0), far_foot = Vector2(9, 0)}
	var gather := pose(base.merged({lean = 4.0, hand = Vector2(-6, 5), far_hand = Vector2(5, 7)}, true))
	var reached := pose(base.merged({hip = Vector2(2, -17.5), lean = 18.0, hand = Vector2(6, 9), far_hand = Vector2(14, -3), head = -6.0, sway = 3.0}, true))
	var held := pose(base.merged({hip = Vector2(-3, -16.0), lean = -10.0, hand = Vector2(-8, 8), far_hand = Vector2(12, -2), head = -4.0, sway = -2.0}, true))
	return [gather, reached, reached, held, blend(held, reached, 0.12), held]


## Yel Soluğu: göğsünü şişirip geri yaslanır, sonra öne eğilip üfler.
func _cast_breath() -> Array:
	var base := {no_blade = true, no_shield = true}
	var fill := pose(base.merged({hip = Vector2(-1, -19.5), lean = -14.0, head = -20.0, hand = Vector2(-8, 6), far_hand = Vector2(-3, 8), sway = -3.0}, true))
	var blow := pose(base.merged({hip = Vector2(2, -16.0), lean = 28.0, head = -22.0, hand = Vector2(8, -4), far_hand = Vector2(10, -2), near_foot = Vector2(-11, 0), far_foot = Vector2(11, 0), sway = 5.0}, true))
	return [blend(rest, fill, 0.5), fill, fill, blend(fill, blow, 0.5), blow, blow, blow, blend(blow, pose(base), 0.5), pose(base)]


## Böri Çağrısı: dizini kırıp başını göğe kaldırır, uzun uzun ulur.
func _cast_howl() -> Array:
	var base := {no_blade = true, no_shield = true, near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0)}
	var crouched := pose(base.merged({hip = Vector2(0, -15.0), lean = 24.0, head = 14.0, hand = Vector2(2, 12), far_hand = Vector2(6, 11)}, true))
	var howl := pose(base.merged({hip = Vector2(0, -18.0), lean = -16.0, head = -46.0, hand = Vector2(-10, 8), far_hand = Vector2(-4, 10), sway = -3.0}, true))
	var sway := pose(base.merged({hip = Vector2(0, -18.0), lean = -18.0, head = -50.0, hand = Vector2(-11, 7), far_hand = Vector2(-5, 9), sway = -4.0}, true))
	return [crouched, crouched, blend(crouched, howl, 0.6), howl, sway, howl, sway, howl, sway, blend(howl, pose(base), 0.6), pose(base)]


## Ruh çıkınca beden kılıcına dayanıp diz çöker.
func _kneel() -> Array:
	var knees := pose({
		hip = Vector2(-2, -11.5), lean = 10.0, head = 26.0, near_foot = Vector2(-11, -1), near_toe = 60.0,
		far_foot = Vector2(5, 0), hand = Vector2(9, 3), far_hand = Vector2(8, 5), no_shield = true, blade = 178.0,
	})
	return [pose({hip = Vector2(-1, -16), lean = -8.0, head = -20.0, far_hand = Vector2(8, 6)}), blend(rest, knees, 0.6), knees]


func _dead() -> Array:
	var knees := pose({
		hip = Vector2(-2, -11.5), lean = 6.0, head = 20.0, near_foot = Vector2(-11, -1), near_toe = 60.0,
		far_foot = Vector2(-8, -1), far_toe = 60.0, hand = Vector2(3, 12), far_hand = Vector2(4, 12), no_blade = true, no_shield = true, dropped = Vector2(8, -1), grounded = true,
	})
	return [
		pose({hip = Vector2(-2, -18), lean = -14.0, head = -14.0, hand = Vector2(7, 8), far_hand = Vector2(8, 5), blade = 100.0, sway = -2.0}),
		pose({hip = Vector2(-1, -15), lean = 4.0, head = 10.0, near_foot = Vector2(-8, 0), far_foot = Vector2(4, 0), hand = Vector2(5, 12), blade = 140.0}),
		knees,
		pose({lean = 34.0, head = 24.0}, knees),
		pose({lean = 64.0, hip = Vector2(-4, -8.5), head = 22.0, hand = Vector2(6, 6), far_hand = Vector2(8, 5)}, knees),
		pose({lean = 84.0, hip = Vector2(-6, -5.0), head = 48.0, near_foot = Vector2(-22, -1), far_foot = Vector2(-20, 0), near_toe = 80.0, far_toe = 80.0, hand = Vector2(9, 3), far_hand = Vector2(10, 2)}, knees),
	]
