extends "res://scenes/enemies/states/enemy_attack.gd"
## Klon tek saldırı yapar, ardından dağılır.


func _finish() -> void:
	enemy.die()
