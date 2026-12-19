extends RefCounted
## Bölge karoları: toprak, taş, arka duvar, tahta ve ot. Biçim ortak, renkler bölgeye göre.
## Toprak ve taş karosu, sekiz komşusunun dolu olup olmadığına göre seçilir; her biri için VARIANTS çeşidi vardır.

const TILE := 16
const VARIANTS := 3
const COLUMNS := 47 ## Kenar ve köşe birleşimlerinin sayısı

# Komşu bitleri; dolu komşu 1'dir.
const N := 1
const NE := 2
const E := 4
const SE := 8
const S := 16
const SW := 32
const W := 64
const NW := 128
const NEIGHBORS: Dictionary[int, Vector2i] = {
	N: Vector2i(0, -1), NE: Vector2i(1, -1), E: Vector2i(1, 0), SE: Vector2i(1, 1),
	S: Vector2i(0, 1), SW: Vector2i(-1, 1), W: Vector2i(-1, 0), NW: Vector2i(-1, -1),
}

## Karo türü → [ilk satır, o türdeki karo sayısı]. Toprak ve taşın satırlarında sütun, kenar birleşimidir.
const EARTH_ROW := 0
const STONE_ROW := VARIANTS
const STRIPS: Dictionary[StringName, Vector2i] = {
	&"wood": Vector2i(6, 5), ## sol uç, orta, orta, sağ uç, tek
	&"wall": Vector2i(7, 8),
	&"rune": Vector2i(8, 3),
	&"post": Vector2i(9, 3), ## tepe, orta, dip
	&"grass": Vector2i(10, 6), ## kısa ot, karakterlerin önünde
	&"weeds": Vector2i(11, 8), ## uzun ot, kemik, kırık ok
	&"rubble": Vector2i(12, 5), ## taş zemindeki döküntü
	&"hanging": Vector2i(13, 5), ## tavandan sarkan kök ve ağ
	&"top": Vector2i(14, PHASES * ENDS), ## toprağın üst yüzeyi, ayakların arkası (bir üstteki hücrede)
	&"lip": Vector2i(15, PHASES * ENDS), ## ayakların önü, sarkan ot ve altındaki gölge (toprağın üstünde)
	&"slab_top": Vector2i(16, PHASES * ENDS), ## aynısı, taş döşeme
	&"slab_lip": Vector2i(17, PHASES * ENDS),
	&"boulder": Vector2i(18, 8), ## toprağın yüzünden çıkan kayalar, ikişer karo
	&"bank": Vector2i(19, PHASES * ENDS), ## yolun ardındaki çalılık sırt, tepesi
	&"bank_base": Vector2i(20, PHASES),
	&"plank_top": Vector2i(21, 5), ## tahta platformun üst yüzeyi, wood ile aynı sıra
}
const ROWS := 22
const PHASES := 8 ## Üst yüzey karoları yan yana dikişsiz sürer; hangisinin geleceğini sütun belirler
const ENDS := 4 ## Uçların biçimi: 0 sürer, 1 solu boş, 2 sağı boş, 3 iki yanı boş
const BACK_DEPTH := 16 ## Üst yüzeyin ayak çizgisinden geriye uzanan bölümü, px
const FRONT_DEPTH := 8 ## Ayak çizgisinden öne uzanan bölümü, px

## Bölge → renkler. Karoların biçimi ortaktır; use() ile bölge seçilir.
const THEMES := {
	oba = {
		soil = [Color("120f19"), Color("1f1a26"), Color("2c2531"), Color("3d333c"), Color("574a4b")],
		turf = [Color("24242a"), Color("42412f"), Color("6b6641"), Color("978c55")],
		rock = [Color("12121b"), Color("20202c"), Color("2d2d3b"), Color("3b3c4d"), Color("565869"), Color("7f8193")],
		wall = [Color("0c0c15"), Color("12131e"), Color("181926"), Color("212333")],
		timber = [Color("1a1115"), Color("37241f"), Color("5a3f2c"), Color("7e5c3c")],
		moss = [Color("1f2d2c"), Color("33483f"), Color("4f6a56")],
		path = [Color("332b33"), Color("45393d"), Color("594a47"), Color("725f54")],
		bank = [Color("0e0f1c"), Color("151627"), Color("1d1e31"), Color("34324a")],
	},
	orman = {
		soil = [Color("0d0f12"), Color("191b1c"), Color("262622"), Color("383529"), Color("524a37")],
		turf = [Color("16241f"), Color("24402c"), Color("3c6038"), Color("6f8c4c")],
		rock = [Color("0f1315"), Color("1a2123"), Color("262f2f"), Color("35403d"), Color("4f5c53"), Color("7b8a74")],
		wall = [Color("080b0d"), Color("0e1315"), Color("141b1c"), Color("1d2725")],
		timber = [Color("12100f"), Color("2a231c"), Color("463a29"), Color("6b5a3c")],
		moss = [Color("1d3323"), Color("365333"), Color("69834a")],
		path = [Color("302f27"), Color("423d30"), Color("564e3b"), Color("6f6449")],
		bank = [Color("0c1517"), Color("122124"), Color("182c2d"), Color("2a4640")],
	},
	magara = { ## Bölge 3: yağlı is bağlamış sarı kireç taşı, kuru ot; bütün mağara dışarısından sıcak
		soil = [Color("120d0a"), Color("231811"), Color("38271a"), Color("553c26"), Color("7d5c38")],
		turf = [Color("211a10"), Color("443619"), Color("766026"), Color("b3963f")],
		rock = [Color("120d0a"), Color("2a1f16"), Color("443423"), Color("614b31"), Color("8a6d46"), Color("b89a68")],
		wall = [Color("0d0907"), Color("1a120d"), Color("271c13"), Color("38291a")],
		timber = [Color("150d09"), Color("35221a"), Color("5a3d28"), Color("84613b")],
		moss = [Color("26260f"), Color("434318"), Color("6f6a29")],
		path = [Color("3d2c1c"), Color("553f28"), Color("705536"), Color("917048")],
		bank = [Color("120c0a"), Color("1e1410"), Color("2c1d15"), Color("4a3322")],
	},
	bayterek = { ## Bölge 4: ak kayın kabuğu, kara kertikler, öz odunu, solgun yosun
		soil = [Color("16110f"), Color("2a201b"), Color("43332a"), Color("5e4a3b"), Color("82684f")],
		turf = [Color("1e2a22"), Color("3a5040"), Color("62806a"), Color("9cb79a")],
		rock = [Color("1a1a1f"), Color("3a383c"), Color("6c6a6c"), Color("a29e9a"), Color("cfcac2"), Color("ece7dc")],
		wall = [Color("120c0b"), Color("1d1412"), Color("2a1d19"), Color("3a2a22")],
		timber = [Color("1d140f"), Color("3e2b1f"), Color("66492f"), Color("957046")],
		moss = [Color("2a3a30"), Color("4a6450"), Color("7e9c7c")],
		path = [Color("3a3230"), Color("524642"), Color("6e5f58"), Color("8e7c70")],
		bank = [Color("14100e"), Color("1e1816"), Color("2a221e"), Color("4a3e36")],
	},
	tamu = { ## Bölge 5: kara bazalt, kızıl toprak, kül bürümüş cılız ot
		soil = [Color("0d080a"), Color("1c1013"), Color("2f191b"), Color("472624"), Color("683a31")],
		turf = [Color("1a1416"), Color("322629"), Color("55403f"), Color("86675c")],
		rock = [Color("0c090d"), Color("181217"), Color("251b20"), Color("36282c"), Color("523d3d"), Color("7d5d55")],
		wall = [Color("090508"), Color("10090c"), Color("180e11"), Color("231416")],
		timber = [Color("120b0c"), Color("2a1817"), Color("472a22"), Color("6b4433")],
		moss = [Color("24181a"), Color("3d2927"), Color("623f34")],
		path = [Color("2f2022"), Color("432c2c"), Color("5a3c37"), Color("795447")],
		bank = [Color("0c0709"), Color("140b0e"), Color("1e1013"), Color("38201f")],
	},
}
const BONE: Array[Color] = [Color("3a3438"), Color("736a60"), Color("a89c84")]
const CARVING: Array[Color] = [Color("8c6b34"), Color("b98f45")]

