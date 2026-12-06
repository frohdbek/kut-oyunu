extends EnemyState
## Parry yiyen düşman. Bu sırada yediği ilk vuruş kritiktir.

var _left := 0.0


func enter() -> void:
	_left = enemy.stats.stun_duration


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	if _left <= 0.0:
		machine.transition_to(&"Chase")
