class_name YakinYazi
extends Label
## Dünyaya yazılmış öğretici söz: yalnızca alp onun odasındayken okunur, yerin üstünden görünmez.

@export var room := Rect2() ## Alp bu dikdörtgendeyken görünür, px


func _ready() -> void:
	modulate.a = 0.0


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var is_near := player != null and room.has_point(player.global_position)
	modulate.a = float(is_near) if UI.is_calm() else move_toward(modulate.a, float(is_near), delta * 3.0)
