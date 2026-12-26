extends "res://tools/environment/prop.gd"
## Tepegöz'ün Mağarası'nın alt katı (OT-139): peri pınarı, çobanın ocağı ve sayım ağılı. `kind` türü seçer.

const OGRE: Array[Color] = [Color("17131a"), Color("433e45"), Color("757070"), Color("b0a898")] ## Tepegöz'ün teni (tepegoz.gd)
const FLEECE: Array[Color] = [Color("2b2422"), Color("6d6152"), Color("a5977c"), Color("dccfae")]
const FACE: Array[Color] = [Color("0d0a0d"), Color("1e181a"), Color("352b2a"), Color("51443d")]
const CLOAK: Array[Color] = [Color("231d1c"), Color("4d4238"), Color("7c6d58"), Color("a99a7c")]
const HIDE: Array[Color] = [Color("1d1416"), Color("3d2a24"), Color("5f4434"), Color("836248")]
const VEIL: Array[Color] = [Color("3c5a66"), Color("6f9aa3"), Color("a9d0d0"), Color("e2f4ee")]
const PAINT: Array[Color] = [Color("5e2413"), Color("93391c"), Color("c25a28"), Color("c25a28")]
const BONE: Array[Color] = [Color("4a4038"), Color("7d705d"), Color("ae9f83"), Color("d8caa8")]
const SIZES := {
	sal = [Vector2i(76, 28), Vector2(38, 8)],
	kepenek = [Vector2i(132, 148), Vector2(66, 8)],
	agil_kapisi = [Vector2i(44, 100), Vector2(22, 96)],
	dev_sepeti = [Vector2i(76, 72), Vector2(38, 52)],
	suru_resmi = [Vector2i(176, 64), Vector2(88, 60)],
	yun_yigini = [Vector2i(64, 40), Vector2(32, 37)],
	koyun = [Vector2i(56, 44), Vector2(26, 41)],
	dev_eli = [Vector2i(84, 84), Vector2(42, 10)],
	dev_kolu = [Vector2i(44, 240), Vector2(22, 232)],
}

var kind := "sal":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]
		is_lit = value != "suru_resmi"
		rest = {wave = 0.0, walk = 0.0, graze = 0.0, duck = 0.0, curl = 0.35, flat = 0.0, airborne = true}


func draw(canvas: Canvas, p: Dictionary) -> void:
	call("_" + kind, canvas, p)


func animations() -> Dictionary:
	if kind == "koyun":
		var steps := []
		for i in 6:
			steps.append(pose({walk = 1.0, wave = i / 6.0}))
		return {
			Idle = {fps = 2.0, loop = true, frames = [pose({}), pose({graze = 0.5}), pose({graze = 1.0}), pose({graze = 1.0, wave = 0.5}), pose({graze = 1.0}), pose({graze = 0.4})]},
			Walk = {fps = 9.0, loop = true, frames = steps},
			Duck = {fps = 1.0, loop = true, frames = [pose({duck = 1.0})]},
		}
	if kind == "dev_eli":
		var feel := []
		for i in 8:
			feel.append(pose({wave = i / 8.0}))
		return {
			Idle = {fps = 8.0, loop = true, frames = feel},
			Pat = {fps = 1.0, loop = true, frames = [pose({flat = 1.0, curl = 0.0})]},
			Grip = {fps = 1.0, loop = true, frames = [pose({curl = 1.0})]},
		}
	return super()


## Koyun derisiyle bağlanmış üç kütük; üstü düz.
func _sal(canvas: Canvas, _p: Dictionary) -> void:
	for x: float in [-22.0, 0.0, 22.0]: # Şişirilmiş tulumlar
		canvas.ellipse(Vector2(x, 8), Vector2(12, 6), HIDE)
	canvas.capsule(Vector2(-31, 3), Vector2(31, 3), 3.4, 3.4, TIMBER)
	for i in 9:
		canvas.line(Vector2(-29 + i * 7, 1 + i % 3), Vector2(-25 + i * 7, 1 + i % 3), TIMBER[3 if i % 2 else 1], true)
	for x: float in [-24.0, -8.0, 9.0, 25.0]:
		rope_tie(canvas, Vector2(x, 3), 1.6, 8)


