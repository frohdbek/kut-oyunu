class_name SpellRing
extends Node2D
## Büyünün yayılan halkası: kısa sürede radius'a büyür ve söner. Düşük efektte tek ince halka.

var radius := 96.0
var color := Color(0.95, 0.78, 0.45)
var duration := 0.45

var _time := 0.0


func _ready() -> void:
	z_index = 3


func _process(delta: float) -> void:
	_time += delta
	if _time >= duration:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := _time / duration
	var r := radius * ease(t, 0.4)
	var fade := Color(color, (1.0 - t) * 0.8)
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, fade, 2.0)
	if GraphicsSettings.effects > 0:
		draw_arc(Vector2.ZERO, r * 0.7, 0.0, TAU, 40, Color(color, (1.0 - t) * 0.35), 1.0)