## Göktürk harfleri. Yazı sağdan sola okunur; diziler de ekrandaki sırayla (soldan sağa) verilir.
const LETTERS := {
	q = ["...#", "...#", "...#", "#..#", ".###", ".#.#", ".#.#", "#..#"],
	u = ["#...", ".#..", "..#.", "...#", "...#", "..#.", ".#..", "#..."],
	t = ["..#..", ".###.", "#.#.#", "..#..", ".#.#.", "#...#", ".#.#.", "..#.."],
	a = ["..#..", "..##.", "..#.#", "..#..", "..#..", "#.#..", ".##..", "..#.."],
	l = ["..#", "..#", "..#", "..#", "..#", "#.#", ".##", "..#"],
	p = ["..#", ".##", "#.#", "..#", "..#", "..#", "..#", "..#"],
	k = ["##..", "..##", "##.#", "..##", "...#", "...#", "...#", "...#"],
	o = ["#..#", "##.#", "#.##", "#..#", "#...", "#...", "#...", "#..."],
}
## Mağara duvarındaki aşı boyası resimler: el izi, yaban keçisi, tek göz
const CAVE_PAINT := [
	["..#.#.#....", "..#.#.#.#..", "..#.#.#.#..", "#.#######..", "##.######..", ".########..", "..#######..", "...#####...", "...#####..."],
	["..##.......", ".#..#......", "#....#.....", ".....##....", "....####...", "..########.", "..#######..", "..#.#..#.#.", "..#.#..#.#."],
	["...#####...", ".##.....##.", "#...###...#", "#..#####..#", "#...###...#", ".##.....##.", "...#####...", "..#..#..#..", ".....#....."],
]
const WORDS := [["t", "u", "q"], ["p", "l", "a"], ["k", "o", "k"]] # kut, alp, kök

static var _masks: Array[int] = []
static var _is_forest := false
static var _is_tree := false ## Bayterek: taş kayın kabuğu, arka duvar öz odunu olur
static var _is_cave := false ## Tepegöz'ün mağarası: yontulmamış kaya, aşı boyası resimler, sarkıtlar
static var soil_ramp: Array[Color] = []
static var turf_ramp: Array[Color] = []
static var rock_ramp: Array[Color] = []
static var wall_ramp: Array[Color] = []
static var timber_ramp: Array[Color] = []
static var moss_ramp: Array[Color] = []
static var path_ramp: Array[Color] = []
static var bank_ramp: Array[Color] = []


static func use(theme: String) -> void:
	_is_forest = theme == "orman"
	_is_tree = theme == "bayterek"
	_is_cave = theme == "magara"
	soil_ramp.assign(THEMES[theme].soil)
	turf_ramp.assign(THEMES[theme].turf)
	rock_ramp.assign(THEMES[theme].rock)
	wall_ramp.assign(THEMES[theme].wall)
	timber_ramp.assign(THEMES[theme].timber)
	moss_ramp.assign(THEMES[theme].moss)
	path_ramp.assign(THEMES[theme].path)
	bank_ramp.assign(THEMES[theme].bank)


## 47 geçerli birleşim: köşe yalnızca iki yanı da doluysa sayılır.
static func masks() -> Array[int]:
	if _masks.is_empty():
		for mask in 256:
			if clean_mask(mask) == mask:
				_masks.append(mask)
	return _masks


static func clean_mask(mask: int) -> int:
	for corner: Array in [[NE, N | E], [SE, S | E], [SW, S | W], [NW, N | W]]:
		if mask & corner[1] != corner[1]:
			mask &= ~corner[0]
	return mask


