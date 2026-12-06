extends EnemyState
## Enemy.current_combo() içindeki saldırıları sırayla yapar. Her vuruşun hazırlığında hedefe döner.

var _index := 0


func enter() -> void:
	_index = 0
	_begin()


func exit() -> void:
	enemy.hitbox.cancel()
	enemy.start_attack_cooldown()


func physics_update(delta: float) -> void:
	var hitbox := enemy.hitbox
	var was_winding_up := hitbox.phase == Hitbox.Phase.WINDUP
	hitbox.advance(delta)
	if machine.current != self:
		return # Vuruş parry edildi.
	if hitbox.phase == Hitbox.Phase.ACTIVE:
		if was_winding_up:
			_strike(hitbox.attack)
		enemy.velocity.x = enemy.facing * hitbox.attack.lunge_speed
	else:
		enemy.apply_friction(delta)
	if hitbox.phase != Hitbox.Phase.IDLE:
		return
	_index += 1
	if _index < enemy.current_combo().size():
		_begin()
	else:
		_finish()


func _strike(attack: AttackData) -> void:
	if attack.leap_speed > 0.0:
		enemy.velocity.y = -attack.leap_speed
	if attack.projectile != null:
		enemy.shoot(attack)


func _begin() -> void:
	enemy.face_target()
	enemy.hitbox.start(enemy.current_combo()[_index], enemy.facing)


func _finish() -> void:
	machine.transition_to(&"Retreat" if enemy.stats.retreat_after_attack else &"Chase")
