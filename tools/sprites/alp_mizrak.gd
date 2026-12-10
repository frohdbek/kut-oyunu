extends "res://tools/sprites/alp.gd"
## Mızrak taşıyan alp. Yürüyüş ve diğer durumlar ortak; saldırılar düz dürtüştür, kol ve gövde ileri uzanır.

const Spear := preload("res://tools/sprites/spear.gd")


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	Spear.draw(canvas, hand, blade_direction(angle))


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		Spear.draw(canvas, p.dropped, blade_direction(88.0))


func animations() -> Dictionary:
	var result := super()
	result.merge(_attacks(), true)
	result.merge(_ride_attacks(), true)
	return result


func _attacks() -> Dictionary:
	var ready := pose({hip = Vector2(0, -18.5), lean = 6.0, near_foot = Vector2(-8, 0), far_foot = Vector2(8, 0)})
	# Geri çekilmiş kol: uç ileri bakar, el bele yakın.
	var drawn := pose({hip = Vector2(-2, -18), lean = -2.0, hand = Vector2(-5, 4), blade = 86.0, far_hand = Vector2(7, 3), sway = -1.0}, ready)
	# Uzanmış kol: gövde öne eğik, ön ayak ileride.
	var thrust := pose({hip = Vector2(4, -17), lean = 16.0, near_foot = Vector2(-10, 0), far_foot = Vector2(14, 0), hand = Vector2(11, -1), blade = 89.0, far_hand = Vector2(10, 1), sway = 4.0}, ready)
	var high := pose({hip = Vector2(0, -22), lean = 4.0, near_foot = Vector2(-8, -8), near_toe = 40.0, far_foot = Vector2(6, -10), hand = Vector2(-3, 2), blade = 100.0, far_hand = Vector2(6, 2), sway = 3.0})
	var low := pose({hip = Vector2(-1, -13), lean = 26.0, head = -6.0, near_foot = Vector2(-9, 0), far_foot = Vector2(10, 0), hand = Vector2(-4, 8), blade = 82.0, far_hand = Vector2(7, 6), sway = 2.0}, ready)
	return {
		light_1_windup = _clip([pose({hand = Vector2(0, 6), blade = 88.0}, ready), drawn]),
		light_1_active = _clip([pose({hip = Vector2(2, -17.5), lean = 10.0, hand = Vector2(9, 1)}, thrust), thrust]),
		light_1_recovery = _clip([thrust, pose({hip = Vector2(2, -18), lean = 10.0, hand = Vector2(6, 3), far_foot = Vector2(11, 0)}, thrust), pose({hand = Vector2(2, 6), blade = 90.0}, ready)]),
		light_2_windup = _clip([pose({hand = Vector2(-2, 1), blade = 80.0, lean = 0.0}, drawn)]),
		light_2_active = _clip([pose({hand = Vector2(10, -4), blade = 84.0}, thrust), pose({hand = Vector2(11, -4), blade = 84.0, lean = 14.0}, thrust)]),
		light_2_recovery = _clip([pose({hand = Vector2(11, -3), blade = 85.0}, thrust), pose({hand = Vector2(3, 4), blade = 88.0}, ready)]),
		light_3_windup = _clip([
			drawn,
			pose({hip = Vector2(-4, -17), lean = -8.0, hand = Vector2(-8, 2), blade = 84.0, far_hand = Vector2(5, 1), sway = -2.0}, drawn),
		]),
		light_3_active = _clip([
			pose({hip = Vector2(3, -16.5), lean = 20.0, far_foot = Vector2(16, 0), hand = Vector2(11, 0), blade = 90.0, sway = 6.0}, thrust),
			pose({hip = Vector2(3, -15.5), lean = 24.0, head = -5.0, far_foot = Vector2(17, 0), hand = Vector2(11, 1), blade = 92.0, sway = 6.0}, thrust),
		]),
		light_3_recovery = _clip([
			pose({hip = Vector2(3, -15.5), lean = 24.0, head = -5.0, far_foot = Vector2(17, 0), hand = Vector2(11, 2), blade = 93.0}, thrust),
			pose({hip = Vector2(3, -17), lean = 14.0, far_foot = Vector2(12, 0), hand = Vector2(8, 4), blade = 92.0}, thrust),
			pose({hand = Vector2(3, 6), blade = 90.0}, ready),
		]),
		heavy_windup = _clip([
			drawn,
			pose({hip = Vector2(-4, -17), lean = -10.0, hand = Vector2(-9, 1), blade = 82.0, far_hand = Vector2(4, 0), sway = -3.0}, drawn),
			pose({hip = Vector2(-5, -16.5), lean = -14.0, head = 4.0, hand = Vector2(-10, 0), blade = 80.0, far_hand = Vector2(3, -1), sway = -3.0}, drawn),
		]),
		heavy_active = _clip([
			pose({hip = Vector2(3, -16), lean = 22.0, near_foot = Vector2(-12, 0), far_foot = Vector2(17, 0), hand = Vector2(11, -1), blade = 88.0, far_hand = Vector2(11, 0), sway = 6.0}, thrust),
			pose({hip = Vector2(3, -15), lean = 26.0, head = -6.0, near_foot = Vector2(-12, 0), far_foot = Vector2(18, 0), hand = Vector2(11, 0), blade = 90.0, far_hand = Vector2(11, 1), sway = 6.0}, thrust),
		]),
		heavy_recovery = _clip([
			pose({hip = Vector2(3, -15), lean = 26.0, head = -6.0, near_foot = Vector2(-12, 0), far_foot = Vector2(18, 0), hand = Vector2(11, 2), blade = 92.0, sway = 3.0}, thrust),
			pose({hip = Vector2(4, -16.5), lean = 18.0, far_foot = Vector2(14, 0), hand = Vector2(8, 4), blade = 94.0}, thrust),
			pose({hand = Vector2(3, 6), blade = 92.0}, ready),
		]),
		air_windup = _clip([high, pose({hand = Vector2(-6, 0), blade = 104.0, lean = -4.0}, high)]),
		air_active = _clip([pose({hand = Vector2(11, 3), blade = 104.0, lean = 14.0, sway = 5.0}, high), pose({hand = Vector2(11, 4), blade = 106.0, lean = 18.0, head = -5.0, sway = 5.0}, high)]),
		air_recovery = _clip([
			pose({hip = Vector2(2, -15), lean = 20.0, far_foot = Vector2(12, 0), hand = Vector2(10, 4), blade = 100.0}, ready),
			pose({hand = Vector2(4, 6), blade = 95.0, lean = 10.0}, ready),
		]),
		dash_windup = _clip([pose({hip = Vector2(1, -17), lean = 12.0, hand = Vector2(-6, 3), blade = 86.0, sway = 4.0}, drawn)]),
		dash_active = _clip([
			pose({hip = Vector2(3, -16), lean = 24.0, near_foot = Vector2(-12, 0), near_toe = 30.0, far_foot = Vector2(17, -1), hand = Vector2(11, 0), blade = 90.0, sway = 7.0}, thrust),
			pose({hip = Vector2(3, -15), lean = 26.0, head = -6.0, near_foot = Vector2(-12, 0), far_foot = Vector2(18, 0), hand = Vector2(11, 1), blade = 90.0, sway = 6.0}, thrust),
		]),
		dash_recovery = _clip([
			pose({hip = Vector2(3, -15.5), lean = 22.0, far_foot = Vector2(16, 0), hand = Vector2(11, 2), blade = 92.0}, thrust),
			pose({hip = Vector2(2, -17.5), lean = 12.0, hand = Vector2(5, 5), blade = 92.0}, ready),
		]),
		roll_cut_windup = _clip([low]),
		roll_cut_active = _clip([
			pose({hip = Vector2(3, -14), lean = 20.0, far_foot = Vector2(13, 0), hand = Vector2(11, 3), blade = 80.0, sway = 4.0}, low),
			pose({hip = Vector2(3, -15), lean = 16.0, far_foot = Vector2(15, 0), hand = Vector2(11, 0), blade = 78.0, sway = 5.0}, low),
		]),
		roll_cut_recovery = _clip([
			pose({hip = Vector2(4, -16), lean = 12.0, far_foot = Vector2(13, 0), hand = Vector2(10, 2), blade = 84.0}, ready),
			pose({hand = Vector2(3, 6), blade = 90.0}, ready),
		]),
		execute_windup = _clip([
			drawn,
			pose({hip = Vector2(-3, -17.5), lean = -8.0, hand = Vector2(-8, -2), blade = 100.0, far_hand = Vector2(4, -2), sway = -2.0}, drawn),
			pose({hip = Vector2(-4, -17), lean = -12.0, head = 4.0, hand = Vector2(-9, -3), blade = 104.0, far_hand = Vector2(3, -3), sway = -3.0}, drawn),
		]),
		execute_active = _clip([
			pose({hip = Vector2(3, -16), lean = 24.0, far_foot = Vector2(17, 0), hand = Vector2(11, 2), blade = 100.0, far_hand = Vector2(11, 2), sway = 6.0}, thrust),
			pose({hip = Vector2(3, -14.5), lean = 30.0, head = -8.0, far_foot = Vector2(18, 0), hand = Vector2(11, 5), blade = 108.0, far_hand = Vector2(11, 5), sway = 6.0}, thrust),
		]),
		execute_recovery = _clip([
			pose({hip = Vector2(3, -14.5), lean = 30.0, head = -8.0, far_foot = Vector2(18, 0), hand = Vector2(11, 6), blade = 110.0, sway = 2.0}, thrust),
			pose({hip = Vector2(3, -17), lean = 14.0, far_foot = Vector2(12, 0), hand = Vector2(6, 5), blade = 100.0}, thrust),
			pose({hand = Vector2(3, 6), blade = 92.0}, ready),
		]),
	}


## Atlıyken mızrak kolun altına alınıp ileri saplanır.
func _ride_attacks() -> Dictionary:
	var seat := _seat()
	return {
		ride_windup = _clip([
			pose({lean = 4.0, hand = Vector2(-2, 3), blade = 95.0, far_hand = Vector2(9, 5)}, seat),
			pose({lean = -2.0, hand = Vector2(-5, 4), blade = 92.0, far_hand = Vector2(9, 4)}, seat),
		]),
		ride_active = _clip([
			pose({lean = 18.0, hand = Vector2(10, 2), blade = 96.0, far_hand = Vector2(9, 5), sway = 3.0}, seat),
			pose({lean = 22.0, head = -6.0, hand = Vector2(11, 3), blade = 100.0, far_hand = Vector2(9, 5), sway = 4.0}, seat),
		]),
		ride_recovery = _clip([
			pose({lean = 14.0, hand = Vector2(6, 5), blade = 105.0, far_hand = Vector2(9, 5)}, seat),
			seat,
		]),
	}


func _clip(frames: Array) -> Dictionary:
	return {fps = 10.0, loop = false, frames = frames}
