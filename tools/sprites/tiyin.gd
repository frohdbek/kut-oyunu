extends "res://tools/environment/prop.gd"
## Kara Tiyin: sincap kılığına girmiş şeytan. Yıldırımın yaktığı kovuktan çıkar: kara kürkü kavruk, kulakları püsküllü,
## koca kuyruğunun ucu kor, gözleri köz. Karede kovuğun ağzından sarkan ya da kütüğün üstüne çıkan hâli çizilir;
## saklanırken yalnızca gözleri görünür (Idle).

const FUR: Array[Color] = [Color("0c090d"), Color("241a20"), Color("45303a"), Color("775060")]
const BELLY: Array[Color] = [Color("2c1713"), Color("5d2c1c"), Color("94492a"), Color("c67a44")]
const EYE: Array[Color] = [Color("ee7a22"), Color("ffc95c"), Color("ffc95c"), Color("fff2c4")]


func _init() -> void:
	super()
	frame_size = Vector2i(96, 96)
	foot = Vector2(46, 90)
	zoom = 1.0
	glow_colors = [EYE[1], EYE[0]]
	rest = {out = 1.0, body = Vector2(0, -38), lean = 0.0, head = Vector2(7, -12), hand = Vector2(9, 2), far_hand = Vector2(10, 4), tail = 0.0, gape = 0.0,
		cone = 0.0, blink = 0.0, wave = 0.0, limp = 0.0, airborne = true}


func fills_between() -> bool:
	return true


func draw(canvas: Canvas, p: Dictionary) -> void:
	if p.out < 0.5: # Karanlıktan bakan iki köz
		if p.blink < 0.5:
			for x: float in [-3.0, 4.0]:
				canvas.ellipse(Vector2(x + p.lean, -21), Vector2(2.0, 1.4), EYE)
		return
	var lean := deg_to_rad(p.lean)
	var hip: Vector2 = p.body
	var chest: Vector2 = hip + Vector2(3, -9).rotated(lean)
	var head: Vector2 = hip + p.head
	# Kuyruk: arkadan yükselip başın üstüne kıvrılan alev
	var at := hip + Vector2(-5, 3)
	var parts := []
	for i in 9:
		var t := i / 8.0
		var way := deg_to_rad(200.0 + t * 128.0 + p.tail * t + sin((p.wave - t * 0.6) * TAU) * 13.0 * t - p.limp * 90.0 * t)
		var next := at + Vector2.from_angle(way) * 5.6
		parts.append([at, next, 3.2 + sin(t * PI) * 5.2, 3.2 + sin(minf(t + 0.125, 1.0) * PI) * 5.2])
		at = next
	canvas.merged(parts, FUR, FUR[0])
	for i in range(1, 9):
		var side: Vector2 = (parts[i][1] - parts[i][0]).orthogonal().normalized()
		for s: float in [-1.0, 1.0]: # Tüyün tel tel kıyısı
			var root: Vector2 = parts[i][0] + side * s * parts[i][2] * 0.6
			canvas.capsule(root, root + side * s * 4.2 + (parts[i][1] - parts[i][0]) * 0.9, 1.7, 0.4, FUR)
	canvas.capsule(parts[7][0], at, 3.0, 1.2, EMBER)
	canvas.dot(at, WHITE_HOT)
	_arm(canvas, chest + Vector2(3, 1), hip + p.far_hand, p, false)
	canvas.merged([[hip + Vector2(-1, 3), chest, 8.0, 6.0], [chest, head, 5.4, 5.0]], FUR, FUR[0])
	canvas.merged([[hip + Vector2(3, 3), chest + Vector2(2.4, 1), 4.4, 3.2]], BELLY, BELLY[1])
	canvas.capsule(hip + Vector2(-2, 5), hip + Vector2(6, 9), 4.2, 2.4, FUR) # But
	# Baş
	for ear: Array in [[-3.4, 0.8], [1.2, 1.0]]:
		var root: Vector2 = head + Vector2(ear[0], -4)
		canvas.capsule(root, root + Vector2(-2.4, -7.0).rotated(p.limp * -0.6), 2.4, 0.7, FUR)
		canvas.line(root + Vector2(-2.2, -7.0), root + Vector2(-4.4, -10.5), FUR[3])
	canvas.merged([[head, head + Vector2(6, 1.6), 6.4, 3.4]], FUR, FUR[0])
	canvas.ellipse(head + Vector2(3.4, 3.2), Vector2(4.0, 2.2), BELLY)
	if p.gape > 0.2:
		canvas.capsule(head + Vector2(5, 4), head + Vector2(8, 5 + p.gape * 3.0), 1.9, 1.1, BELLY)
		canvas.line(head + Vector2(7.4, 3.4), head + Vector2(7.6, 6.4), Palette.BONE[3])
		canvas.line(head + Vector2(8.8, 3.4), head + Vector2(8.8, 6.0), Palette.BONE[3])
	canvas.dot(head + Vector2(10, 1), FUR[0])
	if p.limp < 0.5:
		canvas.ellipse(head + Vector2(3.0, -0.8), Vector2(2.1, 1.7), EYE)
	else:
		canvas.line(head + Vector2(1.4, -1), head + Vector2(5, 0), FUR[3])
	_arm(canvas, chest + Vector2(0, 2), hip + p.hand, p, true)


