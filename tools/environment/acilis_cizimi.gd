extends SceneTree
## Açılış sahnesinin tek uzun tablosu: Bayterek'in dalları, gövdesi, bozkır ve toprağın altındaki kökleri.
## Kamera yukarıdan aşağı iner (scenes/ui/intro.gd). Üretir: assets/backgrounds/acilis_*.png
##   arka: geride kalan dallar; agac: gövde, dallar, yaprak; toprak: yerin altı; kok ve kok_curuk: aynı köklerin iki hâli
## Çalıştır: godot --headless --path . -s res://tools/environment/acilis_cizimi.gd, ardından --import

const SIZE := Vector2i(520, 840)
const GROUND := 520.0
const TRUNK := 214.0
const BARK: Array[Color] = [Color("080c17"), Color("151d2f"), Color("28344b"), Color("465670"), Color("7688a0"), Color("b4c3cd")]
const FAR_BARK: Array[Color] = [Color("0c1226"), Color("111a31"), Color("18233d"), Color("202d49"), Color("2a3956"), Color("2a3956")]
const LEAF: Array[Color] = [Color("0a1420"), Color("13262f"), Color("223f45"), Color("3d6263"), Color("7f9a86"), Color("d6cf9a")]
const FAR_LEAF: Array[Color] = [Color("0d1629"), Color("121f34"), Color("192b41"), Color("21374b"), Color("2a4453"), Color("35525c")]
const ROT: Array[Color] = [Color("040305"), Color("0b0709"), Color("150d10"), Color("23161a"), Color("38242a"), Color("4c3238")]
const VEIN: Array[Color] = [Color("5a1518"), Color("a8302a")]
const SOIL: Array[Color] = [Color("07060a"), Color("0e0c12"), Color("16121a"), Color("201a23"), Color("2c2430"), Color("3a313c")]

var _image: Image
var _rng := RandomNumberGenerator.new()
var _tips: Array[Vector2] = []


func _initialize() -> void:
	_new_image(41)
	for limb: Array in [[Vector2(214, 330), Vector2(80, 250), Vector2(40, 90), 9.0], [Vector2(214, 340), Vector2(380, 270), Vector2(420, 120), 9.0],
			[Vector2(215, 260), Vector2(250, 120), Vector2(230, 10), 10.0], [Vector2(210, 260), Vector2(140, 150), Vector2(120, 20), 7.0], [Vector2(216, 260), Vector2(320, 150), Vector2(350, 30), 7.0]]:
		_branch(limb[0], limb[1], limb[2], limb[3], 2, FAR_BARK)
	_foliage(FAR_LEAF, 46, 24.0)
	_save("arka")

	_new_image(7)
	_trunk()
	var limbs: Array = [ # Çıkış, büklüm, uç, kalınlık
		[Vector2(214, 330), Vector2(120, 300), Vector2(14, 236), 13.0], [Vector2(218, 300), Vector2(330, 290), Vector2(446, 212), 13.0],
		[Vector2(208, 250), Vector2(130, 200), Vector2(56, 120), 11.0], [Vector2(222, 230), Vector2(290, 180), Vector2(372, 116), 11.0],
		[Vector2(214, 150), Vector2(196, 90), Vector2(206, 8), 10.0], [Vector2(212, 176), Vector2(170, 104), Vector2(150, 22), 9.0], [Vector2(217, 168), Vector2(246, 96), Vector2(268, 14), 9.0],
		[Vector2(206, 372), Vector2(150, 372), Vector2(84, 338), 6.0], [Vector2(226, 380), Vector2(290, 384), Vector2(356, 340), 6.0]]
	for limb: Array in limbs:
		_branch(limb[0], limb[1], limb[2], limb[3], 3, BARK)
	_foliage(LEAF, 24, 15.0)
	_save("agac")
	var hung := _tips.duplicate()
	hung.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	print("uçlar: ", hung.map(func(p: Vector2) -> Vector2: return p.round()).filter(func(p: Vector2) -> bool: return p.y > 40.0 and p.y < 340.0 and p.x > 20.0 and p.x < 470.0))

	_new_image(3)
	_soil()
	_save("toprak")
	_new_image(19)
	_all_roots(BARK, false)
	_save("kok")
	_new_image(19)
	_all_roots(ROT, true)
	_save("kok_curuk")
	quit()


