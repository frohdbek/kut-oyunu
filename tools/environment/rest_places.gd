extends "res://tools/environment/sacred_tree.gd"
## Bölgelerin dinlenme yerleri (OT-34); `kind` hangisi olduğunu seçer (build_sprites.gd, _variants). Hepsi dilek
## ağacının karesini ve ayak noktasını kullanır; sahneleri scenes/objects/rest/ içindedir. Kaynaklar: docs/kaynakca.md.

const ROCK: Array[Color] = [Color("14151c"), Color("30333c"), Color("575b62"), Color("8f9290")]
const BIRCH: Array[Color] = [Color("2b2a33"), Color("6d6b70"), Color("b9b5aa"), Color("f2eee0")]
const WHITE_LEAF: Array[Color] = [Color("1f2f2c"), Color("476a50"), Color("84a868"), Color("d3e2a0")]
const FAR_WHITE_LEAF: Array[Color] = [Color("18241f"), Color("2c4538"), Color("48694a"), Color("6f9260")]
const GOLD_LEAF: Array[Color] = [Color("4a2608"), Color("a5641a"), Color("e6a935"), Color("fff0a0")]
const FAR_GOLD_LEAF: Array[Color] = [Color("321a0a"), Color("6b3d14"), Color("9c6420"), Color("cb9138")]
const PINE: Array[Color] = [Color("0a0b10"), Color("1c1d25"), Color("33323a"), Color("56524f")]
const NEEDLE: Array[Color] = [Color("081114"), Color("12262a"), Color("204039"), Color("4a7a5f")]
const JUNIPER: Array[Color] = [Color("1c1014"), Color("43292a"), Color("75503f"), Color("b08a62")]
const JUNIPER_LEAF: Array[Color] = [Color("0d1a1e"), Color("1e3c44"), Color("3b6a6c"), Color("86b6a6")]
const POPLAR: Array[Color] = [Color("0a0c12"), Color("222733"), Color("4b5566"), Color("a3b2c2")]
const POPLAR_LEAF: Array[Color] = [Color("10131b"), Color("303847"), Color("66758a"), Color("dbe8f0")]
const WATER: Array[Color] = [Color("0b2b3a"), Color("1b6478"), Color("48b2b4"), Color("d3fff0")]
const MOSS_STONE: Array[Color] = [Color("10171a"), Color("283a30"), Color("4c6a42"), Color("8ea65c")]

var kind := "oba_yigini"


func draw(canvas: Canvas, p: Dictionary) -> void:
	call("_" + kind, canvas, p.wave)


