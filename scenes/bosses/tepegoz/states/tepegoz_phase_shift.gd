extends TepegozState
## Kızgın şiş gözüne saplandı: çığlık atar, debelenir, sonra sesi dinlemeye başlar.

var _elapsed := 0.0
var _has_roared := false


func enter() -> void:
	_elapsed = 0.0
	_has_roared = false
	boss.is_intangible = true
	boss.hitbox.cancel()
	GameFeel.moment(8.0)
	GameFeel.spawn_particles(boss.get_parent(), boss.eye.global_position, boss.facing, Color(1.0, 0.55, 0.2), 26)
	AudioManager.play_at(&"tepegoz_blind", boss.eye.global_position)


func exit() -> void:
	boss.is_intangible = false
	if boss.arena is TepegozArena:
		(boss.arena as TepegozArena).open_sword(2)


func physics_update(delta: float) -> void:
	var duration := boss.boss_stats().phase_shift_time
	_elapsed += delta
	boss.apply_friction(delta)
	if not _has_roared and _elapsed >= duration * 0.6:
		_has_roared = true
		boss.arena.set_rage(true)
		AudioManager.play_at(&"tepegoz_roar", boss.global_position)
		GameFeel.shake(6.0)
	if _elapsed >= duration:
		machine.transition_to(&"Chase")
