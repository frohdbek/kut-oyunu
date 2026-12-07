extends PlayerState


func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	player.apply_air_movement(delta)
	if player.try_jump():
		machine.transition_to(&"Jump")
	elif player.is_on_floor():
		transition_to_ground_state()
	elif player.try_air_attack():
		machine.transition_to(&"AirAttack")
