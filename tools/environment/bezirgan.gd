extends "res://tools/environment/prop.gd"
## Bezirgan: yağmadan sonra gelip ölülerin malını toplayan tüccar. Yüzü kukuletanın karanlığında, üstünde üst üste
## giydiği ölü kuşakları; arkasındaki sırıkta sahiplerinden kalanlar asılı: çizmeler, kesik örgü, tulga, bilezikler,
## çocuk patiği. Terazisinde bir yüzük tartar, kuzgunu izler. Ayağının dibindeki kandil yüzünü alttan aydınlatır.

const HOOD: Array[Color] = [Color("0c0a10"), Color("1e1a22"), Color("37303a"), Color("574c55")]


func _init() -> void:
	super()
	frame_size = Vector2i(152, 92)
	foot = Vector2(80, 88)


func animations() -> Dictionary:
	return waves(8, 4.0)


func draw(canvas: Canvas, p: Dictionary) -> void:
	var breath := sin(p.wave * TAU) * 0.7
	var sway := sin(p.wave * TAU + 1.0)
	_draw_rack(canvas, sway)
	_draw_pile(canvas)
	_draw_body(canvas, breath, sway)
	_draw_crow(canvas, p.wave)
	canvas.outline()
	_draw_lamp(canvas, p.wave)
	# Kukuletanın karanlığında iki sönük pırıltı; bir karede kırpar
	if p.wave < 0.8:
		canvas.dot(Vector2(3, -36 + breath), Palette.GOLD[3])
		canvas.dot(Vector2(7, -36 + breath), Palette.GOLD[2])


func _draw_rack(canvas: Canvas, sway: float) -> void:
	beam(canvas, Vector2(-62, -2), Vector2(-58, -66), 1.8, TIMBER)
	beam(canvas, Vector2(-14, -2), Vector2(-17, -68), 1.8, TIMBER)
	beam(canvas, Vector2(-67, -61), Vector2(-9, -64), 1.5, TIMBER)
	# Bir çift çizme
	for i in 2:
		var x := -55.0 + i * 7.0 + sway * 0.6
		canvas.line(Vector2(-54 + i * 6, -61), Vector2(x, -50), ROPE[2])
		canvas.capsule(Vector2(x, -50), Vector2(x, -40), 2.6, 2.2, Palette.LEATHER)
		canvas.capsule(Vector2(x, -39), Vector2(x + 4, -38), 2.0, 1.5, Palette.LEATHER)
		canvas.line(Vector2(x - 2, -48), Vector2(x + 2, -48), RED[2], true)
	# Kesik saç örgüsü, ucunda boncuk
	var bend := sway * 1.2
	for i in 9:
		var at := Vector2(-39 + bend * i / 9.0 + (0.8 if i % 2 else -0.8), -60 + i * 3.0)
		canvas.ellipse(at, Vector2(2.0 - i * 0.08, 1.9), Palette.HAIR)
	canvas.ellipse(Vector2(-39 + bend, -32), Vector2(1.7, 1.7), Palette.CRIMSON)
	# Tulga: alnı yarık
	canvas.line(Vector2(-29, -62), Vector2(-29, -53), ROPE[2])
	canvas.cloth(PackedVector2Array([Vector2(-34, -43), Vector2(-33, -49), Vector2(-29, -54), Vector2(-25, -49), Vector2(-24, -43)]), METAL)
	canvas.line(Vector2(-34, -44), Vector2(-24, -44), BRASS[2], true)
	canvas.line(Vector2(-30, -52), Vector2(-27, -46), Palette.OUTLINE, true)
	# İpe dizili bilezikler ve çocuk patiği
	canvas.line(Vector2(-20, -63), Vector2(-20 + sway * 0.8, -44), ROPE[2])
	for i in 3:
		var hoop := Vector2(-20 + sway * 0.3 * i, -56 + i * 5.0)
		for a in 10:
			canvas.dot(hoop + Vector2(cos(a * TAU / 10.0) * 2.4, sin(a * TAU / 10.0) * 2.2), BRASS[3 if a > 5 else 2])
	canvas.capsule(Vector2(-20 + sway, -42), Vector2(-16 + sway, -40), 1.9, 1.5, RED)
	canvas.line(Vector2(-22 + sway, -44), Vector2(-18 + sway, -44), Palette.BONE[2], true)


