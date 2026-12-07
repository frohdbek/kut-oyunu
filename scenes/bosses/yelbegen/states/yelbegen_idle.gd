extends YelbegenState
## Uyur; BossArena uyandırır.


func physics_update(delta: float) -> void:
	boss.apply_friction(delta)
