class_name MoonFire
extends Node2D
## Ay soluğu: devin ağzından yere vuran soğuk ışık. Uca kadar yürür, geri döner; ardında soğuk alev bırakır.
## Kalkan tutmaz; ışığın ayağından zıplanır ya da içinden takla atılır.

@export var speed := 230.0
@export var flame_every := 34.0 ## Bu kadar yolda bir soğuk alev, px
@export var flame_scene: PackedScene = preload("res://scenes/bosses/yelbegen/cold_flame.tscn")

var direction := 1
var limit := Vector2(-INF, INF)
var mouth: Callable ## Ağzın dünya konumunu verir
var is_done := false

var _returns := false
var _walked := 0.0
var _time := 0.0

@onready var hazard: Hazard = $Hazard


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	global_position.x += direction * speed * delta
	_walked += speed * delta
	hazard.strike(direction)
	if _walked >= flame_every and not _returns:
		_walked = 0.0
		var flame: Node2D = flame_scene.instantiate()
		flame.position = position
		get_parent().add_child(flame)
	queue_redraw()
	if global_position.x > limit.x and global_position.x < limit.y:
		return
	if _returns:
		is_done = true
		queue_free()
		return
	_returns = true
	limit = Vector2(limit.x, INF) if direction > 0 else Vector2(-INF, limit.y)
	global_position.x -= direction * 4.0
	direction = -direction


func turn_limits(near: float) -> void:
	if direction > 0:
		limit.x = near
	else:
		limit.y = near


func _draw() -> void:
	var from := to_local(mouth.call()) if mouth.is_valid() else Vector2(0, -100)
	var throb := 1.0 + sin(_time * 34.0) * 0.14
	for ring: Array in [[15.0, Color(0.35, 0.6, 1.0, 0.16)], [9.0, Color(0.6, 0.82, 1.0, 0.38)], [4.0, Color(0.93, 0.98, 1.0, 0.95)]]:
		var wide: float = ring[0] * throb
		# Ağız iki yanda da olabilir: köşe sırası ışını kendine dolamasın.
		draw_colored_polygon(Geometry2D.convex_hull(PackedVector2Array([from + Vector2(0, -wide * 0.3), from + Vector2(0, wide * 0.3), Vector2(wide, 0), Vector2(-wide, 0)])).slice(1), ring[1])
	for i in 6:
		var turn := _time * 9.0 + i * 1.7
		var tall := 10.0 + 14.0 * absf(sin(turn))
		draw_line(Vector2((i - 2.5) * 5.0, 0), Vector2((i - 2.5) * 7.0, -tall), Color(0.8, 0.94, 1.0, 0.8), 2.0)
