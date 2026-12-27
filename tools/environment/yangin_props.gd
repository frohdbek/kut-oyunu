extends "res://tools/environment/prop.gd"
## Girişin ormanı ve alp'in kendi çadırı; `kind` seçer. Orman yakılarak geçilmiştir: kabuk kömür, çatlaklarında kor durur.
## devrik: sökülmüş dev çam (kök topu, üstünden yürünen gövde). kovuk: dibi oyuk ulu gövde, altından geçilir.
## asili: iki ağacın arasına takılmış gövde. Ayak noktası onun alt kıyısının sol ucudur.

const BARK: Array[Color] = [Color("0d0a10"), Color("211a1f"), Color("3a2d2b"), Color("58433a"), Color("7c6150")]
const BURNT: Array[Color] = [Color("07060b"), Color("100d13"), Color("1b161c"), Color("2b2328"), Color("41363a")]
const WOOD: Array[Color] = [Color("4a2f22"), Color("7d5535"), Color("b3834e"), Color("dcb377")]
const SOIL: Array[Color] = [Color("120d13"), Color("221920"), Color("362930"), Color("4c3a3c")]
const HAIR: Array[Color] = [Color("07060c"), Color("15121d"), Color("2c2636")]

const SIZES := { ## kare, ayak
	devrik = [Vector2i(310, 150), Vector2(68, 140)], kovuk = [Vector2i(140, 304), Vector2(70, 296)], asili = [Vector2i(354, 120), Vector2(48, 62)],
	dusen = [Vector2i(28, 52), Vector2(14, 49)], yigin = [Vector2i(64, 112), Vector2(32, 104)],
	agac1 = [Vector2i(130, 304), Vector2(65, 296)], agac2 = [Vector2i(130, 304), Vector2(65, 296)], agac3 = [Vector2i(130, 304), Vector2(65, 296)],
	kutuk = [Vector2i(64, 52), Vector2(32, 46)], tomruk = [Vector2i(150, 44), Vector2(75, 38)], siper = [Vector2i(150, 140), Vector2(60, 128)],
	aski = [Vector2i(72, 66), Vector2(36, 62)], aski_yanik = [Vector2i(72, 66), Vector2(36, 62)],
	kazan = [Vector2i(44, 48), Vector2(22, 44)], kazan_devrik = [Vector2i(60, 32), Vector2(30, 28)],
	yarali1 = [Vector2i(130, 304), Vector2(65, 296)], yarali2 = [Vector2i(130, 304), Vector2(65, 296)],
	cadir = [Vector2i(148, 84), Vector2(70, 80)],
	eyer = [Vector2i(56, 32), Vector2(28, 28)], eyer_yanik = [Vector2i(56, 32), Vector2(28, 28)], sac = [Vector2i(28, 48), Vector2(8, 46)],
}

var kind := "devrik":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	rest.fall = 0.0
	kind = "devrik"


func animations() -> Dictionary:
	if kind != "cadir":
		return super()
	var falls := [0.0, 0.05, 0.02, 0.16, 0.4, 0.72, 1.0, 0.93, 1.0]
	return {Idle = {fps = 1.0, loop = true, frames = [pose({fall = 0.0})]}, Yikik = {fps = 1.0, loop = true, frames = [pose({fall = 1.0})]},
			Cok = {fps = 11.0, loop = false, frames = falls.map(func(fall: float) -> Dictionary: return pose({fall = fall}))}}


