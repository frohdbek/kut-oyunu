extends "res://tools/sprites/rig.gd"
## Boz At: alp'in bozkırda bulduğu eyerli at. Kurt iskeletinin büyüğü; uzun bacak, uzun boyun, toynak.
## chest ve rump gövdenin uçları, neck göğse göre başın yeri. Ayak sırası: ön/arka + yakın/uzak.
## Binen alp ayrıca çizilir (alp.gd "Ride" satırları); eyerin üstü SADDLE yüksekliğindedir.

const SADDLE := -32.0 ## Eyerin üstü, ayak çizgisine göre; alp'in oturuşu buna göre çizilir
const HEAD := [
	"...kk.........",
	"..kNMk........",
	"..nNNMMk......",
	".nNNNNNMMk....",
	"nNNNeNNNNMMk..",
	"nNNNNNNNNNNMMk",
	".nNNNNNNNNNNNMk",
	"..nnNNNNNNNNNNk",
	"....nnnnNNNNoo",
	"........nnnoo.",
]
const HEAD_ANCHOR := Vector2(3, 6)
const FRONT_UPPER := 9.5
const FRONT_LOWER := 10.0
const BACK_THIGH := 9.5
const BACK_SHANK := 8.5
const HOCK := 7.0

var coat := Palette.ASH
var far_coat: Array[Color] = [Palette.ASH[0], Palette.ASH[0], Palette.ASH[1], Palette.ASH[2]]
var mane := Palette.HAIR


