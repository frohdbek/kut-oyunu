extends Node2D
## Kör Tepegöz'ün duyduğu ses: yerden yayılan halka. Oyuncu neyin ses çıkardığını görür.

@export var lifetime := 0.6
@export var radius := 26.0
@export var color := Color(0.95, 0.85, 0.6)

var _age := 0.0


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := _age / lifetime
	var fade := Color(color, (1.0 - t) * 0.8)
	for i in 2:
		var r := radius * (t + i * 0.3)
		draw_arc(Vector2(0, -2), r, PI, TAU, 18, fade, 1.0)