func draw(canvas: Canvas, p: Dictionary) -> void:
	match kind:
		"cadir":
			_burning_yurt(canvas, p.fall)
			return
		"devrik": _fallen_giant(canvas)
		"kovuk": _hollow_giant(canvas)
		"asili": _lodged(canvas)
		"dusen": _log(canvas, Vector2(0, -47), Vector2(1, -7), 7.5, 4.0, 0.95, 5.0)
		"yigin": _pile(canvas)
		"yarali1": _scored(canvas, 1)
		"yarali2": _scored(canvas, 2)
		"agac1": _snag(canvas, 1)
		"agac2": _snag(canvas, 2)
		"agac3": _snag(canvas, 3)
		"kutuk": _stump(canvas, Vector2.ZERO, 19.0, 30.0, 0.8)
		"tomruk": _cinder_log(canvas)
		"siper": _root_plate(canvas, Vector2(16, -60), Vector2(26, 66), 4.0)
		"aski", "aski_yanik": _rack(canvas, kind == "aski_yanik")
		"kazan": _cauldron(canvas)
		"kazan_devrik": _spilled(canvas)
		"eyer", "eyer_yanik": _saddle(canvas, kind == "eyer_yanik")
		"sac":
			_hair(canvas)
			return
	canvas.outline(Color("05040a"))


## Gövde: kabuk oluklu, ışık üstten. `burnt` 0–1 kömürleşen pay; kömürün çatlağında kor yanar.
func _log(canvas: Canvas, from: Vector2, to: Vector2, from_radius: float, to_radius: float, burnt: float, salt: float) -> void:
	var way := (to - from).normalized()
	var side := way.orthogonal()
	if side.y > 0.0 or (is_zero_approx(side.y) and side.x < 0.0):
		side = -side # Işığa bakan yan
	var length := from.distance_to(to)
	for i in range(0, int(length * 1.5) + 1):
		var along := i / 1.5
		var t := along / length
		var radius := lerpf(from_radius, to_radius, t) + (noise(floorf(along / 7.0), salt) - 0.5) * 1.8
		for j in range(-int(radius * 1.5), int(radius * 1.5) + 1):
			var across := j / 1.5
			var strip := floorf(across / 2.4 + sin(along * 0.045 + salt) * 0.8)
			var crack := noise(strip, floorf(along / (8.0 + 7.0 * noise(strip, salt))) + salt)
			var light := 1.75 + across / radius * 1.5 + (crack - 0.5) * 1.5
			var patch := _soft(along / 26.0, across / 13.0, salt)
			var at := from + way * along + side * across
			if patch < burnt:
				var color := BURNT[clampi(int(light), 0, 4)]
				# Kor kabuğun boyuna çatlaklarındadır; öbek öbek yanar, öbür yerler kara kalır
				var edge := fposmod(across / 2.4 + sin(along * 0.045 + salt) * 0.8, 1.0)
				var heat := _soft(along / 19.0 + 9.0, across / 7.0, salt + 3.0) + (noise(strip, floorf(along / 5.0)) - 0.5) * 0.24
				if edge < 0.42 and patch < burnt - 0.12 and heat > 0.6:
					color = EMBER[2 if heat > 0.82 else 1 if heat > 0.71 else 0]
				canvas.dot(at, color)
			else:
				canvas.dot(at, BARK[clampi(int(light), 0, 4)])


func _soft(x: float, y: float, salt: float) -> float:
	var cell := Vector2(floorf(x), floorf(y))
	var part := Vector2(smoothstep(0.0, 1.0, x - cell.x), smoothstep(0.0, 1.0, y - cell.y))
	var value := func(dx: int, dy: int) -> float: return noise(cell.x + dx + (cell.y + dy) * 17.0, salt)
	return lerpf(lerpf(value.call(0, 0), value.call(1, 0), part.x), lerpf(value.call(0, 1), value.call(1, 1), part.x), part.y)


## Kırık uç: açık renkli kıymıklar `way` yönüne uzar.
func _splinters(canvas: Canvas, at: Vector2, radius: float, way: Vector2, burnt := false) -> void:
	var side := way.orthogonal()
	for i in int(radius * 2.0):
		var root := at + side * (i - radius + 0.5)
		var tall := 3.0 + noise(i, at.x + radius) * radius * 1.1
		canvas.line(root - way * 2.0, root + way * tall, BURNT[2 + i % 2] if burnt and i % 3 else WOOD[posmod(i, 3) + (0 if burnt else 1)])


