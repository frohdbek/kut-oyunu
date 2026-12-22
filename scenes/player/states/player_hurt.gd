extends PlayerState

var _left := 0.0


func enter() -> void:
	_left = player.stagger_duration
	player.is_flung = false


func exit() -> void:
	player.is_flung = false


func physics_update(delta: float) -> void:
	_left -= delta
	player.apply_gravity(delta)
	if player.is_flung and player.is_on_floor() and player.velocity.y >= 0.0:
		player.is_flung = false
		GameFeel.spawn_dust(player.get_parent(), player.global_position, 1.2)
	if not player.is_flung:
		player.apply_friction(delta)
	if _left <= 0.0:
		transition_to_neutral()
