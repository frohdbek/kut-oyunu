class_name RiderBridge
extends StaticBody2D
## Kuyu ağzının üstündeki görünmez geçit: atlı alp ve başıboş at ağzın üstünden atlayıp geçer, yaya düşer.

const FOOT_REACH := 220.0 ## Yaya alp bu kadar yakınken ağız açıktır, px

@onready var shape: CollisionShape2D = $CollisionShape2D


func _physics_process(_delta: float) -> void:
	apply(shape, get_tree().get_first_node_in_group(&"player") as Player)


## Ağız yayaya açık, atlıya kapalı.
static func apply(mouth: CollisionShape2D, player: Player) -> void:
	if player == null:
		return
	var on_foot := player.horse == null and player.global_position.distance_to(mouth.global_position) < FOOT_REACH
	if mouth.disabled != on_foot:
		mouth.set_deferred("disabled", on_foot)
