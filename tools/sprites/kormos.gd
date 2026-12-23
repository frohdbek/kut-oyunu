extends "res://tools/environment/prop.gd"
## Körmös: savaşta ölmüş, aşı verilmemiş yiğidin ruhu. Yatay uçar; miğferi çatlak, yüzü kurukafa, gözleri kor.
## Bacakları yoktur, belden gerisi lime lime sancak gibi dalgalanır. Kırık kılıcını önünde tutar.

const CLOAK: Array[Color] = [Color("0b0e1e"), Color("1b2242"), Color("313c69"), Color("566299")]
const RAG: Array[Color] = [Color("230a14"), Color("4b1522"), Color("7c2430"), Color("a8403f")]
const BONE: Array[Color] = [Color("3b3b47"), Color("77788a"), Color("b3b5c0"), Color("e4e6e8")]
const HELM: Array[Color] = [Color("171a24"), Color("39404f"), Color("67707f"), Color("a4adb8")]
const GLOW: Array[Color] = [Color("ff9a2e"), Color("ffe29a")]


func _init() -> void:
	super()
	frame_size = Vector2i(160, 96)
	foot = Vector2(84, 88)
	is_lit = false
	glow_colors = GLOW.duplicate()
	rest = {wave = 0.0, tilt = -16.0, arm = 40.0, blade = -40.0, fade = 0.0, long = 1.0, jaw = 0.2, drop = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var chest := Vector2(4, -30.0 + p.drop)
	var back := chest + Vector2(-16, 0).rotated(deg_to_rad(p.tilt))
	var head := chest + Vector2(11, -9).rotated(deg_to_rad(p.tilt) * 0.5)
	# Gövdenin ardında dalgalanan parçalar
	for i in 6:
		var last := back + Vector2(2, -5.0 + i * 2.2)
		for step in 6:
			var t := (step + 1) / 6.0
			var next := back + Vector2(-(34.0 + 9.0 * noise(i, 7.0)) * t * p.long, -5.0 + i * 2.2).rotated(deg_to_rad(p.tilt * 0.8)) \
					+ Vector2(0, sin(p.wave * TAU - t * 5.0 + i * 0.7) * 5.0 * t + t * t * 5.0)
			canvas.capsule(last, next, 4.2 * (1.0 - t * 0.6), 4.2 * (1.0 - t * 0.9), RAG if i == 2 else CLOAK)
			last = next
	canvas.merged([[back, chest, 6.5, 8.5], [chest, head, 7.0, 4.0]], CLOAK, CLOAK[0])
	# Pul pul zırhtan kalanlar
	for i in 3:
		for j in 3:
			canvas.capsule(chest + Vector2(-7 + i * 5, -4 + j * 4), chest + Vector2(-5 + i * 5, -3 + j * 4), 1.7, 1.3, HELM)
	_head(canvas, head, p)
	_arm(canvas, chest + Vector2(3, 0), p)
	canvas.outline()


func _head(canvas: Canvas, at: Vector2, p: Dictionary) -> void:
	canvas.ellipse(at + Vector2(2, 1), Vector2(6.0, 5.6), BONE)
	canvas.capsule(at + Vector2(3, 5.0 + p.jaw * 4.0), at + Vector2(7, 5.0 + p.jaw * 4.0), 2.2, 1.6, BONE)
	for i in 3:
		canvas.line(at + Vector2(3 + i * 2, 4), at + Vector2(3 + i * 2, 5), BONE[0])
	for x: float in [2.0, 6.0]:
		canvas.ellipse(at + Vector2(x, 1), Vector2(1.8, 1.8), [CLOAK[0], CLOAK[0], CLOAK[0], CLOAK[0]] as Array[Color])
		if p.fade < 0.5:
			canvas.dot(at + Vector2(x, 1), GLOW[0])
			canvas.dot(at + Vector2(x + 1, 1), GLOW[1])
	# Sivri, yanı çatlak miğfer ve ensesindeki at kılı
	canvas.cloth(PackedVector2Array([at + Vector2(-6, 0), at + Vector2(-5, -6), at + Vector2(0, -13), at + Vector2(6, -6), at + Vector2(9, -1)]), HELM, 0)
	canvas.line(at + Vector2(0, -13), at + Vector2(0, -17), HELM[3])
	canvas.line(at + Vector2(2, -9), at + Vector2(4, -3), CLOAK[0])
	canvas.line(at + Vector2(-6, 0), at + Vector2(9, -1), HELM[3])
	for i in 4:
		var hair := at + Vector2(0, -16)
		canvas.line(hair, hair + Vector2(-9.0 - i * 3.0, 2.0 + i * 2.0 + sin(p.wave * TAU + i) * 2.0), RAG[2 if i % 2 else 1])


func _arm(canvas: Canvas, from: Vector2, p: Dictionary) -> void:
	var elbow := from + Vector2(9, 0).rotated(deg_to_rad(p.arm))
	var hand := elbow + Vector2(9, 0).rotated(deg_to_rad(p.arm * 0.4 + p.blade * 0.3))
	canvas.merged([[from, elbow, 3.8, 3.0]], CLOAK, CLOAK[0])
	canvas.merged([[elbow, hand, 2.0, 1.7]], BONE, BONE[0])
	var aim := Vector2.from_angle(deg_to_rad(p.blade))
	var side := aim.orthogonal()
	canvas.line(hand - side * 4.0, hand + side * 4.0, HELM[2])
	var last := hand
	for i in 6: # Eğri, ucu kırık kılıç
		var next := hand + aim * (4.0 * (i + 1)) + side * (i * i * 0.16)
		canvas.capsule(last, next, 1.7, 1.5, HELM)
		canvas.line(last, next, BONE[3])
		last = next
	canvas.dot(last + aim, RAG[3])


func _cycle(count: int, changes: Dictionary) -> Array:
	var frames := []
	for i in count:
		var frame := changes.duplicate()
		frame.wave = i / float(count)
		frames.append(pose(frame))
	return frames


func fills_between() -> bool:
	return true


func animations() -> Dictionary:
	var raised := {tilt = -34.0, arm = -80.0, blade = -150.0, jaw = 0.8}
	return {
		Idle = {fps = 7.0, loop = true, frames = _cycle(6, {})},
		Chase = {fps = 8.0, loop = true, frames = _cycle(6, {tilt = -8.0})},
		Chase_move = {fps = 9.0, loop = true, frames = _cycle(6, {tilt = -4.0, long = 1.15})},
		kormos_dalis_windup = {fps = 8.0, loop = false, frames = [pose({tilt = -26.0, arm = -30.0, blade = -90.0}), pose(raised), pose(raised.merged({wave = 0.3, tilt = -40.0}, true))]},
		kormos_dalis_active = {fps = 14.0, loop = true, frames = _cycle(4, {tilt = 6.0, arm = 4.0, blade = 2.0, long = 1.5, jaw = 1.0})},
		kormos_dalis_recovery = {fps = 8.0, loop = false, frames = [pose({tilt = 2.0, arm = 30.0, blade = 40.0, long = 1.2}), pose({tilt = -10.0, wave = 0.4})]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({tilt = -50.0, arm = -40.0, blade = -110.0, jaw = 1.0}), pose({tilt = -30.0})]},
		Stunned = {fps = 5.0, loop = true, frames = _cycle(4, {tilt = -40.0, drop = 12.0, arm = 80.0, blade = 80.0})},
		Dead = {fps = 12.0, loop = false, frames = [pose({tilt = -50.0, jaw = 1.0}), pose({tilt = -60.0, drop = 6.0, wave = 0.3}), pose({tilt = -70.0, drop = 12.0, fade = 1.0, wave = 0.6}), pose({tilt = -80.0, drop = 18.0, fade = 1.0, wave = 0.9})]},
	}
