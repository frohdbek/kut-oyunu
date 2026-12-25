extends EnemyState
## Av: yerde koşup sıçrama uzaklığında durur, beklerken geri kaçar ya da tavana tırmanır;
## tavandayken alp'in üstüne sürünür. Tavan bittiyse kendini bırakır.

@export var keep_away := 62.0 ## Beklerken bundan yakına sokulmaz
@export var climb_chance := 0.55
@export var hang_limit := 3.2 ## Tavanda en çok bu kadar oyalanır, sn

var _hang := 0.0
var _wants_up := false


func enter() -> void:
	_hang = 0.0
	_wants_up = randf() < climb_chance


func physics_update(delta: float) -> void:
	var yek := enemy as Yek
	if not yek.can_sense_target(yek.stats.lose_range):
		if yek.on_ceiling:
			yek.velocity = Vector2.ZERO
		machine.transition_to(&"Idle")
	elif yek.on_ceiling:
		_hunt_above(yek, delta)
	else:
		_hunt_below(yek, delta)


func _hunt_above(yek: Yek, delta: float) -> void:
	_hang += delta
	var offset := yek.target.global_position.x - yek.global_position.x
	if absf(offset) > 6.0:
		yek.facing = 1 if offset > 0.0 else -1
	if absf(offset) < 16.0 and yek.can_drop():
		machine.transition_to(&"Attack")
	elif absf(offset) < 6.0:
		yek.velocity = Vector2.ZERO
	elif not yek.crawl(yek.facing, delta) or _hang > hang_limit:
		yek.let_go()
		yek.climb_left = yek.climb_cooldown


func _hunt_below(yek: Yek, delta: float) -> void:
	if not yek.is_on_floor():
		return
	yek.face_target()
	var gap := absf(yek.target.global_position.x - yek.global_position.x)
	if yek.can_attack():
		machine.transition_to(&"Attack")
	elif _wants_up and gap < 150.0 and yek.wants_to_climb():
		machine.transition_to(&"Climb")
	elif gap < keep_away and yek.is_facing_target():
		_back_off(yek, delta)
	elif not yek.is_facing_target() or yek.is_in_attack_position(0.8):
		yek.apply_friction(delta)
	else:
		yek.walk_forward(delta)


## Yüzü alp'te, geri geri kaçar; ardında zemin yoksa durur.
func _back_off(yek: Yek, delta: float) -> void:
	yek.floor_check.position.x = -absf(yek.floor_check.position.x) * yek.facing
	yek.floor_check.force_raycast_update()
	if yek.floor_check.is_colliding():
		yek.velocity.x = -yek.facing * yek.stats.move_speed * 0.8
	else:
		yek.apply_friction(delta)
