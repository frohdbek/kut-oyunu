extends "res://tools/sprites/rig.gd"
## Dört ayaklı kurt iskeleti. Renkler değişkendir; Kara Kurt ve Asena bundan türer.
## chest ve rump gövdenin uçları, head göğse göre başın yeri. Ayak sırası: ön/arka + yakın/uzak.

const HEAD := [
	"..wM...wM.......",
	"..wNM..wNM......",
	"..nNNM.nNNM.....",
	"..nNNNMMNNM.....",
	".nNNNNNNNMMM....",
	"nNNNNNNNeEMMMM..",
	"nNNNNNNNNMMMMMkk",
	"nNLLNNNNNNMMMMMk",
	".LLLLNNNNNNNNN..",
	"..LLLLLn........",
]
const JAW := [
	"LLNNNNNNNN.",
	".LLLNNNN...",
]
const HEAD_ANCHOR := Vector2(4, 7)
const FRONT_UPPER := 7.0
const FRONT_LOWER := 8.0
const BACK_THIGH := 7.5
const BACK_SHANK := 6.5
const PASTERN := 5.0

var fur_ramp := Palette.WOLF
var far_ramp: Array[Color] = [Palette.WOLF[0], Palette.WOLF[0], Palette.WOLF[1], Palette.WOLF[2]]
var eye_colors: Array[Color] = [Palette.GOLD[2], Palette.GOLD[3]]


func _init() -> void:
	rest = {
		chest = Vector2(9, -16), rump = Vector2(-10, -15.5), head = Vector2(8, -7), head_angle = 0.0, jaw = 0.0,
		front_near = Vector2(7, 0), front_far = Vector2(12, 0), back_near = Vector2(-13, 0), back_far = Vector2(-8, 0),
		tail = 120.0, bristle = 0.0,
	}


func draw(canvas: Canvas, p: Dictionary) -> void:
	_tail(canvas, p)
	_front_leg(canvas, p, "front_far", Vector2(1.5, 1), far_ramp, far_ramp[0])
	_back_leg(canvas, p, "back_far", Vector2(2.0, 1), far_ramp, far_ramp[0])
	_mane(canvas, p)
	_body(canvas, p)
	# Yakın bacaklar gövdeyle aynı kürktür; arada yalnızca yumuşak bir gölge kalır.
	_back_leg(canvas, p, "back_near", Vector2(-0.5, 1), fur_ramp, fur_ramp[1])
	_front_leg(canvas, p, "front_near", Vector2(-1.5, 2), fur_ramp, fur_ramp[1])
	_head(canvas, p)


## Sırt ve ense tüyleri; hırlarken dikilir. Gövdeden önce çizilir, yalnızca uçları görünür.
func _mane(canvas: Canvas, p: Dictionary) -> void:
	var chest: Vector2 = p.chest
	var rump: Vector2 = p.rump
	var nape: Vector2 = chest + p.head + Vector2(-3, -3)
	var tufts: Array[Vector2] = []
	for i in 6:
		tufts.append(rump.lerp(chest, i / 5.0) + Vector2(0, -lerpf(3.6, 5.6, i / 5.0)))
	for i in 3:
		tufts.append((chest + Vector2(0, -6)).lerp(nape, (i + 1) / 3.0))
	for i in tufts.size():
		var along := i / float(tufts.size() - 1)
		var length: float = 2.6 + (i % 2) * 1.2 + p.bristle * (0.5 + along)
		var root := tufts[i]
		canvas.cloth(PackedVector2Array([
			root + Vector2(3.0, 0.5), root + Vector2(-2.4, -length), root + Vector2(-2.6, 1.5),
		]), [fur_ramp[1], fur_ramp[1], fur_ramp[2], fur_ramp[3]])


func _body(canvas: Canvas, p: Dictionary) -> void:
	var chest: Vector2 = p.chest
	var rump: Vector2 = p.rump
	var loin := rump.lerp(chest, 0.5) + Vector2(0, -1.0)
	canvas.merged([
		[rump, loin, 4.8, 4.2], [loin, chest, 4.2, 6.4],
		[chest + Vector2(1, -1.5), chest + p.head + Vector2(0, 1), 5.6, 4.2],
	], fur_ramp, fur_ramp[0])
	# Göğüs altı tutamları ve kürk çizgileri
	for i in 3:
		canvas.line(chest + Vector2(-3 + i * 3, 5.6), chest + Vector2(-4 + i * 3, 7.4), fur_ramp[1])
	for stroke: Array in [[0.15, -1.5, 3], [0.4, 0.5, 1], [0.55, -2.5, 3], [0.72, 1.5, 1], [0.85, -2.0, 3], [1.0, 2.5, 1]]:
		var at := rump.lerp(chest, stroke[0]) + Vector2(0, stroke[1])
		canvas.line(at, at + Vector2(-2.2, 1.0), fur_ramp[stroke[2]], true)


