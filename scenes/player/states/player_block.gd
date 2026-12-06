extends PlayerState
## Kalkan kaldırma. Yön kilitlidir; parry zamanlamasını Player tutar.


func enter() -> void:
	player.stamina.regen_multiplier = player.stats.block_regen_multiplier


func exit() -> void:
	player.stamina.regen_multiplier = 1.0


func physics_update(delta: float) -> void:
	var facing := player.facing
	player.apply_gravity(delta)
	player.apply_ground_movement(delta, player.stats.block_move_speed)
	player.facing = facing
	if handle_ground_transitions():
		return
	if not player.wants_block():
		transition_to_ground_state()
