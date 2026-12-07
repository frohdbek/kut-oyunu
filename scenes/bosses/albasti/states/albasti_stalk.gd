extends AlbastiState
## Hamleler arasında hedefe doğru süzülür, düşünme süresi dolunca hamle seçer.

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
	if _think_left <= 0.0:
		_start_move(distance <= boss.stats.attack_range)


func _start_move(is_close: bool) -> void:
	var move := &"Summon"
	if not boss.can_summon():
		# Pençe dışındaki hamleler üst üste gelmez.
		move = boss.pick_move(boss.boss_stats().close_moves if is_close else boss.boss_stats().far_moves,
				&"" if _last_move == &"Attack" else _last_move)
	_last_move = move
	machine.transition_to(move)
