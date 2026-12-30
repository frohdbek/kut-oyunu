extends PlayerState

const SKID_SPEED := 60.0 ## Ağır vuruşta bundan hızlı kayan ayak toz kaldırır

var _left := 0.0
var _dust_left := 0.0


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
	if player.is_launched and player.is_on_floor() and player.velocity.y >= 0.0:
		player.is_launched = false
		player.visual.squash(0.22)
		GameFeel.spawn_dust(player.get_parent(), player.global_position, 1.6)
		GameFeel.shake(2.5)
		AudioManager.play_at(&"body_fall", player.global_position)
	if player.visual.hurt_pose == &"Hurt_heavy" and player.is_on_floor() and absf(player.velocity.x) > SKID_SPEED:
		_dust_left -= delta
		if _dust_left <= 0.0:
			_dust_left = 0.06
			GameFeel.spawn_dust(player.get_parent(), player.global_position, 0.5)
	if not player.is_flung and not player.is_launched:
		player.apply_friction(delta)
	if _left <= 0.0:
		transition_to_neutral()
