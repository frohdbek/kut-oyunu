extends EnemyState
## Yıkılır ve kalır: beden dağılmaz.

var is_settled := false


func enter() -> void:
	enemy.z_index = -1
	if not is_settled and enemy.target != null: # Alp'in gittiği yönün tersine kayarak yıkılır: üst üste kalmasınlar
		var way := signf(enemy.target.velocity.x) if absf(enemy.target.velocity.x) > 20.0 else signf(enemy.target.global_position.x - enemy.global_position.x)
		enemy.velocity.x = -way * 250.0
	if is_settled:
		enemy.visual.play(&"Dead")
		enemy.visual.sprite.frame = 99
		(enemy as YabanDomuzu).embers.reveal = 1.0


func physics_update(delta: float) -> void:
	enemy.velocity.x = move_toward(enemy.velocity.x, 0.0, 260.0 * delta)
