class_name Enemy
extends CharacterBody2D
## Düşmanların ortak tabanı. Davranış durumlarda, sayılar EnemyStats içinde.

signal died(enemy: Enemy)

@export var stats: EnemyStats
@export_enum("Sol:-1", "Sağ:1") var start_facing := -1

var facing := -1
var target: Player

var _spawn_position: Vector2
var _poise_left := 0.0
var _poise_reset_left := 0.0
var _cooldown_left := 0.0

@onready var state_machine: StateMachine = $StateMachine
@onready var visual: CharacterVisual = $Visual
@onready var health: HealthComponent = $Health
@onready var hitbox: Hitbox = $Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var floor_check: RayCast2D = $FloorCheck
@onready var health_bar: StatBar = $HealthBar


func _ready() -> void:
	_spawn_position = global_position
	health.max_health = stats.max_health
	health.changed.connect(health_bar.set_value)
	hurtbox.handler = _receive_hit
	hitbox.hit_resolved.connect(_on_hit_resolved)
	state_machine.state_changed.connect(visual.play)
	state_machine.start()
	reset()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	_cooldown_left -= delta
	_poise_reset_left -= delta
	if _poise_reset_left <= 0.0:
		_poise_left = stats.poise
	velocity.y = minf(velocity.y + stats.gravity * delta, stats.max_fall_speed)
	state_machine.physics_update(delta)
	move_and_slide()
	visual.set_facing(facing)
	visual.show_attack(hitbox)


## Başlangıç hâline döndürür (oyuncu ölünce, ileride ağaçta dinlenince).
func reset() -> void:
	state_machine.transition_to(&"Idle")
	global_position = _spawn_position
	velocity = Vector2.ZERO
	facing = start_facing
	_poise_left = stats.poise
	_cooldown_left = 0.0
	health.reset()
	health_bar.hide()
	show()
	set_physics_process(true)


func is_dead() -> bool:
	return health.is_empty()


func die() -> void:
	if state_machine.current.name == &"Dead":
		return
	health.take_damage(health.current)
	health_bar.hide()
	state_machine.transition_to(&"Dead")
	died.emit(self)


func can_sense_target(distance: float) -> bool:
	if target == null or target.is_dead():
		return false
	var offset := target.global_position - global_position
	return absf(offset.x) <= distance and absf(offset.y) <= stats.vertical_range


func can_attack() -> bool:
	return _cooldown_left <= 0.0 and can_sense_target(stats.attack_range)


func start_attack_cooldown() -> void:
	_cooldown_left = stats.attack_cooldown


func face_target() -> void:
	var offset := target.global_position.x - global_position.x
	if absf(offset) > 4.0:
		facing = 1 if offset > 0.0 else -1


## Baktığı yöne yürür, uçurum kenarında durur.
func walk_forward(delta: float) -> void:
	floor_check.position.x = absf(floor_check.position.x) * facing
	floor_check.force_raycast_update()
	if floor_check.is_colliding():
		velocity.x = facing * stats.move_speed
	else:
		apply_friction(delta)


func apply_friction(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, stats.friction * delta)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_dead():
		return Hurtbox.Result.IGNORED
	var was_stunned := state_machine.current.name == &"Stunned"
	health.take_damage(hit.damage * (hit.critical_multiplier if was_stunned else 1.0))
	health_bar.show()
	visual.flash()
	if is_dead():
		velocity.x = hit.direction * hit.attack.knockback
		die()
		return Hurtbox.Result.HIT
	_poise_left -= hit.attack.poise_damage
	_poise_reset_left = stats.poise_reset_time
	if _poise_left <= 0.0 or was_stunned:
		_poise_left = stats.poise
		velocity.x = hit.direction * hit.attack.knockback
		state_machine.transition_to(&"Hurt")
	elif state_machine.current.name == &"Idle":
		# Arkadan vurulan düşman uyanır.
		facing = -hit.direction
		state_machine.transition_to(&"Chase")
	return Hurtbox.Result.HIT


func _on_hit_resolved(result: Hurtbox.Result) -> void:
	if result == Hurtbox.Result.PARRIED:
		velocity.x = 0.0
		state_machine.transition_to(&"Stunned")
