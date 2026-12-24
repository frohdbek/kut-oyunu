extends "res://tools/environment/prop.gd"
## Gözcü Sırtı'nın doğu yarısı; `kind` hangisi olduğunu seçer (build_sprites.gd, _variants).
## kagni: kaçarken devrilmiş öküz arabası. yanan_oba: sırttan görünen yangın, uzaktan karaltı. yanan_tepe: ardından yangının yükseldiği karaltı sırt.

const FAR: Array[Color] = [Color("0d070d"), Color("170b13"), Color("241019"), Color("6e2a1a")]
const HILL: Array[Color] = [Color("0e0a12"), Color("1b1119")]
const PELT: Array[Color] = [Color("2a201f"), Color("53433a"), Color("85705b"), Color("b39c7c")]
const SIZES := { ## kare, ayak
	kagni = [Vector2i(120, 68), Vector2(60, 64)], yanan_oba = [Vector2i(384, 168), Vector2(192, 166)],
	yanan_tepe = [Vector2i(760, 112), Vector2(380, 111)],
}
## Çadırlar: x, yarı genişlik, yükseklik, yanma payı
const YURTS: Array[Vector4] = [Vector4(-150, 15, 21, 0.6), Vector4(-108, 22, 31, 1.0), Vector4(-64, 16, 22, 0.3), Vector4(-12, 28, 40, 1.0),
		Vector4(44, 18, 25, 0.8), Vector4(94, 24, 34, 1.0), Vector4(146, 16, 22, 0.7)]

var kind := "kagni":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	kind = "kagni"


func animations() -> Dictionary:
	return waves(10, 9.0) if kind == "yanan_oba" else super()


func draw(canvas: Canvas, p: Dictionary) -> void:
	if kind == "kagni":
		_kagni(canvas)
	elif kind == "yanan_tepe":
		_yanan_tepe(canvas)
	else:
		_yanan_oba(canvas, p.wave)


## Bir tekeri kopmuş, burnu yere saplı; yükü önüne dökülmüş.
func _kagni(canvas: Canvas) -> void:
	_wheel(canvas, Vector2(-20, -13), Vector2(11, 13)) # Arkadaki teker
	beam(canvas, Vector2(-44, -25), Vector2(26, -9), 2.6, TIMBER)
	for i in 5: # Yan parmaklık
		var foot_at := Vector2(-40 + i * 13.0, -25 + i * 3.0)
		beam(canvas, foot_at, foot_at + Vector2(-3, -13 + (i % 3) * 2.0), 1.3, TIMBER)
	beam(canvas, Vector2(-45, -38), Vector2(-6, -29), 1.4, TIMBER)
	canvas.ellipse(Vector2(-22, -31), Vector2(13, 8), PELT) # Denkler
	canvas.ellipse(Vector2(-6, -25), Vector2(10, 7), FELT)
	rope_tie(canvas, Vector2(-22, -31), 12.0, 2)
	canvas.cloth(PackedVector2Array([Vector2(-14, -30), Vector2(2, -28), Vector2(10, -12), Vector2(5, -3), Vector2(-2, -7), Vector2(-8, -16)]), RED, 3)
	beam(canvas, Vector2(14, -12), Vector2(54, -1), 2.0, TIMBER) # Ok ve boyunduruk
	beam(canvas, Vector2(47, -9), Vector2(53, 0), 1.7, TIMBER)
	_wheel(canvas, Vector2(-6, -14), Vector2(13, 14))
	for i in 9: # Yere yatık öbür teker
		canvas.capsule(Vector2(28 + i * 2.4, -1.5 - sin(i / 8.0 * PI) * 3.0), Vector2(29 + i * 2.4, -1.5), 1.2, 1.2, TIMBER)
	canvas.ellipse(Vector2(-50, -4), Vector2(6, 4.5), PELT)
	canvas.cloth(PackedVector2Array([Vector2(-42, 0), Vector2(-40, -5), Vector2(-31, -4), Vector2(-28, 0)]), FELT, 1)
	beam(canvas, Vector2(-34, -41), Vector2(-29, -22), 0.7, TIMBER) # Saplı kalan ok
	canvas.line(Vector2(-35, -43), Vector2(-33, -39), RED[3])
	canvas.outline()


## Dolu teker: üç tahtadan, ortası demir.
func _wheel(canvas: Canvas, middle: Vector2, size: Vector2) -> void:
	canvas.ellipse(middle, size, TIMBER)
	canvas.ellipse(middle, size * 0.84, [TIMBER[0], TIMBER[1], TIMBER[1], TIMBER[2]])
	for x: float in [-0.34, 0.34]:
		canvas.line(middle + Vector2(size.x * x, -size.y * 0.8), middle + Vector2(size.x * x, size.y * 0.8), TIMBER[0], true)
	canvas.ellipse(middle, Vector2(3, 3.2), METAL)


