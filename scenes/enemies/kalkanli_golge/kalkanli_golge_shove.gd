extends EnemyState
## Kalkanını öne vurdu: kısa bir toparlanma.

@export var duration := 0.4

var _left := 0.0


func enter() -> void:
	_left = duration
	enemy.velocity.x = 0.0


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	if _left <= 0.0:
		machine.transition_to(&"Chase")
