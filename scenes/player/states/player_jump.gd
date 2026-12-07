extends PlayerState

var _was_cut := false


func enter() -> void:
	_was_cut = false
	player.velocity.y = player.stats.jump_velocity()


func physics_update(delta: float) -> void:
	# Tuş erken bırakılırsa daha alçak zıplanır.
	if not _was_cut and not Input.is_action_pressed(&"jump"):
		_was_cut = true
		player.velocity.y *= player.stats.jump_cut_multiplier
	player.apply_gravity(delta)
	player.apply_air_movement(delta)
	if player.try_air_attack():
		machine.transition_to(&"AirAttack")
	elif player.velocity.y >= 0.0:
		machine.transition_to(&"Fall")
