extends Node2D
## Ay soluğunun yerde bıraktığı soğuk alev: basanı bir süre yakar, sonra söner.

@export var burn_time := 2.6

var _age := 0.0


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_age += delta
	if _age < burn_time - 0.4:
		($Hazard as Hazard).strike()
	queue_redraw()
	if _age >= burn_time:
		queue_free()


func _draw() -> void:
	var life := clampf((burn_time - _age) / 0.6, 0.0, 1.0) * clampf(_age / 0.2, 0.0, 1.0)
	for i in 5:
		var x := (i - 2) * 5.0
		var tall := (7.0 + 6.0 * absf(sin(_age * 8.0 + i * 1.9 + position.x))) * life
		draw_colored_polygon(PackedVector2Array([Vector2(x - 3.5, 0), Vector2(x + sin(_age * 6.0 + i) * 2.0, -tall - 2.0), Vector2(x + 3.5, 0)]), Color(0.28, 0.5, 0.95, 0.65 * life))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 1.8, 0), Vector2(x, -tall * 0.6 - 1.0), Vector2(x + 1.8, 0)]), Color(0.85, 0.96, 1.0, 0.95 * life))
