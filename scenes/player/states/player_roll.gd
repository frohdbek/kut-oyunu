extends PlayerState
## Takla iptal edilemez; yönü başlangıçta kilitlenir. Geri taklada alp önündekine bakmayı sürdürür.

var _elapsed := 0.0
var _side := 1 ## Gidilen yön; bakılanın tersiyse geri takladır


func enter() -> void:
	_elapsed = 0.0
	_side = player.roll_side()
	player.velocity.x = _side * player.roll_speed()
	if _side != player.facing:
		player.visual.play_reversed()


func exit() -> void:
	player.is_invulnerable = false
	player.start_roll_cooldown()


func physics_update(delta: float) -> void:
	_elapsed += delta
	player.roll_age = _elapsed
	var stats := player.stats
	player.is_invulnerable = (
		_elapsed >= stats.iframe_start
		and _elapsed < stats.iframe_start + stats.iframe_duration
	)
	player.velocity.x = _side * player.roll_speed()
	player.apply_gravity(delta)
	if _elapsed < stats.roll_duration:
		return
	player.velocity.x = _side * stats.move_speed
	if player.try_execute():
		machine.transition_to(&"Execute")
	elif player.try_attack(&"light_attack", player.weapon.roll_attack):
		player.face_input()
		machine.transition_to(&"RollAttack")
	else:
		transition_to_neutral()