func _arm(canvas: Canvas, from: Vector2, to: Vector2, p: Dictionary, is_near: bool) -> void:
	var elbow := joint(from, to, 6.5, 6.5, -1.0)
	canvas.capsule(from, elbow, 2.6, 2.0, FUR)
	canvas.capsule(elbow, to, 2.0, 1.6, FUR)
	for i in 3:
		canvas.line(to, to + Vector2(2.6, -1.6 + i * 1.6), Palette.BONE[2])
	if is_near and p.cone > 0.5:
		cone(canvas, to + Vector2(2, -3), p.wave)


## Kor kozalak: pul pul, aralarından ateş sızar.
func cone(canvas: Canvas, at: Vector2, wave: float) -> void:
	canvas.ellipse(at, Vector2(4.6, 5.4), EMBER)
	for row in 4:
		for i in 3:
			var spot := at + Vector2(-3.0 + i * 3.0 + (row % 2) * 1.4 - 0.7, -3.8 + row * 2.5)
			canvas.line(spot + Vector2(-1, 0), spot + Vector2(0.6, 0.9), TIMBER[1 + int(noise(i + row * 3.0, floorf(wave * 4.0)) > 0.5)], true)


func animations() -> Dictionary:
	var hidden := []
	for i in 8:
		hidden.append(pose({out = 0.0, lean = 1.0 if i > 4 else -1.0, blink = float(i == 3)}))
	var peek := pose({body = Vector2(2, -30), lean = 12.0, head = Vector2(9, -9)})
	var perch := []
	for i in 6:
		var t := i / 6.0
		perch.append(pose({wave = t, body = Vector2(0, -38 + sin(t * TAU) * 0.6), gape = float(i % 2) * 0.6}))
	var reach_back := pose({hand = Vector2(-9, -13), lean = -14.0, head = Vector2(5, -13), tail = -16.0, cone = 1.0, gape = 0.4})
	var hold := pose({hand = Vector2(-11, -17), lean = -20.0, head = Vector2(4, -13), tail = -24.0, cone = 1.0, gape = 0.9, wave = 0.4})
	var thrown := pose({hand = Vector2(15, -3), far_hand = Vector2(6, 6), lean = 20.0, head = Vector2(11, -10), tail = 26.0, gape = 1.0})
	var limp := pose({body = Vector2(3, -8), lean = 74.0, head = Vector2(13, -1), hand = Vector2(12, 6), far_hand = Vector2(15, 5), tail = -40.0, limp = 1.0, gape = 0.5})
	return {
		Idle = {fps = 3.0, loop = true, frames = hidden},
		Chase = {fps = 8.0, loop = true, frames = hidden},
		throw_windup = {fps = 10.0, loop = false, frames = [peek, pose({cone = 1.0, hand = Vector2(8, -2)}), reach_back, hold, hold]},
		throw_active = {fps = 14.0, loop = false, frames = [blend(hold, thrown, 0.6), thrown]},
		throw_recovery = {fps = 8.0, loop = false, frames = [thrown] + perch + perch.slice(0, 3) + [peek]},
		Hurt = {fps = 10.0, loop = false, frames = [pose({lean = -30.0, head = Vector2(1, -13), hand = Vector2(8, -9), gape = 1.0, tail = -30.0}), pose({})]},
		Stunned = {fps = 5.0, loop = true, frames = [limp, pose({wave = 0.5, head = Vector2(13, -2)}, limp)]},
		Dead = {fps = 9.0, loop = false, frames = [pose({lean = -30.0, head = Vector2(1, -13), gape = 1.0}), pose({body = Vector2(2, -18)}, limp), limp]},
	}
