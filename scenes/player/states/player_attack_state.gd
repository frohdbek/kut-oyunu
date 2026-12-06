class_name PlayerAttackState
extends PlayerState
## Hafif ve ağır saldırının ortak akışı. Saldırı başladıktan sonra iptal edilemez.


func begin(attack: AttackData) -> void:
	player.face_input()
	player.hitbox.start(attack, player.facing)
	player.hitbox.critical_multiplier = player.weapon.critical_multiplier


func exit() -> void:
	player.hitbox.cancel()


func physics_update(delta: float) -> void:
	player.hitbox.advance(delta, holds_windup(delta))
	player.apply_gravity(delta)
	if player.hitbox.phase == Hitbox.Phase.ACTIVE:
		player.velocity.x = player.facing * player.hitbox.attack.lunge_speed
	else:
		player.apply_friction(delta)
	if player.hitbox.phase == Hitbox.Phase.IDLE:
		finish()


func holds_windup(_delta: float) -> bool:
	return false


func finish() -> void:
	transition_to_neutral()
