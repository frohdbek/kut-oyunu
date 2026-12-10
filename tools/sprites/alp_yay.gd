extends "res://tools/sprites/alp_mizrak.gd"
## Yaylı alp. Bitirici mızraklınınki gibi yakından dürtüştür (yayın ucuyla); öbür saldırılar nişan alıp bırakmaktır:
## yay öndeki elde, öbür el kirişi göğse çeker.

const Bow := preload("res://tools/sprites/bow.gd")


func _blade(canvas: Canvas, hand: Vector2, angle: float) -> void:
	Bow.draw(canvas, hand, blade_direction(angle))


func finish(canvas: Canvas, p: Dictionary) -> void:
	if p.has("dropped"):
		Bow.draw(canvas, p.dropped, blade_direction(88.0), 0.0)


func animations() -> Dictionary:
	var result := super()
	var stand := pose({hip = Vector2(0, -18.5), lean = 2.0, near_foot = Vector2(-8, 0), far_foot = Vector2(8, 0)})
	var air := pose({hip = Vector2(0, -22), lean = 2.0, near_foot = Vector2(-8, -8), near_toe = 40.0, far_foot = Vector2(6, -10)})
	for name in ["light_1", "light_2", "light_3", "heavy", "dash", "roll_cut"]:
		result.merge(_shot(name, stand, 3 if name == "heavy" else 1), true)
	result.merge(_shot("air", air, 1), true)
	result.merge(_shot("ride", _seat(), 1), true)
	return result


## Nişan, bırakış ve indiriş; ağır atışta kiriş daha uzun çekilir.
func _shot(name: String, base: Dictionary, draws: int) -> Dictionary:
	var aim := pose({hand = Vector2(13, 1), blade = 90.0, far_hand = Vector2(6, 0), sway = 0.0}, base)
	var drawn := []
	for i in draws:
		var t := (i + 1.0) / draws
		drawn.append(pose({far_hand = Vector2(lerpf(6.0, 0.0, t), 0), lean = base.get("lean", 0.0) - t * 3.0}, aim))
	return {
		name + "_windup": _clip([pose({hand = Vector2(6, 2), blade = 100.0, far_hand = Vector2(6, 1)}, base)] + drawn),
		name + "_active": _clip([pose({far_hand = Vector2(-3, 1), lean = base.get("lean", 0.0) - 4.0}, aim)]),
		name + "_recovery": _clip([pose({far_hand = Vector2(-1, 0)}, aim), pose({hand = Vector2(6, 3), blade = 100.0, far_hand = Vector2(5, 2)}, base)]),
	}