static func atlas(theme: String) -> Image:
	use(theme)
	var image := Image.create_empty(COLUMNS * TILE, ROWS * TILE, false, Image.FORMAT_RGBA8)
	for variant in VARIANTS:
		for column in COLUMNS:
			_put(image, _earth(masks()[column], variant), column, EARTH_ROW + variant)
			_put(image, _stone(masks()[column], variant), column, STONE_ROW + variant)
	var painters: Dictionary[StringName, Callable] = {
		&"wood": _wood, &"wall": _wall, &"rune": _rune, &"post": _post,
		&"grass": _grass, &"weeds": _weeds, &"rubble": _rubble, &"hanging": _hanging,
		&"top": _top, &"lip": _lip, &"slab_top": _slab_top, &"slab_lip": _slab_lip,
		&"boulder": _boulder, &"bank": _bank, &"bank_base": _bank_base, &"plank_top": _plank_top,
	}
	for strip in STRIPS:
		for i in STRIPS[strip].y:
			_put(image, painters[strip].call(i), i, STRIPS[strip].x)
	return image


static func _put(image: Image, tile: Image, column: int, row: int) -> void:
	image.blit_rect(tile, Rect2i(0, 0, TILE, TILE), Vector2i(column, row) * TILE)


static func _blank() -> Image:
	return Image.create_empty(TILE, TILE, false, Image.FORMAT_RGBA8)


static func _noise(x: int, y: int, salt: int) -> float:
	return fposmod(sin(x * 127.1 + y * 311.7 + salt * 74.7) * 43758.5453, 1.0)


## Pikselin en yakın boş komşuya uzaklığı; içeride 99.
static func _edge_distance(x: int, y: int, mask: int) -> float:
	var distance := 99.0
	if not mask & W:
		distance = minf(distance, x)
	if not mask & E:
		distance = minf(distance, 15 - x)
	if not mask & S:
		distance = minf(distance, 15 - y)
	for corner: Array in [[NW, N | W, Vector2(0, 0)], [NE, N | E, Vector2(15, 0)], [SW, S | W, Vector2(0, 15)], [SE, S | E, Vector2(15, 15)]]:
		if not mask & corner[0] and mask & corner[1] == corner[1]:
			distance = minf(distance, Vector2(x, y).distance_to(corner[2]))
	return distance


## Dış köşelerde ve yan yüzlerde tek piksellik kırıklar.
static func _is_chipped(x: int, y: int, mask: int, salt: int) -> bool:
	var sides := [not mask & W and x == 0, not mask & E and x == 15, not mask & S and y == 15]
	var count := sides.count(true) + int(not mask & N and y == 0 and (sides[0] or sides[1]))
	return count >= 2 or (count == 1 and y > 1 and _noise(x + y * 3, y, salt) < 0.28)


static func _earth(mask: int, variant: int) -> Image:
	var tile := _blank()
	for y in TILE:
		for x in TILE:
			if _is_chipped(x, y, mask, variant):
				continue
			var blotch := _noise(x / 4, y / 3, 11 + variant * 5)
			var tone := 2 if blotch > 0.62 else 1
			var speck := _noise(x, y, 23 + variant)
			if speck > 0.95:
				tone = 3
			elif speck < 0.07:
				tone = 0
			var distance := _edge_distance(x, y, mask)
			if distance < 1.0:
				tone = 0
			elif distance < 3.0:
				tone = 4 if speck > 0.6 and distance < 2.0 else 3
			tile.set_pixel(x, y, soil_ramp[tone])
	# Gömülü taşlar
	for i in [0, 0, 2][variant]:
		var center := Vector2(4.0 + i * 7.0, 8.0 + i * 4.0)
		var radius := Vector2(2.6 - i * 0.8, 1.6)
		for y in TILE:
			for x in TILE:
				var offset := (Vector2(x, y) - center) / radius
				if offset.length() <= 1.0:
					tile.set_pixel(x, y, soil_ramp[3] if offset.y < 0.0 else soil_ramp[2])
	if not mask & N:
		_turf(tile, mask, variant)
	return tile


static func _turf(tile: Image, mask: int, variant: int) -> void:
	for x in TILE:
		if tile.get_pixel(x, 2).a == 0.0:
			continue
		var depth := 3 + int(_noise(x / 2, variant, 41) * 2.6) + int(_noise(x, variant, 43) > 0.8) * 2
		for y in depth + 1:
			if tile.get_pixel(x, y).a == 0.0 and y == 0:
				continue
			var tone := 1
			if y == depth:
				tile.set_pixel(x, y, soil_ramp[0])
				continue
			if y == 0:
				tone = 3 if _noise(x, variant, 47) > 0.35 else 2
			elif y == 1:
				tone = 2
			elif y == 2:
				tone = 2 if _noise(x, variant, 53) > 0.6 else 1
			elif y == depth - 1:
				tone = 0 if _noise(x, variant, 59) > 0.5 else 1
			tile.set_pixel(x, y, turf_ramp[tone])


static func _stone(mask: int, variant: int) -> Image:
	if _is_tree:
		return _bark(mask, variant)
	if _is_cave:
		return _raw_rock(mask, variant)
	var tile := _blank()
	var has_floor := not mask & N
	# Sıra başına derz yeri; taşlar karo sınırında kesilmeden sürer.
	var joints: Array = [[5, 12], [10, 3], [7, 14]][variant]
	for y in TILE:
		for x in TILE:
			if _is_chipped(x, y, mask, 60 + variant):
				continue
			var course := 0 if y < 8 else 1
			var row := y % 8
			var joint: int = joints[course]
			if variant == 1 and x > 3 and x < 13:
				# İki sıra boyunca tek büyük taş
				row = 7 if y == 15 else mini(y, 5)
				joint = 4 if x < 8 else 12
			var speck := _noise(x, y, 67 + variant)
			var tone := 2
			if speck > 0.93:
				tone = 3
			elif speck < 0.12:
				tone = 1
			if row == 0:
				tone = 3 if _noise(x / 3, course, 71 + variant) > 0.3 else 2
			elif row == 6 and speck < 0.55:
				tone = 1
			elif row == 7 or x == joint:
				tone = 0
			elif x == posmod(joint + 1, TILE):
				tone = 3
			var distance := _edge_distance(x, y, mask)
			if distance < 1.0:
				tone = 1 if tone > 0 else 0
			elif distance < 2.0 and tone > 0:
				tone = 4
			elif distance < 3.0 and tone > 0:
				tone = 3
			tile.set_pixel(x, y, rock_ramp[tone])
	if variant == 2:
		_crack(tile, Vector2i(3, 1), 5, rock_ramp[0])
	if has_floor:
		_slab(tile, mask, variant)
	return tile


