extends "res://tools/environment/prop.gd"
## Gözcü ateşinin çevresi ve o gecenin bozkırı: sokuk kökünden sökülmüş çam, takili iki çamın arasına düşmüş gövde. Kule, keçe çadır, çentikli direk, bezli ardıç ve sahibi dönmemiş yay askısı.

const SIZES := { ## kare, ayak
	kule = [Vector2i(184, 212), Vector2(92, 206)], cadir = [Vector2i(136, 84), Vector2(68, 78)], centik = [Vector2i(40, 92), Vector2(20, 88)],
	sokuk = [Vector2i(360, 130), Vector2(56, 122)], takili = [Vector2i(500, 72), Vector2(250, 68)],
	ardic = [Vector2i(136, 128), Vector2(64, 122)], aski = [Vector2i(64, 56), Vector2(30, 52)],
}
const HIDE: Array[Color] = [Color("231a1c"), Color("44302a"), Color("6b4b37"), Color("93704d")]
const THATCH: Array[Color] = [Color("231d1a"), Color("43372a"), Color("695638"), Color("93794a")]
const JUNIPER: Array[Color] = [Color("10181a"), Color("1c2c2a"), Color("2d453a"), Color("4b6a4c")]
const BARK: Array[Color] = [Color("1c1417"), Color("3a2a26"), Color("5c4436"), Color("836650")]
const RAGS: Array[Color] = [Color("a63a34"), Color("d9cbb0"), Color("3f6f8f"), Color("c79a3c"), Color("7d2830")]
const PALE: Array[Color] = [Color("7b5f42"), Color("a98556"), Color("cfae78"), Color("ecd3a0")] ## Yeni kesilmiş ağaç

var kind := "kule":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	kind = "kule"


func animations() -> Dictionary:
	return waves(8, 6.0) if kind in ["ardic", "kule"] else super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	match kind:
		"kule": _tower(canvas, p.wave)
		"cadir": _tent(canvas)
		"centik": _tally(canvas)
		"ardic": _juniper(canvas, p.wave)
		"aski": _rack(canvas)
		"sokuk": _uprooted(canvas)
		"takili": _lodged(canvas)
	canvas.outline()


func _lash(canvas: Canvas, at: Vector2, half := 4.0) -> void:
	for i in 3:
		canvas.line(at + Vector2(-half, -2 + i * 2), at + Vector2(half, -3 + i * 2), ROPE[2 if i % 2 else 3], true)


func _rag(canvas: Canvas, at: Vector2, length: float, color: Color, wave: float, salt: float) -> void:
	for i in int(length):
		var t := i / length
		var x := sin((wave - t * 0.55) * TAU + salt) * 3.2 * t + t * 2.5
		for j in 2:
			canvas.dot(at + Vector2(x + j, i), color if j == 0 else color.darkened(0.35))


