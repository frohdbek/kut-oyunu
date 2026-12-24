class_name SonZemini
extends Node2D
## Son sahnelerinin yeri: önde duran koyu toprak ve kenarındaki ot; rüzgârda hafifçe eğilir.

@export var color := Color("2c3f2f")

var _time := 0.0


func _process(delta: float) -> void:
	if UI.is_calm():
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 2, 480, 60), color.darkened(0.35))
	draw_rect(Rect2(0, 2, 480, 3), color)
	for i in 160:
		var x := i * 3.0 + sin(i * 12.9) * 1.5
		var height := 3.0 + absf(sin(i * 7.3)) * 6.0
		var lean := sin(_time * 1.4 + x * 0.03) * 1.6 + sin(i * 3.1)
		draw_line(Vector2(x, 4), Vector2(x + lean, 4 - height), color.lightened(0.12 * absf(sin(i * 2.2))), 1.0)