## Sökülmüş kök tablası: toprak dolu disk, çevresine savrulan kökler.
func _root_plate(canvas: Canvas, center: Vector2, half: Vector2, salt: float) -> void:
	for i in 26: # Arkadaki ince kökler
		var angle := i / 26.0 * TAU + noise(i, salt) * 0.3
		var way := Vector2(cos(angle), sin(angle))
		var from := center + way * half * 0.7
		var bend := (noise(i, salt + 1.0) - 0.5) * 1.6
		for k in 5:
			var to := from + way.rotated(bend * k * 0.25) * (3.5 + noise(i, salt + 2.0) * 4.0)
			if to.y < 0.0:
				canvas.capsule(from, to, 2.4 - k * 0.42, 2.0 - k * 0.42, [BARK[0], BARK[1], BARK[2], BARK[3]])
			from = to
	for y in range(int(-half.y), int(half.y) + 1):
		for x in range(int(-half.x), int(half.x) + 1):
			var rim := Vector2(x / half.x, y / half.y).length() + (_soft(x / 5.0, y / 5.0, salt) - 0.5) * 0.3
			if rim > 1.0 or center.y + y > 0.0:
				continue
			var clod := _soft(x / 4.0, y / 3.2, salt + 5.0)
			canvas.dot(center + Vector2(x, y), SOIL[clampi(int(1.4 - y / half.y * 1.1 + (clod - 0.5) * 3.0), 0, 3)])
	for i in 11: # Öndeki kalın kökler, ortadan dışa
		var angle := i / 11.0 * TAU + 0.3
		var way := Vector2(cos(angle) * half.x, sin(angle) * half.y)
		var tip := center + way * (0.95 + noise(i, salt + 7.0) * 0.3)
		tip.y = minf(tip.y, 0.0)
		canvas.capsule(center + way * 0.15, center + way * 0.6 + Vector2(noise(i, 8.0) * 6.0 - 3.0, 2), 3.6, 2.6, [BARK[0], BARK[1], BARK[2], BARK[3]])
		canvas.capsule(center + way * 0.6 + Vector2(noise(i, 8.0) * 6.0 - 3.0, 2), tip, 2.6, 1.2, [BARK[0], BARK[1], BARK[3], BARK[4]])


## Basamak kütüğü, kök topu ve üstünden yürünen gövde: üst kıyısı -80, 64'ten 224'e. Altından geçilir.
func _fallen_giant(canvas: Canvas) -> void:
	_log(canvas, Vector2(48, -64), Vector2(232, -65), 16.0, 14.0, 0.42, 2.0)
	for i in 5: # Kırılmış dal dipleri
		var x := 92.0 + i * 29.0
		_log(canvas, Vector2(x, -54), Vector2(x + 7, -40 + noise(i, 3.0) * 8.0), 3.2, 1.6, 0.6, i + 4.0)
	_root_plate(canvas, Vector2(32, -40), Vector2(33, 42), 1.0)
	for x in range(2, 62): # Üstü düz basılan toprak
		for y in 5 + int(noise(floorf(x / 3.0), 6.0) * 4.0):
			canvas.dot(Vector2(x, -80 + y), SOIL[3 - mini(y / 2, 3)])
	_stump(canvas, Vector2(-26, 0), 22.0, 32.0, 0.35)


func _stump(canvas: Canvas, base: Vector2, radius: float, tall: float, burnt: float) -> void:
	for side: int in [-1, 1]:
		canvas.capsule(base + Vector2(side * radius * 0.6, -6), base + Vector2(side * (radius + 5), -1), 5.0, 2.0, [BARK[0], BARK[1], BARK[2], BARK[3]])
	for x in range(int(-radius), int(radius) + 1):
		var top := tall - 3.0 * absf(x / radius) * absf(x / radius)
		for y in int(top):
			var strip := floorf((x + sin(y * 0.2) * 1.2) / 2.4)
			var light := 2.1 - absf(x / radius + 0.2) * 1.6 + (noise(strip, floorf(y / 9.0) + base.x) - 0.5) * 1.5
			var is_burnt := _soft(x / 9.0, y / 11.0, base.x + 1.0) < burnt
			canvas.dot(base + Vector2(x, -y), (BURNT if is_burnt else BARK)[clampi(int(light), 0, 4)])
	var fresh: Array[Color] = [WOOD[0], WOOD[0], WOOD[1], WOOD[2]]
	var glowing: Array[Color] = [BURNT[0], BURNT[2], EMBER[0], EMBER[1]]
	canvas.ellipse(base + Vector2(0, -tall + 2), Vector2(radius - 1.0, 3.6), fresh if burnt < 0.6 else glowing)