## Yontulmamış kaya: üst üste oturmuş köşeli bloklar. Kenardaki çekirdekler bütün çeşitlerde aynıdır, karolar dikişsiz birleşir.
static func _raw_rock(mask: int, variant: int) -> Image:
	var tile := _blank()
	var seeds: Array[Vector2] = [Vector2(0, 2), Vector2(9, 0), Vector2(1, 10), Vector2(14, 6)]
	seeds.append([Vector2(7, 8), Vector2(8, 11), Vector2(6, 6)][variant])
	if variant == 1:
		seeds.append(Vector2(11, 12))
	for y in TILE:
		for x in TILE:
			if _is_chipped(x, y, mask, 60 + variant):
				continue
			var near := 99.0
			var second := 99.0
			var toward := Vector2.ZERO
			for seed_at in seeds:
				for shift: Vector2 in [Vector2.ZERO, Vector2(16, 0), Vector2(-16, 0), Vector2(0, 16), Vector2(0, -16), Vector2(16, 16), Vector2(-16, -16), Vector2(16, -16), Vector2(-16, 16)]:
					var offset := Vector2(x, y) - seed_at - shift
					var away := absf(offset.x) * 0.75 + absf(offset.y) * 1.15
					if away < near:
						second = near
						near = away
						toward = offset
					elif away < second:
						second = away
			var tone := 2
			var light := -toward.y * 0.9 - toward.x * 0.45 + (_noise(x, y, 67 + variant) - 0.5) * 1.6
			if light > 2.6:
				tone = 3
			elif light < -2.4:
				tone = 1
			if second - near < 0.95:
				tone = 0
			elif light > 2.2 and second - near < 2.4:
				tone = 4 # Bloğun ışığa dönük kırığı
			var distance := _edge_distance(x, y, mask)
			if distance < 1.0:
				tone = mini(tone, 1)
			elif distance < 2.6 and tone > 0:
				tone = mini(tone + 1, 4)
			tile.set_pixel(x, y, rock_ramp[tone])
	if not mask & N:
		for x in TILE:
			for y in 3:
				if tile.get_pixel(x, y).a > 0.0:
					tile.set_pixel(x, y, rock_ramp[[5, 4, 3][y] - int(_noise(x / 2, y, 79) > 0.7)])
	return tile


## Mağaranın arka duvarı: suyun oyduğu akıntılı kaya, isli çatlaklar.
static func _raw_wall(index: int) -> Image:
	var tile := _blank()
	for y in TILE:
		for x in TILE:
			# Dalga karo sınırında başa döner
			var flow := sin(x / 16.0 * TAU + sin(y / 16.0 * TAU) * 1.3) * cos(y / 16.0 * TAU + sin(x / 16.0 * TAU) * 1.1)
			var tone := 1 + int(flow > 0.55) - int(flow < -0.72)
			if _noise(x, y, 101 + index) > 0.93:
				tone += 1
			tile.set_pixel(x, y, wall_ramp[clampi(tone, 0, 3)])
	match index:
		2:
			_crack(tile, Vector2i(4, 1), 12, wall_ramp[0])
		5:
			for y in range(4, 11):
				for x in range(4, 12):
					var offset := Vector2(x - 7.5, y - 7.0) / Vector2(4.0, 3.0)
					if offset.length() < 1.0:
						tile.set_pixel(x, y, wall_ramp[0 if offset.y < 0.4 else 3])
	return tile


## Ak kayın kabuğu: dikey lifler, yatay kara kertikler (kamın çıktığı kertikli kayın).
static func _bark(mask: int, variant: int) -> Image:
	var tile := _blank()
	for y in TILE:
		for x in TILE:
			if _is_chipped(x, y, mask, 60 + variant):
				continue
			var fiber := _noise(x, 0, 80 + variant)
			var tone := 4 if fiber > 0.35 else 3
			if _noise(x, y, 83 + variant) > 0.94:
				tone = 5
			# Kara kertikler: kısa yatay çizgiler, karo sınırında kesilmez
			var band := posmod(y + int(_noise(x / 5, 0, 85) * 6.0), 7)
			if band == 0 and _noise(x / 4, y / 7, 87 + variant) > 0.45:
				tone = 1 if _noise(x, y, 89) > 0.3 else 0
			var distance := _edge_distance(x, y, mask)
			if distance < 1.0:
				tone = 1
			elif distance < 2.0:
				tone = mini(tone, 2)
			tile.set_pixel(x, y, rock_ramp[tone])
	return tile


## Gövdenin içi: öz odununun dikey damarları, yer yer budak.
static func _heartwood(index: int) -> Image:
	var tile := _blank()
	for y in TILE:
		for x in TILE:
			var grain := _noise(x + index * 16, 0, 111)
			var tone := 2 if grain > 0.55 else 1
			if posmod(x + int(sin((y + index * 5) * 0.4) * 1.5), 5) == 0:
				tone = 0
			if _noise(x, y, 113 + index) > 0.96:
				tone = 3
			tile.set_pixel(x, y, wall_ramp[tone])
	if index == 6:
		for y in 5:
			for x in 5:
				if Vector2(x - 2, y - 2).length() <= 2.2:
					tile.set_pixel(6 + x, 5 + y, wall_ramp[0 if Vector2(x - 2, y - 2).length() > 1.2 else 3])
	return tile


## Taş zeminin üstündeki aşınmış döşeme.
static func _slab(tile: Image, _mask: int, variant: int) -> void:
	var joint: int = [4, 11, 8][variant]
	for x in TILE:
		for y in 6:
			if tile.get_pixel(x, y).a == 0.0:
				continue
			var tone := 3
			if y == 0:
				tone = 5 if _noise(x / 2, variant, 79) > 0.25 else 4
			elif y == 1:
				tone = 4
			elif y == 4:
				tone = 2
			elif y == 5:
				tone = 0
			elif _noise(x, y, 83 + variant) < 0.15:
				tone = 2
			if x == joint and y > 0:
				tone = 0
			tile.set_pixel(x, y, rock_ramp[tone])
	if variant == 1:
		# Yosun
		for x in range(2, 9):
			for y in int(1 + _noise(x, 1, 89) * 3.0):
				tile.set_pixel(x, y, moss_ramp[2 if y == 0 else 1])