## Bozkır: yolcuların yükselttiği "oba", dağın ve tepenin yerini tutan taş yığını. Tepesinde bezli sırıklar ve at
## kafatası, önünde ağaçtan yontulmuş kuzgun ile aygır.
func _oba_yigini(canvas: Canvas, wave: float) -> void:
	for pole: Array in [[-9.0, 98.0, -0.1], [0.0, 120.0, 0.02], [10.0, 102.0, 0.12]]:
		var top := Vector2(pole[0] + pole[2] * pole[1], -pole[1])
		canvas.capsule(Vector2(pole[0], -40), top, 1.8, 1.1, TIMBER)
		for i in 3:
			var ramp: Array[Color] = []
			ramp.assign(CLOTHS[(i + int(absf(pole[0]))) % 4])
			canvas.merged(chain_capsules(strand(top + Vector2(0, 3 + i * 9), Vector2(1.0, 0.35), 24.0 - i * 4.0, 6, wave + i * 0.3 + pole[0], 2.6), 2.2, 0.9), ramp, ramp[0])
	for side: float in [-1.0, 1.0]: # Sırıklardan yere gerilen bezli ip
		var from := Vector2(side * 2.0, -100)
		var to := Vector2(side * 62.0, -3)
		for i in 24:
			var t := i / 23.0
			var at := from.lerp(to, t) + Vector2(0, sin(t * PI) * 9.0)
			canvas.line(at, from.lerp(to, minf(t + 0.044, 1.0)) + Vector2(0, sin(minf(t + 0.044, 1.0) * PI) * 9.0), TIMBER[2])
			if i % 3 == 1:
				var cloth: Array = CLOTHS[(i / 3) % 4]
				for y in 7:
					canvas.line(at + Vector2(sin((wave + t) * TAU) * y * 0.25, y), at + Vector2(3.0 + sin((wave + t) * TAU) * y * 0.25, y), cloth[2 if y < 4 else 1])
	var y := -3.0
	var half := 46.0
	for row in 9: # Taşlar alttan yukarı daralarak yığılır
		var count := int(half * 2.0 / 11.0) + 1
		for i in count:
			var x := lerpf(-half, half, (i + 0.5) / count) + (noise(row * 9 + i, 3.0) - 0.5) * 5.0
			canvas.ellipse(Vector2(x, y + noise(i, row) * 2.0), Vector2(6.6 + noise(i, row + 2.0) * 3.0, 4.6 + noise(row, i) * 1.8), ROCK if (row + i) % 4 else MOSS_STONE)
		y -= 5.6
		half -= 4.4 + row * 0.35
	_horse_skull(canvas, Vector2(1, y + 1))
	for figure: Array in [[-31.0, 1.0], [30.0, -1.0]]: # Yontma kuzgun ve aygır
		var root := Vector2(figure[0], -20)
		canvas.capsule(root, root + Vector2(0, -15), 1.6, 1.4, TIMBER)
		if figure[1] > 0.0:
			canvas.merged([[root + Vector2(-7, -15), root + Vector2(4, -18), 2.0, 3.0], [root + Vector2(4, -19), root + Vector2(11, -18), 2.6, 0.6]], CHAR, CHAR[0])
		else:
			canvas.merged([[root + Vector2(-5, -17), root + Vector2(6, -17), 3.0, 3.0], [root + Vector2(-5, -18), root + Vector2(-10, -26), 2.4, 1.8], [root + Vector2(-10, -26), root + Vector2(-15, -23), 1.9, 1.2]], TIMBER, TIMBER[0])
			for x: float in [-5.0, 6.0]:
				canvas.line(root + Vector2(x, -14), root + Vector2(x, -10), TIMBER[2])


func _horse_skull(canvas: Canvas, at: Vector2) -> void:
	canvas.merged([[at + Vector2(-4, -5), at + Vector2(4, -4), 5.0, 4.2], [at + Vector2(4, -4), at + Vector2(16, 1), 4.0, 2.4]], Palette.BONE, Palette.BONE[0])
	canvas.ellipse(at + Vector2(2, -5), Vector2(2.2, 1.8), CHAR)
	canvas.line(at + Vector2(6, 0), at + Vector2(16, 3), Palette.BONE[1])


## Kara Orman: dibine ak at derisi serilen yuvalı kara çam. Çocuk isteyen onun karşısında dua ederdi.
func _yuvali_cam(canvas: Canvas, wave: float) -> void:
	for bough: Array in [[-1, -116, 26], [1, -108, 34], [-1, -96, 40], [1, -84, 46]]:
		_pine_bough(canvas, bough, wave, true)
	canvas.merged([[Vector2(0, -6), Vector2(3, -60), 11.0, 8.0], [Vector2(3, -60), Vector2(0, -104), 8.0, 4.0], [Vector2(0, -104), Vector2(2, -132), 4.0, 1.0],
			[Vector2(-5, -8), Vector2(-28, 0), 6.5, 1.6], [Vector2(5, -8), Vector2(27, 0), 6.0, 1.6], [Vector2(0, -6), Vector2(10, 0), 5.0, 2.0]], PINE, PINE[0])
	for i in 60: # Pul pul kabuk
		var at := Vector2((noise(i, 2.0) - 0.5) * 17.0, -5.0 - noise(i, 1.0) * 92.0)
		canvas.line(at, at + Vector2(0.5, -4 - noise(i, 3.0) * 5.0), PINE[0 if i % 3 else 3], true)
	for bough: Array in [[1, -122, 22], [-1, -106, 32], [1, -94, 38], [-1, -80, 50], [1, -66, 52], [-1, -56, 34]]:
		_pine_bough(canvas, bough, wave, false)
	var nest := Vector2(-21, -73) # Sık dallı "yuva"
	for i in 34:
		var turn := noise(i, 5.0) * TAU
		var from := nest + Vector2(cos(turn) * 10.0, absf(sin(turn)) * 5.0)
		canvas.line(from, from + Vector2((noise(i, 6.0) - 0.5) * 13.0, (noise(i, 7.0) - 0.6) * 5.0), TIMBER[1 + i % 3])
	for i in 3:
		canvas.ellipse(nest + Vector2(-5 + i * 5, -2), Vector2(2.8, 3.4), Palette.BONE)
	# Ak at derisi: gövdeye yaslı baş, yere serili post
	canvas.cloth(PackedVector2Array([Vector2(-44, 0), Vector2(-36, -6), Vector2(-15, -10), Vector2(8, -8), Vector2(26, -5), Vector2(40, 0), Vector2(22, 0), Vector2(16, -2), Vector2(-20, -1), Vector2(-30, 0)]), BIRCH, 2)
	for i in 14:
		canvas.line(Vector2(-34 + i * 5, -5 - noise(i, 1.0) * 2.0), Vector2(-36 + i * 5, -2), BIRCH[1 if i % 2 else 3], true)
	for i in 4:
		var ramp: Array[Color] = []
		ramp.assign(CLOTHS[(i + 1) % 4])
		canvas.merged(chain_capsules(strand(Vector2(18 + i * 8, -60 + i * 2), Vector2(0.1, 1.0), 15.0 - i * 2.0, 5, wave + i * 0.2, 2.0), 1.5, 1.2), ramp, ramp[0])


