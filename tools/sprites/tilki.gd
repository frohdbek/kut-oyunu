extends "res://tools/sprites/kara_kurt.gd"
## Siyah Tilki: Irle Han'ın kızının kılığı. Küçük, ince, kapkara kürklü; kuyruğu dolgun, ucu ak.
## Gözleri kızıl altın. Durur, bakar; kovalanınca alçak dörtnalla kaçar.

const BLACK: Array[Color] = [Color("07060b"), Color("141219"), Color("262230"), Color("3d3848")]
const TIP: Array[Color] = [Color("6d6a72"), Color("a8a3a8"), Color("d8d4d0"), Color("f4f0ea")]


func _init() -> void:
	super()
	zoom = 0.8
	fur_ramp = BLACK
	far_ramp = [BLACK[0], BLACK[0], BLACK[1], BLACK[2]]
	eye_colors = [Palette.EMBER[2], Palette.GOLD[3]]


## Uzun, dolgun kuyruk; ucu ak.
func _tail(canvas: Canvas, p: Dictionary) -> void:
	var lift: float = (p.tail - 150.0) * 0.1
	var points := [p.rump + Vector2(-2, 2), Vector2(-15, -2 - lift), Vector2(-24, -4 - lift * 1.5), Vector2(-30, -6 - lift * 2.0)]
	canvas.merged([[points[0], points[1], 2.0, 3.8], [points[1], points[2], 3.8, 3.4], [points[2], points[3], 3.4, 1.0]], fur_ramp, fur_ramp[0])
	canvas.merged([[points[2] + Vector2(-1, 0), points[3], 2.6, 1.0]], TIP, TIP[0])


func animations() -> Dictionary:
	var alert := pose({chest = Vector2(8, -15), rump = Vector2(-9, -13), head = Vector2(9, -9), head_angle = -8.0, tail = 150.0})
	var low := pose({chest = Vector2(9, -13), rump = Vector2(-10, -13), head = Vector2(11, -3), head_angle = 6.0, tail = 175.0})
	return {
		Idle = {fps = 4.0, loop = true, frames = _breathing(alert, 0.6)},
		Run = {fps = 18.0, loop = true, frames = gallop(low, 8, 9.0, 6.0, 0.38)},
	}


## Tilki serilmez.
func fall_angle() -> float:
	return 0.0
