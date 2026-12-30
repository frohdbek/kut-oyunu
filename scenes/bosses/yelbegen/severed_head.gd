class_name SeveredHead
extends Node2D
## Kopan baş: 2. formda arenada diri kalır. Yaklaşana döner, çenesini açar ve ısırır. Bir vuruş onu bir süre susturur.
## Dev onu kapıp savurabilir (HeadThrow); havadayken vurulursa geri uçup deve çarpar.

@export var sense_range := 46.0
@export var open_time := 0.5 ## Çenesi açıkken geçen uyarı, sn
@export var bite_time := 0.3
@export var rest_time := 1.3
@export var throw_time := 0.95 ## Savrulunca yere inene kadar, sn
@export var fall_pull := -240.0 ## Eksi: önce dik iner, sonra yere yatarak gelir; kılıçla karşılanabilsin
@export var return_speed := 520.0 ## Geri vurulunca deve dönüşü, px/sn
@export var quiet_time := 9.0 ## Vurulunca susar, sn

var is_quiet := false

var _left := 0.0
var _mode := &"Idle"
var _drop := Vector2.ZERO ## Boyundan düşerken hız
var _floor := 0.0
var _is_falling := false
var _boss: Boss ## Savuran dev; Yelbegen diye yazılmaz, sahneler birbirini yükler
var _lands_at := Vector2.ZERO
var _flight := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hazard: Hazard = $Hazard
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	hurtbox.handler = _receive_hit
	_set_mode(&"Idle", 0.6)


## Devin boynundan kopup `to` noktasına düşer.
func fall_from(from: Vector2, to: Vector2) -> void:
	const TIME := 0.75
	global_position = from
	_floor = to.y
	_drop = Vector2((to.x - from.x) / TIME, (to.y - from.y) / TIME - 0.5 * 700.0 * TIME)
	_is_falling = true


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if _is_falling:
		_drop.y += 700.0 * delta
		global_position += _drop * delta
		sprite.rotation += delta * 7.0
		if global_position.y >= _floor and _drop.y > 0.0:
			_is_falling = false
			global_position.y = _floor
			sprite.rotation = 0.0
			GameFeel.spawn_dust(get_parent(), global_position, 1.0)
			GameFeel.shake(3.0)
			AudioManager.play_at(&"hit_heavy", global_position)
		return
	if _mode in [&"Held", &"Thrown", &"Returned"]:
		_fly(delta)
		return
	_left -= delta
	var player := get_tree().get_first_node_in_group(&"player") as Player
	match _mode:
		&"Idle":
			if _left <= 0.0 and player != null and not player.is_dead() \
					and absf(player.global_position.x - global_position.x) < sense_range and absf(player.global_position.y - global_position.y) < 40.0:
				sprite.scale.x = 1.0 if player.global_position.x >= global_position.x else -1.0
				_set_mode(&"Open", GameManager.warn_time(open_time))
				AudioManager.play_at(&"yelbegen_windup", global_position)
		&"Open":
			if _left <= 0.0:
				_set_mode(&"Bite", bite_time)
				AudioManager.play_at(&"yelbegen_bite", global_position)
		&"Bite":
			if _left > bite_time - 0.14:
				hazard.strike(int(sprite.scale.x))
			if _left <= 0.0:
				_set_mode(&"Idle", rest_time)
		&"Quiet":
			if _left <= 0.0:
				is_quiet = false
				_set_mode(&"Idle", 0.5)


func can_be_lifted() -> bool:
	return not is_quiet and not _is_falling and _mode in [&"Idle", &"Open"]


func lift(by: Boss) -> void:
	_boss = by
	_flight = 0.0
	_mode = &"Held"
	sprite.play(&"Open")


## Hamle yarıda kaldı: baş olduğu yerden düşer.
func drop() -> void:
	if _mode == &"Held":
		_mode = &"Idle"
		fall_from(global_position, Vector2(global_position.x, _floor))


func throw(to: Vector2) -> void:
	_mode = &"Thrown"
	hurtbox.scale = Vector2(1.7, 1.9) # Geri vurmak için cömert pay
	_lands_at = to
	_flight = 0.0
	_drop = Vector2((to.x - global_position.x) / throw_time, (to.y - global_position.y) / throw_time - 0.5 * fall_pull * throw_time)
	sprite.play(&"Bite")
	AudioManager.play_at(&"swing_heavy", global_position)


func _fly(delta: float) -> void:
	_flight += delta
	queue_redraw()
	if not is_instance_valid(_boss) or _boss.is_dead():
		_mode = &"Idle"
		fall_from(global_position, Vector2(global_position.x, _floor))
		return
	var grip := _boss.global_position + Vector2(_boss.facing * 39.0, -152.0 * _boss.visual.size_scale)
	match _mode:
		&"Held":
			global_position = global_position.lerp(grip, 1.0 - exp(-7.0 * delta))
			sprite.rotation = sin(_flight * 22.0) * 0.15
		&"Thrown":
			_drop.y += fall_pull * delta
			global_position += _drop * delta
			sprite.rotation += delta * 13.0
			hazard.strike(1 if _drop.x > 0.0 else -1)
			if global_position.y >= _lands_at.y and _drop.y > 0.0:
				global_position = _lands_at
				sprite.rotation = 0.0
				queue_redraw()
				GameFeel.spawn_dust(get_parent(), global_position, 1.3)
				GameFeel.shake(4.0)
				AudioManager.play_at(&"hit_heavy", global_position)
				_set_mode(&"Idle", rest_time)
		&"Returned":
			var goal := _boss.global_position + Vector2(0, -92.0)
			global_position = global_position.move_toward(goal, return_speed * delta)
			sprite.rotation -= delta * 20.0
			if global_position.distance_to(goal) < 8.0:
				_boss.call(&"struck_by_head")
				_mode = &"Quiet"
				is_quiet = true
				_left = quiet_time
				sprite.play(&"Quiet")
				fall_from(global_position, Vector2(_boss.arena.clamp_x(global_position.x + _boss.facing * 70.0, 26.0), _floor))


## Savrulan başın ineceği yer.
func _draw() -> void:
	if _mode != &"Thrown":
		return
	var ready := clampf(_flight / throw_time, 0.0, 1.0)
	draw_set_transform(to_local(_lands_at), 0.0, Vector2(1.0, 0.28))
	draw_arc(Vector2.ZERO, lerpf(32.0, 18.0, ready), 0.0, TAU, 20, Color(1.0, 0.78, 0.25, 0.4 + ready * 0.6), 2.5)
	draw_set_transform(Vector2.ZERO)


func _set_mode(mode: StringName, time: float) -> void:
	hurtbox.scale = Vector2.ONE
	_mode = mode
	_left = time
	sprite.play(mode)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if _mode == &"Thrown":
		_mode = &"Returned"
		queue_redraw()
		hit.blood = Color(0.66, 0.08, 0.07, 1)
		GameFeel.hit_stop(6)
		AudioManager.play_at(&"parry", global_position)
		return Hurtbox.Result.HIT
	if is_quiet or _is_falling or _mode in [&"Held", &"Returned"]:
		return Hurtbox.Result.IGNORED
	is_quiet = true
	hit.blood = Color(0.66, 0.08, 0.07, 1)
	_set_mode(&"Quiet", quiet_time)
	return Hurtbox.Result.HIT
