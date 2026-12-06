extends EnemyState


func physics_update(delta: float) -> void:
	enemy.apply_friction(delta)
	if enemy.can_sense_target(enemy.stats.detection_range):
		machine.transition_to(&"Chase")
