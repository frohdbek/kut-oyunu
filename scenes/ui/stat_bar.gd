class_name StatBar
extends Control
## Can / stamina barı. Azalan miktar kısa süre iz olarak görünür.

@export var fill_color := Color(0.62, 0.13, 0.15)
@export var trail_color := Color(0.87, 0.72, 0.35)
@export var back_color := Color(0.06, 0.06, 0.1)
@export var border_color := Color(0.55, 0.51, 0.43)
@export var trail_speed := 0.6 ## İzin saniyede kapandığı bar oranı

var _ratio := 1.0
var _trail := 1.0


func set_value(current: float, maximum: float) -> void:
	_ratio = current / maximum
	_trail = maxf(_trail, _ratio)
	queue_redraw()


func _process(delta: float) -> void:
	if _trail > _ratio:
		_trail = move_toward(_trail, _ratio, trail_speed * delta)
		queue_redraw()


func _draw() -> void:
	var inner := Rect2(Vector2.ONE, size - Vector2(2, 2))
	draw_rect(Rect2(Vector2.ZERO, size), border_color)
	draw_rect(inner, back_color)
	draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * _trail), inner.size.y)), trail_color)
	draw_rect(Rect2(inner.position, Vector2(roundf(inner.size.x * _ratio), inner.size.y)), fill_color)