func _pine_bough(canvas: Canvas, bough: Array, wave: float, is_far: bool) -> void:
	var side: float = bough[0]
	var root := Vector2(side * 3.0, bough[1])
	var sway := sin((wave + bough[1] * 0.01) * TAU)
	canvas.capsule(root, root + Vector2(side * bough[2], 11.0 + sway), 2.4, 0.8, PINE)
	for i in int(bough[2]):
		var at := root + Vector2(side * i, (11.0 + sway) * i / bough[2])
		for j in int(6 + noise(i, bough[1]) * 10.0):
			canvas.dot(at + Vector2(side * j * 0.35, j - 3), NEEDLE[0 if is_far and j > 3 else 1 if is_far or j > 6 else 3 if j < 2 and i % 3 else 2])


## Mağara: perilerin konak yeri olan kutlu pınar. Kayadan sızan su küçük gölete iner, yanındaki çalıya bez bağlanır.
func _kutlu_pinar(canvas: Canvas, wave: float) -> void:
	canvas.merged([[Vector2(-30, -8), Vector2(-27, -54), 17.0, 13.0], [Vector2(-27, -54), Vector2(-12, -78), 13.0, 8.0], [Vector2(-12, -78), Vector2(8, -82), 8.0, 4.0]], ROCK, ROCK[0])
	canvas.merged([[Vector2(-44, -5), Vector2(-46, -27), 10.0, 6.0], [Vector2(40, -3), Vector2(44, -18), 9.0, 5.0], [Vector2(52, -2), Vector2(54, -9), 6.0, 4.0]], ROCK, ROCK[0])
	for i in 46:
		var at := Vector2(-47.0 + noise(i, 1.0) * 46.0, -6.0 - noise(i, 2.0) * 72.0)
		canvas.line(at, at + Vector2(3, 2), ROCK[0 if i % 3 else 3], true)
	for i in 40:
		canvas.dot(Vector2(-44.0 + noise(i, 4.0) * 52.0, -60.0 - noise(i, 5.0) * 28.0), MOSS_STONE[1 + i % 3], true)
	for i in 5: # Sızan suyun ipleri
		var x := -8.0 + i * 3.4
		var top := -77.0 + absf(i - 2) * 1.6
		for y in range(int(top), -7):
			var bright := fposmod(y * 0.055 - wave * 2.0 + i * 0.3, 1.0)
			canvas.dot(Vector2(x + sin(y * 0.08 + i) * 1.1, y), WATER[3 if bright > 0.82 else 2 if bright > 0.4 else 1])
	canvas.ellipse(Vector2(6, -4), Vector2(37, 5.5), WATER)
	for i in 3: # Halkalar
		var grow := fposmod(wave + i / 3.0, 1.0)
		for a in 40:
			var dir := Vector2.from_angle(a / 40.0 * TAU)
			canvas.dot(Vector2(-1, -5) + dir * Vector2(6.0 + grow * 24.0, 1.0 + grow * 3.0), WATER[3 if grow < 0.5 else 2], true)
	for i in 9: # Göletin kenar taşları
		canvas.ellipse(Vector2(-32 + i * 9.4, -1.0 + (i % 2) * 0.6), Vector2(5.4, 3.0), ROCK if i % 3 else MOSS_STONE)
	# Çalı ve bezleri
	canvas.merged([[Vector2(34, -5), Vector2(38, -28), 3.4, 2.6], [Vector2(38, -28), Vector2(28, -48), 2.6, 1.0], [Vector2(38, -28), Vector2(51, -46), 2.4, 1.0], [Vector2(35, -36), Vector2(40, -58), 1.8, 0.8]], BARK, BARK[0])
	for cluster: Vector3 in [Vector3(27, -51, 8), Vector3(40, -62, 9), Vector3(53, -49, 8)]:
		_leaves(canvas, cluster, LEAF, wave)
	for i in 5:
		var ramp: Array[Color] = []
		ramp.assign(CLOTHS[i % 4])
		canvas.merged(chain_capsules(strand(Vector2(26 + i * 6.5, -42 + absf(i - 2) * -1.0), Vector2(0.0, 1.0), 12.0 + (i % 3) * 3.0, 5, wave + i * 0.23, 1.6), 1.4, 1.2), ramp, ramp[0])


