extends PlayerState

var _left := 0.0


func enter() -> void:
	_left = player.stats.hurt_duration


func physics_update(delta: float) -> void:
	_left -= delta
	player.apply_gravity(delta)
	player.apply_friction(delta)
	if _left <= 0.0:
		transition_to_neutral()
