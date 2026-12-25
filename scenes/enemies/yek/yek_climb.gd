extends EnemyState
## Yerden tavana sıçrar; tavana değince tutunur.

@export var rise_speed := 330.0
@export var limit := 1.0

var _time := 0.0


func enter() -> void:
	_time = 0.0
	var yek := enemy as Yek
	yek.climb_left = yek.climb_cooldown
	GameFeel.spawn_dust(yek.get_parent(), yek.global_position, 0.8)


func physics_update(delta: float) -> void:
	var yek := enemy as Yek
	_time += delta
	yek.velocity = Vector2(yek.facing * 20.0, -rise_speed)
	var ceiling := yek.ceiling_above()
	if yek.is_on_ceiling() or not is_nan(ceiling) and yek.global_position.y - ceiling <= yek.body_height + 6.0:
		if not is_nan(ceiling) or yek.is_on_ceiling():
			yek._cling_to(ceiling if not is_nan(ceiling) else yek.global_position.y - yek.body_height)
			AudioManager.play_at(&"yek_click", yek.global_position)
			machine.transition_to(&"Chase")
	elif _time > limit:
		machine.transition_to(&"Chase")
