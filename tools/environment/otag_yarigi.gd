extends SceneTree
## Erlik'in tahtının ardındaki yarığı çizer: tavandan inen, tahtın ardında açılıp dipte yürünen tünele kavuşan çatlak.
## İki resim üretir: `otag_yarigi.png` (kırık taş kenar, kökler, ince çatlaklar ve içi) ve `otag_yarigi_yol.png`
## (R: kıyıdan ortaya 0-1, G: açılış sırası, B: ince çatlak mı). İkincisini `otag_yarigi.gdshader` açılırken okur.
## Çalıştır: godot --headless --path . -s res://tools/environment/otag_yarigi.gd, ardından --import

const SIZE := Vector2i(330, 290)
const ORIGIN := Vector2(130, 290) ## Yarığın sahnedeki yeri (yerde)
const WALL := 74.0 ## Ön taşın başladığı yer; tünel onun altındadır, 80 px boyunda

## Kıyılar yukarıdan aşağı, kırık kırık. Tahtın ardı görünmez, sağı görünür.
const LEFT: Array[Vector2] = [Vector2(-9, -290), Vector2(-13, -272), Vector2(-3, -254), Vector2(-7, -238), Vector2(5, -219), Vector2(0, -204),
	Vector2(-9, -190), Vector2(1, -171), Vector2(-3, -157), Vector2(9, -140), Vector2(6, -124), Vector2(-4, -106), Vector2(1, -84), Vector2(-9, -60), Vector2(-5, -34), Vector2(-16, 0)]
const RIGHT: Array[Vector2] = [Vector2(4, -290), Vector2(2, -270), Vector2(12, -256), Vector2(8, -236), Vector2(22, -221), Vector2(18, -207),
	Vector2(13, -193), Vector2(24, -176), Vector2(20, -160), Vector2(35, -146), Vector2(33, -128), Vector2(42, -118), Vector2(40, -103),
	Vector2(56, -94), Vector2(60, -83), Vector2(78, -79), Vector2(96, -71), Vector2(113, -75), Vector2(134, -66), Vector2(158, -72), Vector2(200, -66), Vector2(200, 0)]

const DEEP: Array[Color] = [Color("04070d"), Color("081420"), Color("0e2030"), Color("193548"), Color("2c5266"), Color("4d7789"), Color("84a9b5")]
const STONE: Array[Color] = [Color("07070c"), Color("12121b"), Color("1d1e2a"), Color("2c2f3e"), Color("455063"), Color("6f8ea1")]
const BARK: Array[Color] = [Color("08070a"), Color("17110f"), Color("2a1f1a"), Color("43352c"), Color("6a7f88")]

var _shape: PackedVector2Array
var _art: Image
var _path: Image


func _initialize() -> void:
	for point in LEFT:
		_shape.append(point)
	for i in range(RIGHT.size() - 1, -1, -1):
		_shape.append(RIGHT[i])
	_art = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	_path = Image.create(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
	for y in SIZE.y:
		for x in SIZE.x:
			_pixel(Vector2(x + 0.5, y + 0.5) - ORIGIN, x, y)
	_hairlines()
	_roots()
	_rubble()
	_art.save_png("res://assets/sprites/otag_yarigi.png")
	_path.save_png("res://assets/sprites/otag_yarigi_yol.png")
	quit()


func _hash(x: float, y: float, salt: float) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453, 1.0)


func _order(at: Vector2) -> float:
	return clampf((at.y + 290.0) / 290.0 * 0.72 + clampf((at.x - 40.0) / 160.0, 0.0, 1.0) * 0.28, 0.0, 1.0)


## En yakın kıyının uzaklığı ve yönü.
func _edge(at: Vector2) -> Vector2:
	var best := Vector2(9999, 9999)
	for i in _shape.size():
		var a := _shape[i]
		var b := _shape[(i + 1) % _shape.size()]
		if (a.y == 0.0 and b.y == 0.0) or (a.y == -290.0 and b.y == -290.0) or (a.x == 200.0 and b.x == 200.0):
			continue
		var near := Geometry2D.get_closest_point_to_segment(at, a, b)
		if near.distance_squared_to(at) < best.length_squared():
			best = near - at
	return best


## Kırık taş: düzensiz parçalar. Dönen: parçanın kimliği (0-1) ve parça kenarına uzaklık.
func _chip(at: Vector2, cell: float) -> Vector2:
	var first := 9999.0
	var second := 9999.0
	var id := 0.0
	var base := (at / cell).floor()
	for j in range(-1, 2):
		for i in range(-1, 2):
			var c := base + Vector2(i, j)
			var seed_at := (c + Vector2(_hash(c.x, c.y, 1.0), _hash(c.x, c.y, 2.0))) * cell
			var d := seed_at.distance_to(at)
			if d < first:
				second = first
				first = d
				id = _hash(c.x, c.y, 3.0)
			elif d < second:
				second = d
	return Vector2(id, second - first)


