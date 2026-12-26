extends "res://tools/sprites/alp_mizrak.gd"
## Yaylı alp. Bitirici mızraklınınki gibi yakından dürtüştür (yayın ucuyla); öbür saldırılar nişan alıp bırakmaktır:
## yay öndeki elde, öbür el kirişi göğse çeker. Nişan yönlerinin (PlayerVisual.set_aim) ayrı satırları vardır.

const Bow := preload("res://tools/sprites/bow.gd")
var is_cracked := false ## Ödünç alınan Kırık Yay (alp_yay_once.gd)

const AIMS := {up = 90.0, rise = 45.0, fall = -45.0} ## Yön adı → yataydan açı


func draw(canvas: Canvas, p: Dictionary) -> void:
	canvas.set_meta(&"pose", _fit(p)) # Kareler aynı anda, ayrı iplerde çizilir: poz betikte değil tuvalde durur
	super(canvas, p)


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	var held := Vector2.INF
	var drawn: Dictionary = canvas.get_meta(&"pose", {})
	if drawn.get("nock", false):
		held = _joint_of(drawn, "far") + drawn.far_hand
	Bow.draw(canvas, hand, blade_direction(angle), 3.0, held, is_cracked)


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		Bow.draw(canvas, p.dropped, blade_direction(88.0), 0.0)


func add_moves(result: Dictionary) -> void:
	super(result)
	var stand := pose({hip = Vector2(0, -18.5), lean = 2.0, near_foot = Vector2(-8, 0), far_foot = Vector2(8, 0)})
	var air := pose({hip = Vector2(0, -22), lean = 2.0, near_foot = Vector2(-8, -8), near_toe = 40.0, far_foot = Vector2(6, -10)})
	for name in ["light_1", "light_2", "light_3", "heavy", "dash", "roll_cut"]:
		result.merge(_shot(name, stand, 3 if name == "heavy" else 1), true)
	result.merge(_shot("air", air, 1), true)
	result.merge(_shot("ride", _seat(), 1), true)
	for way: String in AIMS:
		result.merge(_shot("aim_" + way, stand, 3, AIMS[way]), true)
		result.merge(_shot("air_aim_" + way, air, 1, AIMS[way]), true)
		result.merge(_shot("ride_aim_" + way, _seat(), 1, AIMS[way]), true)


## Nişan, bırakış ve indiriş; çok kareli çekişte kiriş adım adım gerilir. angle: yataydan yukarı, derece.
func _shot(name: String, base: Dictionary, draws: int, angle := 0.0) -> Dictionary:
	var turn := -deg_to_rad(angle)
	var lean: float = base.get("lean", 0.0) - angle * 0.16
	# Yukarı nişanda yay yüzün önünde kalır, börkün üstüne binmez.
	var bow_hand := Vector2(13, 1).rotated(turn) + Vector2(maxf(sin(-turn), 0.0) * 6.0, 0)
	var aim := pose({hand = bow_hand, blade = 90.0 - angle, far_hand = _string_hand(bow_hand, turn, 8.0), lean = lean, head = -angle * 0.3, sway = 0.0}, base)
	var drawn := []
	for i in draws:
		var t := (i + 1.0) / draws
		drawn.append(pose({far_hand = _string_hand(bow_hand, turn, lerpf(8.0, 14.0, t)), lean = lean - t * 3.0, nock = true}, aim))
	return {
		name + "_windup": _clip([pose({hand = Vector2(6, 2).rotated(turn * 0.5), blade = 100.0 - angle * 0.6, far_hand = Vector2(6, 1)}, base)] + drawn),
		name + "_active": _clip([pose({far_hand = _string_hand(bow_hand, turn, 16.0), lean = lean - 4.0}, aim)]),
		name + "_recovery": _clip([pose({far_hand = _string_hand(bow_hand, turn, 12.0)}, aim), pose({hand = Vector2(6, 3), blade = 100.0, far_hand = Vector2(5, 2)}, base)]),
	}


## Kirişi çeken elin yeri: yaydan nişan çizgisi boyunca geride (iki omuzun arası 5,5 px).
func _string_hand(bow_hand: Vector2, turn: float, distance: float) -> Vector2:
	return bow_hand - Vector2(5.5, 0) - Vector2(distance, 0).rotated(turn)
