extends "res://tools/environment/backdrop.gd"
## Ön plan: kameraya en yakın karaltılar. Ekranın altında kalır, ortası boştur ki dövüş örtülmesin.
## WIDE pikselde bir dikişsiz tekrar eder.

const WIDE := 1280
const OBA: Array[Color] = [Color("05060e"), Color("0a0b16")]
const FOREST: Array[Color] = [Color("03080a"), Color("081114")]
const TOMB: Array[Color] = [Color("04040a"), Color("0a0a13")]
const CAVE: Array[Color] = [Color("080504"), Color("150e09")]


static func images() -> Dictionary[String, Image]:
	return {
		oba_front = _steppe_front(), orman_front = _forest_front(),
		kurgan_front = _cave_front(TOMB, 3), kok_front = _cave_front(FOREST, 5),
		dag_front = _mountain_front(), magara_front = _cave_front(CAVE, 7),
	}


static func _empty() -> Image:
	return Image.create_empty(WIDE, SCREEN.y, false, Image.FORMAT_RGBA8)


static func _dot(image: Image, x: float, y: float, color: Color) -> void:
	if y >= 0.0 and y < SCREEN.y:
		image.set_pixel(posmod(floori(x), WIDE), int(y), color)


static func _edge(image: Image, height: float, ramp: Array[Color], salt: int) -> void:
	for x in WIDE:
		var swell := height + sin(x / float(WIDE) * TAU * 9.0 + salt) * height * 0.4 + sin(x / float(WIDE) * TAU * 23.0) * height * 0.25
		for i in int(maxf(swell + _noise(x, 1, salt) * 3.0, 0.0)):
			_dot(image, x, SCREEN.y - 1 - i, ramp[0])


static func _blade(image: Image, root: Vector2, height: float, bend: float, width: float, color: Color) -> void:
	for i in int(height):
		var t := i / height
		for x in int(ceilf(width * (1.0 - t))):
			_dot(image, root.x + bend * t * t + x, root.y - i, color)


static func _fern(image: Image, root: Vector2, size: float, color: Color, salt: int) -> void:
	for i in 8:
		var direction := Vector2.from_angle(lerpf(-2.8, -0.35, (i + _noise(i, salt, 3) * 0.6) / 7.6))
		var length := size * (0.65 + _noise(i, salt, 5) * 0.45)
		var at := root
		for step in int(length):
			direction = (direction + Vector2(0, 0.024)).normalized()
			at += direction
			_dot(image, at.x, at.y, color)
			_dot(image, at.x + 1, at.y, color)
			if step % 3 == 0 and step > 3:
				for side: float in [-1.0, 1.0]:
					for leaf in int((1.0 - step / length) * 6.0 + 1.5):
						var tip: Vector2 = at + direction.rotated(side * 1.15) * leaf
						_dot(image, tip.x, tip.y, color)
						_dot(image, tip.x, tip.y + 1, color)


static func _stone(image: Image, center: Vector2, radius: Vector2, ramp: Array[Color]) -> void:
	for y in range(int(center.y - radius.y), SCREEN.y):
		for x in range(int(center.x - radius.x), int(center.x + radius.x) + 1):
			var offset := Vector2(x - center.x, minf(y - center.y, 0.0)) / radius
			var inside := pow(absf(offset.x), 2.4) + pow(absf(offset.y), 2.4)
			if inside < 1.0:
				_dot(image, x, y, ramp[1] if inside > 0.74 and offset.y < -0.2 else ramp[0])


