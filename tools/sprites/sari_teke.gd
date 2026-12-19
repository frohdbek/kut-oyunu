extends "res://tools/sprites/kurt.gd"
## Sarı Albastı'nın teke kılığı: iri, sarı tüylü, geriye kıvrık koca boynuzlu. Gözleri Albastı'nın kızıl gözüdür.

const STRAW: Array[Color] = [Color("21160f"), Color("5a3f20"), Color("96733a"), Color("d6b878")]
const HORN: Array[Color] = [Color("1d1718"), Color("4a3f3a"), Color("85776a"), Color("c9bb9d")]


func _init() -> void:
	super()
	frame_size = Vector2i(160, 128)
	foot = Vector2(80, 122)
	zoom = 1.75
	fur_ramp = STRAW
	far_ramp = [STRAW[0], STRAW[0], STRAW[1], STRAW[2]]
	eye_colors = [Palette.EYE[0], Palette.EYE[1]]
	rest = pose({chest = Vector2(9, -17.5), rump = Vector2(-9, -17), head = Vector2(8, -9), head_angle = 14.0, tail = 215.0, horn = 0.0})


func _head(canvas: Canvas, p: Dictionary) -> void:
	var at: Vector2 = p.chest + p.head
	var turn := deg_to_rad(p.head_angle)
	_horn(canvas, at + Vector2(1.5, -5.0).rotated(turn), turn, [HORN[0], HORN[0], HORN[1], HORN[2]])
	# Sakal
	var chin := at + Vector2(5, 2.5).rotated(turn)
	canvas.cloth(PackedVector2Array([chin + Vector2(-2.5, 0), chin + Vector2(2.5, 0), chin + Vector2(0.0, 7.0)]), [fur_ramp[0], fur_ramp[1], fur_ramp[3], fur_ramp[3]])
	if p.jaw > 0.0:
		canvas.capsule(at + Vector2(2, 2.5).rotated(turn), at + Vector2(8, 2.5).rotated(turn + deg_to_rad(p.jaw)), 1.6, 1.1, fur_ramp)
	# Kafatası ve uzun burun
	canvas.merged([[at + Vector2(-1, -1).rotated(turn), at + Vector2(3, -0.5).rotated(turn), 4.2, 3.4],
			[at + Vector2(3, -0.5).rotated(turn), at + Vector2(9.5, 1.5).rotated(turn), 3.2, 2.0]], fur_ramp, fur_ramp[0])
	canvas.dot(at + Vector2(11, 0.5).rotated(turn), Palette.OUTLINE)
	canvas.dot(at + Vector2(10.6, 1.2).rotated(turn), Palette.OUTLINE)
	canvas.line(at + Vector2(7.5, 3).rotated(turn), at + Vector2(10.5, 2.8).rotated(turn), Palette.OUTLINE)
	for i in 3:
		canvas.dot(at + Vector2(3.0 + i * 0.6, -1.6).rotated(turn), eye_colors[1 if i == 1 else 0])
	canvas.line(at + Vector2(2.4, -2.6).rotated(turn), at + Vector2(5.0, -2.0).rotated(turn), Palette.OUTLINE)
	# Sarkık kulak
	canvas.capsule(at + Vector2(-2.5, -3).rotated(turn), at + Vector2(-6.5, -0.5).rotated(turn), 1.5, 0.8, fur_ramp)
	_horn(canvas, at + Vector2(-0.5, -5.0).rotated(turn), turn, HORN)


## Geriye kıvrılan, boğum boğum boynuz.
func _horn(canvas: Canvas, root: Vector2, turn: float, ramp: Array[Color]) -> void:
	var points: Array[Vector2] = []
	for step: Vector2 in [Vector2.ZERO, Vector2(-2.5, -5.5), Vector2(-7.0, -8.5), Vector2(-12.0, -8.0), Vector2(-15.0, -4.5), Vector2(-14.5, -0.5)]:
		points.append(root + step.rotated(turn))
	var parts := []
	for i in points.size() - 1:
		parts.append([points[i], points[i + 1], 2.5 - i * 0.4, 2.1 - i * 0.4])
	canvas.merged(parts, ramp, ramp[0])
	for i in points.size() - 1:
		var middle := points[i].lerp(points[i + 1], 0.5)
		var across := (points[i + 1] - points[i]).normalized().orthogonal() * 1.4
		canvas.line(middle - across, middle + across, ramp[1], true)


## Kısa, dik kuyruk.
func _tail(canvas: Canvas, p: Dictionary) -> void:
	var root: Vector2 = p.rump + Vector2(-3.5, -3)
	canvas.merged([[root, root + Vector2(5, 0).rotated(deg_to_rad(p.tail)), 1.8, 0.7]], fur_ramp, fur_ramp[0])


func _front_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color], edge: Color) -> void:
	super(canvas, p, key, offset, ramp, edge)
	_hoof(canvas, p[key])


