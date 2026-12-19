class_name CrushRing
extends Node2D
## Yer yaran vuruşun zamanı: alp'in çevresinde daralan kızıl halka. Takla anı gelince altına döner.

const GOOD := Vector2(0.045, 0.19) ## Vuruşa bu kadar kala başlayan takla kurtarır, sn

var target: Node2D
var left := 1.0
var total := 1.0


func _process(_delta: float) -> void:
	if is_instance_valid(target):
		global_position = target.global_position + Vector2(0, -22)
	queue_redraw()


func is_now() -> bool:
	return left <= GOOD.y and left >= GOOD.x


func _draw() -> void:
	var share := clampf(left / maxf(total, 0.01), 0.0, 1.0)
	var color := Color(1.0, 0.82, 0.3) if is_now() else Color(0.95, 0.16, 0.12, 0.35 + (1.0 - share) * 0.6)
	draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 32, Color(color, color.a * 0.45), 1.0)
	draw_arc(Vector2.ZERO, 24.0 + share * 70.0, 0.0, TAU, 40, color, 3.0 if is_now() else 2.0)
