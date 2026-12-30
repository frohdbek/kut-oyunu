extends AlbastiState
## Hedefin üstüne yükselir, asılı kalır ve yere çakılır. İnişten sonra uzun süre açıktır.
## Form 2'de üst üste çakılır; form 2 ve 3'te iki yanından saç kazıkları çıkar.

enum Step { CROUCH, RISE, HOVER, DROP, LANDED }

const LANDING_HIT_TIME := 0.1
## Havadaki adımların pozu; yerdekileri saldırının kendi animasyonu gösterir.
const AIR_POSES: Dictionary[Step, StringName] = {
	Step.RISE: &"Slam_rise",
	Step.HOVER: &"Slam_hover",
	Step.DROP: &"Slam_drop",
}

@export var landing_squash := 0.2

var _step := Step.CROUCH
var _elapsed := 0.0
var _slams_left := 0


func enter() -> void:
	_slams_left = boss.boss_stats().phase_two_slams if boss.phase == 2 else 1
	_set_step(Step.CROUCH)
	boss.hitbox.start(boss.boss_stats().slam_attack, boss.facing)


func exit() -> void:
	boss.visual.held_pose = &""
	boss.hitbox.cancel()
	boss.slam_marker.hide()


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	_elapsed += delta
	boss.hitbox.advance(delta, _step < Step.DROP)
	match _step:
		Step.CROUCH:
			boss.apply_friction(delta)
			if boss.hitbox.is_windup_done():
				_set_step(Step.RISE)
		Step.RISE:
			var offset := boss.target.global_position.x - boss.global_position.x
			boss.velocity.x = clampf(offset * 8.0, -stats.slam_track_speed, stats.slam_track_speed)
			var is_high := (
				boss.global_position.y <= boss.floor_y() - stats.slam_height or boss.is_on_ceiling()
			)
			boss.velocity.y = 0.0 if is_high else -stats.slam_rise_speed
			if is_high and (absf(offset) < 8.0 or _elapsed >= stats.slam_track_time):
				_set_step(Step.HOVER)
				boss.velocity = Vector2.ZERO
				boss.slam_marker.global_position = Vector2(boss.global_position.x, boss.floor_y())
				boss.slam_marker.show()
				boss.visual.warn(stats.slam_attack)
		Step.HOVER:
			boss.velocity = Vector2.ZERO
			if _elapsed >= GameManager.warn_time(stats.slam_hover_time):
				_set_step(Step.DROP)
		Step.DROP:
			boss.velocity = Vector2(0, stats.slam_drop_speed)
			if boss.is_on_floor():
				_set_step(Step.LANDED)
				boss.slam_marker.hide()
				_play_landing()
		Step.LANDED:
			boss.velocity.x = 0.0
			if _elapsed >= LANDING_HIT_TIME:
				boss.hitbox.interrupt()
				if _slams_left > 1:
					_slams_left -= 1
					boss.face_target()
					boss.hitbox.start(stats.slam_attack, boss.facing)
					_set_step(Step.CROUCH)
					return
			if boss.hitbox.phase == Hitbox.Phase.IDLE:
				machine.transition_to(&"Chase")


func _set_step(step: Step) -> void:
	_step = step
	_elapsed = 0.0
	boss.visual.held_pose = AIR_POSES.get(step, &"")


func _play_landing() -> void:
	GameFeel.shake(boss.boss_stats().slam_attack.shake)
	AudioManager.play_at(&"albasti_slam", boss.global_position)
	GameFeel.spawn_dust(boss.arena, boss.global_position, 2.0)
	boss.visual.squash(landing_squash)
	for side: int in [-1, 1]:
		GameFeel.spawn_particles(boss.arena, boss.global_position, side, boss.visual.slash_color)
		if boss.phase > 1:
			for i in boss.boss_stats().slam_hair:
				boss.raise_hair(boss.global_position.x + side * (78.0 + i * boss.boss_stats().hair_spacing), i * boss.boss_stats().hair_delay)
