extends EnemyState


func physics_update(delta: float) -> void:
	if not enemy.can_sense_target(enemy.stats.lose_range):
		machine.transition_to(&"Idle")
		return
	enemy.face_target()
	if enemy.should_retreat():
		machine.transition_to(&"Retreat")
	elif enemy.can_attack():
		machine.transition_to(&"Attack")
	elif not enemy.is_facing_target() or enemy.is_in_attack_position(0.8):
		enemy.apply_friction(delta)
	else:
		enemy.walk_forward(delta)
