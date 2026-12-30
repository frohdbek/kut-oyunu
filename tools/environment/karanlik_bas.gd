extends "res://tools/environment/prop.gd"
## Yelbegen'in karanlıktaki başı (OT-214): karaltı, ama kaşı, çenesi, dişi ve boynuzları kenar ışığıyla seçilir.
## Shut: ağız kapalı, dişler dışarıda. Open, Wide: açılır. Bite: çene avın üstüne kapanmış. Sağa bakar,
## ayak noktası boynun başa girdiği yerdir; gözü DerinKaralti yakar.

const HIDE: Array[Color] = [Color("04080c"), Color("0c161b"), Color("16272d"), Color("2f4d53")]
const RIM := Color("6fa3a4") ## Ağaçların arasından sızan ışık
const HORN: Array[Color] = [Color("0a0d10"), Color("26302f"), Color("4d5b55"), Color("8c9c8e")]
const TOOTH := Color("cfd4bb")
const TOOTH_FAR := Color("7d8a7c")
const MAW: Array[Color] = [Color("090305"), Color("1d0709"), Color("350d0f"), Color("35100f")]


func _init() -> void:
	super()
	frame_size = Vector2i(84, 76)
	foot = Vector2(20, 40)
	rest = {wave = 0.0, airborne = true, gape = 0.0, hold = 0.0}


func animations() -> Dictionary:
	return {
		Shut = {fps = 1.0, loop = true, frames = [pose({gape = 0.0})]},
		Open = {fps = 1.0, loop = true, frames = [pose({gape = 20.0})]},
		Wide = {fps = 1.0, loop = true, frames = [pose({gape = 44.0})]},
		Bite = {fps = 1.0, loop = true, frames = [pose({gape = 17.0, hold = 1.0})]},
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var up := deg_to_rad(-p.gape * 0.45)
	var down := deg_to_rad(p.gape * 0.75)
	var hinge := Vector2(9, 2)
	var top := func(x: float, y: float) -> Vector2: return hinge + (Vector2(x, y) - hinge).rotated(up)
	var low := func(x: float, y: float) -> Vector2: return hinge + (Vector2(x, y) - hinge).rotated(down)
	# Ağzın içi
	if p.gape > 0.0:
		canvas.cloth(PackedVector2Array([hinge + Vector2(-2, -3), top.call(43, -1), low.call(38, 6), hinge + Vector2(-2, 5)]), MAW)
	# Geriye yatan boynuzlar ve yele dikenleri
	for i in 3:
		var root := Vector2(2 - i * 5, -11 + i * 3)
		canvas.merged([[root, root + Vector2(-9, -7 + i * 2), 3.2 - i * 0.4, 2.2], [root + Vector2(-9, -7 + i * 2), root + Vector2(-17, -8 + i * 4), 2.2, 0.5]], HORN, HORN[0])
	# Alt çene
	canvas.merged([[Vector2(-4, 6), hinge + Vector2(0, 5), 8.0, 7.0], [hinge + Vector2(0, 5), low.call(24, 8), 6.6, 4.8], [low.call(24, 8), low.call(38, 6), 4.8, 3.0]], HIDE, HIDE[0])
	for i in 6: # Alt dişler
		_tooth(canvas, low.call(17 + i * 4, 4.0), Vector2(0.12, -1).rotated(down), 5.6 if i in [1, 4] else 3.6, TOOTH if i % 2 else TOOTH_FAR)
	for i in 3: # Çene altı dikenleri
		var root: Vector2 = low.call(12 + i * 8, 11 - i)
		canvas.merged([[root, root + Vector2(-4, 5).rotated(down), 2.0, 0.4]], HORN, HORN[0])
	# Kafatası, kaş ve burun
	canvas.merged([
		[Vector2(-6, 0), Vector2(6, -5), 10.5, 11.0], [Vector2(6, -5), top.call(17, -7), 11.0, 8.6],
		[top.call(17, -7), top.call(32, -4), 8.0, 6.2], [top.call(32, -4), top.call(41, -4), 6.2, 5.0],
	], HIDE, HIDE[0])
	canvas.merged([[top.call(8, -13), top.call(22, -11), 3.6, 2.6], [top.call(22, -11), top.call(25, -8), 2.6, 1.2]], HIDE, HIDE[0]) # Kaş
	canvas.merged([[top.call(37, -9), top.call(40, -12), 2.4, 1.0]], HORN, HORN[0]) # Burun boynuzu
	canvas.ellipse(top.call(41, -5), Vector2(1.6, 1.2), [HIDE[0], HIDE[0], HIDE[0], HIDE[0]] as Array[Color])
	canvas.ellipse(top.call(16, -7), Vector2(4.6, 3.2), [HIDE[0], HIDE[0], HIDE[0], HIDE[0]] as Array[Color]) # Göz çukuru
	# Üst dişler: kapalı ağızda da dışarı taşar
	for i in 8:
		var long := i in [2, 6]
		_tooth(canvas, top.call(15 + i * 3.7, 2.2 - i * 0.2), Vector2(-0.1, 1).rotated(up), 8.0 if long else 4.4, TOOTH if i % 2 == 0 else TOOTH_FAR)
	# Kenar ışığı: tepeden vurur
	var last: Vector2 = Vector2(-8, -10)
	for at: Vector2 in [Vector2(0, -15), top.call(8, -16.4), top.call(20, -13.6), top.call(27, -10.6), top.call(36, -9.4)]:
		canvas.line(last, at, RIM, true)
		last = at
	for i in 12: # Pullar
		var at := Vector2(-9 + (i % 4) * 6 + (i / 4) * 2, -8 + (i / 4) * 5)
		canvas.line(at, at + Vector2(2.4, 1.4), HIDE[3], true)
		canvas.dot(at + Vector2(2.4, -0.6), HIDE[3], true)
	for i in 4:
		canvas.dot(top.call(27 + i * 3, -6 + i % 2 * 2), HIDE[3], true)


func _tooth(canvas: Canvas, root: Vector2, way: Vector2, length: float, color: Color) -> void:
	for i in int(length):
		var at := root + way * i
		canvas.dot(at, color)
		if i < length * 0.55:
			canvas.dot(at + Vector2(1, 0), color)