## Mezar Yolu: sahibinin ruhunu bekleyen ardıçlı mezar. Kökleri taş örtüyü sarar, dibinde saçı çanağı yanar.
func _ardicli_mezar(canvas: Canvas, wave: float) -> void:
	for cluster: Vector3 in [Vector3(-26, -78, 14), Vector3(8, -92, 14), Vector3(30, -70, 12)]:
		_leaves(canvas, cluster, NEEDLE, wave)
	for row in 3: # Mezarın taş örtüsü
		for i in 9 - row * 2:
			canvas.ellipse(Vector2(-44.0 + row * 11.0 + i * 11.0 + noise(i, row) * 3.0, -4.0 - row * 6.0), Vector2(7.0, 4.6), ROCK if (i + row) % 3 else MOSS_STONE)
	canvas.merged([[Vector2(-2, -14), Vector2(8, -34), 8.0, 6.6], [Vector2(8, -34), Vector2(-4, -54), 6.6, 5.4], [Vector2(-4, -54), Vector2(4, -74), 5.4, 3.4],
			[Vector2(-4, -54), Vector2(-28, -68), 4.0, 1.6], [Vector2(2, -66), Vector2(28, -66), 3.2, 1.2], [Vector2(4, -74), Vector2(2, -92), 3.2, 1.0],
			[Vector2(-4, -16), Vector2(-26, -11), 5.0, 2.8], [Vector2(-26, -11), Vector2(-48, 0), 2.8, 0.9], [Vector2(0, -15), Vector2(24, -12), 5.0, 2.6], [Vector2(24, -12), Vector2(44, 0), 2.6, 0.9], [Vector2(0, -14), Vector2(8, 0), 4.0, 1.6]], JUNIPER, JUNIPER[0])
	for i in 34: # Lifli, burkulmuş kabuk
		var t := noise(i, 1.0)
		var at := Vector2(-2, -14).lerp(Vector2(8, -34), t) if i % 2 else Vector2(8, -34).lerp(Vector2(-4, -54), t)
		canvas.line(at + Vector2(noise(i, 2.0) * 10.0 - 5.0, 0), at + Vector2(noise(i, 2.0) * 10.0 - 3.0, -7), JUNIPER[3 if i % 3 == 0 else 1], true)
	for cluster: Vector3 in [Vector3(-32, -72, 13), Vector3(-12, -88, 13), Vector3(4, -102, 12), Vector3(20, -84, 12), Vector3(35, -68, 12)]:
		_leaves(canvas, cluster, JUNIPER_LEAF, wave)
		for i in 7: # Ardıç yemişi
			canvas.dot(Vector2(cluster.x, cluster.y) + Vector2(noise(i, cluster.x) - 0.5, noise(i, cluster.y) - 0.5) * cluster.z * 1.8, Palette.CRIMSON[3], true)
	canvas.ellipse(Vector2(-24, -20), Vector2(7, 3.6), CHAR) # Saçı çanağı, ardıç tütsüsü
	canvas.ellipse(Vector2(-24, -22), Vector2(5, 1.6), [EMBER[1], EMBER[2], EMBER[2], EMBER[3]] as Array[Color])
	for i in 16:
		var t := fposmod(i / 16.0 + wave, 1.0)
		canvas.dot(Vector2(-24 + sin(t * 7.0 + i) * (1.0 + t * 4.0), -24.0 - t * 34.0), Color("8c94a8"))
	for i in 3:
		var ramp: Array[Color] = []
		ramp.assign(CLOTHS[[1, 2, 1][i]])
		canvas.merged(chain_capsules(strand(Vector2(-22 + i * 22, -63), Vector2(0, 1.0), 14.0, 5, wave + i * 0.3, 1.2), 1.4, 1.1), ramp, ramp[0])


