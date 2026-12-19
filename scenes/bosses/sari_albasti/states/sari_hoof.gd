extends SariState
## Teke şahlanıp hedefin üstüne iner.


func enter() -> void:
	boss.face_target()
	boss.hitbox.start(boss.boss_stats().hoof_attack, boss.facing)


func exit() -> void:
	boss.hitbox.cancel()


func physics_update(delta: float) -> void:
	var was_winding_up := boss.hitbox.phase == Hitbox.Phase.WINDUP
	boss.hitbox.advance(delta)
	if machine.current != self:
		return
	if boss.hitbox.phase == Hitbox.Phase.ACTIVE:
		if was_winding_up:
			boss.velocity.y = -boss.hitbox.attack.leap_speed
		boss.velocity.x = boss.facing * boss.hitbox.attack.lunge_speed
		return
	boss.apply_friction(delta)
	if boss.hitbox.phase == Hitbox.Phase.IDLE:
		machine.transition_to(&"Chase")