static func _crack(tile: Image, from: Vector2i, length: int, color: Color) -> void:
	var at := from
	for i in length:
		tile.set_pixelv(at, color)
		at += Vector2i(int(_noise(i, from.x, 97) > 0.4), 1)
		if not Rect2i(0, 0, TILE, TILE).has_point(at):
			return


## Arka duvar: oyun alanının gerisinde, düşük karşıtlıkta büyük taşlar.
static func _wall(index: int) -> Image:
	if _is_tree:
		return _heartwood(index)
	if _is_cave:
		return _raw_wall(index)
	var tile := _blank()
	var joint: int = [3, 9, 13, 6, 11, 2, 8, 5][index]
	for y in TILE:
		for x in TILE:
			var speck := _noise(x, y, 101 + index)
			var tone := 1
			if speck > 0.9:
				tone = 2
			if y == 0 and _noise(x / 3, index, 103) > 0.3:
				tone = 2
			if y == 15 or x == joint:
				tone = 0
			elif x == joint + 1:
				tone = 2
			tile.set_pixel(x, y, wall_ramp[tone])
	match index:
		5:
			_crack(tile, Vector2i(6, 0), 12, wall_ramp[0])
		6:
			_paint_rows(tile, [ # Koçboynuzu kabartması
				".##...##.",
				"#..#.#..#",
				"#..#.#..#",
				"..#.#.#..",
				"....#....",
				"....#....",
				"...###...",
			], Vector2i(4, 4), wall_ramp[3])
		7:
			tile.fill_rect(Rect2i(4, 3, 8, 10), wall_ramp[0]) # Boş niş
			tile.fill_rect(Rect2i(4, 13, 8, 1), wall_ramp[3])
	return tile


static func _rune(index: int) -> Image:
	var tile := _wall(index)
	if _is_cave:
		_paint_rows(tile, CAVE_PAINT[index], Vector2i(2, 2), Color("8a3a1e"))
		return tile
	var x := 0
	var width := -1
	for letter: String in WORDS[index]:
		width += str(LETTERS[letter][0]).length() + 1
	x = (TILE - width) / 2
	for letter: String in WORDS[index]:
		_paint_rows(tile, LETTERS[letter], Vector2i(x + 1, 5), wall_ramp[0])
		_paint_rows(tile, LETTERS[letter], Vector2i(x, 4), CARVING[0])
		tile.set_pixel(x + str(LETTERS[letter][0]).find("#"), 4, CARVING[1])
		x += str(LETTERS[letter][0]).length() + 1
	return tile


static func _paint_rows(tile: Image, rows: Array, at: Vector2i, color: Color) -> void:
	for y in rows.size():
		for x in str(rows[y]).length():
			if str(rows[y])[x] == "#" and Rect2i(0, 0, TILE, TILE).has_point(at + Vector2i(x, y)):
				tile.set_pixelv(at + Vector2i(x, y), color)


## Tek yönlü tahta platform: üstte kalaslar, uçlarda halat bağı ve payanda.
static func _wood(index: int) -> Image:
	if _is_tree:
		return _twig(index)
	var tile := _blank()
	var left := index == 0 or index == 4
	var right := index == 3 or index == 4
	for x in TILE:
		if (left and x == 0) or (right and x == 15):
			continue
		var grain := _noise(x / 3, index, 107)
		tile.set_pixel(x, 0, timber_ramp[3] if grain > 0.2 else timber_ramp[2])
		tile.set_pixel(x, 1, timber_ramp[2])
		tile.set_pixel(x, 2, timber_ramp[1] if grain > 0.65 else timber_ramp[2])
		tile.set_pixel(x, 3, timber_ramp[1])
		tile.set_pixel(x, 4, timber_ramp[0])
	var gap: int = [10, 6, 12, 5, 8][index]
	for y in range(0, 4):
		tile.set_pixel(gap, y, timber_ramp[0])
	tile.set_pixel(gap - 2, 1, rock_ramp[4])
	tile.set_pixel(gap + 2, 1, rock_ramp[4])
	for side: Array in [[left, 3, 1], [right, 12, -1]]:
		if not side[0]:
			continue
		var x: int = side[1]
		for y in 6:
			tile.set_pixel(x, y, BONE[1] if y % 2 == 0 else BONE[0])
			tile.set_pixel(x + side[2], y, BONE[0] if y % 2 == 0 else BONE[1])
		for i in 5:
			tile.set_pixel(x - side[2] + i * side[2] * 1, 5 + (4 - i), timber_ramp[1])
			tile.set_pixel(x - side[2] + i * side[2] * 1, 6 + (4 - i), timber_ramp[0])
	return tile


## Bayterek'te basamak tahta değil, gövdeden çıkan ince ak kayın dalıdır: üstü aydınlık, altı gölgeli, kara kertikli.
static func _twig(index: int) -> Image:
	var tile := _blank()
	var left := index == 0 or index == 4
	var right := index == 3 or index == 4
	for x in TILE:
		var edge := mini(x if left else 99, TILE - 1 - x if right else 99)
		if edge < 1:
			continue
		var wx := index * TILE + x
		var bottom := 5 + int(_smooth(wx, 0.0, Vector2(8, 1), 401) * 2.4) - maxi(0, 3 - edge)
		for y in bottom + 1:
			var tone := 5 if y == 0 else 4
			if y >= bottom - 1:
				tone = 2
			elif y >= bottom - 2 or _noise(x / 3, y, 403 + index) > 0.8:
				tone = 3
			if y == bottom or edge == 1:
				tone = 1
			tile.set_pixel(x, y, rock_ramp[tone])
		# Kara kertikler dalın çevresini dolanır
		if _noise(wx / 2, 0, 409) > 0.82:
			for y in range(1, bottom - int(_noise(wx / 2, 1, 411) * 3.0)):
				tile.set_pixel(x, y, rock_ramp[1])
		if _noise(wx / 3, 2, 413) > 0.8:
			tile.set_pixel(x, 0, moss_ramp[2])
			tile.set_pixel(x, 1, moss_ramp[1])
	# Kırık sürgün ve yapraklar
	if index in [1, 3]:
		for i in 4:
			tile.set_pixel(6 + i, 7 + i, rock_ramp[2])
		for leaf: Vector2i in [Vector2i(10, 10), Vector2i(11, 11), Vector2i(9, 12), Vector2i(10, 12)]:
			tile.set_pixel(leaf.x, leaf.y, turf_ramp[2 if leaf.y % 2 else 3])
	return tile