## Dibi oyulmuş ulu çam: iki ayağının arasından geçilir.
func _hollow_giant(canvas: Canvas) -> void:
	for y in range(0, 296):
		var half := 27.0 + 15.0 * exp(-y / 20.0) + sin(y * 0.05) * 1.6
		var arch := 0.0
		if y < 54:
			arch = 20.0 * sqrt(maxf(0.0, 1.0 - pow(y / 54.0, 2.6))) + sin(y * 0.4) * 1.2
		for x in range(int(-half), int(half) + 1):
			if absf(x) < arch - 3.0:
				if y > 4 and noise(floorf(x / 3.0), floorf(y / 7.0)) > 0.35:
					canvas.dot(Vector2(x, -y), BURNT[0])
				else:
					canvas.dot(Vector2(x, -y), BURNT[1])
				continue
			if absf(x) < arch: # Oyuğun kömür dudağı
				canvas.dot(Vector2(x, -y), EMBER[0] if noise(floorf(y / 5.0), 3.0) > 0.45 else BURNT[2])
				continue
			var strip := floorf((x + sin(y * 0.035) * 5.0) / 3.4)
			var ridge := noise(strip, floorf(y / (13.0 + 9.0 * noise(strip, 1.0))))
			var light := 2.4 - absf(x / half + 0.25) * 2.0 + (ridge - 0.5) * 1.7
			var is_burnt := _soft(x / 15.0, y / 30.0, 8.0) < 0.62 - y / 700.0
			canvas.dot(Vector2(x, -y), (BURNT if is_burnt else BARK)[clampi(int(light), 0, 4)])
	for side: int in [-1, 1]:
		canvas.capsule(Vector2(side * 38, -9), Vector2(side * 58, -1), 6.0, 2.4, [BARK[0], BARK[1], BARK[2], BARK[3]])
	_log(canvas, Vector2(24, -186), Vector2(62, -214), 7.0, 3.4, 0.8, 6.0)
	_log(canvas, Vector2(-22, -236), Vector2(-60, -252), 6.0, 2.6, 0.7, 7.0)


## Takılı gövde: 272 px boyunca altından geçilir; kabuğundan kök ve yosun sarkar.
func _lodged(canvas: Canvas) -> void:
	_log(canvas, Vector2(-24, -17), Vector2(292, -20), 16.0, 18.0, 0.4, 11.0)
	_splinters(canvas, Vector2(-26, -17), 14.0, Vector2.LEFT, true)
	for i in 30: # Alt kıyıdaki kabuk şeritleri
		var x := noise(i, 2.0) * 268.0
		var from := Vector2(x, -4)
		for k in 3 + int(noise(i, 4.0) * 4.0):
			var to := from + Vector2((noise(i, k + 5.0) - 0.5) * 3.0, 3.6)
			canvas.line(from, to, BARK[1 + i % 3])
			from = to
	for i in 5: # Yukarı kalkan kırık dallar
		var x := 26.0 + i * 54.0
		_log(canvas, Vector2(x, -30), Vector2(x + 13, -48 - noise(i, 9.0) * 9.0), 4.4, 1.8, 0.65, i + 2.0)