func _init() -> void:
	rest = {
		chest = Vector2(12, -24), rump = Vector2(-12, -25), neck = Vector2(9, -15), head_angle = 20.0,
		front_near = Vector2(10, 0), front_far = Vector2(15, 0), back_near = Vector2(-15, 0), back_far = Vector2(-10, 0),
		tail = 110.0, mane_flow = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	_front_leg(canvas, p, "front_far", Vector2(1.5, 1), far_coat, far_coat[0])
	_back_leg(canvas, p, "back_far", Vector2(2.5, 1), far_coat, far_coat[0])
	_tail(canvas, p)
	_body(canvas, p)
	_saddle(canvas, p)
	_back_leg(canvas, p, "back_near", Vector2(-0.5, 1), coat, coat[1])
	_front_leg(canvas, p, "front_near", Vector2(-1.5, 2), coat, coat[1])
	_neck(canvas, p)
	_head(canvas, p)


func _body(canvas: Canvas, p: Dictionary) -> void:
	var chest: Vector2 = p.chest
	var rump: Vector2 = p.rump
	var belly := rump.lerp(chest, 0.5) + Vector2(0, 1.5)
	canvas.merged([
		[rump, belly, 6.8, 6.6], [belly, chest, 6.6, 6.8],
	], coat, coat[0])
	# Kaburga ve sağrı gölgesi
	for i in 3:
		var at := rump.lerp(chest, 0.45 + i * 0.1) + Vector2(0, 2.5)
		canvas.line(at, at + Vector2(-1.5, 3.0), coat[1], true)
	canvas.line(rump + Vector2(2, -4), rump + Vector2(5, -5.5), coat[3], true)


## Kızıl keçe eyer örtüsü, üstünde deri eyer ve altın düğme.
func _saddle(canvas: Canvas, p: Dictionary) -> void:
	var middle: Vector2 = p.rump.lerp(p.chest, 0.52)
	var top := middle + Vector2(0, -6.5)
	canvas.cloth(PackedVector2Array([
		top + Vector2(-7, 0), top + Vector2(6, -0.5), top + Vector2(6.5, 7), top + Vector2(-7.5, 7.5),
	]), Palette.CRIMSON)
	canvas.line(top + Vector2(-7.5, 7.5), top + Vector2(6.5, 7), Palette.GOLD[2], true)
	canvas.capsule(top + Vector2(-5, -0.5), top + Vector2(4, -1), 1.8, 1.8, Palette.LEATHER)
	canvas.dot(top + Vector2(4.5, -2), Palette.LEATHER[3])
	canvas.dot(top + Vector2(0, 2), Palette.GOLD[3], true)
	# Üzengi kayışı
	canvas.line(top + Vector2(0, 1), top + Vector2(0.5, 11), Palette.LEATHER[1])
	canvas.line(top + Vector2(-1, 11), top + Vector2(2, 11), Palette.STEEL[2])


func _neck(canvas: Canvas, p: Dictionary) -> void:
	var chest: Vector2 = p.chest
	var head: Vector2 = chest + p.neck
	canvas.merged([[chest + Vector2(-2, -1), head + Vector2(-1, 2), 6.8, 4.4]], coat, coat[0])
	# Yele: boynun sırtından ince tutamlar halinde geriye ve aşağı dökülür.
	var along := (head - chest).normalized()
	var crest := along.orthogonal()
	if crest.y > 0.0:
		crest = -crest
	for i in 7:
		var t := i / 6.0
		var root := (head + Vector2(-1, 2)).lerp(chest + Vector2(-2, -1), t) + crest * lerpf(3.8, 6.0, t)
		var flow := Vector2(-2.0 - p.mane_flow, 2.2 + sin(t * 5.0 + p.mane_flow) * 0.8)
		canvas.capsule(root, root + flow, 1.2, 0.6, mane)
	canvas.capsule(head + Vector2(1, -4), head + Vector2(4, -3), 1.3, 0.7, mane)


func _head(canvas: Canvas, p: Dictionary) -> void:
	var at: Vector2 = p.chest + p.neck
	var colors := {
		n = coat[1], N = coat[2], M = coat[3], k = Palette.OUTLINE, e = Palette.OUTLINE, o = coat[1].darkened(0.3),
	}
	canvas.stamp(HEAD, colors, at, HEAD_ANCHOR, p.head_angle)
	# Gem ve dizgin
	var turn := deg_to_rad(p.head_angle)
	var bit := at + Vector2(10, 3).rotated(turn)
	canvas.dot(bit, Palette.STEEL[3], true)
	canvas.line(at + Vector2(4, -1).rotated(turn), bit, Palette.LEATHER[2], true)


func _front_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color], edge: Color) -> void:
	var start: Vector2 = p.chest + offset + Vector2(-2, 2)
	var hoof := reach(start, p[key] - Vector2(0, 1.5), FRONT_UPPER + FRONT_LOWER)
	var knee_at := joint(start, hoof, FRONT_UPPER, FRONT_LOWER, -1.0)
	canvas.merged([[start, knee_at, 3.6, 1.8], [knee_at, hoof, 1.6, 1.3]], ramp, edge)
	_hoof(canvas, hoof)


func _back_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color], edge: Color) -> void:
	var start: Vector2 = p.rump + offset + Vector2(1, 1)
	var hoof := reach(start, p[key] - Vector2(0, 1.5), BACK_THIGH + BACK_SHANK + HOCK - 3.0)
	var hock := reach(start, hoof + Vector2(-2.5, -HOCK), BACK_THIGH + BACK_SHANK)
	var stifle := joint(start, hock, BACK_THIGH, BACK_SHANK, 1.0)
	canvas.merged([[start, stifle, 4.8, 2.6], [stifle, hock, 2.4, 1.5], [hock, hoof, 1.4, 1.3]], ramp, edge)
	_hoof(canvas, hoof)


func _hoof(canvas: Canvas, at: Vector2) -> void:
	canvas.capsule(at + Vector2(-0.5, 0.2), at + Vector2(1.2, 0.6), 1.5, 1.3, Palette.LEATHER)


func _tail(canvas: Canvas, p: Dictionary) -> void:
	var root: Vector2 = p.rump + Vector2(-5.5, -4)
	var direction := Vector2.RIGHT.rotated(deg_to_rad(p.tail))
	var middle := root + direction * 7.0 + Vector2(-1, 0)
	var tip := middle + direction.rotated(0.25) * 10.0
	canvas.merged([[root, middle, 1.8, 2.8], [middle, tip, 2.8, 1.2]], mane, mane[0])
	canvas.line(middle, tip - direction * 2.0, mane[2], true)