## Dört ayaklı gözcü kulesi: ayakları yana açık, korkuluğuna post gerilmiş, sazdan damlı. Boynuz saçakta asılı.
func _tower(canvas: Canvas, wave: float) -> void:
	for side: float in [-1.0, 1.0]: # Arkadaki ayaklar
		beam(canvas, Vector2(side * 34, -2), Vector2(side * 22, -132), 2.6, CHAR)
	for i in 3:
		var y := -18.0 - i * 38.0
		var wide := 44.0 - i * 5.0
		beam(canvas, Vector2(-wide, y), Vector2(wide - 4, y - 32), 1.8, CHAR if i % 2 else TIMBER)
		beam(canvas, Vector2(wide, y), Vector2(-wide + 4, y - 32), 1.8, TIMBER)
	for side: float in [-1.0, 1.0]:
		beam(canvas, Vector2(side * 52, 0), Vector2(side * 31, -190), 3.6, TIMBER)
		for y: float in [-40.0, -80.0, -120.0]:
			_lash(canvas, Vector2(side * lerpf(52, 31, -y / 190.0), y), 5.0)
	# Merdiven
	for x: float in [-9.0, 7.0]:
		beam(canvas, Vector2(x, 0), Vector2(x + 4, -132), 1.5, TIMBER)
	for i in 14:
		beam(canvas, Vector2(-9 + i * 0.28, -8 - i * 9), Vector2(8 + i * 0.28, -8.5 - i * 9), 1.1, TIMBER)
	# Döşeme
	for i in 3:
		beam(canvas, Vector2(-52, -128 - i * 2.4), Vector2(53, -129 - i * 2.4), 2.0, TIMBER)
	for i in 11:
		canvas.capsule(Vector2(-50 + i * 10, -126), Vector2(-50 + i * 10, -124), 1.6, 1.2, TIMBER)
	# Korkuluk: gerili postlar
	canvas.cloth(PackedVector2Array([Vector2(-47, -154), Vector2(-14, -152), Vector2(-15, -134), Vector2(-44, -133)]), HIDE, 3)
	canvas.cloth(PackedVector2Array([Vector2(17, -152), Vector2(46, -154), Vector2(43, -133), Vector2(19, -134)]), RED, 3)
	beam(canvas, Vector2(-49, -154), Vector2(49, -155), 1.8, TIMBER)
	for x: float in [-30.0, 32.0]: # Postun üstünde koçboynuzu
		for side: float in [-1.0, 1.0]:
			for i in 9:
				var a := i / 8.0 * PI * 1.3
				canvas.dot(Vector2(x + side * (3.5 - cos(a) * 3.0), -146 + sin(a) * -3.2 + i * 0.5), BRASS[3 if x > 0 else 0], true)
	# Dam
	for i in 60:
		var x := -62.0 + i * 2.1
		var top := -206.0 + absf(x) * 0.42 + noise(i, 2.0) * 1.6
		canvas.capsule(Vector2(x * 0.35, -203), Vector2(x, top + 25 + noise(i, 5.0) * 4.0), 1.6, 1.5, THATCH)
	for i in 80:
		var x := (noise(i, 7.0) - 0.5) * 110.0
		canvas.line(Vector2(x * 0.7, -196 + absf(x) * 0.25), Vector2(x, -186 + absf(x) * 0.3 + noise(i, 9.0) * 5.0), THATCH[0 if i % 3 else 3], true)
	beam(canvas, Vector2(-5, -203), Vector2(6, -204), 2.4, TIMBER)
	# Boynuz ve bezler
	canvas.line(Vector2(-40, -176), Vector2(-40, -166), ROPE[3])
	canvas.merged([[Vector2(-46, -164), Vector2(-39, -161), 1.4, 2.4], [Vector2(-39, -161), Vector2(-32, -165), 2.4, 3.6]], [Color("4a3a2c"), Color("8a7050"), Color("c0a678"), Color("e8d4a4")] as Array[Color], Color("4a3a2c"))
	for i in 5:
		_rag(canvas, Vector2(36 - i * 3.0, -172 + i % 2), 12.0 + noise(i, 3.0) * 8.0, RAGS[i % 5], wave, i * 1.3)


