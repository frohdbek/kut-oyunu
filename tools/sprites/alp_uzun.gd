extends "res://tools/sprites/alp_govde.gd"
## Kılıçlı, kaftanlı alp. Kutun kopuşu (Kopus) yalnızca bu sayfada ve öncesinde (alp_uzun_once.gd) vardır.


func add_moves(result: Dictionary) -> void:
	if armor.is_empty():
		result.Kopus = {fps = 8.0, loop = false, frames = _rift_fall() if is_torn else _rift_pull()}


# `rift` yalnızca yüzü değiştirir: 1 kan çekilir, 2 gözlerden kan gelir. Yoksa yüz sayfanın kendi yüzüdür.

## Kopuştan önce: elini göğsüne atar, kut onu ayak uçlarına kaldırır, yüzünden kan çekilir.
func _rift_pull() -> Array:
	var clutch := pose({lean = 14.0, head = 16.0, hand = Vector2(4, 11), far_hand = Vector2(0, 3), blade = 140.0, no_shield = true, guard = true, rift = 0})
	var fight := pose({hip = Vector2(-1, -18.5), lean = -4.0, head = -8.0}, clutch)
	var lifted := pose({
		hip = Vector2(-2, -20.5), lean = -20.0, head = -26.0, near_foot = Vector2(-5, -1), far_foot = Vector2(2, -1), near_toe = 35.0, far_toe = 35.0,
		hand = Vector2(-8, 9), far_hand = Vector2(9, 6), blade = 165.0, sway = -2.0, rift = 1,
	}, clutch)
	var shaken := pose({hip = Vector2(-2, -21.0), lean = -23.0, hand = Vector2(-9, 8), far_hand = Vector2(10, 5)}, lifted)
	return [pose({no_shield = true, guard = true, rift = 0}), clutch, clutch, fight, clutch, fight, lifted, shaken, lifted, shaken, lifted, shaken]


## Kopuştan sonra: savrulur, kılıcına dayanıp çöker. Gözlerinden kan gelir; eliyle siler, kızıl yayılır ve kalır.
func _rift_fall() -> Array:
	var extra := {no_shield = true, guard = true, rift = 1}
	var burst := pose({
		hip = Vector2(-2, -20.5), lean = -22.0, head = -28.0, near_foot = Vector2(-6, -1), far_foot = Vector2(3, -1), near_toe = 35.0, far_toe = 35.0,
		hand = Vector2(-9, 8), far_hand = Vector2(10, 4), blade = 165.0, sway = 2.5,
	}.merged(extra))
	var knees: Dictionary = pose(extra, _kneel()[2])
	var gaze := pose({lean = 2.0, head = -8.0, far_hand = Vector2(7, 8), rift = 2}, knees) # Başını kaldırır, kan yanaklarında
	var touch := pose({lean = 6.0, head = 0.0, far_hand = Vector2(2.5, -5.5)}, gaze)
	var wiped := pose({far_hand = Vector2(7.0, -4.0)}, touch)
	wiped.erase("rift")
	var again := pose({far_hand = Vector2(2.0, -4.5)}, wiped)
	var looks := pose({lean = 8.0, head = 14.0, far_hand = Vector2(9, 1)}, wiped) # Eline bakar
	var rests: Dictionary = pose({no_shield = true, guard = true}, _kneel()[2])
	return [
		burst, pose({hip = Vector2(-2, -18.0), lean = -10.0, sway = 3.5}, burst), blend(burst, knees, 0.7), knees, knees, knees,
		gaze, gaze, gaze, gaze, gaze, gaze, gaze, touch, touch, touch, wiped, again, wiped, wiped, looks, looks, looks, looks, looks, rests, rests,
	]
