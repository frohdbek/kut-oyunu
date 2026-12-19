extends TepegozState
## Hamleler arasında ağır ağır yürür, düşünme süresi dolunca hamle seçer.
## Bacaklarının arasına gireni hemen çiğner. Gözlüyken oyuncuya, körken son duyduğu yere yürür; önündeki ruhu görürse kapmaya gelir.

var _think_left := 0.0
var _last_move := &""


func enter() -> void:
	_think_left = boss.think_time()


func physics_update(delta: float) -> void:
	if boss.target == null or boss.target.is_dead():
		boss.apply_friction(delta)
		return
	if boss.wants_snatch():
		machine.transition_to(&"Snatch")
		return
	var aim := boss.target.global_position
	if boss.is_blind():
		if not boss.can_hear_target():
			boss.apply_friction(delta) # Sessizlikte durup dinler.
			return
		aim = boss.heard_at
	if boss.is_underfoot():
		# Dibindekine dönmeye çalışmaz: ayağını kaldırır.
		boss.apply_friction(delta)
		_think_left = minf(_think_left, boss.boss_stats().underfoot_think) - delta
		if _think_left <= 0.0:
			_last_move = &"stomp"
			boss.choose_attack(_last_move)
			machine.transition_to(&"Attack")
		return
	boss.face_target()
	var distance := absf(aim.x - boss.global_position.x)
	var stats := boss.boss_stats()
	if distance > stats.attack_range * 0.7:
		boss.walk_forward(delta, stats.blind_speed if boss.is_blind() else stats.move_speed)
	else:
		boss.apply_friction(delta)
	_think_left -= delta
	if _think_left > 0.0 or (not boss.is_blind() and not boss.is_facing_target()):
		return
	var is_close := distance <= stats.attack_range
	var moves := stats.close_moves if is_close else stats.far_moves
	if boss.is_blind():
		moves = stats.close_moves if is_close else stats.blind_far_moves
	# Savurma dışındaki hamleler üst üste gelmez.
	_last_move = boss.pick_move(moves, &"" if _last_move == &"swipe" else _last_move)
	if _last_move == &"Chase":
		_think_left = boss.think_time()
		return
	if _last_move == &"leap":
		machine.transition_to(&"Leap")
		return
	boss.choose_attack(_last_move)
	machine.transition_to(&"Attack")