## Yolu tıkayan yığın: devrilmiş dallar, sökülmüş kök ve toprak.
func _pile(canvas: Canvas) -> void:
	for y in 98:
		var half := lerpf(20.0, 8.0, y / 98.0) + (_soft(y / 6.0, 0.0, 2.0) - 0.5) * 9.0
		for x in range(int(-half), int(half) + 1):
			canvas.dot(Vector2(x, -y), SOIL[clampi(int(1.3 + (_soft(x / 4.0, y / 4.0, 3.0) - 0.5) * 3.4), 0, 3)])
	for i in 15:
		var y := -5.0 - i * 6.2
		var tilt := (noise(i, 1.0) - 0.5) * 26.0
		var half := lerpf(25.0, 13.0, i / 15.0)
		_log(canvas, Vector2(-half, y + tilt * 0.5), Vector2(half, y - tilt * 0.5), 3.6, 2.4, 0.55, i + 20.0)


## Ayakta kalmış yanık çam.
func _snag(canvas: Canvas, salt: int) -> void:
	var lean: float = [0.0, 6.0, -5.0, 9.0][salt]
	var tall: float = [0.0, 296.0, 296.0, 172.0][salt]
	var thick: float = [0.0, 11.0, 15.0, 13.0][salt]
	for side: int in [-1, 1]:
		canvas.capsule(Vector2(side * thick * 0.6, -8), Vector2(side * (thick + 11), 1), 5.0, 2.0, [BURNT[0], BURNT[1], BURNT[2], BURNT[3]])
	var limbs: Array = [[], [[92, 1, 30, 16], [150, -1, 34, 12], [214, 1, 26, -10], [246, -1, 22, 14]],
			[[98, 1, 44, -3], [140, -1, 26, 18], [196, -1, 40, 6], [230, 1, 30, 14]], [[88, -1, 26, 14], [126, 1, 24, 12]]][salt]
	for limb: Array in limbs:
		var from := Vector2(lean * limb[0] / tall, -limb[0])
		var knee := from + Vector2(limb[1] * limb[2] * 0.6, -limb[3] * 0.3)
		_log(canvas, from, knee, thick * 0.4, thick * 0.26, 0.9, limb[0])
		_log(canvas, knee, from + Vector2(limb[1] * limb[2], -limb[3]), thick * 0.26, 1.2, 0.95, limb[0] + 1.0)
	_log(canvas, Vector2(0, 1), Vector2(lean, -tall), thick, thick * (0.66 if salt < 3 else 0.8), 0.86, salt * 3.0)
	if salt == 3:
		_splinters(canvas, Vector2(lean, -tall), thick * 0.8, Vector2.UP, true)


func _scored(canvas: Canvas, salt: int) -> void:
	var thick := 21.0 - salt * 2.0
	for side: int in [-1, 1]:
		canvas.capsule(Vector2(side * thick * 0.6, -8), Vector2(side * (thick + 13), 1), 6.0, 2.0, [BARK[0], BARK[1], BARK[1], BARK[2]])
	for limb: Array in [[128, 1, 40, -8], [176, -1, 44, -4], [222, 1, 36, 8]]:
		var way: int = limb[1] * (1 if salt == 1 else -1)
		_log(canvas, Vector2(0, -limb[0]), Vector2(way * limb[2], -limb[0] - limb[3]), thick * 0.3, 1.2, 0.0, limb[0])
	_log(canvas, Vector2(0, 1), Vector2(-4, -298), thick, thick * 0.8, 0.0, salt * 5.0)
	_claw(canvas, Vector2(-1, -58.0 - salt * 6.0), salt)
	if salt == 1:
		_claw(canvas, Vector2(1, -104.0), 5)


