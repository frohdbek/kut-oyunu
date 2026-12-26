class_name AgilKapisi
extends StaticBody2D
## Sayım ağılının taş kapısı: yalnızca sayan el (`SayimAgili`) kaldırır.

const RISE := 92.0

@onready var visual: Node2D = $Visual
@onready var shape: CollisionShape2D = $CollisionShape2D


## amount 0 kapalı, 1 açık.
func lift(amount: float) -> void:
	visual.position.y = -RISE * amount
	shape.set_deferred("disabled", amount > 0.55)
