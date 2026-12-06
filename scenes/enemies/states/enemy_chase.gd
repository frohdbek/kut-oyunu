extends EnemyState


func physics_update(delta: float) -> void:
	if not enemy.can_sense_target(enemy.stats.lose_range):
		machine.transition_to(&"Idle")
		return
	enemy.face_target()
	if enemy.can_attack():
		machine.transition_to(&"Attack")
	elif enemy.can_sense_target(enemy.stats.attack_range * 0.8):
		enemy.apply_friction(delta)
	else:
		enemy.walk_forward(delta)
