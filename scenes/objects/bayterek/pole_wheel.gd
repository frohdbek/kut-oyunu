class_name PoleWheel
extends Node2D
## Demir Kazık: gök onun çevresinde döner. Yıldız basamakları kazığın çevresinde ağır ağır dolanır;
## düğümün yeri dönüşün ortasıdır. Basamaklar hep yataydır.

@export var radius := Vector2(88, 52)
@export var turn_time := 11.0 ## Bir tam dönüş, sn
@export var clockwise := true

var _angle := 0.0

@onready var steps: Array[Node] = $Steps.get_children()


func _ready() -> void:
	_place()


func reset() -> void:
	_angle = 0.0


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_angle += delta * TAU / turn_time * (1.0 if clockwise else -1.0)
	_place()
	queue_redraw()


func _place() -> void:
	for i in steps.size():
		(steps[i] as Node2D).global_position = step_at(i)


func step_at(index: int) -> Vector2:
	return global_position + Vector2.from_angle(_angle + index * TAU / steps.size()) * radius


func _draw() -> void:
	for i in steps.size(): # Yıldızları kazığa bağlayan ipler
		draw_line(Vector2.ZERO, step_at(i) - global_position, Color(0.7, 0.78, 1.0, 0.16), 1.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, radius.y / radius.x))
	draw_arc(Vector2.ZERO, radius.x, 0.0, TAU, 48, Color(0.7, 0.78, 1.0, 0.14), 1.0)
