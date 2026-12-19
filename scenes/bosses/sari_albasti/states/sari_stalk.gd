extends SariState
## Hamleler arasında yaklaşır; kılığına göre hamle seçer.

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
		boss.walk_forward(delta, boss.boss_stats().goat_speed if boss.is_goat else boss.stats.move_speed)
	else:
		boss.apply_friction(delta)
	_think_left -= delta
	if _think_left > 0.0:
		return
	var move := boss.next_move(distance <= boss.stats.attack_range, _last_move)
	_last_move = move
	if move == &"Chase":
		_think_left = boss.think_time()
		return
	boss.moves_left -= 1
	machine.transition_to(move)
