extends RefCounted
## Tek bir animasyon karesi. Şekiller kenar yumuşatma olmadan, 4 tonlu paletle boyanır.
## Koordinatlar karakterin ayak ucuna göredir: (0, 0) yer, y yukarı doğru eksi.

const Palette := preload("res://tools/sprites/palette.gd")

const LIGHT := Vector2(0.45, -0.89) ## Işık önden ve yukarıdan gelir
const BRUISE := Color(0.92, 0.9, 1.04)
const RAW := Color(1.12, 0.93, 0.86)
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var size: Vector2i
var origin: Vector2 ## Ayak noktasının kare içindeki yeri
var zoom: float ## Çizim ölçeği; pikseller büyütülmez, şekiller küçük veya büyük çizilir
var image: Image
var surfaces: Dictionary[Color, StringName] = {} ## Rampanın orta tonu → doku ("flesh", "scales", "hair", "bark"); boşsa düz boyanır


func _init(frame_size: Vector2i, foot: Vector2, scale := 1.0) -> void:
	size = frame_size
	origin = foot
	zoom = scale
	image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)


## İki ucu yuvarlak uzuv. Ton, yüzeyin ışığa bakışına göre seçilir.
func capsule(from: Vector2, to: Vector2, from_radius: float, to_radius: float, ramp: Array[Color]) -> void:
	merged([[from, to, from_radius, to_radius]], ramp, ramp[0])


## Birden çok kapsülü aralarında çizgi olmadan tek yüzey gibi boyar (hayvan gövdesi).
## capsules: [başlangıç, bitiş, başlangıç yarıçapı, bitiş yarıçapı] dizileri.
func merged(capsules: Array, ramp: Array[Color], edge: Color) -> void:
	var mask: Dictionary[Vector2i, Color] = {}
	var nearest: Dictionary[Vector2i, float] = {}
	for part: Array in capsules:
		var a := _place(part[0])
		var b := _place(part[1])
		var from_radius: float = part[2] * zoom
		var to_radius: float = part[3] * zoom
		var reach := Vector2.ONE * (maxf(from_radius, to_radius) + 1.0)
		var axis := b - a
		for pixel in _pixels_between(a.min(b) - reach, a.max(b) + reach):
			var center := Vector2(pixel) + Vector2(0.5, 0.5)
			var t := clampf((center - a).dot(axis) / maxf(axis.length_squared(), 0.001), 0.0, 1.0)
			var normal := (center - a - axis * t) / lerpf(from_radius, to_radius, t)
			var distance := normal.length()
			if distance <= 1.0 and distance < nearest.get(pixel, INF):
				nearest[pixel] = distance
				if surfaces.has(ramp[2]):
					var way := axis.normalized() if axis.length_squared() > 0.01 else Vector2.RIGHT
					mask[pixel] = _textured(ramp, normal.dot(LIGHT), (center - a).dot(way), (center - a).dot(way.orthogonal()), axis.length(), part[2] * 7.0 + part[3])
				else:
					mask[pixel] = _tone(ramp, normal.dot(LIGHT))
	paint(mask, edge)


func ellipse(center: Vector2, half_size: Vector2, ramp: Array[Color]) -> void:
	var middle := _place(center)
	var radius := half_size * zoom
	var mask: Dictionary[Vector2i, Color] = {}
	for pixel in _pixels_between(middle - radius - Vector2.ONE, middle + radius + Vector2.ONE):
		var normal := (Vector2(pixel) + Vector2(0.5, 0.5) - middle) / radius
		if normal.length() > 1.0:
			continue
		if surfaces.has(ramp[2]):
			mask[pixel] = _textured(ramp, normal.dot(LIGHT), normal.y * radius.y, normal.x * radius.x, 0.0, half_size.x * 3.0)
		else:
			mask[pixel] = _tone(ramp, normal.dot(LIGHT))
	paint(mask, ramp[0])


## Kumaş ve gövde. Önü açık, arkası koyu tonlanır; folds kıvrım çizgilerinin sayısıdır.
func cloth(shape: PackedVector2Array, ramp: Array[Color], folds := 0) -> void:
	var points := Transform2D(0.0, Vector2.ONE * zoom, 0.0, origin) * shape
	var low := points[0]
	var high := points[0]
	for point in points:
		low = low.min(point)
		high = high.max(point)
	var rows: Dictionary[int, Vector2i] = {}
	var inside: Array[Vector2i] = []
	for pixel in _pixels_between(low, high):
		if not Geometry2D.is_point_in_polygon(Vector2(pixel) + Vector2(0.5, 0.5), points):
			continue
		inside.append(pixel)
		var span: Vector2i = rows.get(pixel.y, Vector2i(pixel.x, pixel.x))
		rows[pixel.y] = Vector2i(mini(span.x, pixel.x), maxi(span.y, pixel.x))
	var mask: Dictionary[Vector2i, Color] = {}
	for pixel in inside:
		var span := rows[pixel.y]
		var across := (pixel.x - span.x + 0.5) / (span.y - span.x + 1.0)
		var tone := 1 if across < 0.3 else 3 if across > 0.82 else 2
		if folds > 0 and tone == 2 and fposmod(across * (folds + 1), 1.0) < 0.22:
			tone = 1
		mask[pixel] = ramp[tone]
	paint(mask, ramp[0])


