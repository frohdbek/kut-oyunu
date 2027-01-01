extends TepegozState
## Çömelir, oyuncunun durduğu yere sıçrar, iki yumruğuyla çakılır. İneceği yer kızıl işaretlidir;
## altında kalan kalkan da tutsa savrulur. İnince göz yere yakındır.

var _elapsed := 0.0
var _in_air := false
var _from := 0.0
var _to := 0.0


func enter() -> void:
	_elapsed = 0.0
	_in_air = false
	boss.face_target()
	boss.hitbox.start(boss.boss_stats().leap_attack, boss.facing)


func exit() -> void:
	boss.visual.held_pose = &""
	boss.hitbox.cancel()
	boss.leap_marker.hide()
	boss.start_attack_cooldown()


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	boss.hitbox.advance(delta, true) # Vuruş iniş anında başlar
	if _in_air:
		_fly(delta)
		return
	boss.apply_friction(delta)
	match boss.hitbox.phase:
		Hitbox.Phase.IDLE:
			machine.transition_to(&"Chase")
		Hitbox.Phase.WINDUP:
			if boss.hitbox.is_windup_done():
				_take_off(stats)


func _take_off(stats: TepegozStats) -> void:
	_in_air = true
	_elapsed = 0.0
	_from = boss.global_position.x
	var aim: float = boss.heard_at.x if boss.is_blind() else boss.target.global_position.x
	_to = boss.arena.clamp_x(aim, 60.0)
	boss.facing = 1 if _to >= _from else -1
	boss.visual.held_pose = &"Airborne"
	boss.velocity.y = -stats.leap_height * 4.0 / stats.leap_time
	boss.leap_marker.global_position = Vector2(_to, boss.global_position.y)
	boss.leap_marker.show()
	GameFeel.spawn_dust(boss.get_parent(), boss.global_position, 1.6)
	GameFeel.shake(2.5)
	AudioManager.play_at(&"swing_heavy", boss.global_position)


## Yay çizer: yerçekimi yerine süreye bağlıdır ki ineceği an hep aynı olsun.
func _fly(delta: float) -> void:
	var stats := boss.boss_stats()
	_elapsed += delta
	var rate := 8.0 * stats.leap_height / (stats.leap_time * stats.leap_time)
	boss.velocity.y = -4.0 * stats.leap_height / stats.leap_time + rate * _elapsed
	boss.velocity.x = (_to - boss.global_position.x) / maxf(stats.leap_time - _elapsed, delta)
	if _elapsed < stats.leap_time * 0.6 or not boss.is_on_floor():
		return
	_in_air = false
	boss.velocity = Vector2.ZERO
	boss.visual.held_pose = &""
	boss.leap_marker.hide()
	boss.hitbox.advance(0.0) # Hazırlık biter, vuruş başlar
	boss.visual.squash(0.14)
	GameFeel.shake(stats.leap_attack.shake * 1.4)
	GameFeel.quake(boss.get_parent(), boss.global_position, stats.leap_quake.x, stats.leap_quake.y)
	AudioManager.play_at(&"tepegoz_slam", boss.global_position)
