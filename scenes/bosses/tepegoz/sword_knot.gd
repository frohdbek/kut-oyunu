class_name SwordKnot
extends Node2D
## Kınsız kılıcı tutan zincirin düğümü. Yalnızca dev diz çöktüğünde ruhla çözülür.

@export var dormant_alpha := 0.2
@export var color := Color(0.6, 0.92, 1.0)

var is_ready := false

var _time := 0.0
var _is_seen := false

@onready var sword: KinsizKilic = get_parent()


func _physics_process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var alpha := (1.0 if _is_seen else 0.55) if is_ready else dormant_alpha
	var pulse := (1.7 + sin(_time * 5.0) * 0.25) if is_ready else 1.0
	draw_circle(Vector2.ZERO, 5.0 * pulse, Color(color, 0.25 * alpha))
	draw_arc(Vector2.ZERO, 4.0 * pulse, 0.0, TAU, 12, Color(color, alpha), 1.0)
	draw_line(Vector2(-3, -3), Vector2(3, 3), Color(color, alpha), 1.0)
	draw_line(Vector2(-3, 3), Vector2(3, -3), Color(color, alpha), 1.0)


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	return is_ready and visible


func untie() -> void:
	is_ready = false
	AudioManager.play_at(&"seal_untie", global_position)
	sword.give()
