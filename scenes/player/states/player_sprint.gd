extends PlayerState
## Takla tuşu basılı tutulunca koşma. Stamina bitince yürümeye döner.


func physics_update(delta: float) -> void:
	player.stamina.drain(player.stats.sprint_stamina_per_second * delta)
	player.apply_gravity(delta)
	player.apply_ground_movement(delta, player.stats.sprint_speed)
	if handle_ground_transitions():
		return
	if not player.wants_sprint():
		transition_to_ground_state()
