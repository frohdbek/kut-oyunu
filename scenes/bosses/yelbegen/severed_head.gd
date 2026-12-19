class_name SeveredHead
extends Node2D
## Kopan baş: 2. formda arenada diri kalır. Yaklaşana döner, çenesini açar ve ısırır. Bir vuruş onu bir süre susturur.

@export var sense_range := 46.0
@export var open_time := 0.5 ## Çenesi açıkken geçen uyarı, sn
@export var bite_time := 0.3
@export var rest_time := 1.3
@export var quiet_time := 9.0 ## Vurulunca susar, sn

var is_quiet := false

var _left := 0.0
var _mode := &"Idle"
var _drop := Vector2.ZERO ## Boyundan düşerken hız
var _floor := 0.0
var _is_falling := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hazard: Hazard = $Hazard


func _ready() -> void:
	($Hurtbox as Hurtbox).handler = _receive_hit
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
	_left -= delta
	var player := get_tree().get_first_node_in_group(&"player") as Player
	match _mode:
		&"Idle":
			if _left <= 0.0 and player != null and not player.is_dead() \
					and absf(player.global_position.x - global_position.x) < sense_range and absf(player.global_position.y - global_position.y) < 40.0:
				sprite.scale.x = 1.0 if player.global_position.x >= global_position.x else -1.0
				_set_mode(&"Open", open_time)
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


func _set_mode(mode: StringName, time: float) -> void:
	_mode = mode
	_left = time
	sprite.play(mode)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_quiet or _is_falling:
		return Hurtbox.Result.IGNORED
	is_quiet = true
	hit.blood = Color(0.66, 0.08, 0.07, 1)
	_set_mode(&"Quiet", quiet_time)
	return Hurtbox.Result.HIT