## Çobanın kepeneği: suyun ağzına gerilmiş iri keçe. Kıvrımında perinin tülü kalmış.
func _kepenek(canvas: Canvas, _p: Dictionary) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-52, 4), Vector2(-30, 9), Vector2(0, 3), Vector2(28, 10), Vector2(50, 2), Vector2(46, 58), Vector2(53, 118), Vector2(30, 126), Vector2(10, 120),
			Vector2(-14, 129), Vector2(-38, 121), Vector2(-46, 66)]), CLOAK, 7)
	for i in 80: # Keçenin tüyü
		var at := Vector2(-44 + noise(i, 1.0) * 88.0, 12 + noise(i, 2.0) * 104.0)
		canvas.line(at, at + Vector2(1, 3), CLOAK[0 if i % 3 else 3], true)
	canvas.cloth(PackedVector2Array([Vector2(-14, 2), Vector2(14, 2), Vector2(11, 26), Vector2(0, 35), Vector2(-11, 26)]), CLOAK, 2) # Kukuleta
	canvas.cloth(PackedVector2Array([Vector2(-7, 9), Vector2(7, 9), Vector2(4, 25), Vector2(0, 29), Vector2(-4, 25)]), CHAR)
	for side: float in [-1.0, 1.0]: # Koçboynuzu nakışı
		for i in 14:
			var turn := i / 13.0 * 4.6
			canvas.dot(Vector2(side * (20 + cos(turn) * (9 - i * 0.45)), 66 - sin(turn) * (9 - i * 0.45)), RED[3], true)
			canvas.dot(Vector2(side * (20 + cos(turn) * (9 - i * 0.45)) + 1, 66 - sin(turn) * (9 - i * 0.45)), RED[2], true)
	for strand in 3: # Perinin tülü: kıvrımdan taşan ince, uçuşan şeritler
		for i in 46:
			var t := i / 45.0
			var at := Vector2(9 + strand * 5 + sin(t * 5.0 + strand) * (3.0 + t * 5.0) + t * (strand - 1) * 7.0, 84 + t * (46 - strand * 7))
			for w in 4 - int(t * 2.5):
				canvas.dot(at + Vector2(w, 0), VEIL[mini(1 + (w + strand) % 3, 3)])


## Ağılın kapısı: kemikle örülmüş ağır taş.
func _agil_kapisi(canvas: Canvas, _p: Dictionary) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-11, 0), Vector2(-12, -40), Vector2(-9, -86), Vector2(-3, -91), Vector2(6, -89), Vector2(11, -78), Vector2(12, -34), Vector2(10, 0)]), STONE, 2)
	for i in 5:
		var y := -14.0 - i * 15.0
		canvas.capsule(Vector2(-13, y + 2), Vector2(13, y - 2), 2.0, 2.0, BONE)
		for side: float in [-1.0, 1.0]:
			canvas.ellipse(Vector2(side * 14, y - side * 2 - 1), Vector2(2.6, 2.0), BONE)
			canvas.ellipse(Vector2(side * 14, y - side * 2 + 2), Vector2(2.4, 1.8), BONE)
	for x in range(-12, 13):
		if noise(x, 4.0) > 0.4:
			canvas.line(Vector2(x, -3 - noise(x, 5.0) * 6.0), Vector2(x, 0), FLEECE[1 + x % 2], true) # Sürtünen yün


## Devin sepeti: kalın sazdan, kulpu halat.
func _dev_sepeti(canvas: Canvas, _p: Dictionary) -> void:
	canvas.capsule(Vector2(-31, 1), Vector2(-4, -44), 1.8, 1.6, ROPE)
	canvas.capsule(Vector2(31, 1), Vector2(4, -44), 1.8, 1.6, ROPE)
	canvas.cloth(PackedVector2Array([Vector2(-33, 0), Vector2(33, 0), Vector2(29, 16), Vector2(-29, 16)]), TIMBER, 0)
	for row in 5:
		for x in range(-31, 32):
			canvas.dot(Vector2(x, 2 + row * 3 + posmod(x / 4 + row, 2)), ROPE[2 if posmod(x / 4 + row, 2) else 1], true)
	canvas.capsule(Vector2(-33, 1), Vector2(33, 1), 1.8, 1.8, ROPE)
	for i in 12:
		canvas.dot(Vector2(-26 + i * 4.6, -1), FLEECE[2 + i % 2])