## Kışlık gözcü çadırı: alçak, isli keçe; ağzında post, yanında eyer ve odun.
func _tent(canvas: Canvas) -> void:
	for i in 7: # Odun yığını
		canvas.ellipse(Vector2(-56 + (i % 4) * 7 + (i / 4) * 3.5, -3.5 - (i / 4) * 6), Vector2(3.6, 3.4), PALE if i == 2 or i == 5 else TIMBER)
	var dome := PackedVector2Array()
	for i in 25:
		var a := i / 24.0 * PI
		dome.append(Vector2(-cos(a) * 42.0, -sin(a) * 34.0 - 22.0 * minf(sin(a) * 4.0, 1.0)))
	dome.append_array([Vector2(43, 0), Vector2(-43, 0)])
	canvas.cloth(dome, FELT, 6)
	for y: float in [-24.0, -38.0]: # Kuşaklar
		for x in range(-41, 42):
			var sag := y + absf(x) * 0.05
			canvas.dot(Vector2(x, sag), ROPE[2 if x % 5 else 1], true)
			canvas.dot(Vector2(x, sag + 1), ROPE[0], true)
	for x in range(-41, 42): # Kuşağın altındaki kırmızı şerit
		if posmod(x, 9) < 6:
			canvas.dot(Vector2(x, -20 + absf(x) * 0.05), RED[3 if posmod(x, 9) < 3 else 2], true)
	for i in 26: # Tündükten sızan is
		canvas.dot(Vector2((noise(i, 1.0) - 0.5) * 26.0, -55 + noise(i, 2.0) * 13.0), CHAR[1], true)
	for x in range(-7, 8): # Ağzı
		for y in 26:
			canvas.dot(Vector2(x + 4, -y), CHAR[0 if y > 3 else 1])
	canvas.cloth(PackedVector2Array([Vector2(-4, -29), Vector2(8, -29), Vector2(3, -12), Vector2(-5, -1)]), HIDE, 2)
	beam(canvas, Vector2(-9, -28), Vector2(16, -29), 1.5, TIMBER)
	for x: float in [-6.0, 6.0]:
		beam(canvas, Vector2(x, -55), Vector2(-x * 1.4, -68), 1.2, TIMBER)
	# Eyer, sehpasında
	beam(canvas, Vector2(48, 0), Vector2(52, -12), 1.4, TIMBER)
	beam(canvas, Vector2(62, 0), Vector2(58, -12), 1.4, TIMBER)
	canvas.merged([[Vector2(47, -14), Vector2(63, -14), 3.4, 3.4], [Vector2(48, -15), Vector2(46, -21), 2.2, 1.6], [Vector2(62, -15), Vector2(64, -20), 2.2, 1.8]], HIDE, HIDE[0])
	canvas.cloth(PackedVector2Array([Vector2(50, -14), Vector2(60, -14), Vector2(61, -4), Vector2(50, -5)]), RED, 2)


## Nöbetçilerin çentikleri: her gece bir çizik, her beşte bir uzun. En üstteki sıra yarım kalmıştır.
func _tally(canvas: Canvas) -> void:
	canvas.merged([[Vector2(0, 2), Vector2(1, -78), 7.6, 6.2], [Vector2(-3, -76), Vector2(-7, -84), 3.0, 1.4]], BARK, BARK[0])
	for x in range(-5, 6): # Soyulmuş yüz
		for y in range(12, 72):
			if absf(x) < 4.6 - noise(y, 3.0) * 1.2:
				canvas.dot(Vector2(x + 0.5, -y), PALE[clampi(int(1.7 - x * 0.28 + noise(x, y) * 0.8), 0, 3)], true)
	for i in 17:
		var y := -15.0 - i * 3.3
		var is_long := i % 5 == 4
		var from := -4.0 if is_long else -2.0
		var to := 4.0 if is_long else 3.0
		if i == 16: # Yarım çentik
			to = 0.0
		canvas.line(Vector2(from, y), Vector2(to, y - 1), BARK[0], true)
	for i in 4: # Dipte daha eski, solmuş el
		canvas.line(Vector2(-3 + i * 2, -4), Vector2(-3 + i * 2, -10), BARK[0], true)
	for i in 5: # Tepedeki bağ
		canvas.line(Vector2(-6, -72 + i), Vector2(7, -73 + i), RAGS[0] if i % 2 else RAGS[4], true)
	canvas.capsule(Vector2(-10, 0), Vector2(-6, -3), 2.4, 1.6, STONE)
	canvas.capsule(Vector2(9, 1), Vector2(6, -2), 2.8, 1.8, STONE)


