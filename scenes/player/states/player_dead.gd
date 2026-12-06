extends PlayerState
## Yeniden doğurma işi bölümündür (Level).


func enter() -> void:
	player.died.emit()


func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	player.apply_friction(delta)
