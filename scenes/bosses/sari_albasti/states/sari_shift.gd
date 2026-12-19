extends SariState
## Kılık değiştirir: kız tekeye, teke kıza döner. Bu sırada vurulamaz.

var _elapsed := 0.0
var _turned := false


func enter() -> void:
	_elapsed = 0.0
	_turned = false
	boss.is_intangible = true
	AudioManager.play_at(&"albasti_vanish", boss.global_position)


func exit() -> void:
	boss.is_intangible = false
	boss.visual.dissolve = 0.0


func physics_update(delta: float) -> void:
	var half := boss.boss_stats().shift_time * 0.5
	_elapsed += delta
	boss.apply_friction(delta)
	boss.visual.dissolve = 0.9 * (1.0 - clampf(absf(_elapsed - half) / half, 0.0, 1.0))
	if not _turned and _elapsed >= half:
		_turned = true
		boss.take_shape(not boss.is_goat)
		GameFeel.spawn_dust(boss.arena, boss.global_position, 1.4)
	if _elapsed >= half * 2.0:
		machine.transition_to(&"Chase")
