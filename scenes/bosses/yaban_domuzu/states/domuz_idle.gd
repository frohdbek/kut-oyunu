extends EnemyState
## Savaş başlayana kadar bekler; BossArena uyandırır.


func physics_update(delta: float) -> void:
	enemy.apply_friction(delta)