## Mezar Yolu'ndaki izin eşi (mezar_props.gd `_tirnak_izi`): beş tırnak, ama kabukta açtığı yaranın dibi ak odundur.
## Yarıklara birkaç uzun saç teli takılıdır.
func _claw(canvas: Canvas, at: Vector2, salt: int) -> void:
	for i in 5:
		var from := at + Vector2(-14.0 + i * 5.2, -18.0 + absf(i - 2) * 3.0)
		var length := 32.0 - absf(i - 2.0) * 5.0
		for y in int(length):
			var t := y / length
			var x := from.x + t * 6.0 + sin(t * 4.0 + i) * 1.2
			var half := roundi(1.6 * sin(t * PI))
			for k in range(-half, half + 1):
				canvas.dot(Vector2(x + k, from.y + y), BURNT[0])
			if half > 0 and noise(y, i + 4.0) > 0.3: # Yaranın ışığa bakan kıyısı
				canvas.dot(Vector2(x + half + 1, from.y + y), WOOD[1 if noise(y, i + salt) > 0.4 else 0])
	for i in 4:
		var from := at + Vector2(-9.0 + i * 5.0, -4.0 + (i * 7) % 5)
		for k in 9 + i * 2:
			var to := from + Vector2(sin(k * 0.45 + i * 1.7 + salt) * 1.0 + 0.4, 2.7)
			canvas.line(from, to, HAIR[2] if i % 2 else HAIR[0])
			from = to


func _cinder_log(canvas: Canvas) -> void:
	_log(canvas, Vector2(-66, -9), Vector2(60, -11), 9.5, 8.0, 0.92, 31.0)
	_splinters(canvas, Vector2(60, -11), 7.0, Vector2.RIGHT, true)
	for i in 4:
		var x := -44.0 + i * 27.0
		_log(canvas, Vector2(x, -15), Vector2(x + 6, -27 - noise(i, 2.0) * 6.0), 2.8, 1.2, 0.95, i + 33.0)


# --- Alp'in çadırı -------------------------------------------------------------------------------------------------

## Eşya askısı: yedek kaftan, kuşak ve sadak. Yanık hâlinde çubuk devrik, kaftanın yarısı kalmış.
func _rack(canvas: Canvas, is_burnt: bool) -> void:
	var ramp := CHAR if is_burnt else TIMBER
	beam(canvas, Vector2(-24, 0), Vector2(-22, -50), 2.2, ramp)
	beam(canvas, Vector2(24, 0), Vector2(22, -30 if is_burnt else -50), 2.2, ramp)
	beam(canvas, Vector2(-28, -49), Vector2(26 if is_burnt else 28, -27 if is_burnt else -49), 2.0, ramp)
	if is_burnt:
		canvas.cloth(PackedVector2Array([Vector2(-17, -45), Vector2(-3, -39), Vector2(-5, -27), Vector2(-9, -31), Vector2(-12, -22), Vector2(-16, -29)]), [RED[0], RED[0], RED[1], RED[2]], 2)
		for i in 7:
			canvas.dot(Vector2(-16 + i * 1.9, -26 - noise(i, 2.0) * 5.0), EMBER[1 + i % 2])
		return
	canvas.cloth(PackedVector2Array([Vector2(-19, -47), Vector2(-3, -47), Vector2(2, -34), Vector2(-3, -36), Vector2(-1, -10), Vector2(-20, -10), Vector2(-18, -36), Vector2(-23, -33)]), [RED[0], RED[1], RED[2], Color("ab4136")], 4)
	canvas.line(Vector2(-19, -26), Vector2(-2, -26), BRASS[2])
	canvas.capsule(Vector2(13, -45), Vector2(15, -18), 4.0, 3.2, [TIMBER[0], TIMBER[1], TIMBER[2], ROPE[2]])
	for i in 4:
		canvas.line(Vector2(10 + i * 2, -46), Vector2(9 + i * 2.4, -54), ROPE[3])
		canvas.dot(Vector2(9 + i * 2.4, -55), RED[3])


## Üç ayağın altında aş kazanı; ateşi sahnede ayrı yanar.
func _cauldron(canvas: Canvas) -> void:
	beam(canvas, Vector2(-17, 0), Vector2(1, -40), 1.6, TIMBER)
	beam(canvas, Vector2(17, 0), Vector2(-1, -40), 1.6, TIMBER)
	canvas.line(Vector2(0, -38), Vector2(0, -25), ROPE[2])
	canvas.ellipse(Vector2(0, -17), Vector2(10, 7.5), METAL)
	canvas.line(Vector2(-10, -22), Vector2(10, -22), METAL[3])