func _pixel(at: Vector2, x: int, y: int) -> void:
	var to_edge := _edge(at)
	var far := to_edge.length()
	var half := lerpf(9.0, 34.0, clampf((at.y + 150.0) / 110.0, 0.0, 1.0))
	if Geometry2D.is_point_in_polygon(at, _shape):
		_path.set_pixel(x, y, Color(clampf(far / half, 0.0, 1.0), _order(at), 0.0, 1.0))
		_art.set_pixel(x, y, _inside(at, to_edge, far))
		return
	var chip := _chip(at, 11.0)
	var rim := 3.0 + chip.x * 9.0 # Kenardan kopan parçalar: kimi dar kimi geniş
	if far > rim:
		return
	_path.set_pixel(x, y, Color(0.0, _order(at), 0.0, 1.0))
	var tone := 1 + int(chip.x * 2.4)
	if chip.y < 1.3 or far > rim - 1.0:
		tone = 0
	elif far < 1.6:
		tone = 5 if to_edge.y > 0.0 or chip.x > 0.45 else 4 # Kıyının içe bakan yüzüne ışık vurur
	elif far < 4.5 and chip.x > 0.3:
		tone += 1
	var color := STONE[clampi(tone, 0, 5)]
	color.a = 1.0
	_art.set_pixel(x, y, color)


## Yarığın içi: önce kayanın kalınlığı (bir kıyısı aydınlık, öbürü gölge), sonra derinden gelen ışık.
func _inside(at: Vector2, to_edge: Vector2, far: float) -> Color:
	var thick := 3.0 + 3.0 * _hash(floorf(at.y / 9.0), 0.0, 5.0) + clampf((at.y + 110.0) / 60.0, 0.0, 1.0) * 3.0
	var chip := _chip(at + Vector2(400, 0), 9.0)
	if far < thick:
		var lit := to_edge.x < 0.0 and to_edge.y <= absf(to_edge.x) # Sol kıyının iç yüzü ışığa bakar
		var tone := (3 if lit else 1) + (1 if chip.x > 0.6 else 0)
		if chip.y < 1.0:
			tone -= 1
		var wall := STONE[clampi(tone, 0, 4)].lerp(DEEP[3], 0.4 if lit else 0.12)
		wall.a = 1.0
		return wall
	var source := Vector2(112, -30)
	var light := 5.6 * exp(-pow(((at - source) * Vector2(0.62, 1.15)).length() / 52.0, 2.0))
	light += 2.7 * exp(-pow((at.x - 14.0 - (at.y + 200.0) * 0.12) / 13.0, 2.0)) * (0.65 + 0.35 * sin(at.y * 0.07 + 1.0))
	light = maxf(light, 1.0) - 0.9 * exp(-(far - thick) / 3.0)
	var jag := (_chip(at + Vector2(900, 0), 15.0).x - 0.5) * 7.0 + (chip.x - 0.5) * 3.0
	light = minf(light, 1.0 + floorf(maxf(far - thick + jag, 0.0) / 6.5) * 1.05) # Kaya geriye doğru kat kat çekilir
	var checker := 0.13 if (int(at.x + 500.0) + int(at.y + 500.0)) % 2 == 0 else -0.13
	return DEEP[clampi(int(roundf(light + checker)), 0, 6)]


func _put(at: Vector2, color: Color, is_line := false) -> void:
	var p := Vector2i((at + ORIGIN).floor())
	if not Rect2i(Vector2i.ZERO, SIZE).has_point(p):
		return
	var old := _path.get_pixelv(p)
	if is_line and old.a > 0.0:
		return
	_art.set_pixelv(p, color)
	if old.a == 0.0:
		_path.set_pixelv(p, Color(0.0, _order(at), 1.0 if is_line else 0.0, 1.0))


## Çevreye yayılan ince çatlaklar: kıyıya yakınken ışık sızar, uzadıkça söner. Kimi çatallanır.
func _hairlines() -> void:
	var starts: Array = [ # Çıkış yeri, yön (derece), boy
		[Vector2(-12, -272), 200.0, 44.0], [Vector2(11, -254), -12.0, 52.0], [Vector2(-7, -238), 158.0, 70.0], [Vector2(22, -221), -24.0, 40.0],
		[Vector2(-9, -190), 187.0, 88.0], [Vector2(24, -176), 12.0, 46.0], [Vector2(-3, -157), 150.0, 60.0], [Vector2(35, -146), -30.0, 38.0],
		[Vector2(42, -118), -8.0, 31.0], [Vector2(-4, -106), 172.0, 96.0], [Vector2(-9, -60), 196.0, 74.0], [Vector2(-9, -60), 158.0, 52.0],
		[Vector2(113, -75), -60.0, 8.0]]
	for i in starts.size():
		_crack(starts[i][0], deg_to_rad(starts[i][1]), starts[i][2], i * 3.7, 0)


