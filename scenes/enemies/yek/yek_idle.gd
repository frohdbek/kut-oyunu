extends "res://scenes/enemies/states/enemy_idle.gd"
## Tavandaysa kıpırdamadan asılı kalır.


func physics_update(delta: float) -> void:
	super(delta)
	if (enemy as Yek).on_ceiling:
		enemy.velocity = Vector2.ZERO
