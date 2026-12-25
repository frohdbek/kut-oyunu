extends "res://scenes/enemies/states/enemy_attack.gd"
## Dönüp savurma ve toprağı yarma: ikisi de tek vuruştur.


func _strike(attack: AttackData) -> void:
	if attack == (enemy as YabanDomuzu).boss_stats().gore_attack:
		(enemy as YabanDomuzu).split_ground()
