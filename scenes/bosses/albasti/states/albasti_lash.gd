extends AlbastiState
## Saçını yere vurur: hedefe doğru yerden sırayla saç kazıkları çıkar; hayaletken iki yana birden.


func enter() -> void:
	boss.face_target()
	boss.hitbox.start(boss.boss_stats().lash_attack, boss.facing)


func exit() -> void:
	boss.hitbox.cancel()


func physics_update(delta: float) -> void:
	var was_winding_up := boss.hitbox.phase == Hitbox.Phase.WINDUP
	boss.apply_friction(delta)
	boss.hitbox.advance(delta)
	if was_winding_up and boss.hitbox.phase == Hitbox.Phase.ACTIVE:
		_strike()
	elif boss.hitbox.phase == Hitbox.Phase.IDLE:
		machine.transition_to(&"Chase")


func _strike() -> void:
	var stats := boss.boss_stats()
	GameFeel.slam(boss.arena, boss.global_position, stats.lash_attack.shake)
	for side: int in ([boss.facing, -boss.facing] if boss.is_ghost else [boss.facing]):
		for i in stats.hair_count:
			boss.raise_hair(boss.global_position.x + side * (40.0 + i * stats.hair_spacing), i * stats.hair_delay)
