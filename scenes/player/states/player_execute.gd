extends PlayerAttackState
## Kutu koparılmış düşmana bitirici vuruş. Bu sırada oyuncu yaralanmaz; isabet Tin kazandırır.


func enter() -> void:
	player.is_invulnerable = true
	player.hitbox.start(player.weapon.execute_attack, player.facing)
	player.hitbox.critical_multiplier = player.weapon.critical_multiplier


func exit() -> void:
	super()
	player.is_invulnerable = false
