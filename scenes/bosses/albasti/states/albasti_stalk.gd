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
		move = _pick(boss.boss_stats().close_moves if is_close else boss.boss_stats().far_moves)
	_last_move = move
	machine.transition_to(move)


## Ağırlıklı rastgele seçim. Pençe dışındaki hamleler üst üste gelmez.
func _pick(moves: Dictionary[StringName, float]) -> StringName:
	var options := moves.duplicate()
	if _last_move != &"Attack":
		options.erase(_last_move)
	var total := 0.0
	for weight: float in options.values():
		total += weight
	var roll := randf() * total
	for move: StringName in options:
		roll -= options[move]
		if roll <= 0.0:
			return move
	return &"Chase"
