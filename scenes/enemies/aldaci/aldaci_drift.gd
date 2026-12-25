extends EnemyState
## Alp ile arasını açık tutar: uzaktaysa ağır ağır süzülür, sokulana sırtını dönmeden geri çekilir.

@export var near := 96.0
@export var far := 134.0


func physics_update(delta: float) -> void:
	var envoy := enemy as Aldaci
	envoy.face_target()
	if not envoy.can_sense_target(envoy.stats.lose_range):
		machine.transition_to(&"Idle")
	elif envoy.can_attack():
		machine.transition_to(&"Attack")
	elif envoy.gap() < near:
		_drift_back(envoy, delta)
	elif envoy.gap() > far and envoy.is_facing_target():
		envoy.walk_forward(delta)
	else:
		envoy.apply_friction(delta)


## Yüzü alp'te geriye süzülür; ardında zemin bitiyorsa durur.
func _drift_back(envoy: Aldaci, delta: float) -> void:
	envoy.floor_check.position.x = -absf(envoy.floor_check.position.x) * envoy.facing
	envoy.floor_check.force_raycast_update()
	if envoy.floor_check.is_colliding():
		envoy.velocity.x = move_toward(envoy.velocity.x, -envoy.facing * envoy.stats.move_speed * 0.9, envoy.stats.friction * delta)
	else:
		envoy.apply_friction(delta)