func animations() -> Dictionary:
	var graze := pose({neck = Vector2(12, -2), head_angle = 75.0, front_near = Vector2(12, 0), tail = 100.0})
	return {
		Idle = {fps = 4.0, loop = true, frames = _breathing(rest)},
		Graze = {fps = 3.0, loop = true, frames = _breathing(graze)},
		Gallop = {fps = 14.0, loop = true, frames = gallop(pose({neck = Vector2(11, -13), head_angle = 30.0, tail = 160.0}), 8)},
		Jump = {fps = 8.0, loop = false, frames = [
			pose({chest = Vector2(12, -27), rump = Vector2(-12, -25), neck = Vector2(10, -14), head_angle = 15.0,
					front_near = Vector2(17, -12), front_far = Vector2(20, -10), back_near = Vector2(-20, -4), back_far = Vector2(-17, -3), tail = 170.0, mane_flow = 2.0}),
			pose({chest = Vector2(12, -26), rump = Vector2(-12, -26), neck = Vector2(11, -12), head_angle = 28.0,
					front_near = Vector2(15, -9), front_far = Vector2(18, -8), back_near = Vector2(-14, -9), back_far = Vector2(-11, -8), tail = 175.0, mane_flow = 2.5}),
		]},
		Rear = {fps = 8.0, loop = false, frames = [
			pose({chest = Vector2(11, -27), neck = Vector2(7, -16), head_angle = 0.0, front_near = Vector2(14, -5), tail = 130.0}),
			pose({chest = Vector2(8, -33), rump = Vector2(-12, -23), neck = Vector2(4, -16), head_angle = -20.0,
					front_near = Vector2(17, -16), front_far = Vector2(19, -13), back_near = Vector2(-10, 0), back_far = Vector2(-6, 0), tail = 140.0, mane_flow = 2.0}),
			pose({chest = Vector2(9, -31), rump = Vector2(-12, -24), neck = Vector2(5, -16), head_angle = -10.0,
					front_near = Vector2(16, -12), front_far = Vector2(18, -10), back_near = Vector2(-11, 0), back_far = Vector2(-7, 0), tail = 135.0, mane_flow = 1.0}),
			pose({chest = Vector2(11, -26), neck = Vector2(8, -15), head_angle = 15.0, tail = 120.0}),
		]},
	}


func _breathing(base: Dictionary) -> Array:
	var frames := []
	for i in 4:
		var breath: float = [0.0, 0.5, 1.0, 0.5][i] * 0.6
		frames.append(pose({
			chest = base.chest + Vector2(0, breath), neck = base.neck + Vector2(0, breath * 0.5),
			tail = base.tail + sin(i * PI * 0.5) * 8.0,
		}, base))
	return frames


## Dörtnal: arka çift iter, gövde uzanır, ön çift karşılar. Kare sayısı alp'in "Ride_move" satırıyla aynıdır.
func gallop(base: Dictionary, count: int) -> Array:
	var frames := []
	for i in count:
		var phase := float(i) / count
		var stretch := cos(phase * TAU)
		var feet := {}
		for leg: Array in [["back_near", 0.0, -14.0], ["back_far", 0.1, -11.0], ["front_near", 0.5, 11.0], ["front_far", 0.6, 14.0]]:
			var foot := _foot(fposmod(phase - leg[1], 1.0), 11.0, 8.0, 0.36)
			feet[leg[0]] = Vector2(leg[2] + foot.x, foot.y)
		frames.append(pose(feet.merged({
			chest = base.chest + Vector2(-stretch * 1.2, sin(phase * TAU) * 1.5),
			rump = base.rump + Vector2(stretch * 1.2, -sin(phase * TAU) * 1.5),
			neck = base.neck + Vector2(0, -sin(phase * TAU) * 1.2),
			head_angle = base.head_angle + sin(phase * TAU) * 5.0,
			tail = base.tail + stretch * 10.0,
			mane_flow = 1.5 + sin(phase * TAU),
		}), base))
	return frames
