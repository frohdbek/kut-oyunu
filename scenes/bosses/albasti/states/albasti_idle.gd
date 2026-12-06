extends AlbastiState
## Savaş başlayana kadar bekler; BossArena uyandırır.


func physics_update(delta: float) -> void:
	boss.apply_friction(delta)
