extends "res://tools/sprites/rig.gd"
## Kutu çalınmışların ortak parçaları: yırtık pelerin ve etek, ince uzuvlar, diz çökme pozu.

const HEAD_ANCHOR := Vector2(5, 12)

var head_rows := []
var head_colors := {}
var head_anchor := HEAD_ANCHOR
var cloak_ramp := Palette.RAG
var tunic_ramp := Palette.SHADE
var shin_ramp := Palette.IRON
var foot_ramp := Palette.SHADE
var sleeve_ramp := Palette.SHADE


func _init() -> void:
	rest.merge({
		hip = Vector2(-2, -18.5), lean = 20.0, head = 4.0, near_foot = Vector2(-7, 0), far_foot = Vector2(5, 0),
		hand = Vector2(4, 12), far_hand = Vector2(6, 12), blade = 132.0,
	}, true)


func draw(canvas: Canvas, p: Dictionary) -> void:
	draw_behind(canvas, p)
	_cloak(canvas, p)
	_arm(canvas, p, "far_hand", Vector2(3.5, 2.5))
	_leg(canvas, p, "far")
	_leg(canvas, p, "near")
	_tunic(canvas, p)
	draw_torso(canvas, p)
	canvas.stamp(head_rows, head_colors, shoulder(p) + Vector2(1.5, -0.5).rotated(deg_to_rad(p.lean)),
			head_anchor, p.lean * 0.3 + p.head)
	draw_front(canvas, p)
	_arm(canvas, p, "hand", Vector2(-3.0, 2.0))


func draw_behind(_canvas: Canvas, _p: Dictionary) -> void:
	pass


func draw_torso(_canvas: Canvas, _p: Dictionary) -> void:
	pass


## Gövdenin önünde, silah tutan kolun arkasında kalanlar (kalkan gibi).
func draw_front(_canvas: Canvas, _p: Dictionary) -> void:
	pass


func draw_weapon(_canvas: Canvas, _hand: Vector2, _angle: float) -> void:
	pass


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		draw_weapon(canvas, p.dropped, 88.0)


func _cloak(canvas: Canvas, p: Dictionary) -> void:
	var top := shoulder(p)
	var sway: float = p.sway
	var tail: float = minf(p.hip.y + 14.0, -3.0)
	var points := PackedVector2Array([top + Vector2(2, -1), top + Vector2(-7, 2), p.hip + Vector2(-9 - sway * 0.5, 0)])
	# Yırtık etek ucu
	for i in 7:
		var x: float = p.hip.x - 13.0 - sway + i * 2.4
		points.append(Vector2(x, tail - (4.0 if i % 2 == 1 else 0.0) - (i % 3)))
	points.append(p.hip + Vector2(4, 0))
	canvas.cloth(points, cloak_ramp, 3)


func _leg(canvas: Canvas, p: Dictionary, side: String) -> void:
	var bend := knee(p, side)
	var foot := ankle(p, side)
	canvas.capsule(hip_joint(p, side), bend, 3.0, 2.3, tunic_ramp)
	canvas.capsule(bend, foot, 2.2, 1.8, shin_ramp)
	canvas.capsule(bend, bend, 2.4, 2.4, shin_ramp)
	canvas.capsule(foot + Vector2(0, 0.6), toe(p, side, 4.0), 1.9, 1.3, foot_ramp)


func _tunic(canvas: Canvas, p: Dictionary) -> void:
	var hip: Vector2 = p.hip
	var near := knee(p, "near")
	var far := knee(p, "far")
	var back: float = minf(minf(near.x, far.x), hip.x - 3.0) - 2.4
	var front: float = maxf(maxf(near.x, far.x), hip.x + 3.0) + 2.2
	var hem: float = maxf(near.y, far.y) + 1.0
	var points := PackedVector2Array([hip + Vector2(-5.0, -3), hip + Vector2(5.5, -3)])
	for i in 8:
		var x := lerpf(front, back, i / 7.0)
		points.append(Vector2(x, hem - (3.5 if i % 2 == 1 else 0.0) + (i % 3) * 0.5))
	canvas.cloth(points, tunic_ramp, 2)


func _arm(canvas: Canvas, p: Dictionary, key: String, offset: Vector2) -> void:
	var points := arm_points(p, key, offset)
	var start := points[0]
	var elbow := points[1]
	var hand := points[2]
	var armed: bool = key == "hand" and not p.get("no_blade", false)
	if armed:
		draw_weapon(canvas, hand, p.blade)
	canvas.capsule(start, elbow, 2.7, 2.1, sleeve_ramp)
	canvas.capsule(elbow, hand, 2.0, 1.7, cloak_ramp)
	canvas.capsule(hand, hand, 1.8, 1.8, Palette.ASH)
	if not armed:
		for spread: float in [-0.5, 0.2]:
			var finger := (hand - elbow).normalized().rotated(spread)
			canvas.line(hand + finger * 1.5, hand + finger * 3.6, Palette.ASH[2])


## Uzvun omuzdan ele kadar noktaları: omuz, dirsek, el.
func arm_points(p: Dictionary, key: String, offset: Vector2) -> Array[Vector2]:
	var start := shoulder(p) + offset
	var hand := reach(start, start + p[key], UPPER_ARM + FOREARM)
	return [start, joint(start, hand, UPPER_ARM, FOREARM, -1.0), hand]


func breathe(base: Dictionary, depth: float) -> Array:
	var frames := []
	for i in 4:
		var breath: float = [0.0, 0.5, 1.0, 0.5][i] * depth
		frames.append(pose({
			hip = base.hip + Vector2(0, breath * 0.8), lean = base.lean + breath * 3.0,
			far_hand = base.far_hand + Vector2(0, breath), blade = base.blade + breath * 3.0,
			sway = base.sway + sin(i * PI * 0.5) * 1.2, glow = 1.0 if i == 2 else 0.5,
		}, base))
	return frames


func knees() -> Dictionary:
	return pose({
		hip = Vector2(-3, -11.0), lean = 24.0, head = 18.0, near_foot = Vector2(-12, -1), near_toe = 60.0,
		far_foot = Vector2(-8, -1), far_toe = 60.0, hand = Vector2(5, 10), far_hand = Vector2(4, 12), grounded = true,
	})


## Parry sonrası: silahına yaslanmış, sallanıyor; kritik vuruşa açık.
func rocking(base: Dictionary) -> Array:
	var frames := []
	for i in 4:
		var rock: float = [0.0, 1.0, 2.0, 1.0][i]
		frames.append(pose({lean = base.lean - 2.0 + rock * 2.5, head = base.head - 2.0 + rock * 3.0,
				glow = 1.0 if i % 2 == 0 else 0.5}, base))
	return frames


## Ölüm: diz çöktüğü yerde öne yıkılırken toza dönüşür.
func crumble(base: Dictionary) -> Array:
	return [
		pose({dissolve = 0.12, glow = 1.0}, base),
		pose({lean = 34.0, dissolve = 0.32, glow = 1.0}, base),
		pose({lean = 42.0, dissolve = 0.55, glow = 1.0}, base),
		pose({lean = 48.0, dissolve = 0.78}, base),
		pose({lean = 50.0, dissolve = 0.93}, base),
	]


func fall_angle() -> float:
	return -86.0