static func _steppe_front() -> Image:
	var image := _empty()
	_edge(image, 5.0, OBA, 2)
	for i in 150:
		# Ot öbek öbek durur; arada bakış açıktır.
		var x := _noise(i, 1, 21) * WIDE
		if sin(x / WIDE * TAU * 5.0 + 1.0) > -0.1:
			_blade(image, Vector2(x, 270), 14.0 + _noise(i, 2, 21) * 24.0, (_noise(i, 3, 21) - 0.35) * 26.0, 2.5, OBA[i % 2])
	for stone: Array in [[180, 26, 15], [214, 15, 9], [700, 32, 17], [1090, 22, 12]]:
		_stone(image, Vector2(stone[0], 270), Vector2(stone[1], stone[2]), OBA)
	# Savaştan kalanlar: eğik mızraklar ve kırık tekerlek
	for spear: Array in [[430, 46, 15], [452, 38, -9], [935, 50, -18]]:
		_blade(image, Vector2(spear[0], 270), spear[1], spear[2], 2.2, OBA[0])
	for i in 130:
		var turn := Vector2.from_angle(-i / 130.0 * PI)
		for thick in 4:
			_dot(image, 560 + turn.x * (27 - thick), 271 + turn.y * (27 - thick), OBA[int(thick == 0)])
	for spoke in 5:
		for i in 25:
			var at := Vector2(560, 271) + Vector2.from_angle(-PI * (spoke + 0.5) / 5.0) * i
			_dot(image, at.x, at.y, OBA[0])
			_dot(image, at.x + 1, at.y, OBA[0])
	return image


static func _forest_front() -> Image:
	var image := _empty()
	_edge(image, 6.0, FOREST, 4)
	for fern: Array in [[40, 38], [96, 30], [300, 34], [345, 42], [610, 36], [680, 28], [860, 42], [905, 34], [1130, 36], [1190, 30]]:
		_fern(image, Vector2(fern[0], 274), fern[1], FOREST[fern[1] / 2 % 2], fern[0])
	for stone: Array in [[200, 28, 14], [470, 20, 11], [770, 34, 15], [1040, 24, 13]]:
		_stone(image, Vector2(stone[0], 270), Vector2(stone[1], stone[2]), FOREST)
	# Üstten sarkan çam dalları; sol üstteki göstergelerin altına inmez.
	for branch: Array in [[250, 96], [640, 120], [1010, 86]]:
		for i in int(branch[1]):
			var t: float = i / float(branch[1])
			var y := 2.0 + sin(t * 2.2) * 12.0
			for thick in 1 + int(3.0 * (1.0 - t)):
				_dot(image, branch[0] + i, y + thick, FOREST[0])
			for needle in int((4.0 + _noise(i, branch[0], 31) * 15.0) * sin(t * PI)):
				_dot(image, branch[0] + i + needle * 0.25, y + needle, FOREST[int(_noise(i, 2, 33) > 0.7)])
	return image


static func _cave_front(ramp: Array[Color], salt: int) -> Image:
	var image := _empty()
	_edge(image, 5.0, ramp, salt)
	for i in 14:
		_stone(image, Vector2((i + _noise(i, 1, salt)) * WIDE / 14.0, 270), Vector2(16.0 + _noise(i, 2, salt) * 22.0, 8.0 + _noise(i, 3, salt) * 14.0), ramp)
	for i in 34:
		# Tavandan sarkanlar: mağarada sarkıt, öbür yeraltlarında kök
		var x := _noise(i, 4, salt) * WIDE
		if ramp == CAVE:
			var reach := 8.0 + pow(_noise(i, 5, salt), 2.0) * 46.0
			for y in int(reach):
				for thick in int((1.0 - y / reach) * (5.0 + reach * 0.16)):
					_dot(image, x + thick - (1.0 - y / reach) * 4.0, y, ramp[int(thick == 0)])
			continue
		var length := 6.0 + pow(_noise(i, 5, salt), 2.0) * 34.0
		for y in int(length):
			for thick in 1 + int((1.0 - y / length) * 2.5):
				_dot(image, x + sin(y * 0.16 + i) * 2.0 + thick, y, ramp[int(thick == 0 and i % 3 == 0)])
	return image


## Dağ eteği: kaya blokları ve kuru dikenler; ortası boş kalır.
static func _mountain_front() -> Image:
	var image := _empty()
	_edge(image, 5.0, CAVE, 6)
	for stone: Array in [[120, 34, 18], [160, 18, 10], [520, 28, 14], [830, 40, 20], [870, 20, 11], [1180, 26, 13]]:
		_stone(image, Vector2(stone[0], 270), Vector2(stone[1], stone[2]), CAVE)
	for i in 90:
		var x := _noise(i, 1, 61) * WIDE
		if sin(x / WIDE * TAU * 4.0 + 2.0) > 0.0:
			_blade(image, Vector2(x, 270), 8.0 + _noise(i, 2, 61) * 18.0, (_noise(i, 3, 61) - 0.5) * 18.0, 1.6, CAVE[i % 2])
	return image
