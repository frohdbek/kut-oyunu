extends RefCounted
## Tek bir animasyon karesi. Şekiller kenar yumuşatma olmadan, 4 tonlu paletle boyanır.
## Koordinatlar karakterin ayak ucuna göredir: (0, 0) yer, y yukarı doğru eksi.

const Palette := preload("res://tools/sprites/palette.gd")

const SIZE := Vector2i(96, 80)
const ORIGIN := Vector2(48, 76)
const LIGHT := Vector2(0.45, -0.89) ## Işık önden ve yukarıdan gelir
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

var image := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)


## İki ucu yuvarlak uzuv. Ton, yüzeyin ışığa bakışına göre seçilir.
func capsule(from: Vector2, to: Vector2, from_radius: float, to_radius: float, ramp: Array[Color]) -> void:
	merged([[from, to, from_radius, to_radius]], ramp, ramp[0])


## Birden çok kapsülü aralarında çizgi olmadan tek yüzey gibi boyar (hayvan gövdesi).
## capsules: [başlangıç, bitiş, başlangıç yarıçapı, bitiş yarıçapı] dizileri.
func merged(capsules: Array, ramp: Array[Color], edge: Color) -> void:
	var mask: Dictionary[Vector2i, Color] = {}
	var nearest: Dictionary[Vector2i, float] = {}
	for part: Array in capsules:
		var a: Vector2 = part[0] + ORIGIN
		var b: Vector2 = part[1] + ORIGIN
		var reach := Vector2.ONE * (maxf(part[2], part[3]) + 1.0)
		var axis := b - a
		for pixel in _pixels_between(a.min(b) - reach, a.max(b) + reach):
			var center := Vector2(pixel) + Vector2(0.5, 0.5)
			var t := clampf((center - a).dot(axis) / maxf(axis.length_squared(), 0.001), 0.0, 1.0)
			var normal := (center - a - axis * t) / lerpf(part[2], part[3], t)
			var distance := normal.length()
			if distance <= 1.0 and distance < nearest.get(pixel, INF):
				nearest[pixel] = distance
				mask[pixel] = _tone(ramp, normal.dot(LIGHT))
	paint(mask, edge)


func ellipse(center: Vector2, radius: Vector2, ramp: Array[Color]) -> void:
	var middle := center + ORIGIN
	var mask: Dictionary[Vector2i, Color] = {}
	for pixel in _pixels_between(middle - radius - Vector2.ONE, middle + radius + Vector2.ONE):
		var normal := (Vector2(pixel) + Vector2(0.5, 0.5) - middle) / radius
		if normal.length() <= 1.0:
			mask[pixel] = _tone(ramp, normal.dot(LIGHT))
	paint(mask, ramp[0])


## Kumaş ve gövde. Önü açık, arkası koyu tonlanır; folds kıvrım çizgilerinin sayısıdır.
func cloth(points: PackedVector2Array, ramp: Array[Color], folds := 0) -> void:
	var low := points[0]
	var high := points[0]
	for point in points:
		low = low.min(point)
		high = high.max(point)
	var rows: Dictionary[int, Vector2i] = {}
	var inside: Array[Vector2i] = []
	for pixel in _pixels_between(low + ORIGIN, high + ORIGIN):
		if not Geometry2D.is_point_in_polygon(Vector2(pixel) + Vector2(0.5, 0.5) - ORIGIN, points):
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
	var middle := (at + ORIGIN).floor() + Vector2(0.5, 0.5)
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
	var steps := ceili(from.distance_to(to) * 2.0) + 1
	for i in steps + 1:
		dot(from.lerp(to, float(i) / steps), color, only_over)


func dot(at: Vector2, color: Color, only_over := false) -> void:
	var pixel := Vector2i((at + ORIGIN).floor())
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
	var middle := pivot + ORIGIN
	image.fill(Color.TRANSPARENT)
	for y in SIZE.y:
		for x in SIZE.x:
			var from := (Vector2(x + 0.5, y + 0.5) - middle).rotated(-deg_to_rad(angle)) + middle
			var pixel := Vector2i(from.floor())
			if _has(pixel):
				image.set_pixel(x, y, source.get_pixelv(pixel))


## En alttaki pikseli yere oturtur.
func settle() -> void:
	var used := image.get_used_rect()
	var source: Image = image.duplicate()
	image.fill(Color.TRANSPARENT)
	image.blit_rect(source, used, Vector2i(used.position.x, int(ORIGIN.y) - used.size.y))


## Yere saplanan silah ucu zeminin önünde görünmesin.
func clip_below_ground() -> void:
	var ground := int(ORIGIN.y)
	image.fill_rect(Rect2i(0, ground, SIZE.x, SIZE.y - ground), Color.TRANSPARENT)


## Parçaları yukarı doğru savurarak siler (gölgelerin dağılması). amount 0–1.
func dissolve(amount: float, noise_seed: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = noise_seed
	var source: Image = image.duplicate()
	image.fill(Color.TRANSPARENT)
	for y in SIZE.y:
		for x in SIZE.x:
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
	for y in SIZE.y:
		for x in SIZE.x:
			if source.get_pixel(x, y).a > 0.0:
				continue
			for side in SIDES:
				var next := Vector2i(x, y) + side
				if _has(next) and source.get_pixelv(next).a > 0.0:
					image.set_pixel(x, y, color)
					break


func _tone(ramp: Array[Color], light: float) -> Color:
	return ramp[3 if light > 0.6 else 2 if light > -0.35 else 1]


func _has(pixel: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, SIZE).has_point(pixel)


func _pixels_between(low: Vector2, high: Vector2) -> Array[Vector2i]:
	var pixels: Array[Vector2i] = []
	for y in range(maxi(floori(low.y), 0), mini(ceili(high.y) + 1, SIZE.y)):
		for x in range(maxi(floori(low.x), 0), mini(ceili(high.x) + 1, SIZE.x)):
			pixels.append(Vector2i(x, y))
	return pixels
