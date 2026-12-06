extends AlbastiState
## Gölge klonlarını çağırır, ardından ışınlanarak aralarına karışır.

var _left := 0.0


func enter() -> void:
	_left = boss.boss_stats().summon_time
	boss.is_casting = true
	AudioManager.play_at(&"albasti_summon", boss.global_position)


func exit() -> void:
	boss.is_casting = false


func physics_update(delta: float) -> void:
	_left -= delta
	boss.apply_friction(delta)
	if _left <= 0.0:
		boss.summon_clones()
		machine.transition_to(&"Teleport")
