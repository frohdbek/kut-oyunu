extends "res://tools/environment/prop.gd"
## Gün batımı bölümünün nesneleri; `kind` seçer. talim: at üstünde vurulan keçe başlı hedef kazığı.
## at_kazigi: gözcü ateşinin yanındaki kazık, ipi sarılı. kopuk_ip: aynı kazık o gece, ipi koparılmış.

const STRAW: Array[Color] = [Color("4a3620"), Color("7d6136"), Color("b3904f"), Color("dcbd78")]

const SIZES := { ## kare, ayak
	talim = [Vector2i(48, 64), Vector2(24, 61)], at_kazigi = [Vector2i(64, 40), Vector2(20, 37)], kopuk_ip = [Vector2i(64, 40), Vector2(20, 37)],
	sag_oba = [Vector2i(320, 150), Vector2(160, 118)],
	kirik_cam = [Vector2i(196, 92), Vector2(60, 86)], yarik_toprak = [Vector2i(112, 34), Vector2(56, 26)],
}
const FAR_FELT: Array[Color] = [Color("4e414b"), Color("75636a"), Color("a08a83"), Color("d3bc9e")]
const FAR_GROUND: Array[Color] = [Color("43363f"), Color("5c4b50")]
## Sağlam obanın çadırları: x, yarı genişlik, yükseklik
const YURTS: Array[Vector3] = [Vector3(-118, 11, 15), Vector3(-90, 14, 19), Vector3(-58, 11, 15), Vector3(-26, 17, 23), Vector3(54, 14, 19), Vector3(86, 17, 22), Vector3(120, 11, 15)]

var kind := "talim":
	set(value):
		kind = value
		frame_size = SIZES[value][0]
		foot = SIZES[value][1]


func _init() -> void:
	super()
	kind = "talim"


func animations() -> Dictionary:
	return waves(12, 7.0) if kind == "sag_oba" else super()


func draw(canvas: Canvas, _p: Dictionary) -> void:
	if kind == "sag_oba":
		return
	if kind == "kirik_cam":
		_snapped_pine(canvas)
	elif kind == "yarik_toprak":
		_furrow(canvas)
		return
	elif kind == "talim":
		_target(canvas)
	else:
		_peg(canvas, kind == "kopuk_ip")
	canvas.outline()


## Uzaktaki oba çerçevesizdir: pusun içinde keskin durmasın.
func draw_light(canvas: Canvas, p: Dictionary) -> void:
	if kind == "sag_oba":
		_whole_camp(canvas, p.wave)


const PINE: Array[Color] = [Color("0e0b10"), Color("231d20"), Color("3b302b"), Color("5e4a38")]
const NEEDLE: Array[Color] = [Color("0b1214"), Color("162321"), Color("24352c"), Color("3d5038")]
const WOUND: Array[Color] = [Color("5a3d28"), Color("99703f"), Color("cfa45f"), Color("efd39a")] ## Yeni kırılmış ağacın içi
const TORN: Array[Color] = [Color("120c10"), Color("2a1b1a"), Color("45302a"), Color("65483a")]