## Yığın: denkler, kabzalar, kırık kalkan, saçılmış yarmaklar.
func _draw_pile(canvas: Canvas) -> void:
	for i in 4: # Demetlenmiş kılıçlar
		var top := Vector2(-52 + i * 4.5, -31 - i % 2 * 4)
		canvas.line(top, Vector2(-47 + i * 2.0, -4), METAL[2])
		canvas.line(top + Vector2(-2, 5), top + Vector2(3, 5), BRASS[2])
		canvas.dot(top, BRASS[3])
	canvas.cloth(PackedVector2Array([Vector2(-61, 0), Vector2(-59, -13), Vector2(-42, -15), Vector2(-38, 0)]), FELT, 2)
	canvas.line(Vector2(-60, -7), Vector2(-39, -8), ROPE[2], true)
	canvas.ellipse(Vector2(-31, -8), Vector2(7.5, 7.5), TIMBER) # Kalkan
	canvas.ellipse(Vector2(-31, -8), Vector2(2.2, 2.2), BRASS)
	canvas.line(Vector2(-35, -13), Vector2(-27, -2), Palette.OUTLINE, true)
	canvas.cloth(PackedVector2Array([Vector2(-46, 0), Vector2(-44, -6), Vector2(-34, -7), Vector2(-32, 0)]), RED, 1)