func _new_image(seed_value: int) -> void:
	_image = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	_rng.seed = seed_value
	_tips.clear()


func _save(id: String) -> void:
	_image.save_png("res://assets/backgrounds/acilis_%s.png" % id)


func _hash(x: float, y: float, salt: float) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453, 1.0)


func _smooth_noise(x: float, y: float, salt: float) -> float:
	var cell := Vector2(floorf(x), floorf(y))
	var f := Vector2(x, y) - cell
	f = f * f * (Vector2(3, 3) - 2.0 * f)
	return lerpf(lerpf(_hash(cell.x, cell.y, salt), _hash(cell.x + 1, cell.y, salt), f.x),
			lerpf(_hash(cell.x, cell.y + 1, salt), _hash(cell.x + 1, cell.y + 1, salt), f.x), f.y)


func _put(x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < SIZE.x and y < SIZE.y:
		_image.set_pixel(x, y, color)


## Yuvarlak kesitli dal: ay sağ üstten vurur. Kabuk boyuna damarlı, enine çizikli. Önce karaltısı, sonra gövdesi çizilir.
func _limb(points: PackedVector2Array, from: float, to: float, ramp: Array[Color], rotten := false) -> void:
	var curve := Curve2D.new()
	for i in points.size():
		var pull := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) * 0.17
		curve.add_point(points[i], -pull, pull)
	var total := maxf(curve.get_baked_length(), 1.0)
	var salt := _rng.randf() * 90.0
	for body in 2:
		if body == 0 and from <= 2.0:
			continue
		var along := 0.0
		while along < total:
			var at := curve.sample_baked(along)
			var ahead := (curve.sample_baked(minf(along + 3.0, total)) - curve.sample_baked(maxf(along - 3.0, 0.0))).normalized()
			var side := ahead.orthogonal()
			if side.dot(Vector2(0.7, -0.7)) < 0.0:
				side = -side
			var girth := lerpf(from, to, along / total) * (0.92 + 0.2 * _smooth_noise(along * 0.07, 0.0, salt))
			var reach := girth + (1.0 if body == 0 else 0.0)
			var s := -reach
			while s <= reach:
				var p := at + side * s
				if body == 0:
					_put(int(p.x), int(p.y), ramp[0])
				else:
					var u := s / maxf(girth, 0.6)
					var light := 1.3 + 1.7 * u + 1.1 * maxf(u, 0.0)
					light += (_smooth_noise(along * 0.12, s * 0.7, salt + 3.0) - 0.5) * 1.7
					if girth > 5.0 and _smooth_noise(along * 0.45, s * 0.16, salt + 5.0) > 0.79:
						light -= 1.8
					var color := ramp[clampi(int(roundf(light)), 0, 5)]
					if rotten and girth > 1.2: # Çürüğün içinde kor gibi kızıl damarlar
						var vein := absf(_smooth_noise(along * 0.09, s * 0.3, salt + 9.0) - 0.5)
						if vein < 0.02:
							color = VEIN[1] if vein < 0.008 else VEIN[0]
						elif _smooth_noise(along * 0.2, s * 0.5, salt + 11.0) > 0.76:
							color = ramp[0]
					_put(int(p.x), int(p.y), color)
				s += 0.5
			along += 0.4


