extends YelbegenState
## Topuzu yere indirir: iki yana toprak dalgası yürür. Topuz saplı kalınca uzun süre açıktır.
## Faz 2'de topuzu söküp bir kez daha indirir (`pound_repeat`).

var _repeats_left := 0


func enter() -> void:
	_repeats_left = boss.boss_stats().pound_repeat if boss.phase == 2 else 0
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
	if boss.hitbox.phase == Hitbox.Phase.IDLE:
		if _repeats_left > 0 and not boss.target.is_dead():
			_repeats_left -= 1
			boss.face_target()
			boss.hitbox.start(boss.boss_stats().pound_attack, boss.facing)
			return
		machine.transition_to(&"Chase")
