extends "res://tools/environment/prop.gd"
## Gün batımı bölümünün nesneleri; `kind` seçer. talim: at üstünde vurulan keçe başlı hedef kazığı.
## at_kazigi: gözcü ateşinin yanındaki kazık, ipi sarılı. kopuk_ip: aynı kazık o gece, ipi koparılmış.

const STRAW: Array[Color] = [Color("4a3620"), Color("7d6136"), Color("b3904f"), Color("dcbd78")]

const SIZES := { ## kare, ayak
	talim = [Vector2i(48, 64), Vector2(24, 61)], at_kazigi = [Vector2i(64, 40), Vector2(20, 37)], kopuk_ip = [Vector2i(64, 40), Vector2(20, 37)],
	sag_oba = [Vector2i(320, 150), Vector2(160, 118)],
}
const FAR_FELT: Array[Color] = [Color("4e414b"), Color("75636a"), Color("a08a83"), Color("d3bc9e")]
const FAR_GROUND: Array[Color] = [Color("43363f"), Color("5c4b50")]
const FAR_LEAF: Array[Color] = [Color("4a4038"), Color("6d5b3f"), Color("977b45"), Color("c9a85c")]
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
	if kind == "talim":
		_target(canvas)
	else:
		_peg(canvas, kind == "kopuk_ip")
	canvas.outline()


## Uzaktaki oba çerçevesizdir: pusun içinde keskin durmasın.
func draw_light(canvas: Canvas, p: Dictionary) -> void:
	if kind == "sag_oba":
		_whole_camp(canvas, p.wave)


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


## Uzaktan sağlam oba: ak çadırlar, tepelerinden tüten duman, ortalarında ulu kayın. Işık batıdan, soldan gelir.
func _whole_camp(canvas: Canvas, wave: float) -> void:
	for x in range(-160, 160):
		var crest := int(pow(absf(x) / 160.0, 4.0) * 22.0 + noise(floorf(x / 5.0), 12.0) * 1.5)
		for y in range(crest, 33):
			canvas.dot(Vector2(x, y), FAR_GROUND[1 if y < crest + 2 else 0])
	for i in YURTS.size():
		_smoke(canvas, Vector2(YURTS[i].x, -YURTS[i].z), fposmod(wave + i * 0.29, 1.0), i)
	# Kayın: ak gövde, güneş vurmuş yapraklar
	canvas.capsule(Vector2(14, 1), Vector2(15, -40), 2.2, 1.3, [Color("5d5055"), Color("9b8b86"), Color("cbb9a6"), Color("ead9bd")] as Array[Color])
	for side: Array in [[-13, -46], [12, -50], [-8, -58], [7, -62]]:
		canvas.capsule(Vector2(14.6, -28), Vector2(14.6 + side[0], side[1]), 1.1, 0.7, FAR_LEAF)
	for i in 210:
		var angle := noise(i, 1.0) * TAU
		var reach := sqrt(noise(i, 2.0))
		var at := Vector2(15 + cos(angle) * reach * 21.0, -53 + sin(angle) * reach * 21.0)
		var tone := 3 if cos(angle) < -0.3 and sin(angle) < 0.3 else 2 if cos(angle) < 0.3 else 1
		canvas.dot(at, FAR_LEAF[tone if i % 5 else 0])
		canvas.dot(at + Vector2(1, 0), FAR_LEAF[maxi(tone - 1, 0)])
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
