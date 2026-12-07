extends EnemyState
## Parry yiyen veya kutu koparılan düşman. Bu sırada yediği ilk vuruş kritiktir.

var _left := 0.0


func enter() -> void:
	_left = enemy.stun_time if enemy.stun_time > 0.0 else enemy.stats.stun_duration
	enemy.stun_time = 0.0


func exit() -> void:
	enemy.is_ripped = false


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	if _left <= 0.0:
		machine.transition_to(&"Chase")