static func _post(index: int) -> Image:
	var tile := _blank()
	for y in TILE:
		for x in range(6, 10):
			var tone: int = [1, 2, 1, 0][x - 6]
			if _noise(x, y / 4, 109 + index) > 0.8:
				tone = maxi(tone - 1, 0)
			tile.set_pixel(x, y, timber_ramp[tone].darkened(0.2))
	if index == 0:
		for y in range(2, 7):
			for x in range(5, 11):
				tile.set_pixel(x, y, BONE[0 if (x + y) % 2 == 0 else 1].darkened(0.25))
	if index == 2:
		for x in range(4, 12):
			tile.set_pixel(x, 15, soil_ramp[3])
			if x > 4 and x < 11:
				tile.set_pixel(x, 14, soil_ramp[2])
	return tile


static func _blade(tile: Image, x: int, height: int, bend: int, tones: Array[Color]) -> void:
	for i in height:
		var t := float(i) / maxf(height - 1, 1.0)
		var at := Vector2i(x + roundi(bend * t * t), 15 - i)
		if Rect2i(0, 0, TILE, TILE).has_point(at):
			tile.set_pixelv(at, tones[mini(int(t * tones.size()), tones.size() - 1)])


static func _grass(index: int) -> Image:
	var tile := _blank()
	for i in 8 + index:
		var x := int(_noise(i, index, 113) * 16.0)
		_blade(tile, x, 2 + int(_noise(i, index, 127) * 2.6), int(_noise(i, index, 131) * 3.0) - 1, [turf_ramp[1], turf_ramp[2], turf_ramp[3]])
	return tile


static func _weeds(index: int) -> Image:
	var tile := _blank()
	if _is_forest and index >= 6:
		return _mushrooms() if index == 6 else _fern()
	match index:
		5: # Kafatası
			_paint_rows(tile, ["..####.", ".######", "#######", "#######", ".######", "..#.#.#"], Vector2i(4, 10), BONE[2])
			_paint_rows(tile, [".......", ".......", "...##.#", "...##.#", "......."], Vector2i(4, 10), soil_ramp[0])
			_paint_rows(tile, [".......", "#......", "#......", "##.....", ".#....."], Vector2i(4, 10), BONE[1])
		6: # Yere saplı ok
			for i in 12:
				tile.set_pixel(5 + i / 2, 15 - i, BONE[1])
			_paint_rows(tile, ["##.", ".##", "#.#"], Vector2i(9, 3), Color("7c2226"))
		7: # Kaburga
			for i in 3:
				for y in 7 - i:
					tile.set_pixel(3 + i * 4 + int(y > 3) + int(y > 5), 15 - y, BONE[2 if y > 2 else 1])
	var count := 7 if index < 5 else 3
	for i in count:
		var x := 1 + int(_noise(i, index, 137) * 14.0)
		_blade(tile, x, 5 + int(_noise(i, index, 139) * 7.0), int(_noise(i, index, 149) * 5.0) - 2, [turf_ramp[0], turf_ramp[1], turf_ramp[1], turf_ramp[2]])
	return tile


static func _mushrooms() -> Image:
	var tile := _blank()
	for cap: Array in [[3, 4], [8, 7], [12, 3]]:
		for y in int(cap[1]):
			tile.set_pixel(cap[0], 15 - y, BONE[1])
		for x in range(-2, 3):
			tile.set_pixel(cap[0] + x, 15 - cap[1], Color("7c2226"))
			if absi(x) < 2:
				tile.set_pixel(cap[0] + x, 14 - cap[1], Color("a83c34"))
		tile.set_pixel(cap[0], 14 - cap[1], BONE[2])
	return tile


static func _fern() -> Image:
	var tile := _blank()
	for frond: Array in [[-7, 9], [-3, 13], [3, 12], [7, 8]]:
		for i in 14:
			var along := i / 13.0
			var at := Vector2i(8 + roundi(frond[0] * along), 15 - roundi(frond[1] * sin(along * 2.1)))
			for y in 1 + int(i % 2 == 0) * 2:
				if Rect2i(0, 0, TILE, TILE).has_point(at + Vector2i(0, y)):
					tile.set_pixelv(at + Vector2i(0, y), turf_ramp[2 if y == 0 else 1])
	return tile


static func _rubble(index: int) -> Image:
	var tile := _blank()
	if index == 4:
		return _weeds(5)
	for i in 2 + index:
		var width := 2 + int(_noise(i, index, 151) * 4.0)
		var height := 1 + int(_noise(i, index, 157) * 3.0)
		var x := int(_noise(i, index, 163) * (16 - width))
		tile.fill_rect(Rect2i(x, 16 - height, width, height), rock_ramp[2])
		tile.fill_rect(Rect2i(x, 16 - height, width - 1, 1), rock_ramp[4])
		tile.set_pixel(x + width - 1, 15, rock_ramp[0])
	return tile


