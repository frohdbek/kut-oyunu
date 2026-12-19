extends TepegozState
## Göz yarı yaralandı: avucunu gözüne bastırıp gölcüğe koşar. Geçerken ocağın üstündeki koyunu devirir:
## şişin akkor ucu ortaya çıkar, ne işe yarayacağı görülsün.

const GIVE_UP := 6.0

var _elapsed := 0.0


func enter() -> void:
	_elapsed = 0.0
	boss.hitbox.cancel()
	boss.skin_open_left = 0.0
	boss.visual.tint = Color.WHITE
	GameFeel.moment(4.0)
	AudioManager.play_at(&"tepegoz_scream", boss.global_position)
	if boss.arena is TepegozArena:
		boss.arena.set_spit_ready(true)


func physics_update(delta: float) -> void:
	_elapsed += delta
	var spot: float = boss.arena.wash_x() if boss.arena is TepegozArena else boss.global_position.x
	var away: float = spot - boss.global_position.x
	if absf(away) > 6.0:
		boss.facing = 1 if away > 0.0 else -1
		boss.velocity.x = boss.facing * boss.boss_stats().reel_speed
	else:
		boss.apply_friction(delta)
	if _elapsed >= boss.boss_stats().reel_time and absf(away) <= 6.0 or _elapsed >= GIVE_UP:
		machine.transition_to(&"Wash")
