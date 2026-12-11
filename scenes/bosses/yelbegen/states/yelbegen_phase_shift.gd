extends YelbegenState
## Üç başı düşer, kalanlar öfkeyle kükrer; dev büyür, canı tam dolar.

var _elapsed := 0.0
var _has_roared := false


func enter() -> void:
	_elapsed = 0.0
	_has_roared = false
	boss.is_intangible = true
	boss.is_ripped = false
	boss.shed_heads()
	boss.swell()
	boss.release_moon()
	GameFeel.moment(6.0)
	GameFeel.spawn_dust(boss.arena, boss.global_position, 2.0)
	AudioManager.play_at(&"yelbegen_kneel", boss.global_position)


func exit() -> void:
	boss.is_intangible = false


func physics_update(delta: float) -> void:
	var duration := boss.boss_stats().phase_shift_time
	_elapsed += delta
	boss.apply_friction(delta)
	if not _has_roared and _elapsed >= duration * 0.55:
		_has_roared = true
		boss.arena.set_rage(true)
		AudioManager.play_at(&"yelbegen_roar", boss.global_position)
		GameFeel.shake(6.0)
	if _elapsed >= duration:
		machine.transition_to(&"Devour")
