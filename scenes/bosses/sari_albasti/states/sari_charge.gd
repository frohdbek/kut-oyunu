extends SariState
## Toynağıyla yeri eşer, boynuzunu eğip arenayı boydan boya koşar. Üstünden zıplanır, takla ile içinden geçilir.
## Duvara toslayınca kılığı düşer; öfkeliyken önce dönüp bir daha koşar.

var _repeats_left := 0


func enter() -> void:
	_repeats_left = boss.boss_stats().charge_repeat if boss.is_enraged else 0
	_begin()


func exit() -> void:
	boss.visual.held_pose = &""
	boss.hitbox.cancel()


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	boss.hitbox.advance(delta)
	if machine.current != self:
		return
	if boss.hitbox.phase != Hitbox.Phase.ACTIVE:
		boss.visual.held_pose = &""
		boss.apply_friction(delta)
		if boss.hitbox.phase == Hitbox.Phase.IDLE:
			machine.transition_to(&"Chase")
		return
	boss.visual.held_pose = &"charge_active"
	boss.velocity.x = boss.facing * stats.charge_speed
	var ahead := boss.global_position.x + boss.facing
	if is_equal_approx(boss.arena.clamp_x(ahead, stats.wall_margin), ahead) and not boss.is_on_wall():
		return
	boss.velocity.x = 0.0
	GameFeel.shake(stats.charge_attack.impact_shake)
	GameFeel.spawn_dust(boss.arena, boss.global_position + Vector2(boss.facing * 34.0, 0), 2.0)
	AudioManager.play_at(&"stone_crack", boss.global_position)
	if _repeats_left > 0 and not boss.target.is_dead():
		_repeats_left -= 1
		_begin()
		return
	boss.unmask(stats.wall_stun)


func _begin() -> void:
	boss.visual.held_pose = &""
	boss.facing = 1 if boss.target.global_position.x > boss.global_position.x else -1
	boss.hitbox.start(boss.boss_stats().charge_attack, boss.facing)
