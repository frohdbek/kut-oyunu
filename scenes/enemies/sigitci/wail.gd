class_name Wail
extends Node2D
## Sıgıtçının ağıdı: dışa açılan titrek halka. Kenarı alp'in üstünden geçerken bir kez değer.

const WIDTH := 14.0

@export var speed := 170.0 ## px/sn
@export var color := Color(1.0, 0.42, 0.36)

var source: Sigitci
var reach := 150.0

var _radius := 12.0
var _is_spent := false


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_radius += speed * delta
	queue_redraw()
	if _radius >= reach or source.is_dead():
		queue_free()
		return
	var player := source.target as Player
	if _is_spent or player == null or player.is_dead() or player.is_invulnerable:
		return
	var away := (player.global_position + Vector2(0, -22)).distance_to(global_position)
	if absf(away - _radius) < WIDTH:
		_is_spent = true
		source.strike(player)


func _draw() -> void:
	var fade := 1.0 - _radius / reach
	var rings := 1 if GameFeel.effects_level() == 0 else 3
	for ring in rings:
		var radius := _radius - ring * 9.0
		if radius <= 4.0:
			continue
		var points := PackedVector2Array()
		for i in 41:
			var angle := TAU * i / 40.0
			points.append(Vector2.from_angle(angle) * (radius + sin(angle * 9.0 + _radius * 0.3) * 2.5))
		draw_polyline(points, Color(color, (0.35 + fade * 0.6) / (ring + 1.0)), 2.0 if ring == 0 else 1.0)