func _draw_body(canvas: Canvas, breath: float, sway: float) -> void:
	# Yaygı: kefenlik ak keçe, kenarı lekeli
	canvas.cloth(PackedVector2Array([Vector2(-24, 0), Vector2(-21, -3), Vector2(32, -3), Vector2(36, 0)]), Palette.WRAP, 2)
	for x: int in [-15, -13, -12, 21, 22, 25]:
		canvas.dot(Vector2(x, -1), RED[1], true)
	# Kat kat kaftan: alttan görünen üç ayrı ölünün eteği
	canvas.cloth(PackedVector2Array([Vector2(-21, -2), Vector2(-17, -20 + breath), Vector2(10, -20 + breath), Vector2(18, -2)]), RED, 3)
	canvas.cloth(PackedVector2Array([Vector2(-19, -5), Vector2(-15, -24 + breath), Vector2(8, -24 + breath), Vector2(14, -5)]), Palette.MOSS, 2)
	canvas.cloth(PackedVector2Array([Vector2(-17, -8), Vector2(-15, -26 + breath), Vector2(-8, -39 + breath), Vector2(6, -38 + breath), Vector2(9, -24 + breath), Vector2(11, -8)]), HOOD, 3)
	# Üst üste ölü kuşakları, her birinde başka toka
	for i in 3:
		var y := -13.0 - i * 4.0 + breath * 0.6
		canvas.line(Vector2(-16 + i, y), Vector2(11 - i, y + 1), Palette.LEATHER[2 if i % 2 else 1], true)
		canvas.dot(Vector2(-2 + i * 3, y), BRASS[3], true)
		canvas.dot(Vector2(-1 + i * 3, y), BRASS[2], true)
		canvas.dot(Vector2(6 - i * 2, y + 1), Palette.STEEL[1], true)
	# Sol el dizinde, parmaklarında yüzükler
	canvas.capsule(Vector2(-11, -30 + breath), Vector2(-15, -14), 3.0, 2.2, HOOD)
	canvas.ellipse(Vector2(-15, -11), Vector2(2.2, 1.7), Palette.ASHEN)
	canvas.dot(Vector2(-16, -10), Palette.GOLD[3])
	canvas.dot(Vector2(-14, -10), Palette.GOLD[2])
	# Sağ el teraziyi kaldırır
	var hand := Vector2(21, -30 + breath * 0.5)
	canvas.capsule(Vector2(5, -30 + breath), Vector2(13, -24 + breath), 3.0, 2.3, HOOD)
	canvas.capsule(Vector2(13, -24 + breath), hand + Vector2(-2, 1), 2.3, 1.6, HOOD)
	canvas.ellipse(hand, Vector2(1.9, 1.7), Palette.ASHEN)
	var tilt := 2.0 + sway * 1.3
	canvas.line(hand + Vector2(0, 1), hand + Vector2(0, 5), BRASS[2])
	canvas.line(hand + Vector2(-8, 5 - tilt * 0.5), hand + Vector2(8, 5 + tilt * 0.5), BRASS[3])
	for side: int in [-1, 1]:
		var end := hand + Vector2(8 * side, 5 + tilt * 0.5 * side)
		canvas.line(end, end + Vector2(-3, 9), BRASS[1])
		canvas.line(end, end + Vector2(3, 9), BRASS[1])
		canvas.line(end + Vector2(-4, 9), end + Vector2(4, 9), BRASS[2])
		canvas.line(end + Vector2(-2, 10), end + Vector2(2, 10), BRASS[1])
	canvas.dot(hand + Vector2(8, 13 + tilt * 0.5), Palette.GOLD[3]) # Yüzük
	canvas.dot(hand + Vector2(9, 12 + tilt * 0.5), Palette.CRIMSON[3])
	canvas.dot(hand + Vector2(-8, 13 - tilt * 0.5), METAL[3])
	# Öne eğik baş: derin kukuleta, içinden yalnızca burun ve seyrek sakal
	canvas.cloth(PackedVector2Array([Vector2(-10, -31 + breath), Vector2(-11, -41 + breath), Vector2(-5, -48 + breath), Vector2(4, -48 + breath), Vector2(11, -42 + breath), Vector2(11, -33 + breath), Vector2(5, -29 + breath)]), HOOD, 2)
	canvas.ellipse(Vector2(5, -36.5 + breath), Vector2(5, 5.5), [Color("060509"), Color("09070c"), Color("0c0a10"), Color("120e15")] as Array[Color])
	canvas.line(Vector2(9, -35 + breath), Vector2(11, -33 + breath), Palette.ASHEN[1])
	canvas.line(Vector2(7, -31 + breath), Vector2(9, -26 + breath), Palette.FUR[2])
	canvas.line(Vector2(5, -31 + breath), Vector2(6, -27 + breath), Palette.FUR[1])
	# Boynunda dişlerden, kemikten gerdan
	for i in 6:
		canvas.dot(Vector2(-6 + i * 2, -28 + breath + sin(i * 0.63) * 2.0), Palette.BONE[2 + i % 2], true)


func _draw_crow(canvas: Canvas, wave: float) -> void:
	var at := Vector2(-49, -66)
	var turn := 1.0 if wave < 0.5 else -1.0 # Başını çevirir
	canvas.capsule(at + Vector2(-4, -3), at + Vector2(3, -6), 2.4, 3.0, Palette.COAL)
	canvas.line(at + Vector2(-5, -3), at + Vector2(-10, 0), Palette.COAL[2])
	canvas.line(at + Vector2(-5, -2), at + Vector2(-9, 1), Palette.COAL[1])
	canvas.ellipse(at + Vector2(4, -10), Vector2(2.5, 2.3), Palette.COAL)
	canvas.line(at + Vector2(4 + 2 * turn, -10), at + Vector2(4 + 5 * turn, -9), Palette.IRON[3])
	canvas.dot(at + Vector2(4 + turn, -11), Palette.EMBER[2])


func _draw_lamp(canvas: Canvas, wave: float) -> void:
	canvas.cloth(PackedVector2Array([Vector2(42, 0), Vector2(41, -5), Vector2(51, -5), Vector2(50, 0)]), METAL)
	flame(canvas, Vector2(46, -5), Vector2(3.4, 7.0), wave)
