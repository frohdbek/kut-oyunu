extends EnemyState
## Solup kaybolur. Sahne silinmez; Enemy.reset() ile yeniden doğar.

var _left := 0.0


func enter() -> void:
	_left = enemy.stats.death_duration


func exit() -> void:
	enemy.visual.tint.a = 1.0


func physics_update(delta: float) -> void:
	_left -= delta
	enemy.apply_friction(delta)
	enemy.visual.tint.a = clampf(_left / enemy.stats.death_duration, 0.0, 1.0)
	if _left <= 0.0:
		enemy.hide()
		enemy.set_physics_process(false)
