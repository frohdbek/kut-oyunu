class_name DevSepeti
extends AnimatableBody2D
## Devin sepeti: içine gireni koyun sanıp yatağına çeker. Alp'e yakın uçta bekler. Düğümün yeri sepetin tabanı, alt uçta.
## Dev ölünce de çalışır: halatı artık kimse tutmaz, taş ağırlık çeker (el görünmez).

const HAND_AT := Vector2(0, -84) ## Elin kulpu tuttuğu yer

@export var travel := Vector2(0, -672)
@export var speed := 122.0
@export var board_time := 0.9 ## İçine girildikten sonra, sn
@export var arena: BossArena

var _at := 0.0
var _hold := 0.0
var _home := Vector2.ZERO
var _goal := 0.0
var _was_ridden := false
var _creak := 0.0

@onready var sensor: Area2D = $Sensor
@onready var hand: AnimatedSprite2D = $Hand
@onready var arm: Sprite2D = $Hand/Arm


func _ready() -> void:
	_home = global_position
	hand.play(&"Grip")
	reset.call_deferred()


## Bölüm açılırken ve dirilince alp'e yakın uçta durur.
func reset() -> void:
	_was_ridden = false
	_hold = 0.0
	_goal = _nearest_end()
	_at = _goal
	global_position = _home + travel * _at


func is_ridden() -> bool:
	for body in sensor.get_overlapping_bodies():
		if body is Player and body.is_on_floor() and not body.is_dead():
			return true
	return false


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	hand.visible = arena == null or not arena.is_defeated()
	var ridden := is_ridden()
	if ridden and not _was_ridden and is_equal_approx(_at, _goal):
		_goal = 1.0 - roundf(_at)
		_hold = board_time
		AudioManager.play_at(&"log_creak", global_position)
	elif not ridden and is_equal_approx(_at, _goal) and not is_equal_approx(_nearest_end(), _goal):
		_goal = _nearest_end()
		_hold = 0.3
	_was_ridden = ridden
	_hold -= delta
	if _hold > 0.0 or is_equal_approx(_at, _goal):
		return
	_creak -= delta
	if _creak <= 0.0:
		_creak = 2.1
		AudioManager.play_at(&"sepet_ceker", global_position)
	var ease_in := clampf(minf(_at, 1.0 - _at) * travel.length() / 60.0, 0.2, 1.0)
	_at = move_toward(_at, _goal, speed * (1.0 if ridden else 1.8) / travel.length() * ease_in * delta)
	global_position = _home + travel * _at


func _nearest_end() -> float:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return _goal
	return 0.0 if absf(player.global_position.y - _home.y) <= absf(player.global_position.y - _home.y - travel.y) else 1.0