## Aşı boyası resim: yan yana koyunlar, üstlerinde koca bir el; birinin ayakları insan ayağı.
func _suru_resmi(canvas: Canvas, _p: Dictionary) -> void:
	for i in 5:
		var at := Vector2(-66 + i * 31, -10)
		var is_man := i == 3
		canvas.ellipse(at, Vector2(10, 6), [PAINT[0], PAINT[1], PAINT[1], PAINT[2]])
		canvas.ellipse(at + Vector2(11, -4), Vector2(3, 3), [PAINT[1], PAINT[1], PAINT[2], PAINT[2]])
		if is_man: # Postun altından iki uzun bacak, iki el
			for x: float in [-3.0, 3.0]:
				canvas.line(at + Vector2(x, 5), at + Vector2(x * 1.4, 10), Color("cdb58a"))
				canvas.line(at + Vector2(x * 1.4, 10), at + Vector2(x * 1.4 + 3, 10), Color("cdb58a"))
		else:
			for x: float in [-7.0, -4.0, 4.0, 7.0]:
				canvas.line(at + Vector2(x, 5), at + Vector2(x, 10), PAINT[1])
	canvas.capsule(Vector2(-10, -58), Vector2(-4, -42), 4.0, 6.0, [PAINT[0], PAINT[1], PAINT[2], PAINT[2]])
	for i in 4: # Sayan parmaklar
		canvas.capsule(Vector2(-10 + i * 5, -40), Vector2(-15 + i * 9, -25 - i % 2 * 3), 1.7, 1.2, [PAINT[1], PAINT[1], PAINT[2], PAINT[2]])
	for i in 13: # Çentikler
		canvas.line(Vector2(22 + i * 4, -50 + i % 2), Vector2(22 + i * 4, -43), PAINT[1 if i % 5 else 2])


func _yun_yigini(canvas: Canvas, _p: Dictionary) -> void:
	for row in 4:
		for i in 6 - row:
			var at := Vector2((i - (5 - row) * 0.5) * 9.5 + noise(i, row) * 4.0 - 2.0, -5 - row * 7 + noise(row, i) * 3.0)
			canvas.ellipse(at, Vector2(7.5, 5.5), FLEECE)
			for k in 5: # Lüle
				canvas.dot(at + Vector2(cos(k * 1.1) * 3.0, sin(k * 1.1) * 2.4), FLEECE[1], true)
	canvas.line(Vector2(17, 0), Vector2(26, -31), TIMBER[3]) # Çobanın değneği
	canvas.line(Vector2(18, 0), Vector2(27, -31), TIMBER[1])
	canvas.line(Vector2(26, -31), Vector2(22, -34), TIMBER[3])
	for i in 34:
		var at := Vector2(-24 + noise(i, 1.0) * 48.0, -2 - noise(i, 2.0) * 26.0)
		canvas.line(at, at + Vector2(2, 1), FLEECE[1 if i % 2 else 3], true)


## Ağılın koyunu: yıllardır kırkılmamış; yünü yere yakın, yüzü kara.
func _koyun(canvas: Canvas, p: Dictionary) -> void:
	var low: float = p.duck * 6.0
	var bob: float = absf(sin(p.wave * TAU)) * p.walk
	for i in 4:
		var x: float = [-10.0, -6.0, 7.0, 11.0][i]
		var swing: float = sin(p.wave * TAU + (PI if i % 2 else 0.0)) * 3.5 * p.walk
		canvas.capsule(Vector2(x, -10 + low), Vector2(x + swing, -1 - maxf(cos(p.wave * TAU + (PI if i % 2 else 0.0)), 0.0) * 1.6 * p.walk), 1.5, 1.2, FACE)
	var body := Vector2(0, -17 - bob + low)
	canvas.ellipse(body, Vector2(17, 10), FLEECE)
	for puff: Array in [[-12, -3, 7], [-5, -7, 7], [4, -7, 7], [12, -4, 6], [-14, 4, 5], [-4, 6, 7], [7, 6, 6]]:
		canvas.ellipse(body + Vector2(puff[0], puff[1]), Vector2(puff[2], puff[2] * 0.8), FLEECE)
	for i in 16:
		var at := body + Vector2(-15 + noise(i, 1.0) * 30.0, -9 + noise(i, 2.0) * 18.0)
		canvas.line(at, at + Vector2(1, 2), FLEECE[1], true)
	var head: Vector2 = body + Vector2(18, -5).lerp(Vector2(19, 9 - low), maxf(p.graze, p.duck * 0.7))
	canvas.capsule(body + Vector2(12, -2), head, 5.0, 3.6, FLEECE)
	canvas.capsule(head, head + Vector2(5, 3 + p.graze * 2.0), 3.2, 2.1, FACE)
	canvas.capsule(head + Vector2(-2, -1), head + Vector2(-6, 2), 1.4, 0.8, FACE) # Kulak
	for i in 7: # Boynuzun kıvrımı
		var turn := -1.6 - i * 0.55
		canvas.ellipse(head + Vector2(-2, -3) + Vector2(cos(turn), sin(turn)) * 3.2, Vector2(1.3, 1.3), BONE)
	canvas.dot(head + Vector2(2, 0), Palette.AMBER[2])