func _crack(from: Vector2, angle: float, length: float, salt: float, depth: int) -> void:
	var at := from
	var way := 0.0
	var step := 0
	while way < length:
		var turn := angle + (_hash(step, salt, 8.0) - 0.5) * 1.7
		var run := 4.0 + _hash(step, salt, 9.0) * 8.0
		for k in int(run):
			at += Vector2.from_angle(turn)
			way += 1.0
			var fade := 1.0 - way / length
			var glow := clampf(fade * 1.25 - 0.3 - depth * 0.25, 0.0, 1.0)
			_put(at, DEEP[clampi(1 + int(glow * 5.0), 1, 5)], true)
			_put(at + Vector2(0, 1), Color(STONE[0], 0.8 * fade + 0.1), true)
			if way < length * 0.4 and depth == 0:
				_put(at + Vector2(0, -1), Color(STONE[0], 0.9), true)
		if depth < 2 and _hash(step, salt, 10.0) > 0.62 and way < length * 0.75:
			_crack(at, turn + (0.8 if _hash(step, salt, 11.0) > 0.5 else -0.8), (length - way) * 0.6, salt + step + 1.3, depth + 1)
		step += 1


## Kökler: duvardan sarkıp yarığın üstünden geçer. Işığı kesen yanları karanlık, kıyıları mavi.
func _roots() -> void:
	var roots: Array = [ # Noktalar, başta ve uçta kalınlık
		[[Vector2(-26, -290), Vector2(-14, -262), Vector2(-2, -240), Vector2(14, -214), Vector2(15, -186), Vector2(27, -160), Vector2(30, -138)], 4.6, 1.0],
		[[Vector2(26, -290), Vector2(20, -262), Vector2(26, -238), Vector2(17, -212), Vector2(5, -186), Vector2(-14, -166), Vector2(-24, -146), Vector2(-22, -130)], 4.0, 0.8],
		[[Vector2(41, -141), Vector2(38, -132), Vector2(30, -122), Vector2(20, -112), Vector2(18, -92)], 2.6, 0.7],
		[[Vector2(60, -92), Vector2(54, -90), Vector2(47, -82), Vector2(44, -68), Vector2(48, -48), Vector2(42, -34)], 3.4, 0.7],
		[[Vector2(70, -88), Vector2(74, -70), Vector2(68, -52), Vector2(74, -38)], 2.4, 0.7],
		[[Vector2(112, -80), Vector2(108, -62), Vector2(114, -48), Vector2(110, -40)], 2.2, 0.6],
		[[Vector2(146, -76), Vector2(150, -56), Vector2(143, -44)], 2.0, 0.6],
		[[Vector2(20, 0), Vector2(26, -14), Vector2(38, -20), Vector2(50, -12), Vector2(60, 0)], 3.2, 2.4],
		[[Vector2(56, 0), Vector2(70, -7), Vector2(88, -4), Vector2(104, 1)], 2.4, 1.2]]
	for r: Array in roots:
		var points: Array = r[0]
		var curve := Curve2D.new()
		for i in points.size():
			var pull: Vector2 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) * 0.2
			curve.add_point(points[i], -pull, pull)
		var total := curve.get_baked_length()
		var way := 0.0
		while way < total:
			var at := curve.sample_baked(way)
			var ahead := (curve.sample_baked(minf(way + 2.0, total)) - at).normalized()
			var side := ahead.orthogonal()
			var girth := lerpf(r[1], r[2], way / total) * (clampf(way / 7.0, 0.25, 1.0) if points[0].y > -290.0 else 1.0) * (0.9 + 0.25 * sin(way * 0.35))
			var s := -girth - 1.0
			while s <= girth + 1.0:
				var across := s / maxf(girth, 0.5)
				var tone := 0
				if absf(s) <= girth:
					tone = 3 if across > 0.35 else (2 if across > -0.35 else 1)
					if _hash(floorf(way / 5.0), floorf(s), 12.0) > 0.78:
						tone -= 1
					var out := at + side * s
					if absf(across) > 0.62 and Geometry2D.is_point_in_polygon(out, _shape):
						tone = 4
				_put(at + side * s, BARK[tone])
				s += 0.5
			way += 0.5


## Dökülmüş taşlar: yarığın dibinde ve geçidin ağzında.
func _rubble() -> void:
	for spec: Array in [[28, 7, 5], [39, 10, 7], [52, 6, 4], [82, 8, 5], [97, 5, 3], [128, 7, 4], [-24, 8, 5], [-38, 5, 3], [-52, 4, 2], [66, 4, 3]]:
		var center := Vector2(spec[0], 0)
		for y in range(-int(spec[2]) - 1, 0):
			for x in range(-int(spec[1]) - 1, int(spec[1]) + 2):
				var high: float = -spec[2] * (1.0 - pow(absf(x) / float(spec[1]), 2.0)) - (_hash(floorf(x / 3.0), spec[0], 13.0) - 0.5) * 2.0
				if absf(x) > spec[1] or y < high - 1.0:
					continue
				var tone := 0 if y < high else (4 if y < high + 1.0 else (2 if x < 0 else 1))
				var color := STONE[tone]
				color.a = 1.0
				_put(center + Vector2(x, y) + Vector2(0.5, 0.5), color)
