extends PlayerAttackState
## Hafif kombo: toparlanma bitmeden yeniden basılırsa sıradaki vuruşa geçer.

var _index := 0


func enter() -> void:
	_index = 0
	begin(player.weapon.light_combo[_index])


func finish() -> void:
	var combo := player.weapon.light_combo
	var next := (_index + 1) % combo.size()
	if player.try_attack(&"light_attack", combo[next]):
		_index = next
		begin(combo[next])
	else:
		super()