## Göğüs hizasından koparılmış çam: gövdesi batıya devrik, yarası taze.
func _snapped_pine(canvas: Canvas) -> void:
	canvas.merged([[Vector2(0, -4), Vector2(1, -34), 9.0, 7.6], [Vector2(-4, -5), Vector2(-15, 1), 5.0, 2.0], [Vector2(4, -5), Vector2(16, 1), 5.0, 2.0]], PINE, PINE[0])
	for i in 9: # Dik duran kıymıklar
		var x := -6.5 + i * 1.7
		canvas.line(Vector2(x, -30), Vector2(x + 1.5 + noise(i, 4.0) * 3.0, -38 - noise(i, 2.0) * 11.0), WOUND[1 + i % 3])
	canvas.merged([[Vector2(9, -37), Vector2(62, -14), 7.4, 6.2], [Vector2(62, -14), Vector2(126, -7), 6.2, 3.6]], PINE, PINE[0])
	for i in 8:
		canvas.line(Vector2(10, -42 + i * 1.5), Vector2(3 - noise(i, 6.0) * 5.0, -42 + i * 1.7), WOUND[1 + i % 3])
	for i in 34:
		var t := noise(i, 1.0)
		var at := Vector2(lerpf(14, 118, t), lerpf(-36, -8, minf(t * 1.7, 1.0)) - 3 + noise(i, 3.0) * 7.0)
		canvas.line(at, at + Vector2(6, 2), PINE[0 if i % 3 else 3], true)
	for bough: Array in [[70, -18, -20], [84, -14, -25], [98, -11, -22], [112, -9, -18], [92, -8, 6], [122, -7, -11]]:
		for i in 24:
			var at := Vector2(bough[0] + i * 0.7, lerpf(bough[1], bough[1] + bough[2], i / 24.0))
			for j in int(3 + noise(i, bough[0]) * 8.0):
				canvas.dot(at + Vector2(j * 0.4 - 1, j), NEEDLE[3 if j == 0 and i % 4 == 0 else 2 if j < 3 else 1])
	for gash: float in [-24.0, -17.0, -11.0]: # Azının kabuktaki izi
		canvas.line(Vector2(-8, gash), Vector2(6, gash - 7), WOUND[2], true)
		canvas.line(Vector2(-8, gash + 1), Vector2(6, gash - 6), WOUND[0], true)


## Dişle yarılmış toprak: iki yana yığılmış kesek, ortada derin oluk.
func _furrow(canvas: Canvas) -> void:
	for x in range(-50, 51):
		var edge := 1.0 - pow(absf(x) / 51.0, 2.4)
		var deep := int((4.0 + noise(floorf(x / 3.0), 3.0) * 3.0) * edge)
		for y in deep + 1:
			canvas.dot(Vector2(x, y), TORN[0 if y > 0 else 1])
	for i in 38:
		var x := -52.0 + noise(i, 1.0) * 104.0
		var size := 1.6 + noise(i, 2.0) * 3.4
		canvas.ellipse(Vector2(x, -size * 0.4 - (3.0 if absf(x) > 30.0 else 0.0) * noise(i, 5.0)), Vector2(size * 1.3, size), TORN)
	for i in 9:
		var x := -44.0 + i * 11.0
		canvas.line(Vector2(x, -2), Vector2(x + 3 - noise(i, 7.0) * 9.0, -6 - noise(i, 8.0) * 5.0), TORN[3])


func _target(canvas: Canvas) -> void:
	beam(canvas, Vector2(0, 1), Vector2(0.6, -34), 1.9, TIMBER)
	beam(canvas, Vector2(-9, -27), Vector2(9.5, -29), 1.3, TIMBER)
	for side: float in [-1.0, 1.0]: # Kollardan sarkan keçe şeritler
		canvas.cloth(PackedVector2Array([Vector2(side * 9 - 2, -28), Vector2(side * 9 + 2, -28), Vector2(side * 10 + 1, -18), Vector2(side * 10 - 3, -19)]), RED, 2)
	canvas.ellipse(Vector2(0.4, -41), Vector2(7.6, 9.0), STRAW)
	for i in 14:
		var at := Vector2(-5.5 + noise(i, 2.0) * 12.0, -48.0 + noise(i, 6.0) * 13.0)
		canvas.line(at, at + Vector2(1.6, 3.2), STRAW[i % 2 * 2 + 1], true)
	for x in range(-7, 9):
		canvas.dot(Vector2(x, -37), RED[2], true)
		canvas.dot(Vector2(x, -36), RED[1], true)
	for i in 5: # Boyundan taşan ot
		canvas.line(Vector2(-4 + i * 2.2, -33), Vector2(-6 + i * 3.0, -29.5), STRAW[2])


