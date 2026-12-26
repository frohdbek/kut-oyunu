class_name GolDugumu
extends SpiritSeal
## Ay gölünün düğümü: havada görünmez, yalnızca sudaki yansısı (`AyGolu`) yerini verir. Ruh yanına varınca belirir.

const NEAR := 60.0 ## px

var _is_spirit_out := false


func _ready() -> void:
	super()
	add_to_group(&"gol_dugumu")


func _process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or is_untied:
		return
	var is_seen := _is_spirit_out and player.spirit.global_position.distance_to(global_position) < NEAR
	visual.modulate.a = move_toward(visual.modulate.a, 1.0 if is_seen else 0.0, delta * 5.0)


func show_spirit(active: bool) -> void:
	_is_spirit_out = active
