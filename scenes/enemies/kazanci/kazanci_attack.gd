extends "res://scenes/enemies/states/enemy_attack.gd"
## Atıldığı alp'e dayanınca durur, içinden geçmez; kepçeyle çektiği alp de önünde durur.

@export var body_gap := 22.0


func physics_update(delta: float) -> void:
	super(delta)
	if machine.current != self or enemy.target == null:
		return
	var gap := (enemy.target.global_position.x - enemy.global_position.x) * enemy.facing
	if gap < -8.0 or gap > body_gap:
		return
	if enemy.hitbox.phase == Hitbox.Phase.ACTIVE:
		enemy.velocity.x = 0.0
	if enemy.target.state_machine.current.name == &"Hurt" and enemy.target.velocity.x * enemy.facing < 0.0:
		enemy.target.velocity.x = 0.0
