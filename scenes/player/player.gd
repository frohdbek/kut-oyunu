class_name Player
extends CharacterBody2D
## Alp. Ortak hareket yardımcıları burada, davranışlar StateMachine altındaki durumlarda.

@export var stats: PlayerStats

var facing := 1
## Takla i-frame'i sırasında true olur. Hurtbox (Aşama 2) bunu kontrol edecek.
var is_invulnerable := false

var _coyote_left := 0.0
var _jump_buffer_left := 0.0
var _roll_buffer_left := 0.0
var _roll_cooldown_left := 0.0

@onready var state_machine: StateMachine = $StateMachine
@onready var visual: PlayerVisual = $Visual
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	state_machine.state_changed.connect(visual.play)
	state_machine.start()


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	state_machine.physics_update(delta)
	move_and_slide()
	visual.set_facing(facing)
	visual.set_invulnerable(is_invulnerable)


func move_input() -> float:
	return Input.get_axis(&"move_left", &"move_right")


func apply_gravity(delta: float) -> void:
	var gravity := stats.rise_gravity() if velocity.y < 0.0 else stats.fall_gravity()
	velocity.y = minf(velocity.y + gravity * delta, stats.max_fall_speed)


func apply_ground_movement(delta: float) -> void:
	var direction := move_input()
	var rate := stats.ground_friction if is_zero_approx(direction) else stats.ground_acceleration
	_move_horizontally(direction, rate * delta)


func apply_air_movement(delta: float) -> void:
	_move_horizontally(move_input(), stats.air_acceleration * delta)


func face_input() -> void:
	var direction := move_input()
	if not is_zero_approx(direction):
		facing = 1 if direction > 0.0 else -1


## Zıplama isteği varsa ve izin varsa isteği tüketip true döner.
func try_jump() -> bool:
	if _jump_buffer_left <= 0.0 or _coyote_left <= 0.0:
		return false
	_jump_buffer_left = 0.0
	_coyote_left = 0.0
	return true


## Takla isteği varsa ve izin varsa isteği tüketip true döner.
func try_roll() -> bool:
	if _roll_buffer_left <= 0.0 or _roll_cooldown_left > 0.0 or not is_on_floor():
		return false
	_roll_buffer_left = 0.0
	return true


func start_roll_cooldown() -> void:
	_roll_cooldown_left = stats.roll_cooldown


func respawn(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	state_machine.transition_to(&"Idle")
	camera.reset_smoothing()


func _move_horizontally(direction: float, max_change: float) -> void:
	velocity.x = move_toward(velocity.x, direction * stats.move_speed, max_change)
	face_input()


func _update_timers(delta: float) -> void:
	_coyote_left = stats.coyote_time if is_on_floor() else _coyote_left - delta
	_roll_cooldown_left -= delta
	_jump_buffer_left -= delta
	_roll_buffer_left -= delta
	if Input.is_action_just_pressed(&"jump"):
		_jump_buffer_left = stats.input_buffer_time
	if Input.is_action_just_pressed(&"roll"):
		_roll_buffer_left = stats.input_buffer_time
