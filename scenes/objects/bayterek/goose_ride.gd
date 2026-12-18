class_name GooseRide
extends AnimatableBody2D
## Göğün kazı: kamı sırtında taşıyan ak kuş. Uykudadır, yalnızca ruh düğümünü çözünce uyanır (`open`, kalıcı).
## Sırtına basan bedeni `travel` kadar öteye götürür; boş kalınca alp'e yakın uca döner. Düğümün yeri sırtıdır.

@export var travel := Vector2(800, 0)
@export var speed := 118.0
@export var board_time := 0.45 ## Binildikten sonra havalanmadan önce, sn
@export var linger := 1.6 ## Boş kazın dönmeden önce beklediği süre, sn

var is_awake := false

var _at := 0.0 ## 0 doğduğu uç, 1 öbür uç
var _goal := 0.0
var _hold := 0.0
var _home := Vector2.ZERO
var _was_ridden := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var sensor: Area2D = $Sensor


func _ready() -> void:
	_home = global_position
	sprite.play(&"Sleep")
	sprite.flip_h = travel.x < 0.0


func open(instant := false) -> void:
	is_awake = true
	sprite.play(&"Idle")
	if not instant:
		AudioManager.play_at(&"birds_flush", global_position)
		GameFeel.spawn_dust(get_parent(), global_position, 0.8)


func reset() -> void:
	_at = 0.0
	_goal = 0.0
	_hold = 0.0
	_was_ridden = false
	global_position = _home


func is_ridden() -> bool:
	for body in sensor.get_overlapping_bodies():
		if body is Player and body.is_on_floor() and not body.is_dead():
			return true
	return false


func _physics_process(delta: float) -> void:
	if not is_awake or GameFeel.is_frozen():
		return
	var ridden := is_ridden()
	if ridden and not _was_ridden and is_equal_approx(_at, _goal):
		_goal = 1.0 - roundf(_at) # Duran kaza binen öbür uca gider
		_hold = board_time
	elif not ridden and (_was_ridden or is_equal_approx(_at, _goal)):
		var wanted := _nearest_end()
		if not is_equal_approx(wanted, _goal):
			_goal = wanted
			_hold = linger
	_was_ridden = ridden
	_hold -= delta
	if _hold > 0.0 or is_equal_approx(_at, _goal):
		return
	var pace := speed * (1.0 if ridden else 1.7) / travel.length()
	var ease_in := clampf(minf(_at, 1.0 - _at) * travel.length() / 60.0, 0.25, 1.0)
	if absf(travel.x) > 1.0:
		sprite.flip_h = (_goal - _at) * travel.x < 0.0
	_at = move_toward(_at, _goal, pace * ease_in * delta)
	global_position = _home + travel * _at


func _nearest_end() -> float:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return _goal
	return 0.0 if player.global_position.distance_to(_home) <= player.global_position.distance_to(_home + travel) else 1.0
