extends "res://tools/environment/prop.gd"
## Sıgıtçı: yuğda ağlayan kadının dinmeyen ruhu. Dimdik ve uzun; dizlerine inen ak saçı iki yana ayrılmış,
## yanakları bıçakla kesik, kanı göğsüne akmış. Ağıdı başlarken tırnaklarını yüzüne geçirir, sonra kollarını açıp haykırır.

const ROBE: Array[Color] = [Color("0c0a10"), Color("1d1822"), Color("352b38"), Color("55454f")]
const HAIR: Array[Color] = [Color("4a4c58"), Color("858793"), Color("bfc0c6"), Color("eeeeea")]
const SKIN: Array[Color] = [Color("565a68"), Color("8d92a0"), Color("c2c6cc"), Color("eceff0")]
const BLOOD: Array[Color] = [Color("5a0f16"), Color("a81c24")]
const GLOW: Array[Color] = [Color("ff5a4a"), Color("ffc2a8")]


func _init() -> void:
	super()
	frame_size = Vector2i(144, 128)
	foot = Vector2(72, 124)
	is_lit = false
	glow_colors = GLOW.duplicate()
	rest = {wave = 0.0, lean = 6.0, near = Vector2(5, 16), far = Vector2(9, 15), jaw = 0.3, spread = 0.0, fade = 0.0, drop = 0.0}


func draw(canvas: Canvas, p: Dictionary) -> void:
	var waist := Vector2(-1, -40.0 + p.drop)
	var chest := waist + Vector2(0, -22).rotated(deg_to_rad(p.lean))
	var head := chest + Vector2(2, -15).rotated(deg_to_rad(p.lean))
	var sway: float = sin(p.wave * TAU) * 2.0
	_hair(canvas, head, sway, p, -1.0)
	_arm(canvas, chest + Vector2(5, -4), p.far)
	# Yere değmeyen, eteği lime lime kaftan
	for i in 6:
		var x := -11.0 + i * 4.4
		var end := waist + Vector2(x * 1.35 + sway * 0.8, 30.0 + 7.0 * noise(i, 5.0))
		canvas.merged([[waist + Vector2(x * 0.5, 0), waist + Vector2(x, 18), 5.0, 4.0], [waist + Vector2(x, 18), end, 4.0, 0.6]], ROBE, ROBE[0])
	canvas.merged([[waist, chest, 6.0, 8.0], [chest, chest + Vector2(1, -7), 8.0, 3.4]], ROBE, ROBE[0])
	canvas.line(waist + Vector2(-6, 0), waist + Vector2(6, -1), BLOOD[0]) # Yas kuşağı
	canvas.line(waist + Vector2(4, 0), waist + Vector2(5, 13), BLOOD[0])
	for i in 3: # Kesik yanaktan göğse süzülen kan
		canvas.line(chest + Vector2(1 + i * 2, -7), chest + Vector2(1 + i * 2, -1 + i * 3), BLOOD[1])
	_face(canvas, head, p)
	_hair(canvas, head, sway, p, 1.0)
	_arm(canvas, chest + Vector2(-3, -3), p.near)
	canvas.outline()


func _face(canvas: Canvas, at: Vector2, p: Dictionary) -> void:
	var jaw: float = p.jaw
	canvas.ellipse(at + Vector2(1, -1), Vector2(6.0, 7.4), SKIN)
	canvas.capsule(at + Vector2(2, 5), at + Vector2(2.5, 7.0 + jaw * 6.0), 3.8, 2.4, SKIN)
	canvas.ellipse(at + Vector2(3, 4.0 + jaw * 2.4), Vector2(2.0, 1.0 + jaw * 4.0), [ROBE[0], ROBE[0], ROBE[0], ROBE[0]] as Array[Color])
	for x: float in [0.0, 5.0]:
		canvas.ellipse(at + Vector2(x, -2), Vector2(1.9, 2.4), [ROBE[0], ROBE[0], ROBE[0], ROBE[0]] as Array[Color])
		if p.fade < 0.5:
			canvas.dot(at + Vector2(x, -2), GLOW[0])
			canvas.dot(at + Vector2(x, -1), GLOW[1])
		for i in 3: # Yanağın üç kesiği
			canvas.line(at + Vector2(x - 1 + i, 1), at + Vector2(x - 2 + i, 5.0 + jaw * 2.0), BLOOD[1])


