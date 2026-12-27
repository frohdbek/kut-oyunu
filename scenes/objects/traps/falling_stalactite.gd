class_name FallingStalactite
extends Node2D
## Sarkıt: altından geçen oyuncunun üstüne kopar. Önce çatırdar ve toz döker, sonra düşer ve parçalanır.
## Tavana, karonun alt kenarına konur. Dinlenince yerine gelir.

enum State { HANGING, WARNING, FALLING, BROKEN }

const TIP := 42.0 ## Ucun tepeden uzaklığı, px

@export var warn_time := 0.55
@export var gravity := 1100.0
@export var max_drop := 420.0 ## Altında zemin bulunamazsa bu kadar düşer, px
@export var debris_color := Color("4b4448")
@export var crack_sound := &"stone_crack"
@export var shatter_sound := &"stone_shatter"

var state := State.HANGING

var _speed := 0.0
var _left := 0.0
var _floor := 0.0

@onready var rock: Node2D = $Rock
@onready var hazard: Hazard = $Rock/Hazard
@onready var sensor: Area2D = $Sensor


func _ready() -> void:
	sensor.body_entered.connect(_on_body_entered)
	add_to_group(&"cuttable")


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	match state:
		State.WARNING:
			_left -= delta
			rock.position.x = randi_range(-1, 1)
			if _left <= 0.0:
				_fall()
		State.FALLING:
			_speed += gravity * delta
			rock.position.y = minf(rock.position.y + _speed * delta, _floor - TIP)
			hazard.strike()
			if rock.position.y >= _floor - TIP:
				_shatter()


func reset() -> void:
	state = State.HANGING
	_speed = 0.0
	rock.position = Vector2.ZERO
	rock.show()


func _on_body_entered(body: Node2D) -> void:
	if state == State.HANGING and body is Player:
		state = State.WARNING
		_left = GameManager.warn_time(warn_time)
		AudioManager.play_at(crack_sound, global_position)
		GameFeel.puff(get_parent(), global_position + Vector2(0, 6), -1, 3, 0.6)
		GameFeel.puff(get_parent(), global_position + Vector2(0, 6), 1, 3, 0.6)


func _fall() -> void:
	state = State.FALLING
	rock.position.x = 0.0
	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, TIP), global_position + Vector2(0, TIP + max_drop), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	_floor = (hit.position.y - global_position.y) if not hit.is_empty() else TIP + max_drop


func _shatter() -> void:
	state = State.BROKEN
	rock.hide()
	var at := global_position + Vector2(0, _floor)
	AudioManager.play_at(shatter_sound, at)
	GameFeel.shake(3.0)
	GameFeel.spawn_dust(get_parent(), at, 1.1)
	for side: int in [-1, 1]:
		GameFeel.spawn_particles(get_parent(), at + Vector2(0, -4), side, debris_color, 6)


## Ruh kılıcı (Spirit.slash) bunu keser.
func can_be_cut() -> bool:
	return state == State.HANGING


func cut_point(from: Vector2) -> Vector2:
	return Geometry2D.get_closest_point_to_segment(from, global_position, global_position + Vector2(0, TIP))


func cut() -> void:
	AudioManager.play_at(crack_sound, global_position)
	_fall()
