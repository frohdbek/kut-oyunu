extends TepegozState
## Göz yarı yaralandı: avucunu gözüne bastırıp gölcüğe yürür.

var _left := 0.0


func enter() -> void:
	_left = boss.boss_stats().reel_time
	boss.hitbox.cancel()
	boss.skin_open_left = 0.0
	GameFeel.moment(4.0)
	AudioManager.play_at(&"tepegoz_scream", boss.global_position)


func physics_update(delta: float) -> void:
	_left -= delta
	var pond: float = boss.arena.pond_x() if boss.arena is TepegozArena else boss.global_position.x
	var away: float = pond - boss.global_position.x
	if absf(away) > 6.0:
		boss.facing = 1 if away > 0.0 else -1
		boss.velocity.x = boss.facing * boss.boss_stats().reel_speed
	else:
		boss.apply_friction(delta)
	if _left <= 0.0 and absf(away) <= 6.0 or _left <= -4.0:
		machine.transition_to(&"Wash")
