class_name ThrownRock
extends Projectile
## Tepegöz'ün söküp attığı kaya. Kavis çizerek hedefin durduğu yere düşer; takla ile atlatılır.
## Yere inince orada kalır: üstüne çıkılır, yukarıdaki göze oradan erişilir. Arenada bir tane olur.

@export var fall_gravity := 620.0
@export var flight_time := Vector2(0.7, 1.15) ## Yakına ve uzağa atışın havada kalma süresi, sn
@export var rest_time := 14.0 ## Yerde kalma süresi, sn
@export var radius := 13.0
@export var colors: Array[Color] = [Color("17151c"), Color("38353f"), Color("5d5a63"), Color("8a8690")]

var is_resting := false

@onready var platform: StaticBody2D = $Platform


func launch(new_attack: AttackData, direction: Vector2) -> void:
	attack = new_attack
	for other in get_tree().get_nodes_in_group(&"thrown_rocks"):
		if other != self:
			other.queue_free()
	add_to_group(&"thrown_rocks")
	var reach := direction.x if absf(direction.x) >= 40.0 else signf(direction.x) * 40.0
	var target_x := global_position.x + reach
	var time := lerpf(flight_time.x, flight_time.y, clampf(absf(reach) / 260.0, 0.0, 1.0))
	var floor_y := _floor_below(Vector2(target_x, global_position.y))
	_velocity = Vector2(reach / time, (floor_y - radius - global_position.y - 0.5 * fall_gravity * time * time) / time)
	platform.process_mode = Node.PROCESS_MODE_DISABLED
	var boss := get_tree().get_first_node_in_group(&"tepegoz")
	if boss != null:
		platform.add_collision_exception_with(boss)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if is_resting:
		lifetime -= delta
		if lifetime <= 0.0:
			queue_free()
		elif lifetime < 0.6:
			modulate.a = lifetime / 0.6
		return
	_velocity.y += fall_gravity * delta
	var next := position + _velocity * delta
	var query := PhysicsRayQueryParameters2D.create(global_position, global_position + _velocity * delta + Vector2(0, radius), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(query)
	if not found.is_empty() and _velocity.y > 0.0:
		_land(found.position)
		return
	position = next
	rotation += _velocity.x * delta * 0.03
	for area in get_overlapping_areas():
		if area is Hurtbox and _try_hit(area):
			_velocity.x *= 0.3
			attack = null
			break
	queue_redraw()


func _try_hit(hurtbox: Hurtbox) -> bool:
	if attack == null:
		return false
	return super(hurtbox)


func _land(at: Vector2) -> void:
	is_resting = true
	global_position = Vector2(global_position.x, at.y - radius + 2.0)
	rotation = 0.0
	lifetime = rest_time
	platform.process_mode = Node.PROCESS_MODE_INHERIT
	set_deferred(&"monitoring", false)
	GameFeel.shake(4.0)
	GameFeel.spawn_dust(get_parent(), Vector2(global_position.x, at.y), 1.4)
	AudioManager.play_at(&"stone_shatter", global_position)
	queue_redraw()


func _floor_below(from: Vector2) -> float:
	var query := PhysicsRayQueryParameters2D.create(from + Vector2(0, -40), from + Vector2(0, 200), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(query)
	return found.position.y if not found.is_empty() else from.y


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius + 1.0, Color(0.04, 0.035, 0.07))
	draw_circle(Vector2.ZERO, radius, colors[1])
	draw_circle(Vector2(-2, -2), radius - 3.0, colors[2])
	draw_circle(Vector2(-4, -5), radius * 0.35, colors[3])
	draw_line(Vector2(-6, 4), Vector2(5, 7), colors[0], 1.0)
	draw_line(Vector2(3, -8), Vector2(6, -1), colors[0], 1.0)
