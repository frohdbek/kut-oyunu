@tool
class_name HorseZone
extends Node2D
## Ata binilebilen açık yer (bozkır, dağ eteği). Alp dışına çıkınca kendiliğinden iner, at kazığına döner.
## Yalnızca dikdörtgendir; çarpışması yoktur.

@export var size := Vector2(640, 160):
	set(value):
		size = value
		queue_redraw()


func contains(point: Vector2) -> bool:
	return Rect2(global_position - size * 0.5, size).has_point(point)


func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(Rect2(-size * 0.5, size), Color(0.9, 0.75, 0.3, 0.6), false, 2.0)
