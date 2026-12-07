extends YelbegenState
## Hamleler arasında ağır ağır yürür, düşünme süresi dolunca hamle seçer.

var _think_left := 0.0
var _last_move := &""


func enter() -> void:
	_think_left = boss.think_time()


func physics_update(delta: float) -> void:
	if boss.target.is_dead():
		boss.apply_friction(delta)
		return
	boss.face_target()
	var distance := absf(boss.target.global_position.x - boss.global_position.x)
	if distance > boss.stats.attack_range * 0.7:
		boss.walk_forward(delta)
	else:
		boss.apply_friction(delta)
	_think_left -= delta
	if _think_left > 0.0 or not boss.is_facing_target():
		return
	var stats := boss.boss_stats()
	if boss.can_devour():
		_last_move = &"Devour"
	else:
		# Isırık dışındaki hamleler üst üste gelmez.
		_last_move = boss.pick_move(stats.close_moves if distance <= stats.attack_range else stats.far_moves,
				&"" if _last_move == &"Attack" else _last_move)
	machine.transition_to(_last_move)