## Tepeden ayrılıp dize inen saç. side -1 arkadaki, 1 öndeki tutam.
func _hair(canvas: Canvas, head: Vector2, sway: float, p: Dictionary, side: float) -> void:
	var lift: float = p.spread * 16.0
	if side < 0.0:
		for i in 6:
			var root := head + Vector2(-5.0 + i, -6)
			var mid := root + Vector2(-7.0 - i * 0.6 - lift * 0.5, 22.0 - lift * 0.4)
			canvas.merged([[root, mid, 3.6, 3.0], [mid, mid + Vector2(-3.0 - lift + sway, 25.0 - i * 2.4 - lift), 3.0, 0.7]], HAIR, HAIR[0])
		return
	canvas.capsule(head + Vector2(-5, -5), head + Vector2(4, -8), 3.4, 2.4, HAIR)
	var front := head + Vector2(-5, -3)
	canvas.merged([[front, front + Vector2(-2.0 - lift * 0.3, 22), 3.0, 2.6], [front + Vector2(-2.0 - lift * 0.3, 22), front + Vector2(-1.0 - lift + sway, 46.0 - lift), 2.6, 0.6]], HAIR, HAIR[0])
	canvas.line(front + Vector2(0, 2), front + Vector2(-2.0 + sway * 0.4, 36.0 - lift), HAIR[3], true)
	var far := head + Vector2(6, -5)
	canvas.merged([[far, far + Vector2(3.0 + lift * 0.3, 15), 1.8, 1.8], [far + Vector2(3.0 + lift * 0.3, 15), far + Vector2(4.0 + lift + sway, 34.0 - lift * 0.8), 1.8, 0.6]], HAIR, HAIR[0])


func _arm(canvas: Canvas, from: Vector2, reach: Vector2) -> void:
	var hand := from + reach
	var elbow := from.lerp(hand, 0.5) + Vector2(-3, 6)
	canvas.merged([[from, elbow, 4.0, 3.4]], ROBE, ROBE[0])
	canvas.cloth(PackedVector2Array([elbow + Vector2(-3, -2), elbow + Vector2(3, -1), elbow + Vector2(4, 9), elbow + Vector2(-1, 14), elbow + Vector2(-4, 8)]), ROBE, 1)
	canvas.merged([[elbow, hand, 1.9, 1.5]], SKIN, SKIN[0])
	var aim := (hand - elbow).normalized()
	for i in 4:
		canvas.line(hand, hand + aim.rotated(deg_to_rad(-36.0 + i * 24.0)) * 5.5, SKIN[3 if i % 2 else 2])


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
	var claws := {near = Vector2(8, -12), far = Vector2(5, -11), lean = 14.0, jaw = 0.5}
	var cry := {near = Vector2(-14, -12), far = Vector2(20, -14), lean = -8.0, jaw = 1.0, spread = 1.0}
	return {
		Idle = {fps = 5.0, loop = true, frames = _cycle(6, {})},
		Chase = {fps = 6.0, loop = true, frames = _cycle(6, {lean = 2.0, jaw = 0.5})},
		Chase_move = {fps = 6.0, loop = true, frames = _cycle(6, {lean = 2.0, jaw = 0.5})},
		sigit_windup = {fps = 6.0, loop = false, frames = [pose({near = Vector2(8, 0), far = Vector2(7, 0), lean = 10.0}), pose(claws), pose(claws.merged({wave = 0.3, lean = 20.0, jaw = 0.7}, true)), pose(claws.merged({wave = 0.6, lean = 22.0}, true))]},
		sigit_active = {fps = 10.0, loop = true, frames = _cycle(4, cry)},
		sigit_recovery = {fps = 6.0, loop = false, frames = [pose({lean = 12.0, jaw = 0.6, spread = 0.4}), pose({lean = 16.0, jaw = 0.4, wave = 0.3})]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({lean = -14.0, jaw = 1.0, spread = 0.5}), pose({lean = -5.0, jaw = 0.6})]},
		Stunned = {fps = 5.0, loop = true, frames = _cycle(4, {lean = 34.0, drop = 10.0, jaw = 0.7})},
		Dead = {fps = 12.0, loop = false, frames = [pose(cry), pose(cry.merged({drop = 5.0, wave = 0.3}, true)), pose({lean = 24.0, drop = 14.0, fade = 1.0, jaw = 1.0, wave = 0.6}), pose({lean = 40.0, drop = 20.0, fade = 1.0, wave = 0.9})]},
	}