## Rüzgâra yatmış ardıç; dallarında nöbete gelenlerin bağladığı bezler.
func _juniper(canvas: Canvas, wave: float) -> void:
	canvas.merged([[Vector2(-2, 0), Vector2(4, -34), 7.0, 5.0], [Vector2(4, -34), Vector2(22, -66), 5.0, 3.0], [Vector2(3, -30), Vector2(-20, -56), 3.6, 2.0],
			[Vector2(12, -50), Vector2(40, -58), 2.6, 1.2], [Vector2(-3, -2), Vector2(-14, 2), 4.0, 1.4], [Vector2(3, -2), Vector2(15, 2), 4.0, 1.4]], BARK, BARK[0])
	for i in 26:
		canvas.line(Vector2(-6 + noise(i, 2.0) * 11.0, -4 - noise(i, 3.0) * 30.0), Vector2(-4 + noise(i, 2.0) * 12.0, -10 - noise(i, 3.0) * 32.0), BARK[0 if i % 2 else 3], true)
	for clump: Array in [[-22, -62, 19, 13], [-6, -76, 20, 15], [16, -88, 24, 17], [38, -74, 21, 13], [22, -70, 22, 13], [44, -60, 14, 8], [2, -62, 14, 9]]:
		canvas.ellipse(Vector2(clump[0], clump[1]), Vector2(clump[2], clump[3]), JUNIPER)
		for i in 60:
			var a := noise(i, clump[0]) * TAU
			var r := sqrt(noise(i, clump[1])) * 1.06
			var at := Vector2(clump[0] + cos(a) * clump[2] * r, clump[1] + sin(a) * clump[3] * r)
			canvas.line(at, at + Vector2(3, -2), JUNIPER[3 if sin(a) < -0.2 and i % 3 == 0 else 2 if i % 2 else 0])
	for i in 15:
		var x := -34.0 + i * 6.2
		_rag(canvas, Vector2(x, -56 - sin(i * 1.7) * 5.0 + absf(x - 8) * 0.06), 11.0 + noise(i, 4.0) * 13.0, RAGS[i % 5], wave, i * 0.9)


## Kırık Yay'ın sahibinden kalanlar: boş yaylık, kopuk kiriş, yontulup bırakılmış yeni bir yay kolu, yongalar.
func _rack(canvas: Canvas) -> void:
	for side: float in [-1.0, 1.0]:
		beam(canvas, Vector2(side * 19, 0), Vector2(side * 13, -40), 2.0, TIMBER)
	beam(canvas, Vector2(-20, -37), Vector2(20, -38), 2.0, TIMBER)
	_lash(canvas, Vector2(-14, -37), 3.5)
	_lash(canvas, Vector2(14, -37), 3.5)
	# Yaylık: yayın biçimini almış, içi boş
	canvas.merged([[Vector2(-7, -33), Vector2(-10, -20), 5.0, 5.4], [Vector2(-10, -20), Vector2(-4, -8), 5.4, 2.6]], HIDE, HIDE[0])
	canvas.line(Vector2(-11, -33), Vector2(-3, -34), CHAR[0])
	canvas.line(Vector2(-14, -24), Vector2(-5, -22), BRASS[3], true)
	canvas.line(Vector2(-14, -17), Vector2(-5, -15), BRASS[2], true)
	for i in 21: # Kopuk kiriş
		canvas.dot(Vector2(4 + sin(i * 0.5) * 1.6, -35 + i), ROPE[3])
	canvas.merged([[Vector2(10, -34), Vector2(12, -25), 2.8, 3.4]], RED, RED[0]) # Kolluk
	canvas.line(Vector2(9, -30), Vector2(14, -29), BRASS[3], true)
	for i in 34: # Yontulmuş yay kolu, ayağın dibinde
		var t := i / 33.0
		canvas.capsule(Vector2(-22 + t * 34, -3 - sin(t * PI) * 5.0), Vector2(-21 + t * 34, -3 - sin(t * PI) * 5.0), 1.3, 1.3, PALE)
	for i in 22:
		var at := Vector2(-20 + noise(i, 1.0) * 44.0, -noise(i, 2.0) * 2.0)
		canvas.line(at, at + Vector2(2, -1), PALE[2 + i % 2])


func _boughs(canvas: Canvas, at: Vector2, way: Vector2, length: float, salt: float) -> void:
	for i in int(length):
		var t := i / length
		var spot := at + way * i + Vector2(0, t * t * 9.0)
		canvas.dot(spot, BARK[1])
		for k in int(9.0 * (1.0 - t * 0.6) * (0.5 + noise(i, salt))):
			canvas.dot(spot + Vector2(way.x * k * 0.5, k), JUNIPER[clampi(2 - k / 3 + int(noise(i, salt + k) * 1.4), 0, 2)])


