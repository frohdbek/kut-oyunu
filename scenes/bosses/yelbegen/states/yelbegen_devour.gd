extends YelbegenState
## Ayı yutar: arena ağır ağır kararır. Soluğu bu sırada koparılırsa ay kurtulur, dev daha uzun diz çöker.

var _left := 0.0


func enter() -> void:
	_left = boss.boss_stats().devour_time
	boss.start_devour_cooldown()
	boss.arena.set_darkness(true)
	AudioManager.play_at(&"yelbegen_devour", boss.global_position)


func exit() -> void:
	if not boss.is_dark:
		boss.arena.set_darkness(false)


func physics_update(delta: float) -> void:
	_left -= delta
	boss.apply_friction(delta)
	if _left <= 0.0:
		boss.swallow_moon()
		machine.transition_to(&"Chase")
