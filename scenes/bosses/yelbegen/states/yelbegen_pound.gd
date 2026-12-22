extends YelbegenState
## Topuzu yere indirir: iki yana toprak dalgası yürür. Topuz saplı kalınca uzun süre açıktır.


var _is_second := false


func enter() -> void:
	_is_second = false
	boss.hitbox.start(boss.boss_stats().pound_attack, boss.facing)


func exit() -> void:
	boss.hitbox.cancel()


func physics_update(delta: float) -> void:
	var was_winding_up := boss.hitbox.phase == Hitbox.Phase.WINDUP
	boss.apply_friction(delta)
	boss.hitbox.advance(delta)
	if was_winding_up and boss.hitbox.phase == Hitbox.Phase.ACTIVE:
		boss.spawn_waves()
		var at := Vector2(boss.global_position.x + boss.facing * boss.boss_stats().wave_offset, boss.global_position.y)
		GameFeel.spawn_dust(boss.arena, at)
		GameFeel.shake(boss.hitbox.attack.impact_shake)
		# Canı azaldıkça sabırsızlanır: ilk inişin ardından topuzu hemen bir daha kaldırır.
		if not _is_second and boss.phase == 1 and boss.health.current < boss.health.max_health * boss.boss_stats().second_pound_ratio:
			_is_second = true
			boss.face_target()
			boss.hitbox.start(boss.boss_stats().pound_attack, boss.facing)
			return
	if boss.hitbox.phase == Hitbox.Phase.IDLE:
		machine.transition_to(&"Chase")