## Elle çizilmiş parça. anchor: parçanın `at` noktasına oturan pikseli. Açı derecedir.
func stamp(rows: Array, colors: Dictionary, at: Vector2, anchor: Vector2, angle := 0.0) -> void:
	var turn := deg_to_rad(angle)
	var middle := _place(at).floor() + Vector2(0.5, 0.5)
	var reach := Vector2.ONE * (Vector2(str(rows[0]).length(), rows.size()).length() + 1.0)
	var mask: Dictionary[Vector2i, Color] = {}
	for pixel in _pixels_between(middle - reach, middle + reach):
		var local := (Vector2(pixel) + Vector2(0.5, 0.5) - middle).rotated(-turn) + anchor
		var cell := Vector2i(local.round())
		if cell.y < 0 or cell.y >= rows.size() or cell.x < 0 or cell.x >= str(rows[cell.y]).length():
			continue
		var key := str(rows[cell.y])[cell.x]
		if colors.has(key):
			mask[pixel] = colors[key]
	paint(mask, Palette.OUTLINE)


## Bir piksel kalınlığında çizgi; yalnızca dolu piksellerin üstüne de çizilebilir.
func line(from: Vector2, to: Vector2, color: Color, only_over := false) -> void:
	var steps := ceili(from.distance_to(to) * zoom * 2.0) + 1
	for i in steps + 1:
		dot(from.lerp(to, float(i) / steps), color, only_over)


func dot(at: Vector2, color: Color, only_over := false) -> void:
	var pixel := Vector2i(_place(at).floor())
	if _has(pixel) and (not only_over or image.get_pixelv(pixel).a > 0.0):
		image.set_pixelv(pixel, color)


## Boyar ve altta kalan parçalarla arasına koyu ayırma çizgisi çeker.
func paint(mask: Dictionary[Vector2i, Color], edge: Color) -> void:
	for pixel in mask:
		for side in SIDES:
			var next := pixel + side
			if not mask.has(next) and _has(next) and image.get_pixelv(next).a > 0.0:
				image.set_pixelv(next, edge)
	for pixel in mask:
		if _has(pixel):
			image.set_pixelv(pixel, mask[pixel])


## Tüm kareyi bir nokta etrafında döndürür (takla ve devrilme).
func rotate(pivot: Vector2, angle: float) -> void:
	var source: Image = image.duplicate()
	var middle := _place(pivot)
	image.fill(Color.TRANSPARENT)
	for y in size.y:
		for x in size.x:
			var from := (Vector2(x + 0.5, y + 0.5) - middle).rotated(-deg_to_rad(angle)) + middle
			var pixel := Vector2i(from.floor())
			if _has(pixel):
				image.set_pixel(x, y, source.get_pixelv(pixel))


## En alttaki pikseli yere oturtur.
func settle() -> void:
	var used := image.get_used_rect()
	var source: Image = image.duplicate()
	image.fill(Color.TRANSPARENT)
	image.blit_rect(source, used, Vector2i(used.position.x, int(origin.y) - used.size.y))


## Yere saplanan silah ucu zeminin önünde görünmesin.
func clip_below_ground() -> void:
	var ground := int(origin.y)
	image.fill_rect(Rect2i(0, ground, size.x, size.y - ground), Color.TRANSPARENT)