## Ak Yazı: dokuz köklü ak kayın; kara çizgili ak gövde, dallarında ak ve gök bezler.
func _ak_kayin(canvas: Canvas, wave: float) -> void:
	_birch(canvas, wave, WHITE_LEAF, FAR_WHITE_LEAF, [1, 2, 1, 2, 1])


## Bayterek'in dalında biten altın yapraklı, sekiz gölgeli bay kayın. Dibine altın yaprak dökülür.
func _altin_kayin(canvas: Canvas, wave: float) -> void:
	_birch(canvas, wave, GOLD_LEAF, FAR_GOLD_LEAF, [3, 1, 0, 1, 3])
	for i in 18:
		canvas.line(Vector2(-46 + i * 5.4 + noise(i, 1.0) * 4.0, -1.0), Vector2(-44 + i * 5.4 + noise(i, 1.0) * 4.0, -2.0), GOLD_LEAF[2 + i % 2])
	for i in 6:
		var t := fposmod(wave + i / 6.0, 1.0)
		canvas.line(Vector2(-40 + i * 16 + sin(t * TAU) * 5.0, -62 + t * 58.0), Vector2(-38 + i * 16 + sin(t * TAU) * 5.0, -63 + t * 58.0), GOLD_LEAF[3])


func _birch(canvas: Canvas, wave: float, leaf: Array[Color], far_leaf: Array[Color], cloths: Array) -> void:
	for cluster: Vector3 in [Vector3(-22, -96, 19), Vector3(22, -100, 19), Vector3(0, -116, 17), Vector3(-44, -76, 14), Vector3(45, -78, 14)]:
		_leaves(canvas, cluster, far_leaf, wave)
	var parts := [[Vector2(0, -8), Vector2(-2, -44), 7.4, 5.8], [Vector2(-2, -44), Vector2(2, -84), 5.8, 3.6], [Vector2(2, -84), Vector2(0, -112), 3.6, 1.4],
			[Vector2(-1, -52), Vector2(-24, -72), 3.6, 2.2], [Vector2(-24, -72), Vector2(-46, -78), 2.2, 1.0], [Vector2(0, -50), Vector2(26, -68), 3.6, 2.2], [Vector2(26, -68), Vector2(48, -74), 2.2, 1.0],
			[Vector2(1, -76), Vector2(-18, -98), 2.6, 1.0], [Vector2(1, -78), Vector2(20, -100), 2.6, 1.0]]
	for i in 9: # Dokuz kök
		var side := (i - 4) / 4.0
		var knee := Vector2(side * 20.0, -7.0 + absf(side) * 3.0)
		parts.append([Vector2(side * 4.0, -9), knee, 3.4, 2.2])
		parts.append([knee, Vector2(side * 46.0, 0), 2.2, 0.8])
	canvas.merged(parts, BIRCH, BIRCH[0])
	for i in 30: # Kabuğun kara çizgileri
		var y := -12.0 - i * 3.3
		var x := (noise(i, 1.0) - 0.5) * 9.0
		canvas.line(Vector2(x - 2.0 - noise(i, 2.0) * 2.0, y), Vector2(x + 2.0, y), BIRCH[0], true)
		if i % 7 == 2:
			canvas.ellipse(Vector2(x * 0.4, y), Vector2(2.2, 1.3), CHAR)
	for i in cloths.size() * 2:
		var ramp: Array[Color] = []
		ramp.assign(CLOTHS[cloths[i % cloths.size()]])
		var x := -44.0 + i * 9.6
		if absf(x) < 8.0:
			continue
		canvas.merged(chain_capsules(strand(Vector2(x, -55.0 - absf(x) * 0.45), Vector2(0.14, 1.0), 13.0 + (i % 3) * 4.0, 6, wave + i * 0.17, 2.4), 1.5, 1.4), ramp, ramp[0])
	for cluster: Vector3 in [Vector3(-50, -82, 12), Vector3(-30, -102, 14), Vector3(-10, -120, 13), Vector3(14, -122, 13), Vector3(34, -104, 14), Vector3(52, -80, 12), Vector3(-8, -98, 10), Vector3(16, -94, 10)]:
		_leaves(canvas, cluster, leaf, wave)


