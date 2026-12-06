extends "res://scenes/enemies/states/enemy_dead.gd"
## Klon yeniden doğmaz; solunca sahneden silinir.


func physics_update(delta: float) -> void:
	super(delta)
	if _left <= 0.0:
		enemy.queue_free()
