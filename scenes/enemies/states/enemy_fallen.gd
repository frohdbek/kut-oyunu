extends EnemyState
## Savrulup yere serilme: havada uçar, yere çarpar, bir süre yatar, doğrulur.

@export var lie_time := 0.6
@export var rise_time := 0.35
@export var min_air_time := 0.08 ## İlk karelerde eski zemin bilgisi yere çarptı sanılmasın

@export var land_shake := 1.2
@export var land_squash := 0.2

var _time := 0.0
var _left := 0.0
var _has_landed := false
var _is_rising := false


func enter() -> void:
	_time = 0.0
	_has_landed = false
	_is_rising = false


func physics_update(delta: float) -> void:
	_time += delta
	if not _has_landed:
		if enemy.is_on_floor() and _time >= min_air_time:
			_land()
		return
	enemy.apply_friction(delta)
	_left -= delta
	if _left > 0.0:
		return
	if _is_rising:
		machine.transition_to(&"Chase")
		return
	_is_rising = true
	_left = rise_time
	enemy.visual.play(&"Fallen_up")


func _land() -> void:
	_has_landed = true
	_left = lie_time
	AudioManager.play_at(&"body_fall", enemy.global_position)
	GameFeel.spawn_dust(enemy.get_parent(), enemy.global_position, 1.3)
	GameFeel.shake(land_shake)
	enemy.visual.squash(land_squash)
