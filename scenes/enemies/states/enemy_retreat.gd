extends EnemyState
## Hedefe sırtını dönüp kısa süre uzaklaşır; yolu kapalıysa hemen savaşa döner.

var _left := 0.0


func enter() -> void:
	_left = enemy.stats.retreat_time
	var away := enemy.global_position.x - enemy.target.global_position.x
	if not is_zero_approx(away):
		enemy.facing = 1 if away > 0.0 else -1


func exit() -> void:
	enemy.start_retreat_cooldown()


func physics_update(delta: float) -> void:
	_left -= delta
	if not enemy.walk_forward(delta, enemy.stats.retreat_speed) or _left <= 0.0:
		machine.transition_to(&"Chase")