func _peg(canvas: Canvas, is_snapped: bool) -> void:
	beam(canvas, Vector2(0, 1), Vector2(-2.4 if is_snapped else 0.0, -21), 2.6, TIMBER)
	canvas.ellipse(Vector2(-2.6 if is_snapped else 0.0, -21), Vector2(3.4, 2.4), TIMBER)
	for y in 4: # Boğuma sarılı ip
		for x in range(-4, 5):
			canvas.dot(Vector2(x - (1.6 if is_snapped else 0.0), -16 + y), ROPE[1 + posmod(x + y, 2) + int(y == 0)])
	if not is_snapped:
		return
	# Koparılmış uç: yerde kıvrılır, telleri dağınık; kazığın dibi eşelenmiş
	var path: Array[Vector2] = [Vector2(2, -13), Vector2(7, -7), Vector2(9, -1.4), Vector2(17, -1.2), Vector2(23, -2.6), Vector2(29, -1.2)]
	for i in path.size() - 1:
		canvas.capsule(path[i], path[i + 1], 1.2, 1.2, ROPE)
	for way: Vector2 in [Vector2(6, -4), Vector2(7, -1), Vector2(6, 1)]:
		canvas.line(path[-1], path[-1] + way, ROPE[3])
	for i in 5:
		canvas.ellipse(Vector2(-10 + i * 4.6, -0.4), Vector2(3.2, 1.6 + noise(i, 4.0)), [TIMBER[0], TIMBER[1], TIMBER[2], TIMBER[2]] as Array[Color])


## Uzaktan sağlam oba: ak çadırlar, tepelerinden tüten duman. Ortalarındaki ulu kayın ayrı çizimdir (`ak_kayin`): gece devrilen ağacın kendisi. Işık batıdan, soldan gelir.
func _whole_camp(canvas: Canvas, wave: float) -> void:
	for x in range(-160, 160):
		var crest := int(pow(absf(x) / 160.0, 4.0) * 22.0 + noise(floorf(x / 5.0), 12.0) * 1.5)
		for y in range(crest, 33):
			canvas.dot(Vector2(x, y), FAR_GROUND[1 if y < crest + 2 else 0])
	for i in YURTS.size():
		_smoke(canvas, Vector2(YURTS[i].x, -YURTS[i].z), fposmod(wave + i * 0.29, 1.0), i)
	for yurt in YURTS:
		_far_yurt(canvas, yurt)
	for i in 34: # Ağıl çiti
		var x := -140.0 + i * 8.4
		if absf(x - 15.0) > 14.0:
			canvas.line(Vector2(x, 1), Vector2(x, -3 - (i % 2)), FAR_GROUND[0])


func _far_yurt(canvas: Canvas, yurt: Vector3) -> void:
	for y in int(yurt.z):
		var t := y / yurt.z
		var wide := yurt.y * (1.0 if t < 0.46 else 0.2 if t > 0.94 else lerpf(1.06, 0.16, pow((t - 0.46) / 0.48, 1.2)))
		for x in range(-int(wide), int(wide) + 1):
			var tone := 3 if x < -wide * 0.35 else 2 if x < wide * 0.35 else 1
			if absf(x) > wide - 1.0 or t > 0.94:
				tone = maxi(tone - 1, 0)
			if y == int(yurt.z * 0.46): # Kuşak
				canvas.dot(Vector2(yurt.x + x, -y), RED[2])
			else:
				canvas.dot(Vector2(yurt.x + x, -y), FAR_FELT[tone])
	for y in int(yurt.z * 0.38):
		for x in range(-1, 2):
			canvas.dot(Vector2(yurt.x + x, -y), RED[1 if x else 0])


## İnce ocak dumanı: yükseldikçe doğuya yatar ve dağılır.
func _smoke(canvas: Canvas, from: Vector2, wave: float, salt: int) -> void:
	for i in 26:
		var t := fposmod(i / 26.0 + wave / 13.0, 1.0)
		var at := from + Vector2(t * t * 18.0 + sin((t * 2.0 + wave) * TAU + salt) * 1.8 * t, -t * 54.0)
		var size := 0.7 + t * 2.4
		for dx in range(-int(size), int(size) + 1):
			if posmod(int(at.x) + dx + int(at.y), 2) == 0 or t < 0.35:
				canvas.dot(at + Vector2(dx, 0), Color(0.93, 0.84, 0.76, (1.0 - t) * 0.6))
