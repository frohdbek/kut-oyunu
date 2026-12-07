extends PlayerAttackState
## Havada tek vuruş; yere basmadan yinelenmez. İsabet ederse oyuncuyu biraz havada tutar.


func enter() -> void:
	begin(player.weapon.air_attack)


func physics_update(delta: float) -> void:
	player.hitbox.advance(delta)
	player.apply_gravity(delta)
	if player.is_on_floor():
		player.apply_friction(delta)
	else:
		var facing := player.facing
		player.apply_air_movement(delta)
		player.facing = facing
	if player.hitbox.phase == Hitbox.Phase.IDLE:
		finish()