func _head(canvas: Canvas, p: Dictionary) -> void:
	var at: Vector2 = p.chest + p.head
	var turn := deg_to_rad(p.head_angle)
	var colors := {
		w = fur_ramp[0], n = fur_ramp[1], N = fur_ramp[2], M = fur_ramp[3], L = fur_ramp[2].lerp(fur_ramp[3], 0.5),
		k = Palette.OUTLINE, e = eye_colors[0], E = eye_colors[1], t = Palette.BONE[3],
	}
	var hinge := at + Vector2(2.5, 1.5).rotated(turn)
	canvas.stamp(JAW, colors, hinge + Vector2(0, 0.5), Vector2.ZERO, p.head_angle + p.jaw)
	if p.jaw > 0.0:
		# Ağız içi ve alt dişler
		var lower := turn + deg_to_rad(p.jaw)
		canvas.line(hinge + Vector2(1, 0).rotated(turn), hinge + Vector2(6, 0).rotated((turn + lower) * 0.5), Palette.EMBER[1])
		for x: float in [4.0, 7.0]:
			canvas.dot(hinge + Vector2(x, -0.6).rotated(lower), Palette.BONE[3])
	canvas.stamp(HEAD, colors, at, HEAD_ANCHOR, p.head_angle)
	if p.jaw > 0.0:
		for x: float in [5.0, 7.0, 10.0]:
			canvas.dot(at + Vector2(x, 2.0).rotated(turn), Palette.BONE[3])
		canvas.dot(at + Vector2(9.0, 3.0).rotated(turn), Palette.BONE[2])


func _front_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color], edge: Color) -> void:
	var start: Vector2 = p.chest + offset
	var paw := reach(start, p[key] - Vector2(0, 1.6), FRONT_UPPER + FRONT_LOWER)
	var elbow := joint(start, paw, FRONT_UPPER, FRONT_LOWER, -1.0)
	canvas.merged([
		[start, elbow, 3.4, 1.9], [elbow, paw, 1.7, 1.1], [paw, paw + Vector2(2.0, 0.2), 1.5, 1.3],
	], ramp, edge)


func _back_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color], edge: Color) -> void:
	var start: Vector2 = p.rump + offset
	var paw := reach(start, p[key] - Vector2(0, 1.6), BACK_THIGH + BACK_SHANK + 2.0)
	var hock := reach(start, paw + Vector2(-2.8, -PASTERN), BACK_THIGH + BACK_SHANK)
	var bend := joint(start, hock, BACK_THIGH, BACK_SHANK, 1.0)
	canvas.merged([
		[start, bend, 4.0, 2.3], [bend, hock, 2.1, 1.3], [hock, paw, 1.2, 1.1], [paw, paw + Vector2(2.0, 0.2), 1.5, 1.3],
	], ramp, edge)


func _tail(canvas: Canvas, p: Dictionary) -> void:
	var root: Vector2 = p.rump + Vector2(-3.5, -2)
	var direction := Vector2.RIGHT.rotated(deg_to_rad(p.tail))
	var middle := root + direction * 6.0
	var tip := middle + direction.rotated(0.35) * 7.0
	canvas.merged([[root, middle, 1.6, 2.6], [middle, tip, 2.6, 0.7]], fur_ramp, fur_ramp[0])
	canvas.line(middle, tip - direction * 2.0, fur_ramp[1], true)


## Dörtnal: arka çift iter, gövde uzanır, ön çift karşılar.
func gallop(base: Dictionary, count: int, stride: float, lift: float, stance: float) -> Array:
	var frames := []
	for i in count:
		var phase := float(i) / count
		var stretch := cos(phase * TAU)
		var feet := {}
		for leg: Array in [["back_near", 0.0, -11.0], ["back_far", 0.1, -8.0], ["front_near", 0.5, 8.0], ["front_far", 0.6, 11.0]]:
			var foot := _foot(fposmod(phase - leg[1], 1.0), stride, lift, stance)
			feet[leg[0]] = Vector2(leg[2] + foot.x, foot.y)
		frames.append(pose(feet.merged({
			chest = base.chest + Vector2(-stretch * 1.2, sin(phase * TAU) * 1.6),
			rump = base.rump + Vector2(stretch * 1.2, -sin(phase * TAU) * 1.6),
			head = base.head + Vector2(0, -sin(phase * TAU) * 1.2),
			head_angle = base.head_angle + sin(phase * TAU) * 4.0,
			tail = base.tail + stretch * 10.0,
		}), base))
	return frames
