@tool
class_name SwingingLog
extends Node2D
## İki halatla dala asılı, ucu kazıklı kütük. Kökü dalın hizasına konur.
## Düğümü (SpiritSeal) çözülürse düşer, altındakini ezer ve bir daha sallanmaz.

@export var length := 92.0: ## Halat boyu, px
	set(value):
		length = value
		_place()
@export_range(0.0, 80.0) var swing := 52.0 ## En çok açıldığı açı, derece
@export var period := 3.0 ## Bir gidiş geliş, sn
@export_range(0.0, 1.0) var offset := 0.0 ## Yan yana kütükler farklı anda sallansın diye başlangıç payı
@export_range(0.0, 1.0) var deadly_speed := 0.35 ## En hızlı anının bu oranından yavaşken vurmaz
@export var rope_color := Color(0.3, 0.26, 0.24)

@export var fall_gravity := 900.0
@export var half_height := 8.0 ## Yere oturduğunda ortasının yüksekliği, px
@export var impact_shake := 4.0

var is_released := false

var _time := 0.0
var _fall_speed := 0.0
var _is_falling := false
var _is_silent := false

@onready var body: Node2D = $Body
@onready var hazard: Hazard = $Body/Hazard


func _ready() -> void:
	_place()
	if not Engine.is_editor_hint():
		add_to_group(&"cuttable")


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or GameFeel.is_frozen():
		return
	if is_released:
		if _is_falling:
			_fall(delta)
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
		if is_released:
			draw_line(Vector2(side, 0), Vector2(side + 1.0, 14.0 + side * 0.3), rope_color, 1.0)
			continue
		draw_line(Vector2(side, 0), body.position + Vector2(side, -4), rope_color, 1.0)


## İpleri çözer. instant: kayıttan açılıyor; sessizce düşer, kimseye vurmaz.
func open(instant := false) -> void:
	is_released = true
	_is_falling = true
	_is_silent = instant
	queue_redraw()


func _fall(delta: float) -> void:
	_fall_speed += fall_gravity * delta
	var from := body.global_position
	var step := _fall_speed * delta
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, step + half_height), 1)
	var ground := get_world_2d().direct_space_state.intersect_ray(query)
	body.global_position.y = from.y + step if ground.is_empty() else ground.position.y - half_height
	if not _is_silent:
		hazard.strike()
	if ground.is_empty():
		return
	_is_falling = false
	if not _is_silent:
		AudioManager.play_at(&"log_fall", body.global_position)
		GameFeel.shake(impact_shake)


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


## Ruh kılıcı (Spirit.slash) bunu keser.
func can_be_cut() -> bool:
	return not is_released


func cut_point(from: Vector2) -> Vector2:
	return Geometry2D.get_closest_point_to_segment(from, global_position, body.global_position)


func cut() -> void:
	open()
