extends YelbegenState
## Başlarını eğip arenayı boydan boya koşar. Takla ile içinden geçilir; duvara çarpınca sersemler.

var _elapsed := 0.0
var _repeats_left := 0


func enter() -> void:
	_elapsed = 0.0
	_repeats_left = boss.boss_stats().charge_repeat if boss.phase == 2 else 0
	boss.hitbox.start(boss.boss_stats().charge_attack, boss.facing)


func exit() -> void:
	boss.visual.held_pose = &""
	boss.hitbox.cancel()


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	var hitbox := boss.hitbox
	hitbox.advance(delta)
	if hitbox.phase != Hitbox.Phase.ACTIVE:
		boss.visual.held_pose = &""
		boss.apply_friction(delta)
		if hitbox.phase == Hitbox.Phase.IDLE:
			machine.transition_to(&"Chase")
		return
	_elapsed += delta
	boss.visual.held_pose = &"charge_active"
	boss.velocity.x = boss.facing * stats.charge_speed
	var ahead := boss.global_position.x + boss.facing
	var hit_wall := not is_equal_approx(boss.arena.clamp_x(ahead, stats.wall_margin), ahead)
	if not hit_wall and _elapsed < stats.charge_time:
		return
	boss.velocity.x = 0.0
	hitbox.interrupt()
	if hit_wall:
		GameFeel.shake(hitbox.attack.impact_shake)
		GameFeel.spawn_dust(boss.arena, boss.global_position + Vector2(boss.facing * 40.0, 0))
		AudioManager.play_at(&"yelbegen_pound", boss.global_position)
		if boss.phase == 2 and stats.wall_waves:
			boss.spawn_waves()
		if _repeats_left > 0 and not boss.target.is_dead():
			# Sersemlemez: döner, bir daha koşar.
			_repeats_left -= 1
			_elapsed = 0.0
			boss.facing = -boss.facing
			hitbox.start(stats.charge_attack, boss.facing)
