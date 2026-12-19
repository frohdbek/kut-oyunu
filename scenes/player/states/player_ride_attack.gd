extends PlayerAttackState
## Atlı vuruş: at koşmayı sürdürür, hasar hıza göre artar. Bitince eyere döner.

const Ride := preload("res://scenes/player/states/player_ride.gd")


func enter() -> void:
	var speed := absf(player.velocity.x) / player.stats.ride_speed
	player.read_aim()
	player.hitbox.start(player.weapon.ride_attack, player.facing)
	player.hitbox.critical_multiplier = player.critical_multiplier()
	player.hitbox.damage_multiplier = lerpf(player.stats.ride_damage_min, player.stats.ride_damage_max, clampf(speed, 0.0, 1.0))


func physics_update(delta: float) -> void:
	if player.horse == null:
		finish()
		return
	advance(delta)
	player.apply_gravity(delta)
	Ride.steer(player, delta)
	if player.hitbox.phase == Hitbox.Phase.IDLE:
		finish()


func finish() -> void:
	if player.horse != null:
		machine.transition_to(&"Ride")
	else:
		transition_to_neutral()
