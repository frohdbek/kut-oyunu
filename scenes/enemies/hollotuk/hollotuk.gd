class_name Hollotuk
extends Enemy
## Hollotuk: hortumun içindeki ruh. Dalın üstünde gidip gelir, alp'i görünce ona yürür; değdiğini savurur
## (bloklanmaz, yere serer). Kılıç işlemez; büyülerden yalnızca Yel Soluğu dağıtır. Ya da ruh hortumun içine girip ortadaki iyenin kutunu
## koparır: ilkinde hortum durulur (`calm_time`), ikincisinde dağılır.

@export var gust: AttackData
@export var patrol_range := 96.0 ## Doğduğu yerin iki yanına gidip gelme, px
@export_range(0.0, 1.0) var rip_share := 0.5 ## Her koparışın götürdüğü can payı
@export var calm_time := 2.6 ## Koparılınca durulduğu süre, sn: savurmaz, yürümez
@export var reach := 26.0 ## Bu kadar yakındakini savurur

var _noticed := false


func _ready() -> void:
	super()
	add_to_group(&"wind_things")


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
	if state_machine.current.name in [&"Dead", &"Stunned"]:
		velocity.x = 0.0
		state_machine.physics_update(delta)
		move_and_slide()
		return
	_watch()
	var speed := stats.move_speed
	if _noticed:
		facing = 1 if target.global_position.x > global_position.x else -1
		speed *= 1.4
	elif absf(global_position.x - _spawn_position.x) > patrol_range:
		facing = 1 if global_position.x < _spawn_position.x else -1
	if not walk_forward(delta, speed) and not _noticed:
		facing = -facing # Dalın ucunda ya da duvarda döner
	move_and_slide()
	hitbox.advance(delta)
	if hitbox.phase == Hitbox.Phase.IDLE and _noticed and target.global_position.distance_to(global_position) <= reach and gust != null:
		hitbox.start(gust, facing)
	visual.set_facing(facing)
	visual.set_motion(absf(velocity.x))
	visual.show_attack(hitbox)


func reset() -> void:
	super()
	_noticed = false
	hitbox.cancel()


func _watch() -> void:
	if target == null or target.is_dead():
		_noticed = false
		return
	var distance := target.global_position.distance_to(global_position)
	if not _noticed and distance <= notice_range():
		_noticed = true
		AudioManager.play_at(stats.alert_sound, global_position)
		state_machine.transition_to(&"Chase")
	elif _noticed and distance > stats.lose_range:
		_noticed = false
		state_machine.transition_to(&"Idle")


## Yel Soluğu hortumu kendi yeliyle dağıtır (`SpellData.Effect.WIND`).
func blow_point() -> Vector2:
	return hurtbox.global_position


func be_blown() -> void:
	if not is_dead():
		die()


## Rüzgâra kılıç işlemez.
func _receive_hit(_hit: HitInfo) -> Hurtbox.Result:
	return Hurtbox.Result.IGNORED


func can_be_ripped() -> bool:
	return stats.can_be_ripped and not is_dead()


## Ruh iyenin kutunu koparır: hortum önce durulur, canı bitince dağılır.
func rip_kut(_duration: float) -> void:
	hitbox.cancel()
	visual.flash()
	health.take_damage(health.max_health * rip_share)
	_show_health_bar(true)
	if health.is_empty():
		die()
		return
	stun_time = calm_time
	state_machine.transition_to(&"Stunned")