func _back_leg(canvas: Canvas, p: Dictionary, key: String, offset: Vector2, ramp: Array[Color], edge: Color) -> void:
	super(canvas, p, key, offset, ramp, edge)
	_hoof(canvas, p[key])


func _hoof(canvas: Canvas, at: Vector2) -> void:
	canvas.cloth(PackedVector2Array([at + Vector2(-1.4, -2.6), at + Vector2(1.8, -2.6), at + Vector2(3.4, 0.4), at + Vector2(-1.6, 0.4)]), HORN)


func animations() -> Dictionary:
	var stand := pose({})
	var low := pose({chest = Vector2(10, -15), rump = Vector2(-9, -17.5), head = Vector2(10, -1), head_angle = 52.0, tail = 240.0, bristle = 1.5})
	var paw := pose({chest = Vector2(8, -14.5), head = Vector2(10, 0), front_near = Vector2(3, -3)}, low)
	var run := pose({chest = Vector2(9, -17.5), rump = Vector2(-9, -17.5), head = Vector2(10, -7), head_angle = 20.0, tail = 225.0})
	var ram := pose({chest = Vector2(11, -15), rump = Vector2(-9, -17.5), head = Vector2(10, -1), head_angle = 58.0, tail = 230.0, bristle = 2.0})
	var crouch := pose({chest = Vector2(5, -11), rump = Vector2(-11, -12), head = Vector2(9, -6), head_angle = 30.0, bristle = 2.0})
	var air := pose({chest = Vector2(10, -21), rump = Vector2(-8, -17), head = Vector2(9, -6), head_angle = 20.0, front_near = Vector2(17, -14), front_far = Vector2(20, -11),
			back_near = Vector2(-18, -2), back_far = Vector2(-15, 0)})
	var dive := pose({chest = Vector2(11, -15), rump = Vector2(-7, -21), head = Vector2(10, -1), head_angle = 66.0, front_near = Vector2(15, -3), front_far = Vector2(19, -2),
			back_near = Vector2(-18, -12), back_far = Vector2(-15, -10)})
	var struck := pose({chest = Vector2(6, -17), rump = Vector2(-11, -14), head = Vector2(4, -10), head_angle = -26.0, jaw = 26.0, front_near = Vector2(9, -4), tail = 190.0})
	var down := pose({chest = Vector2(8, -8), rump = Vector2(-10, -7), head = Vector2(9, -3), head_angle = 34.0, front_near = Vector2(17, 0), front_far = Vector2(20, 0),
			back_near = Vector2(-4, 0), back_far = Vector2(-1, 0), tail = 170.0})
	var dazed := []
	for i in 4:
		var sway: float = [0.0, 1.0, 0.0, -1.0][i]
		dazed.append(pose({chest = Vector2(8 + sway, -12.5), rump = Vector2(-10, -14), head = Vector2(8, -4), head_angle = 40.0 + sway * 10.0, jaw = 10.0}))
	return {
		Idle = {fps = 4.0, loop = true, frames = _breathing(stand)},
		Chase = {fps = 5.0, loop = true, frames = _breathing(pose({head_angle = 26.0, bristle = 1.0}))},
		Chase_move = {fps = 12.0, loop = true, frames = gallop(run, 8, 6.0, 4.0, 0.5)},
		charge_windup = {fps = 8.0, loop = false, frames = [low, paw, low, paw, pose({chest = Vector2(6, -13.5), rump = Vector2(-12, -15)}, low)]},
		charge_active = {fps = 18.0, loop = true, frames = gallop(ram, 8, 10.0, 6.0, 0.36)},
		charge_recovery = {fps = 8.0, loop = false, frames = [pose({chest = Vector2(9, -13)}, ram), low, stand]},
		hoof_windup = {fps = 8.0, loop = false, frames = [pose({head_angle = 22.0}), blend(stand, crouch, 0.6), crouch]},
		hoof_active = {fps = 8.0, loop = false, frames = [air, blend(air, dive, 0.5), dive]},
		hoof_recovery = {fps = 8.0, loop = false, frames = [pose({chest = Vector2(8, -11), head_angle = 44.0}, crouch), crouch, stand]},
		Shift = {fps = 9.0, loop = false, frames = [stand, pose({chest = Vector2(6, -21), front_near = Vector2(11, -10), front_far = Vector2(15, -13), head_angle = -16.0, jaw = 24.0}), crouch, stand]},
		Hurt = {fps = 8.0, loop = false, frames = [struck, pose({head_angle = 0.0}, struck), stand]},
		Stunned = {fps = 5.0, loop = true, frames = dazed},
		Dead = {fps = 10.0, loop = false, frames = [struck, blend(struck, down, 0.5), down, down, down]},
	}


func _breathing(base: Dictionary) -> Array:
	var frames := []
	for i in 4:
		var breath: float = [0.0, 0.5, 1.0, 0.5][i] * 0.7
		frames.append(pose({chest = base.chest + Vector2(0, breath), head = base.head + Vector2(0, breath * 0.6)}, base))
	return frames