func _spilled(canvas: Canvas) -> void:
	canvas.ellipse(Vector2(-7, -8), Vector2(8, 9), METAL)
	canvas.ellipse(Vector2(0, -8), Vector2(3, 8), [Color("06060a"), Color("0b0b10"), Color("111117"), METAL[1]])
	canvas.line(Vector2(6, -1), Vector2(22, 0), SOIL[3])
	beam(canvas, Vector2(-26, -1), Vector2(10, -4), 1.6, CHAR)
	beam(canvas, Vector2(4, 0), Vector2(27, -14), 1.6, CHAR)


func _saddle(canvas: Canvas, is_burnt: bool) -> void:
	var felt := CHAR if is_burnt else RED
	canvas.capsule(Vector2(-20, -5), Vector2(-4, -5), 5.0, 5.0, felt) # Sarılı keçe
	canvas.line(Vector2(-13, -10), Vector2(-13, 0), ROPE[2])
	canvas.capsule(Vector2(4, -7), Vector2(20, -8), 6.0, 5.0, CHAR if is_burnt else TIMBER)
	canvas.capsule(Vector2(3, -9), Vector2(1, -18), 2.6, 1.8, CHAR if is_burnt else TIMBER)
	canvas.capsule(Vector2(20, -9), Vector2(24, -17), 2.6, 1.8, CHAR if is_burnt else TIMBER)
	if is_burnt:
		for i in 6:
			canvas.dot(Vector2(-18 + i * 7.4, -4 - noise(i, 5.0) * 6.0), EMBER[i % 3])
	else:
		canvas.line(Vector2(5, -14), Vector2(19, -14), BRASS[2])


## Kabuğa takılmış birkaç uzun saç teli.
func _hair(canvas: Canvas) -> void:
	for i in 6:
		var from := Vector2(i * 0.8 - 2.0, i % 3 - 44.0)
		for k in 9 + int(noise(i, 2.0) * 7.0):
			var to := from + Vector2(sin(k * 0.4 + i) * 0.9 + 0.55, 2.6)
			canvas.line(from, to, HAIR[2 if i % 3 == 0 else 1])
			from = to