static func _hanging(index: int) -> Image:
	var tile := _blank()
	if index >= 3:
		# Köşe ağı (3: sol, 4: sağ)
		for i in 9:
			for point: Vector2i in [Vector2i(i, 0), Vector2i(0, i), Vector2i(i, i), Vector2i(i, 6 - i), Vector2i(i, 9 - i)]:
				if point.y >= 0 and point.x + point.y < 12:
					tile.set_pixel(point.x if index == 3 else 15 - point.x, point.y, Color(rock_ramp[4], 0.45))
		return tile
	if _is_cave:
		# Küçük sarkıtlar
		for i in 2 + index:
			var root := 2.0 + _noise(i, index, 167) * 11.0
			var reach := 4.0 + _noise(i, index, 173) * 10.0
			for y in int(reach):
				var half := (1.0 - y / reach) * 2.2
				for x in range(ceili(root - half), floori(root + half) + 1):
					if x >= 0 and x < TILE:
						tile.set_pixel(x, y, rock_ramp[4 if x < root - half * 0.3 else 2 if x < root + half * 0.5 else 1])
		return tile
	for i in 2 + index:
		var x := 2 + int(_noise(i, index, 167) * 12.0)
		var length := 5 + int(_noise(i, index, 173) * 10.0)
		for y in length:
			tile.set_pixel(clampi(x + roundi(sin(y * 0.7 + i) * 0.9), 0, 15), y, soil_ramp[3 if y < length / 2 else 2])
	return tile


# --- Derinlik: üst yüzey, kayalar ve arkadaki sırt

## Yatayda PHASES karoda bir başa dönen yumuşak gürültü; scale.x TILE'ı tam bölmeli.
static func _smooth(x: float, y: float, scale: Vector2, salt: int) -> float:
	var period := int(PHASES * TILE / scale.x)
	var at := Vector2(x, y) / scale
	var cell := at.floor()
	var blend := Vector2(smoothstep(0.0, 1.0, at.x - cell.x), smoothstep(0.0, 1.0, at.y - cell.y))
	var left := posmod(int(cell.x), period)
	var right := posmod(int(cell.x) + 1, period)
	return lerpf(
			lerpf(_noise(left, int(cell.y), salt), _noise(right, int(cell.y), salt), blend.x),
			lerpf(_noise(left, int(cell.y) + 1, salt), _noise(right, int(cell.y) + 1, salt), blend.x), blend.y)


static func _pick(ramp: Array[Color], value: float) -> Color:
	return ramp[clampi(int(value * ramp.size()), 0, ramp.size() - 1)]


## Açık uca uzaklık, px; uç yoksa 99.
static func _end_distance(x: int, index: int) -> int:
	var ends := index / PHASES
	return mini(x if ends & 1 else 99, TILE - 1 - x if ends & 2 else 99)


## Yukarıdan görünen toprak: ortasında çiğnenmiş patika, iki yanında ot. depth: ayak çizgisine göre y.
static func _turf_color(x: int, depth: int) -> Color:
	var t := float(depth + BACK_DEPTH) / (BACK_DEPTH + FRONT_DEPTH)
	var grain := _smooth(x, depth + 60, Vector2(4.0, lerpf(1.5, 2.5, t)), 211) * 0.65 + _noise(x, depth, 223) * 0.35
	var from_path := absf(t - 0.56 + (_smooth(x, 0.0, Vector2(16, 1), 227) - 0.5) * 0.24)
	var color := _pick(turf_ramp, clampf(grain * 0.8 + t * 0.1, 0.0, 0.99))
	if from_path < 0.24 + (_noise(x, depth, 229) - 0.5) * 0.1:
		color = _pick(path_ramp, grain * 0.95)
		if _noise(x / 3, depth / 2, 233) > 0.955:
			color = rock_ramp[4]
	return color.darkened((1.0 - t) * 0.42)


static func _top(index: int) -> Image:
	var tile := _blank()
	for x in TILE:
		var wx := index % PHASES * TILE + x
		var edge := _end_distance(x, index)
		if edge < 1:
			continue
		var tuft := int(_noise(wx, 0, 239) * 4.5) if _noise(wx / 2, 0, 241) > 0.35 else 0
		# Arka kenar düz değil; açık uçta yuvarlanarak biter.
		for y in range(clampi(4 + maxi(0, 7 - edge) - tuft, 0, 15), TILE):
			tile.set_pixel(x, y, _turf_color(wx, y - BACK_DEPTH))
	return tile


static func _lip(index: int) -> Image:
	var tile := _blank()
	for x in TILE:
		var wx := index % PHASES * TILE + x
		if _end_distance(x, index) < 1:
			continue
		var lip := FRONT_DEPTH - 2 + int(_smooth(wx, 3.0, Vector2(4, 1), 251) * 2.6) - maxi(0, 3 - _end_distance(x, index))
		for y in lip:
			tile.set_pixel(x, y, _turf_color(wx, y))
		tile.set_pixel(x, lip, turf_ramp[3] if _noise(wx, 1, 257) > 0.35 else turf_ramp[2])
		var blade := int(pow(_noise(wx, 2, 263), 2.0) * 5.5)
		for i in range(1, TILE - lip):
			if i <= blade:
				tile.set_pixel(x, lip + i, turf_ramp[2 if i < blade else 1])
			elif i < 8:
				tile.set_pixel(x, lip + i, Color(soil_ramp[0], 0.8 * (1.0 - i / 8.0)))
	return tile


## Taş döşeme: geriye gittikçe daralan sıralar, sıralar arasında kaymış derzler.
static func _slab_color(x: int, depth: int) -> Color:
	if _is_tree:
		return _limb_color(x, depth)
	if _is_cave:
		# Aşınmış düz kaya: döşeme derzi yok, çukur ve kabartı var
		var rise := _smooth(x, depth + 40, Vector2(16, 6), 431) * 0.65 + _smooth(x, depth + 40, Vector2(4, 3), 433) * 0.35
		var raw := rock_ramp[clampi(1 + int(rise * 4.2), 1, 4)]
		if rise < 0.24:
			raw = rock_ramp[0]
		return raw.darkened((1.0 - float(depth + BACK_DEPTH) / (BACK_DEPTH + FRONT_DEPTH)) * 0.45)
	var rows := [-BACK_DEPTH, -12, -7, -1, 99]
	var row := 0
	while depth >= rows[row + 1]:
		row += 1
	var shift: int = [5, 21, 11, 27][row]
	var along := posmod(x + shift, 32)
	var stone := posmod(x + shift, PHASES * TILE) / 32
	var t := float(depth + BACK_DEPTH) / (BACK_DEPTH + FRONT_DEPTH)
	var tone := 2 + int(_noise(stone, row, 269) > 0.45)
	if depth == rows[row] or along == 0:
		tone = 0
	elif depth == rows[row] + 1 or along == 1:
		tone += 1
	elif _noise(x, depth, 271) < 0.12:
		tone -= 1
	var color := rock_ramp[tone]
	if _smooth(x, depth + 40, Vector2(8, 4), 277) > 0.72 and tone > 0:
		color = moss_ramp[1 if _noise(x, depth, 281) > 0.35 else 0]
	return color.darkened((1.0 - t) * 0.45)


