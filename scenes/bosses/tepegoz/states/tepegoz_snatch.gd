extends TepegozState
## Göz ruhu gördü: dev başını kaldırır, elini ruha uzatır. Yetişirse Tin'ini emer.

var _elapsed := 0.0
var _has_grabbed := false


func enter() -> void:
	_elapsed = 0.0
	_has_grabbed = false
	boss.start_snatch_cooldown()
	AudioManager.play_at(&"tepegoz_windup", boss.global_position)


func physics_update(delta: float) -> void:
	var stats := boss.boss_stats()
	_elapsed += delta
	boss.apply_friction(delta)
	if _elapsed < stats.snatch_windup:
		return
	if not _has_grabbed:
		_has_grabbed = true
		boss.try_snatch()
	if _elapsed >= stats.snatch_time:
		machine.transition_to(&"Chase")
