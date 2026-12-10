extends TepegozState
## Ocağın başında uyur; BossArena uyandırır.


func physics_update(delta: float) -> void:
	boss.apply_friction(delta)
