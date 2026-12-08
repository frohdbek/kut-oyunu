extends AlbastiState
## Faz 2'ye geçiş: kaybolur, arenanın ortasında belirip ışıkları boğar.

var _elapsed := 0.0
var _moved := false


func enter() -> void:
	_elapsed = 0.0
	_moved = false
	boss.is_intangible = true
	boss.is_casting = true
	AudioManager.play_at(&"albasti_vanish", boss.global_position)


func exit() -> void:
	boss.is_intangible = false
	boss.is_casting = false
	boss.visual.dissolve = 0.0


func physics_update(delta: float) -> void:
	var half := boss.boss_stats().phase_shift_time * 0.5
	_elapsed += delta
	boss.velocity = Vector2.ZERO
	boss.visual.dissolve = 1.0 - clampf(absf(_elapsed - half) / half, 0.0, 1.0)
	if not _moved and _elapsed >= half:
		_moved = true
		boss.global_position = Vector2(boss.arena.center_x(), boss.floor_y())
		boss.arena.set_darkness(true)
		boss.arena.set_rage(true)
		AudioManager.play_at(&"albasti_scream", boss.global_position)
		GameFeel.moment(5.0)
	if _elapsed >= half * 2.0:
		machine.transition_to(&"Summon" if boss.can_summon() else &"Chase")