func _fallen_trunk(canvas: Canvas, from: Vector2, to: Vector2, thick: float, thin: float) -> void:
	canvas.capsule(from, to, thick, thin, BARK)
	var along := to - from
	for i in 70:
		var t := noise(i, 11.0)
		var half := lerpf(thick, thin, t) * 0.8
		var spot := from + along * t + Vector2(0, (noise(i, 12.0) * 2.0 - 1.0) * half)
		canvas.line(spot, spot + along.normalized() * (5.0 + noise(i, 13.0) * 12.0), BARK[0 if i % 3 else 2], true)


## Gün batımında ayakta duran çam: kök tabağı toprağıyla havada, gövdesi doğuya yatmış.
func _uprooted(canvas: Canvas) -> void:
	for i in 9:
		var x := 150.0 + i * 15.0
		_boughs(canvas, Vector2(x, -14 - i * 0.4), Vector2(0.75, -0.62 - noise(i, 2.0) * 0.3), 34.0 - i * 1.5, i)
	_fallen_trunk(canvas, Vector2(6, -34), Vector2(286, -9), 10.0, 3.0)
	for i in 8:
		_boughs(canvas, Vector2(140.0 + i * 18.0, -14 + i * 0.6), Vector2(0.92, -0.1 - noise(i, 5.0) * 0.4), 30.0 - i * 1.6, i + 20.0)
	canvas.ellipse(Vector2(0, -40), Vector2(15, 44), [Color("191316"), Color("2c2122"), Color("41312c"), Color("5a4438")] as Array[Color])
	for i in 60: # Köklere yapışmış toprak ve taş
		var a := noise(i, 1.0) * TAU
		var r := sqrt(noise(i, 2.0))
		canvas.dot(Vector2(cos(a) * 13.0 * r, -40 + sin(a) * 41.0 * r), [Color("191316"), Color("6d5442"), Color("7f7a80")][i % 3], true)
	for i in 17:
		var a := i / 16.0 * PI * 1.6 - PI * 1.3
		var from := Vector2(cos(a) * 9.0 - 3.0, -40 + sin(a) * 38.0)
		var bend := from + Vector2(cos(a) * 14.0 - 6.0, sin(a) * 12.0 + (noise(i, 3.0) - 0.5) * 9.0)
		var tip := bend + Vector2(cos(a) * 9.0 - 5.0, 5.0 + noise(i, 4.0) * 9.0)
		canvas.capsule(from, bend, 2.6, 1.5, BARK)
		canvas.capsule(bend, tip, 1.5, 0.7, BARK)


## Göğsünden kırılıp iki çamın arasına sıkışmış ulu gövde; köprünün kalın ipi buna bağlıdır.
func _lodged(canvas: Canvas) -> void:
	canvas.origin.y -= 26.0
	for i in 10:
		var x := -200.0 + i * 43.0
		_boughs(canvas, Vector2(x, -6), Vector2(0.55 if i % 2 else -0.5, -0.5), 26.0, i + 3.0)
	_fallen_trunk(canvas, Vector2(-226, 2), Vector2(222, -7), 11.0, 7.0)
	for i in 6: # Kırık ucun kıymıkları
		canvas.line(Vector2(-234, -6 + i * 3), Vector2(-240 - noise(i, 6.0) * 7.0, -8 + i * 3.4), PALE[1 + i % 3])
	for i in 9:
		var x := -190.0 + i * 47.0
		_boughs(canvas, Vector2(x, 4), Vector2(0.6 if i % 2 else -0.6, 0.35), 20.0 + noise(i, 8.0) * 10.0, i + 30.0)
	for x: float in [-6.0, 0.0, 6.0]: # İp bağı
		canvas.line(Vector2(x, -13), Vector2(x + 1, 9), ROPE[3])
		canvas.line(Vector2(x + 1, -13), Vector2(x + 2, 9), ROPE[1])
