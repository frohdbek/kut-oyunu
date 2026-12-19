extends SariState
## Kaybolup hedefin ardında belirir ve pençeye geçer: hep arkadan vurur.

var _elapsed := 0.0
var _moved := false


func enter() -> void:
	_elapsed = 0.0
	_moved = false
	boss.is_intangible = true
	AudioManager.play_at(&"albasti_vanish", boss.global_position)


func exit() -> void:
	boss.is_intangible = false
	boss.visual.dissolve = 0.0


func physics_update(delta: float) -> void:
	var fade := boss.boss_stats().teleport_fade
	_elapsed += delta
	boss.velocity.x = 0.0
	boss.visual.dissolve = 1.0 - clampf(absf(_elapsed - fade) / fade, 0.0, 1.0)
	if not _moved and _elapsed >= fade:
		_moved = true
		boss.step_behind_target()
	if _elapsed >= fade * 2.0:
		machine.transition_to(&"Chase" if boss.target.is_dead() else &"Attack")