## Parçaları yukarı doğru savurarak siler (gölgelerin dağılması). amount 0–1.
func dissolve(amount: float, noise_seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = noise_seed
	var source: Image = image.duplicate()
	image.fill(Color.TRANSPARENT)
	for y in size.y:
		for x in size.x:
			var roll := random.randf()
			var drift := random.randf()
			var color := source.get_pixel(x, y)
			if color.a == 0.0:
				continue
			if roll > amount:
				image.set_pixel(x, y, color)
			elif drift < 0.35:
				var pixel := Vector2i(x - roundi(drift * 12.0 * amount), y - roundi(roll * 26.0))
				if _has(pixel):
					image.set_pixelv(pixel, color)


## Siluetin dışına tek piksellik koyu çerçeve.
func outline(color := Palette.OUTLINE) -> void:
	var source: Image = image.duplicate()
	for y in size.y:
		for x in size.x:
			if source.get_pixel(x, y).a > 0.0:
				continue
			for side in SIDES:
				var next := Vector2i(x, y) + side
				if _has(next) and source.get_pixelv(next).a > 0.0:
					image.set_pixel(x, y, color)
					break


func _place(point: Vector2) -> Vector2:
	return point * zoom + origin


func _tone(ramp: Array[Color], light: float) -> Color:
	return ramp[3 if light > 0.6 else 2 if light > -0.35 else 1]


## Dokulu yüzey: ışığın üstüne kas, kırışık, pul, kıl ya da kabuk biner; tonlar arasında ara renk kullanılır.
## along, across: uzvun ekseni boyunca ve ona dik uzaklık (px). Uzuvla birlikte döner.
func _textured(ramp: Array[Color], light: float, along: float, across: float, length: float, salt: float) -> Color:
	var value := 1.0 + (light + 0.75) * 1.05
	match surfaces[ramp[2]]:
		&"flesh":
			# Kas kütleleri, boyuna lifler, eklemde enine kırışıklar, damar ve siğil
			# Kütlelerin eğimi ışıklanır: her kasın üstü açık, altı koyudur.
			var bulge := grain(along / 15.0, across / 9.0, salt)
			value += light * 0.35 + (bulge - grain((along + 2.0) / 15.0, (across - 3.0) / 9.0, salt)) * 3.4
			value += (grain(along / 4.0, across / 3.6, salt + 3.0) - 0.5) * 0.7
			if length > 0.0:
				value += (grain(along / 16.0, across / 2.4, salt + 5.0) - 0.5) * 0.55
				var end := minf(along, length - along)
				if sin(along * 1.5 + sin(across * 0.3) * 1.6) > 0.55:
					value -= 0.8 * smoothstep(10.0, 2.0, absf(end)) * smoothstep(0.75, 0.2, light)
			if absf(grain(along / 11.0, across / 5.0, salt + 7.0) - 0.5) < 0.022:
				value -= 0.8
			var wart := _hash(floorf(along / 3.0), floorf(across / 3.0), salt + 11.0)
			if wart > 0.955:
				value += 0.9 if fposmod(across, 3.0) > 1.5 else -0.7
		&"scales":
			# Kiremit gibi dizili pullar: her birinin dibi gölgeli, sırtı ışıklı
			var row := floorf(along / 3.6)
			var cell := Vector2(fposmod(along, 3.6) / 3.6, fposmod(across + (2.1 if posmod(int(row), 2) else 0.0), 4.2) / 4.2 - 0.5)
			var edge := cell.x + cell.y * cell.y * 2.4
			value += -1.05 if edge > 0.94 or absf(cell.y) > 0.44 else 0.5 - cell.x * 0.75
			value += (grain(along / 10.0, across / 7.0, salt) - 0.5) * 1.1
		&"hair":
			value += (grain(along / 10.0, across / 1.3, salt) - 0.5) * 2.4
		&"bark":
			value += (grain(along / 12.0, across / 1.8, salt) - 0.5) * 1.9
			if _hash(floorf(along / 5.0), floorf(across / 4.0), salt) > 0.93:
				value -= 0.9
	value = roundf(clampf(value, 0.5, 3.0) * 2.0) * 0.5
	var color := ramp[int(value)].lerp(ramp[mini(int(value) + 1, 3)], value - floorf(value))
	if surfaces[ramp[2]] == &"flesh":
		# Çürük ve kan oturmuş lekeler: gri ten yer yer morarır, yer yer kızarır.
		var patch := grain(along / 17.0, across / 14.0, salt + 17.0) + (grain(along / 3.0, across / 3.0, salt + 19.0) - 0.5) * 0.3
		color = color * RAW.lerp(BRUISE, roundf(clampf(patch * 1.5 - 0.25, 0.0, 1.0) * 6.0) / 6.0)
	return color


## Yumuşak gürültü, 0–1.
func grain(x: float, y: float, salt: float) -> float:
	var cell := Vector2(floorf(x), floorf(y))
	var blend := Vector2(smoothstep(0.0, 1.0, x - cell.x), smoothstep(0.0, 1.0, y - cell.y))
	return lerpf(lerpf(_hash(cell.x, cell.y, salt), _hash(cell.x + 1.0, cell.y, salt), blend.x),
			lerpf(_hash(cell.x, cell.y + 1.0, salt), _hash(cell.x + 1.0, cell.y + 1.0, salt), blend.x), blend.y)


func _hash(x: float, y: float, salt: float) -> float:
	return fposmod(sin(x * 127.1 + y * 269.5 + salt * 31.17) * 43758.5453, 1.0)


func _has(pixel: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, size).has_point(pixel)


func _pixels_between(low: Vector2, high: Vector2) -> Array[Vector2i]:
	var pixels: Array[Vector2i] = []
	for y in range(maxi(floori(low.y), 0), mini(ceili(high.y) + 1, size.y)):
		for x in range(maxi(floori(low.x), 0), mini(ceili(high.x) + 1, size.x)):
			pixels.append(Vector2i(x, y))
	return pixels
