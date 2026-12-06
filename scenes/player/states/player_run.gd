extends PlayerState


func physics_update(delta: float) -> void:
	player.apply_gravity(delta)
	player.apply_ground_movement(delta)
	if handle_ground_transitions():
		return
	if is_zero_approx(player.move_input()):
		machine.transition_to(&"Idle")
	elif player.wants_sprint():
		machine.transition_to(&"Sprint")