## Sırt çizgisi karenin üstünden 18 px aşağıdadır; altı ekranın dibine kadar doludur.
func _yanan_tepe(canvas: Canvas) -> void:
	canvas.origin = Vector2(380, 18)
	for x in range(-380, 380):
		var crest := int(sin(x * 0.016) * 4.0 + sin(x * 0.041 + 1.3) * 2.0 + noise(floorf(x / 4.0), 21.0) * 1.6)
		for y in range(crest, 94):
			canvas.dot(Vector2(x, y), HILL[1 if y == crest else 0])
	for i in 34: # Sırtta çalı ve seyrek çam karaltısı
		var x := -372.0 + i * 22.4 + noise(i, 3.0) * 12.0
		var tall := 9.0 + noise(i, 9.0) * 5.0 if i % 5 == 2 else 2.0 + noise(i, 5.0) * 2.0
		var base := sin(x * 0.016) * 4.0 + sin(x * 0.041 + 1.3) * 2.0 + 2.0
		for y in int(tall) + 2:
			var half := int((tall - y) * (0.3 if tall > 8.0 else 0.9)) + int(posmod(y, 3) == 0 and tall > 8.0)
			for dx in range(-half, half + 1):
				canvas.dot(Vector2(x + dx, base - y), HILL[0])
	canvas.origin = foot


func _yanan_oba(canvas: Canvas, wave: float) -> void:
	canvas.origin = Vector2(192, 110) # Altında obanın oturduğu tepe var; ayak çizgisinin altı kırpılır
	for x in range(-192, 192):
		var crest := int(pow(absf(x) / 192.0, 5.0) * 40.0 + noise(floorf(x / 5.0), 12.0) * 1.6)
		for y in range(crest - 1, 56):
			canvas.dot(Vector2(x, y), FAR[2 if y == crest - 1 else 0])
	for i in YURTS.size(): # Çadırların ardındaki büyük alevler
		var yurt := YURTS[i]
		if yurt.w > 0.4:
			flame(canvas, Vector2(yurt.x + yurt.y * 0.2, -yurt.z * 0.4), Vector2(yurt.y * 0.8, yurt.z * 1.5) * yurt.w, fposmod(wave + i * 0.37, 1.0))
	for i in 46: # Çitin kazıkları
		var x := -186.0 + i * 8.2
		if noise(i, 2.0) > 0.2:
			canvas.line(Vector2(x, 0), Vector2(x + noise(i, 6.0) * 3.0 - 1.5, -7 - noise(i, 4.0) * 8.0), FAR[1])
	for i in YURTS.size():
		_far_yurt(canvas, YURTS[i], i)
	# Yanan gözcü kulesi
	for side: float in [-1.0, 1.0]:
		canvas.capsule(Vector2(-186 + 6 + side * 6, 0), Vector2(-180 + side * 4, -46), 1.3, 1.0, FAR)
	canvas.cloth(PackedVector2Array([Vector2(-188, -44), Vector2(-172, -44), Vector2(-174, -54), Vector2(-186, -54)]), FAR)
	flame(canvas, Vector2(-180, -53), Vector2(6, 15), wave)
	for i in 9: # Çitin dibinde küçük alevler
		flame(canvas, Vector2(-150 + i * 37 + noise(i, 8.0) * 14.0, 0), Vector2(3.4, 7 + noise(i, 9.0) * 6.0), fposmod(wave + i * 0.23, 1.0))
	canvas.origin = foot


## Karaltı çadır; çatısının yangına bakan kenarı kızıl, yanık yerinden kafesi görünür.
func _far_yurt(canvas: Canvas, yurt: Vector4, salt: int) -> void:
	var half := yurt.y
	var tall := yurt.z
	for y in int(tall):
		var t := y / tall
		var wide := half * (1.0 if t < 0.44 else 0.2 if t > 0.94 else lerpf(1.08, 0.15, pow((t - 0.44) / 0.5, 1.25))) # Duvar, eğik çatı, tepe çemberi
		for x in range(-int(wide), int(wide) + 1):
			var is_edge := absf(x) > wide - 1.5 or y == int(tall) - 1
			var burnt := yurt.w > 0.6 and x > half * 0.1 + noise(y, salt) * 5.0
			if burnt and posmod(x + y, 5) != 0 and posmod(x - y, 5) != 0 and not is_edge:
				canvas.dot(Vector2(yurt.x + x, -y - 1), EMBER[1 if t < 0.35 else 0])
			else:
				canvas.dot(Vector2(yurt.x + x, -y - 1), FAR[3] if is_edge and t > 0.3 else FAR[2] if y == int(tall * 0.45) else FAR[1])
