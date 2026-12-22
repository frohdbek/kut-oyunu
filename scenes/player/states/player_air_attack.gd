extends PlayerAttackState
## Havada tek vuruş; yere basmadan yinelenmez. İsabet ederse oyuncuyu biraz havada tutar.
## plunge_speed verilen saldırı (balta) bunun yerine aşağı dalar ve yere değince biter.

var _is_plunging := false


func enter() -> void:
	_is_plunging = false
	begin(player.weapon.air_attack)
	player.hitbox.damage_multiplier = player.stats.air_power


func physics_update(delta: float) -> void:
	if _is_plunging and player.is_on_floor():
		_is_plunging = false
		player.hitbox.interrupt()
		slam()
	advance(delta)
	player.apply_gravity(delta)
	if player.is_on_floor():
		player.apply_friction(delta)
	else:
		var facing := player.facing
		player.apply_air_movement(delta)
		player.facing = facing
		_plunge()
	if player.hitbox.phase == Hitbox.Phase.IDLE:
		finish()


func _plunge() -> void:
	var hitbox := player.hitbox
	_is_plunging = hitbox.phase == Hitbox.Phase.ACTIVE and hitbox.attack.plunge_speed > 0.0
	if _is_plunging:
		player.velocity.y = maxf(player.velocity.y, hitbox.attack.plunge_speed)
