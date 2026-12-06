@tool
class_name SwingingLog
extends Node2D
## İki halatla dala asılı, ucu kazıklı kütük. Kökü dalın hizasına konur.

@export var length := 92.0: ## Halat boyu, px
	set(value):
		length = value
		_place()
@export_range(0.0, 80.0) var swing := 52.0 ## En çok açıldığı açı, derece
@export var period := 3.0 ## Bir gidiş geliş, sn
@export_range(0.0, 1.0) var offset := 0.0 ## Yan yana kütükler farklı anda sallansın diye başlangıç payı
@export_range(0.0, 1.0) var deadly_speed := 0.35 ## En hızlı anının bu oranından yavaşken vurmaz
@export var rope_color := Color(0.3, 0.26, 0.24)

var _time := 0.0

@onready var body: Node2D = $Body
@onready var hazard: Hazard = $Body/Hazard


func _ready() -> void:
	_place()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or GameFeel.is_frozen():
		return
	var before := _speed()
	_time += delta
	_place()
	if absf(_speed()) >= deadly_speed:
		hazard.strike(1 if _speed() > 0.0 else -1)
	if absf(before) < absf(_speed()) and absf(before) < 0.2 and absf(_speed()) >= 0.2:
		AudioManager.play_at(&"log_creak", body.global_position)


func _draw() -> void:
	if body == null:
		return
	for side: float in [-14.0, 14.0]:
		draw_line(Vector2(side, 0), body.position + Vector2(side, -4), rope_color, 1.0)


## -1 ile 1 arası; eksi sola gidiş.
func _speed() -> float:
	return cos(_phase())


func _phase() -> float:
	return (_time / period + offset) * TAU


func _place() -> void:
	if body == null:
		return
	body.position = Vector2(0, length).rotated(-deg_to_rad(swing) * sin(_phase()))
	queue_redraw()