## Tepegöz'ün aşağı sarkan eli; bilek (0, 0), parmaklar aşağıda. curl 1 yumruk, flat 1 açılıp bastırır.
func _dev_eli(canvas: Canvas, p: Dictionary) -> void:
	canvas.capsule(Vector2(0, -10), Vector2(0, 8), 13.0, 13.0, OGRE)
	var palm := [[Vector2(-7, 9), Vector2(-9, 26), 11.0, 11.0], [Vector2(7, 9), Vector2(9, 26), 11.0, 11.0], [Vector2(0, 8), Vector2(0, 27), 12.0, 12.0]]
	canvas.merged(palm, OGRE, OGRE[0])
	for i in 4:
		var across := -15.0 + i * 10.0
		var beat: float = sin((p.wave + i * 0.18) * TAU) * 0.22 * (1.0 - p.flat) * float(p.curl < 0.9)
		var spread: float = across * (0.018 + p.flat * 0.022)
		var bend: float = p.curl * (1.5 if p.curl > 0.9 else 0.9) + beat
		var root := Vector2(across, 33 - absf(i - 1.5) * 2.0)
		var mid := root + Vector2(0, 15 - p.flat * 4.0).rotated(-spread)
		var tip := mid + Vector2(0, 14 - p.flat * 3.0).rotated(-spread * 1.5 + signf(1.5 - i) * bend * 0.55)
		if p.curl > 0.9:
			mid = root + Vector2(0, 9)
			tip = root + Vector2(0, 1)
		canvas.capsule(root, mid, 5.2, 4.6, OGRE)
		canvas.capsule(mid, tip, 4.6, 3.4, OGRE)
		canvas.ellipse(tip + Vector2(0, 2), Vector2(2.4, 3.0), HIDE) # Kirli tırnak
		canvas.line(mid + Vector2(-3, 0), mid + Vector2(3, 0), OGRE[1], true)
	var thumb := Vector2(-20, 22)
	canvas.capsule(Vector2(-13, 14), thumb, 6.4, 5.4, OGRE)
	canvas.capsule(thumb, thumb + (Vector2(12, 14) if p.curl > 0.9 else Vector2(-7 - p.flat * 4.0, 13)), 5.2, 3.8, OGRE)
	for i in 26: # Yaralar ve kıllar
		var at := Vector2(-15 + noise(i, 1.0) * 30.0, -8 + noise(i, 2.0) * 38.0)
		canvas.line(at, at + Vector2(1, 3), OGRE[1], true)
	canvas.line(Vector2(3, 12), Vector2(13, 24), Color("7c3436"), true)


## Tepegöz'ün ön kolu: aşağıdan (bilek) yukarı, karanlığa.
func _dev_kolu(canvas: Canvas, _p: Dictionary) -> void:
	canvas.cloth(PackedVector2Array([Vector2(-12, 6), Vector2(-15, -40), Vector2(-18, -95), Vector2(-17, -160), Vector2(-15, -231), Vector2(15, -231), Vector2(17, -160), Vector2(18, -95),
			Vector2(15, -40), Vector2(12, 6)]), OGRE)
	for i in 110:
		var y := -noise(i, 2.0) * 220.0
		var at := Vector2(-14 + noise(i, 1.0) * 28.0, y)
		canvas.line(at, at + Vector2(noise(i, 3.0) * 2.0 - 1.0, 5), OGRE[1 if i % 3 else 0], true)
	for i in 3:
		canvas.line(Vector2(-9 + i * 6, -40 - i * 47), Vector2(2 + i * 4, -60 - i * 47), Color("7c3436"), true)