func _curve(from: Vector2, bend: Vector2, to: Vector2, wobble: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var salt := _rng.randf() * 60.0
	var count := maxi(int(from.distance_to(to) / 7.0), 3)
	for i in count + 1:
		var t := i / float(count)
		var at := from.lerp(bend, t).lerp(bend.lerp(to, t), t)
		var shift := (_smooth_noise(t * count * 0.17, 0.0, salt) - 0.5) * wobble * 1.7 * sin(t * PI)
		points.append(at + (to - from).normalized().orthogonal() * shift)
	return points


func _branch(from: Vector2, bend: Vector2, to: Vector2, girth: float, depth: int, ramp: Array[Color]) -> void:
	var points := _curve(from, bend, to, girth * 2.2)
	if depth > 0:
		for i in range(maxi(points.size() / 4, 1), points.size() - 1, maxi(points.size() / 5, 1)):
			var t := i / float(points.size())
			var ahead := (points[i + 1] - points[i]).normalized()
			var way := 1.0 if _rng.randf() > 0.5 else -1.0
			var length := from.distance_to(to) * _rng.randf_range(0.28, 0.46) * (1.15 - t * 0.5)
			var turn := ahead.rotated(way * _rng.randf_range(0.45, 0.95))
			var end := points[i] + turn * length + Vector2(0, -length * 0.18)
			_branch(points[i], points[i] + ahead.rotated(way * 0.3) * length * 0.5, end, girth * (1.0 - t * 0.6) * 0.5, depth - 1, ramp)
	if depth <= 1:
		_tips.append(to)
	if depth == 0:
		_tips.append(points[points.size() / 2])
	_limb(points, girth, maxf(girth * 0.22, 0.6), ramp)


func _trunk() -> void:
	for y in range(120, int(GROUND) + 6):
		var t := maxf(y - 130.0, 0.0) / (GROUND - 130.0)
		var half := lerpf(13.0, 37.0, pow(t, 0.8)) + 46.0 * pow(maxf(t - 0.8, 0.0) / 0.2, 2.6) - maxf(138.0 - y, 0.0) * 0.55
		var center := TRUNK + sin(t * 3.4) * 5.0
		for x in range(int(center - half) - 1, int(center + half) + 2):
			var u := (x - center) / half
			if absf(u) > 1.0:
				_put(x, y, BARK[0])
				continue
			var light := 1.5 + 1.6 * u + 1.2 * maxf(u, 0.0) * maxf(u, 0.0) - 1.2 * maxf(-u - 0.4, 0.0)
			light += (_smooth_noise(u * 7.0 + 20.0, y * 0.05, 4.0) - 0.5) * 2.1 # Gövdenin boyuna olukları
			light += (_smooth_noise(x * 0.3, y * 0.2, 6.0) - 0.5) * 0.8
			if _smooth_noise(x * 0.11, y * 0.5, 8.0) > 0.8: # Kayının enine çizikleri
				light -= 1.9
			if t > 0.8:
				light -= maxf(sin(u * 13.0), 0.0) * (t - 0.8) * 6.0
			_put(x, y, BARK[clampi(int(roundf(light)), 0, 5)])


## Yapraklar uçlarda kümelenir: önce koyu arkadakiler, sonra ay alan öndekiler; aralarında gök görünür.
func _foliage(ramp: Array[Color], count: int, spread: float) -> void:
	for band in 3:
		for tip in _tips:
			for i in count / (band + 1):
				var angle := _rng.randf() * TAU
				var far := sqrt(_rng.randf()) * spread * (1.0 - band * 0.14)
				var at := tip + Vector2(cos(angle) * far * 1.25, sin(angle) * far * 0.8)
				var light := band * 1.0 - 0.3 + (at.x - tip.x) / spread * 1.0 - (at.y - tip.y) / spread * 1.5 + _rng.randf_range(-0.4, 0.5)
				var color := ramp[clampi(int(roundf(light)), 0, 5 if _rng.randf() > 0.8 else 3)]
				_leaf(at, color, _rng.randi() % 4)


func _leaf(at: Vector2, color: Color, kind: int) -> void:
	var cells: Array = [[[0, 0], [1, 0], [0, 1], [1, 1], [2, 1]], [[0, 0], [1, 0], [2, 0], [1, 1]], [[0, 0], [0, 1], [1, 1], [1, 2]], [[0, 0], [1, 0], [1, 1]]][kind]
	for cell: Array in cells:
		_put(int(at.x) + cell[0], int(at.y) + cell[1], color)


## Yerin altı: katman katman toprak, gömülü taşlar; indikçe kararır.
func _soil() -> void:
	for x in SIZE.x:
		var top := GROUND + 2.0 + 5.0 * _smooth_noise(x * 0.03, 0.0, 2.0) + 2.0 * _smooth_noise(x * 0.2, 0.0, 3.0)
		for y in range(int(top), SIZE.y):
			var deep := (y - top) / (SIZE.y - top)
			var light := 3.0 - deep * 2.6
			var strata := y + 9.0 * _smooth_noise(x * 0.02, y * 0.01, 5.0) + 3.0 * _smooth_noise(x * 0.09, 0.0, 6.0)
			light += (_hash(floorf(strata / 13.0), 0.0, 7.0) - 0.5) * 1.1
			light += (_smooth_noise(x * 0.16, y * 0.22, 8.0) - 0.5) * 1.2
			if fposmod(strata, 13.0) < 1.0:
				light -= 0.8
			if y < top + 1.0:
				_put(x, y, Color("3f5560"))
			elif y < top + 4.0 + 3.0 * _hash(x, 0.0, 9.0):
				_put(x, y, Color("1c2a30"))
			else:
				_put(x, y, SOIL[clampi(int(roundf(light)), 0, 5)])
		if _hash(x, 1.0, 9.0) > 0.35: # Ot
			for h in int(2.0 + 5.0 * _hash(x, 2.0, 9.0)):
				_put(x + int(h * 0.3), int(top) - h, Color("16242c") if h < 3 else Color("33505a"))
	for i in 46:
		var at := Vector2(_rng.randf() * SIZE.x, GROUND + 26.0 + _rng.randf() * 290.0)
		var size := Vector2(_rng.randf_range(3, 13), _rng.randf_range(2, 7))
		var dim := clampf(1.0 - (at.y - GROUND) / 360.0, 0.2, 1.0)
		for y in range(int(-size.y) - 1, int(size.y) + 2):
			for x in range(int(-size.x) - 1, int(size.x) + 2):
				var r := Vector2(x / size.x, y / size.y).length() + (_hash(floorf(x / 3.0), floorf(y / 2.0), i) - 0.5) * 0.35
				if r < 1.12:
					var tone := 0 if r > 0.95 else clampi(int(2.4 - y / size.y * 1.6 + x / size.x * 0.6), 1, 4)
					_put(int(at.x) + x, int(at.y) + y, BARK[tone].lerp(SOIL[1], 0.72 - dim * 0.3) if tone > 0 else SOIL[0])


func _all_roots(ramp: Array[Color], rotten: bool) -> void:
	for spec: Array in [[-52, Vector2(120, 580), Vector2(8, 640), 11.0], [52, Vector2(320, 574), Vector2(440, 650), 11.0], [-30, Vector2(150, 640), Vector2(76, 770), 12.0],
			[32, Vector2(296, 640), Vector2(352, 790), 12.0], [0, Vector2(205, 660), Vector2(222, 826), 16.0], [-14, Vector2(196, 640), Vector2(150, 800), 9.0], [16, Vector2(250, 650), Vector2(280, 800), 9.0]]:
		_root(Vector2(TRUNK + spec[0], GROUND - 4.0), spec[1], spec[2], spec[3], 3, ramp, rotten)


func _root(from: Vector2, bend: Vector2, to: Vector2, girth: float, depth: int, ramp: Array[Color], rotten: bool) -> void:
	var points := _curve(from, bend, to, girth * 3.4)
	if depth > 0:
		for i in range(maxi(points.size() / 3, 1), points.size() - 1, maxi(points.size() / 4, 1)):
			var t := i / float(points.size())
			var ahead := (points[i + 1] - points[i]).normalized()
			var way := 1.0 if _rng.randf() > 0.5 else -1.0
			var length := from.distance_to(to) * _rng.randf_range(0.3, 0.5)
			var end := points[i] + ahead.rotated(way * _rng.randf_range(0.5, 1.0)) * length + Vector2(0, length * 0.2)
			_root(points[i], points[i] + ahead.rotated(way * 0.2) * length * 0.5, end, girth * (1.0 - t * 0.6) * 0.5, depth - 1, ramp, rotten)
	_limb(points, girth, 0.7, ramp, rotten)
