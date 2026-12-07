extends PlayerAttackState
## Koşudan ve takladan çıkan tek vuruş. Saldırıyı silahın verilen alanından alır.

@export var attack_property := &"sprint_attack"


func enter() -> void:
	begin(player.weapon.get(attack_property))
