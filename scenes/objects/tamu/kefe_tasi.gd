class_name KefeTasi
extends Node2D
## Kefenin altına asılmış damgalı taş (Terazi). Ruh ipini çözer ya da ruh kılıcıyla keser; düşer, kefe hafifler.
## Düğümün yeri zincirin tepesidir.

signal dropped

var is_cut := false

var _speed := 0.0
var _swing := 0.0
var _time := 0.0

@onready var knot: Node2D = $Knot


func _ready() -> void:
	add_to_group(&"cuttable")
	add_to_group(&"spirit_seals")
	_time = position.x


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	if not is_cut:
		_swing = move_toward(_swing, 0.0, delta * 0.4)
		rotation = sin(_time * 2.1) * (0.03 + _swing)
		return
	_speed += 900.0 * delta
	position.y += _speed * delta
	rotation += delta * 1.4
	modulate.a = move_toward(modulate.a, 0.0, delta * 1.6)
	if modulate.a <= 0.0:
		queue_free()


func shake() -> void:
	_swing = 0.12


func show_spirit(active: bool) -> void:
	knot.modulate.a = 1.0 if active else 0.0


func can_be_untied() -> bool:
	return not is_cut


func untie() -> void:
	cut()


func can_be_cut() -> bool:
	return not is_cut


func cut_point(_from: Vector2) -> Vector2:
	return global_position + Vector2(0, 14)


func cut() -> void:
	if is_cut:
		return
	is_cut = true
	knot.hide()
	var at := global_position
	reparent(get_parent().get_parent())
	global_position = at
	AudioManager.play_at(&"zincir_kopar", at)
	GameFeel.spawn_particles(get_parent(), at, 0, Color(0.7, 0.9, 1.0), 8)
	dropped.emit()