## Alevin içinde kalan çadır: keçesi yanıp dökülmüş, kafesi ve çatı çubukları karaltı. Araları boştur, ardındaki alev
## görünür. `fall` 0–1 çöküş: tepe çemberi içeri iner, sağ duvar dışarı açılır, çubuklar kırılır.
func _burning_yurt(canvas: Canvas, fall: float) -> void:
	var black := BURNT[0]
	var edge := BURNT[2]
	var crown := Vector2(3.0 + 9.0 * fall, -57.0 + 36.0 * fall)
	var eave := func(x: float) -> Vector2:
		var right := smoothstep(-10.0, 46.0, x)
		return Vector2(x + right * 13.0 * fall, -27.0 - 2.0 * sin(x * 0.13) + (6.0 + 13.0 * right) * fall)
	# Kafes duvar: çapraz çıtalar, yer yer eksik
	for i in 12:
		var x := -46.0 + i * 8.3
		for way: float in [-1.0, 1.0]:
			if noise(i * 3.0 + way, 2.0) < 0.2 + 0.12 * fall:
				continue
			var to: Vector2 = eave.call(clampf(x + way * 15.0, -46.0, 46.0))
			canvas.line(Vector2(x, 0), to, black)
			canvas.line(Vector2(x + 1, 0), to + Vector2(1, 0), edge if way > 0.0 else black)
	for x: float in [-46.0, -13.0, 11.0, 46.0]: # Direkler ve kapı söveleri
		canvas.capsule(Vector2(x, 0), eave.call(x), 1.7, 1.4, BURNT)
	# Çatı çubukları
	for i in 11:
		var from: Vector2 = eave.call(-45.0 + i * 9.0)
		var to := crown + Vector2(-9.0 + i * 1.8, 2.0)
		var middle := from.lerp(to, 0.5) + Vector2((i - 5) * 0.7, -4.0 + 7.0 * fall)
		if i in [3, 8]: # Kırık çubuk: ucu boşlukta
			to = middle + Vector2(2.0, 5.0 + 9.0 * fall)
		elif fall > 0.3 and i in [6, 9]:
			to = middle + Vector2(-5.0, -11.0)
		canvas.capsule(from, middle, 1.3, 1.1, BURNT)
		canvas.capsule(middle, to, 1.1, 0.9, BURNT)
	for i in 23: # Saçak kuşağı
		canvas.capsule(eave.call(-46.0 + i * 4.0), eave.call(-42.0 + i * 4.0), 1.6, 1.6, BURNT)
	canvas.capsule(crown + Vector2(-10, 1.0 - 4.0 * fall), crown + Vector2(10, 1.0 + 5.0 * fall), 2.2, 2.2, BURNT)
	canvas.line(crown + Vector2(-6, -2), crown + Vector2(7, -5), edge)
	canvas.line(crown + Vector2(-5, -5), crown + Vector2(8, -1), black)
	# Yanıp dökülen keçe: solda duvarın yarısı, çatıda iki parça
	_tatter(canvas, -49.0, -20.0, func(x: float) -> float: return (eave.call(x) as Vector2).y - 1.0, func(x: float) -> float: return -3.0 - 13.0 * _soft(x / 6.0, 0.0, 4.0), 1.0)
	_tatter(canvas, 27.0, 47.0 + 11.0 * fall, func(x: float) -> float: return (eave.call(minf(x, 46.0)) as Vector2).y, func(x: float) -> float: return -14.0 - 10.0 * _soft(x / 5.0, 2.0, 8.0) + 9.0 * fall, 2.0)
	_tatter(canvas, -44.0, -12.0, func(x: float) -> float: return lerpf((eave.call(-46.0) as Vector2).y, crown.y, pow((x + 46.0) / 50.0, 0.72)) - 3.0,
			func(x: float) -> float: return lerpf((eave.call(-46.0) as Vector2).y, crown.y, pow((x + 46.0) / 50.0, 0.9)) + 5.0 + 8.0 * _soft(x / 7.0, 5.0, 3.0), 3.0)
	for i in 5: # Dökülen çubuklar dipte yığılı
		var x := 14.0 + i * 11.0 + 6.0 * fall
		canvas.capsule(Vector2(x - 9.0, -1.0), Vector2(x + 7.0, -3.0 - noise(i, 6.0) * (4.0 + 9.0 * fall)), 1.4, 1.1, BURNT)
	# Kor: kömürün kıyısında
	for i in 60:
		var at := Vector2(-48.0 + 100.0 * noise(i, 31.0), -56.0 * noise(i, 37.0))
		for step in 2:
			canvas.dot(at + Vector2(step, 0), EMBER[1 + int(noise(i, 41.0) > 0.7)], true)


## Lime lime keçe: üstü `top`, altı `bottom` çizgisinde; kıyısı kor.
func _tatter(canvas: Canvas, from: float, to: float, top: Callable, bottom: Callable, salt: float) -> void:
	for i in int(to - from):
		var x := from + i
		var high: float = top.call(x)
		var low: float = bottom.call(x) - 3.0 * noise(x, salt)
		for y in range(floori(high), ceili(low) + 1):
			var fold := 0.5 + 0.5 * sin(x * 0.7 + y * 0.12)
			if _soft(x / 5.0, y / 5.0, salt + 6.0) > 0.76:
				continue # Yanık delik
			var tone: Color = BURNT[1 + int(fold > 0.55) + int(fold > 0.9)]
			if y > low - 1.5:
				tone = EMBER[2 if noise(x, salt + 2.0) > 0.6 else 1 if noise(x, salt + 2.0) > 0.25 else 0]
			canvas.dot(Vector2(x, y), tone)
