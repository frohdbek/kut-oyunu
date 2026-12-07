extends EnemyState

var _left := 0.0


func enter() -> void:
	_left = enemy.stats.hurt_duration * enemy.stagger_scale


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	if _left <= 0.0:
		machine.transition_to(&"Chase")
