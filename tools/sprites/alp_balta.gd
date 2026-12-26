extends "res://tools/sprites/alp_govde.gd"
## Balta taşıyan alp. Yürüyüş ve diğer durumlar ortak; saldırılar daha ağır, gövdeyle birlikte savrulur.
## Pozda edge = -1 baltanın ağzını ters çevirir (aşağıdan yukarı vuruş).

const Axe := preload("res://tools/sprites/axe.gd")


func draw(canvas: Canvas, p: Dictionary) -> void:
	canvas.set_meta(&"edge", p.get("edge", 1.0)) # Kareler aynı anda, ayrı iplerde çizilir: yön betikte değil tuvalde durur
	super(canvas, p)


func finish(canvas: Canvas, p: Dictionary) -> void:
	canvas.set_meta(&"edge", -1.0) # Düşen baltanın ağzı toprağa gömülmesin.
	super(canvas, p)


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	Axe.draw(canvas, hand, blade_direction(angle), canvas.get_meta(&"edge", 1.0))


func add_moves(result: Dictionary) -> void:
	result.merge(_attacks(), true)


func _attacks() -> Dictionary:
	var ready := pose({hip = Vector2(0, -18), lean = 10.0, near_foot = Vector2(-9, 0), far_foot = Vector2(8, 0)})
	var raised := pose({hip = Vector2(-4, -17), lean = -13.0, hand = Vector2(-6, -11), blade = -62.0, far_hand = Vector2(0, -9), sway = -2.0}, ready)
	var planted := pose({hip = Vector2(6, -13.5), lean = 34.0, head = -10.0, near_foot = Vector2(-11, 0), far_foot = Vector2(16, 0), hand = Vector2(9, 10), blade = 116.0, far_hand = Vector2(5, 10), sway = 4.0}, ready)
	var low := pose({hip = Vector2(-3, -15), lean = 18.0, head = -8.0, hand = Vector2(-10, 8), blade = 238.0, far_hand = Vector2(9, 5), edge = -1.0, sway = -2.0}, ready)
	var aloft := pose({hip = Vector2(0, -22), lean = -16.0, near_foot = Vector2(-9, -8), near_toe = 40.0, far_foot = Vector2(6, -10), hand = Vector2(-5, -12), blade = -55.0, far_hand = Vector2(-1, -10), sway = 4.0})
	return {
		light_1_windup = _clip([
			pose({lean = 2.0, hand = Vector2(4, 1), blade = 30.0, far_hand = Vector2(6, 6)}, ready),
			pose({hip = Vector2(-2, -17.5), lean = -6.0, hand = Vector2(-2, -11), blade = -25.0, far_hand = Vector2(5, -2)}, ready),
			raised,
		]),
		light_1_active = _clip([
			pose({hip = Vector2(3, -17), lean = 16.0, far_foot = Vector2(13, 0), hand = Vector2(12, -5), blade = 58.0, far_hand = Vector2(7, 2), sway = 4.0}, ready),
			pose({hip = Vector2(4, -16), lean = 24.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(11, 6), blade = 108.0, far_hand = Vector2(4, 8), sway = 4.0}, ready),
		]),
		light_1_recovery = _clip([
			pose({hip = Vector2(4, -15.5), lean = 27.0, head = -6.0, far_foot = Vector2(14, 0), hand = Vector2(7, 11), blade = 134.0, far_hand = Vector2(3, 10), sway = 2.0}, ready),
			pose({hip = Vector2(4, -16), lean = 23.0, head = -4.0, far_foot = Vector2(13, 0), hand = Vector2(4, 12), blade = 148.0, far_hand = Vector2(3, 11)}, ready),
			pose({hip = Vector2(1, -18.5), lean = 10.0, hand = Vector2(5, 11), blade = 128.0}, ready),
		]),
		light_2_windup = _clip([
			pose({hip = Vector2(1, -17), lean = 18.0, hand = Vector2(0, 12), blade = 185.0, edge = -1.0}, ready),
			low,
			pose({hip = Vector2(-5, -14), hand = Vector2(-12, 5), blade = 250.0}, low),
		]),
		light_2_active = _clip([
			pose({hip = Vector2(3, -15.5), lean = 16.0, far_foot = Vector2(14, 0), hand = Vector2(12, 6), blade = 104.0, far_hand = Vector2(-5, 7), edge = -1.0, sway = 5.0}, ready),
			pose({hip = Vector2(5, -18), lean = 0.0, near_toe = 25.0, far_foot = Vector2(14, 0), hand = Vector2(10, -9), blade = 32.0, far_hand = Vector2(-9, 5), edge = -1.0, sway = 6.0}, ready),
		]),
		light_2_recovery = _clip([
			pose({hip = Vector2(5, -18.5), lean = -9.0, head = -4.0, far_foot = Vector2(13, 0), hand = Vector2(1, -13), blade = -20.0, far_hand = Vector2(-7, 7), edge = -1.0, sway = 3.0}, ready),
			pose({hip = Vector2(4, -18), lean = -6.0, far_foot = Vector2(12, 0), hand = Vector2(2, -12), blade = -8.0, far_hand = Vector2(-3, 9), edge = -1.0}, ready),
			pose({hip = Vector2(2, -18), lean = 0.0, hand = Vector2(7, -5), blade = 38.0, far_hand = Vector2(1, 10)}, ready), # Bilek tepede döner: ağız yeniden öne bakar
			pose({hip = Vector2(1, -18.5), lean = 6.0, hand = Vector2(8, 6), blade = 90.0, far_hand = Vector2(3, 11)}, ready),
		]),
		heavy_windup = _clip([
			pose({hip = Vector2(-1, -17), lean = 8.0, hand = Vector2(3, 10), blade = 150.0, far_hand = Vector2(5, 9)}, ready),
			pose({hip = Vector2(-3, -16), lean = -2.0, hand = Vector2(-9, 5), blade = 245.0, far_hand = Vector2(6, 5)}, ready),
			pose({hip = Vector2(-4, -16.5), lean = -12.0, hand = Vector2(-9, -7), blade = 285.0, far_hand = Vector2(1, -8)}, ready),
			pose({hip = Vector2(-5, -15.5), lean = -17.0, hand = Vector2(-4, -12), blade = -70.0, far_hand = Vector2(-2, -11), sway = -3.0}, ready),
		]),
		heavy_active = _clip([
			pose({hip = Vector2(4, -19), lean = 12.0, near_toe = 35.0, far_foot = Vector2(13, -3), hand = Vector2(11, -8), blade = 45.0, far_hand = Vector2(9, -5), sway = 6.0}, ready),
			planted,
		]),
		heavy_recovery = _clip([
			planted,
			pose({hip = Vector2(6, -13), head = -6.0, sway = 1.0}, planted),
			pose({hip = Vector2(5, -14), lean = 30.0, sway = 0.0}, planted),
			pose({hip = Vector2(3, -16.5), lean = 18.0, far_foot = Vector2(12, 0), hand = Vector2(5, 12), blade = 145.0}, ready),
			pose({hip = Vector2(1, -18.5), lean = 9.0, hand = Vector2(5, 11), blade = 125.0}, ready),
		]),
		air_windup = _clip([
			pose({lean = -4.0, hand = Vector2(2, -11), blade = -10.0, far_hand = Vector2(5, -6), sway = 2.0}, aloft),
			aloft,
		]),
		air_active = _clip([
			pose({lean = 18.0, hand = Vector2(12, -4), blade = 70.0, far_hand = Vector2(8, 0)}, aloft),
			pose({lean = 30.0, head = -8.0, near_foot = Vector2(-11, -9), hand = Vector2(9, 9), blade = 124.0, far_hand = Vector2(6, 9), sway = 6.0}, aloft),
		]),
		air_recovery = _clip([
			pose({hip = Vector2(3, -13.5), lean = 32.0, head = -8.0, far_foot = Vector2(12, 0), hand = Vector2(8, 10), blade = 120.0, far_hand = Vector2(4, 10), sway = 3.0}, ready),
			pose({hip = Vector2(3, -14.5), lean = 26.0, far_foot = Vector2(11, 0), hand = Vector2(6, 11), blade = 132.0, far_hand = Vector2(3, 11)}, ready),
			pose({hip = Vector2(1, -18), lean = 12.0, hand = Vector2(5, 11), blade = 128.0}, ready),
		]),
		dash_windup = _clip([
			pose({hip = Vector2(1, -17), lean = 14.0, hand = Vector2(-5, -8), blade = -40.0, far_hand = Vector2(5, 0), sway = 4.0}, ready),
			pose({hip = Vector2(2, -19), lean = 0.0, near_toe = 35.0, far_foot = Vector2(10, -5), hand = Vector2(-6, -11), blade = -68.0, far_hand = Vector2(1, -8), sway = 5.0}, ready),
		]),
		dash_active = _clip([
			pose({hip = Vector2(5, -17), lean = 18.0, near_foot = Vector2(-11, 0), near_toe = 30.0, far_foot = Vector2(15, -1), hand = Vector2(12, -4), blade = 64.0, far_hand = Vector2(8, 0), sway = 6.0}, ready),
			planted,
		]),
		dash_recovery = _clip([
			planted, pose({lean = 30.0, sway = 1.0}, planted),
			pose({hip = Vector2(2, -17.5), lean = 14.0, hand = Vector2(5, 12), blade = 138.0}, ready),
		]),
		roll_cut_windup = _clip([
			pose({hip = Vector2(-1, -12.5), lean = 28.0, hand = Vector2(-9, 8), blade = 235.0, far_hand = Vector2(8, 6), edge = -1.0, sway = 2.0}, ready),
		]),
		roll_cut_active = _clip([
			pose({hip = Vector2(3, -13), lean = 24.0, head = -8.0, far_foot = Vector2(13, 0), hand = Vector2(9, 9), blade = 122.0, far_hand = Vector2(-5, 6), edge = -1.0, sway = 4.0}, ready),
			pose({hip = Vector2(4, -14), lean = 16.0, far_foot = Vector2(14, 0), hand = Vector2(12, 2), blade = 76.0, far_hand = Vector2(-8, 5), edge = -1.0, sway = 5.0}, ready),
		]),
		roll_cut_recovery = _clip([
			pose({hip = Vector2(4, -15), lean = 8.0, far_foot = Vector2(13, 0), hand = Vector2(9, -6), blade = 35.0, far_hand = Vector2(-4, 8), edge = -1.0, sway = 2.0}, ready),
			pose({hip = Vector2(1, -18), lean = 8.0, hand = Vector2(8, 7), blade = 95.0}, ready),
		]),
		execute_windup = _clip([
			pose({hip = Vector2(-1, -18), lean = 0.0, hand = Vector2(4, -2), blade = 15.0, far_hand = Vector2(7, 0)}, ready),
			raised,
			pose({hip = Vector2(-5, -16), lean = -18.0, head = -6.0, hand = Vector2(-3, -13), blade = -72.0, far_hand = Vector2(-2, -12), sway = -3.0}, ready),
		]),
		execute_active = _clip([
			pose({hip = Vector2(4, -18), lean = 14.0, near_toe = 30.0, far_foot = Vector2(14, 0), hand = Vector2(12, -6), blade = 52.0, far_hand = Vector2(9, -3), sway = 6.0}, ready),
			planted,
		]),
		execute_recovery = _clip([
			planted, pose({hip = Vector2(6, -13)}, planted),
			pose({hip = Vector2(3, -16.5), lean = 16.0, far_foot = Vector2(12, 0), hand = Vector2(0, 11), blade = 170.0}, ready),
		]),
	}


func _clip(frames: Array) -> Dictionary:
	return {fps = 10.0, loop = false, frames = frames}