## Bayterek: yukarıdan görünen dalın sırtı; lifler dal boyunca uzanır, arada kara kertik ve yosun.
static func _limb_color(x: int, depth: int) -> Color:
	var t := float(depth + BACK_DEPTH) / (BACK_DEPTH + FRONT_DEPTH)
	var fiber := _smooth(x, depth * 3.0, Vector2(16, 2), 421) * 0.7 + _noise(x / 3, depth, 423) * 0.3
	var tone := 5 if fiber > 0.62 else 4 if fiber > 0.34 else 3
	if _noise(x / 2, depth / 4, 427) > 0.93 and _noise(x / 2, depth, 429) > 0.2:
		tone = 1
	var color := rock_ramp[tone]
	if _smooth(x, depth + 40, Vector2(8, 4), 431) > 0.76:
		color = moss_ramp[2 if _noise(x, depth, 433) > 0.4 else 1]
	return color.darkened((1.0 - t) * 0.4)


static func _slab_top(index: int) -> Image:
	var tile := _blank()
	for x in TILE:
		var edge := _end_distance(x, index)
		for y in range(4 + maxi(0, 4 - edge), TILE):
			if edge > 0:
				tile.set_pixel(x, y, _slab_color(index % PHASES * TILE + x, y - BACK_DEPTH))
	return tile


static func _slab_lip(index: int) -> Image:
	var tile := _blank()
	for x in TILE:
		var wx := index % PHASES * TILE + x
		if _end_distance(x, index) < 1:
			continue
		var lip := FRONT_DEPTH - int(_noise(wx / 3, 5, 283) > 0.8)
		var joint := not _is_tree and not _is_cave and posmod(wx + 27, 32) == 0
		for y in lip:
			tile.set_pixel(x, y, _slab_color(wx, y))
		tile.set_pixel(x, lip - 1, rock_ramp[0 if joint else 5 if _noise(wx / 2, 7, 293) > 0.3 else 4])
		for i in 3:
			tile.set_pixel(x, lip + i, rock_ramp[0 if joint else 2 - i])
		for i in range(3, 8):
			if lip + i < TILE:
				tile.set_pixel(x, lip + i, Color(rock_ramp[0], 0.85 * (1.0 - (i - 2) / 6.0)))
	return tile


static func _boulder(index: int) -> Image:
	var tile := _blank()
	var kind := index / 2
	var stones: Array = [
		[[16, 8, 10.5, 6.0]], [[11, 9, 7.0, 5.0], [22, 7, 6.0, 4.0]], [[17, 7, 8.0, 5.2], [8, 11, 4.0, 2.8]], [[15, 9, 6.0, 4.0], [24, 5, 3.6, 2.6], [6, 5, 3.0, 2.2]],
	][kind]
	for y in TILE:
		for x in TILE:
			var wx := x + index % 2 * TILE
			for stone: Array in stones:
				var offset := Vector2((wx - stone[0]) / stone[2], (y - stone[1]) / stone[3])
				var edge := pow(absf(offset.x), 2.5) + pow(absf(offset.y), 2.5)
				if edge < 1.0:
					var value := 0.45 - offset.y * 0.3 - offset.x * 0.1 + (_noise(wx, y, 307 + kind) - 0.5) * 0.16
					tile.set_pixel(x, y, rock_ramp[0] if edge > 0.8 and offset.y > 0.0 else _pick(rock_ramp, clampf(value, 0.18, 0.8)))
				elif edge < 1.6 and offset.y > 0.0 and tile.get_pixel(x, y).a == 0.0:
					tile.set_pixel(x, y, Color(soil_ramp[0], 0.7))
	return tile


static func _bank(index: int) -> Image:
	var tile := _blank()
	for x in TILE:
		var wx := index % PHASES * TILE + x
		var height := 2.0 + _smooth(wx, 0.0, Vector2(16, 1), 311) * 9.0 + _smooth(wx, 2.0, Vector2(4, 1), 313) * 3.0
		height -= maxf(0.0, 12.0 - _end_distance(x, index)) * 1.1
		var tuft := int(_noise(wx, 4, 317) * 4.0) if _noise(wx, 3, 331) > 0.6 else 0
		for i in mini(int(height) + tuft, TILE):
			var value := _smooth(wx, i, Vector2(4, 2), 337) * 0.6 + _noise(wx, i, 347) * 0.4
			tile.set_pixel(x, 15 - i, bank_ramp[3] if i >= int(height) - 1 and height > 1.0 else bank_ramp[int(value * 2.99)])
	return tile


static func _bank_base(index: int) -> Image:
	var tile := _blank()
	for y in TILE:
		for x in TILE:
			var wx := index * TILE + x
			tile.set_pixel(x, y, bank_ramp[int((_smooth(wx, y, Vector2(4, 2), 349) * 0.6 + _noise(wx, y, 353) * 0.4) * 2.2)])
	return tile


static func _plank_top(index: int) -> Image:
	var ramp := timber_ramp
	if _is_tree: # Ak dalın arkada kalan sırtı
		ramp = [rock_ramp[2], rock_ramp[3], rock_ramp[4], rock_ramp[5]]
	var tile := _blank()
	var left := index == 0 or index == 4
	var right := index == 3 or index == 4
	for y in range(10, TILE):
		for x in range(int(left) * (1 + (15 - y) / 2), TILE - int(right) * (1 + (15 - y) / 2)):
			var tone := 2 if _noise(x / 4, y, 359 + index) > 0.4 else 1
			if not _is_tree and (y == 12 or x == [10, 6, 12, 5, 8][index]):
				tone = 0
			tile.set_pixel(x, y, ramp[tone].darkened((15 - y) * 0.06))
	return tile
