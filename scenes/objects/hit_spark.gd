class_name HitSpark
extends Node2D
## Vuruş anında çakan iz: darbe yönünde uzun bir kesik, çevresinde kısa ışınlar, ağır vuruşta halka.

@export var duration := 0.15
@export var lengths: Array[float] = [13.0, 20.0, 28.0] ## AttackData.Force sırasıyla yarım uzunluk

var color := Color.WHITE
var force := 0
var direction := 1

var _left := 0.0
var _tilt := 0.0


func _ready() -> void:
	_left = duration
	_tilt = randf_range(-0.45, 0.25) * direction


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		queue_free()
	queue_redraw()


func _draw() -> void:
	var life := clampf(_left / duration, 0.0, 1.0)
	var reach := lengths[force] * (1.35 - life * 0.35)
	var along := Vector2(direction, 0).rotated(_tilt)
	_blade(along, reach, 3.0 * life + force)
	_blade(along.orthogonal(), reach * 0.45, 2.0 * life + force * 0.5)
	for i in 3 + force * 2:
		var ray := along.rotated((i - 1.0 - force) * 0.42)
		draw_line((ray * reach * (1.0 - life) * 0.9).round(), (ray * reach * (1.2 - life * 0.5)).round(), Color(color, life), 1.0)
	if force > 0:
		draw_arc(Vector2.ZERO, reach * (1.1 - life * 0.8), 0.0, TAU, 20, Color(color, life * 0.7), 1.0)


func _blade(along: Vector2, reach: float, width: float) -> void:
	var side := along.orthogonal() * width * 0.5
	if width > 0.5:
		draw_colored_polygon([along * reach, side, -along * reach * 0.7, -side], Color(color.lightened(0.6), 0.95))