## Yer Ucu: yerle göğü bağlayan demir ağacın sürgünü, demir kavak. Yaprağı kılıç ucu, kabuğu perçinli; zincirli.
func _demir_kavak(canvas: Canvas, wave: float) -> void:
	var parts := [[Vector2(0, -4), Vector2(0, -60), 9.0, 6.6], [Vector2(0, -60), Vector2(0, -130), 6.6, 1.2],
			[Vector2(-4, -8), Vector2(-20, -5), 5.0, 3.0], [Vector2(-20, -5), Vector2(-34, 0), 3.0, 0.8], [Vector2(4, -8), Vector2(20, -5), 5.0, 3.0], [Vector2(20, -5), Vector2(34, 0), 3.0, 0.8]]
	var boughs := []
	for i in 7: # Kavak gibi göğe dikilen dallar
		for side: float in [-1.0, 1.0]:
			var root := Vector2(0, -44.0 - i * 10.5)
			var elbow := root + Vector2(side * (21.0 - i * 2.0), -5)
			var tip := elbow + Vector2(side * 4.0, -25.0 + i * 1.6)
			parts.append([root, elbow, 2.8 - i * 0.2, 2.0 - i * 0.12])
			parts.append([elbow, tip, 2.0 - i * 0.12, 0.7])
			boughs.append([elbow, tip, side])
	canvas.merged(parts, POPLAR, POPLAR[0])
	for i in 6: # Çemberler ve perçinler
		var y := -14.0 - i * 13.0
		var half := 8.5 - i * 0.8
		canvas.line(Vector2(-half, y), Vector2(half, y), POPLAR[0], true)
		canvas.line(Vector2(-half, y - 1), Vector2(half, y - 1), POPLAR[3], true)
		for x: float in [-half * 0.6, 0.0, half * 0.6]:
			canvas.dot(Vector2(x, y - 4), POPLAR[3], true)
	for i in 26: # Pas
		canvas.dot(Vector2((noise(i, 1.0) - 0.5) * 13.0, -4.0 - noise(i, 2.0) * 80.0), EMBER[1], true)
	for index in boughs.size():
		var bough: Array = boughs[index]
		for i in 5:
			var at: Vector2 = bough[0].lerp(bough[1], 0.1 + i * 0.22)
			var turn := sin((wave + i * 0.21 + index * 0.13) * TAU) * 0.16
			var dir := Vector2(bough[2] * (0.75 if i % 2 == 0 else -0.5), -1.0).normalized().rotated(turn)
			canvas.cloth(PackedVector2Array([at, at + dir * 5.0 + dir.orthogonal() * 2.8, at + dir * 12.0, at + dir * 5.0 - dir.orthogonal() * 2.8]), POPLAR_LEAF, 1)
			canvas.line(at, at + dir * 9.0, POPLAR_LEAF[3 if (i + index) % 3 == 0 else 1])
	for side: float in [-1.0, 1.0]: # Yere inen zincirler
		for i in 15:
			var t := i / 14.0
			var at := Vector2(side * 6.0, -52).lerp(Vector2(side * 50.0, -2), t) + Vector2(0, sin(t * PI) * 10.0)
			canvas.ellipse(at, Vector2(2.0, 1.3) if i % 2 else Vector2(1.3, 2.0), POPLAR)
		canvas.capsule(Vector2(side * 50.0, 0), Vector2(side * 51.0, -7), 2.4, 1.6, POPLAR)
	for i in 3:
		var ramp: Array[Color] = []
		ramp.assign(CLOTHS[[0, 3, 0][i]])
		canvas.merged(chain_capsules(strand(Vector2(-19 + i * 19, -50 - (i % 2) * 12), Vector2(0.2, 1.0), 15.0, 6, wave + i * 0.3, 2.2), 1.5, 1.2), ramp, ramp[0])
