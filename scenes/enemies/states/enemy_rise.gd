extends EnemyState
## Pusudan doğrulma: hedefi fark eden düşman önce ayağa kalkar, sonra kovalar.

@export var duration := 0.7

var _left := 0.0


func enter() -> void:
	_left = duration


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	if _left <= 0.0:
		enemy.face_target()
		machine.transition_to(&"Chase")
