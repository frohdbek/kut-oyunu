class_name Sal
extends AnimatableBody2D
## Sal: tulum üstüne bağlanmış kütükler. Suyun (`PinarSuyu`) yüzünde iner çıkar; `drift` verilirse su her
## çekildiğinde karşı yana sürüklenir. Pınar açılınca `ferry` boyunca gidip gelir. Düğümün yeri salın üstü; `is_beached` ise su kaldırana dek orada kuruda durur.

const FLOAT := 7.0 ## Üstü suyun yüzünden bu kadar yukarıda, px
const DIP := 3.0 ## Basılınca batması, px

@export var water: PinarSuyu
@export var drift := 0.0 ## px
@export var drift_time := 2.7
@export var ferry := Vector2.ZERO ## Pınar açıkken gidip geldiği aralık, yerinden px
@export var ferry_speed := 46.0
@export var is_beached := false

var _home := Vector2.ZERO
var _dip := 0.0
var _time := 0.0
var _was_ridden := false
var _way := -1.0

@onready var sensor: Area2D = $Sensor
@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group(&"sallar")
	_home = global_position
	_time = _home.x


func is_ridden() -> bool:
	for body in sensor.get_overlapping_bodies():
		if body is Player and body.is_on_floor():
			return true
	return false


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	var ridden := is_ridden()
	if ridden and not _was_ridden:
		AudioManager.play_at(&"log_creak", global_position)
	_was_ridden = ridden
	_dip = lerpf(_dip, DIP if ridden else 0.0, 1.0 - exp(-7.0 * delta))
	var at := global_position
	at.y = water.surface_y() - FLOAT + _dip
	if is_beached:
		at.y = minf(at.y, _home.y)
	if water.is_free and ferry != Vector2.ZERO:
		var goal := _home.x + (ferry.x if _way < 0.0 else ferry.y)
		at.x = move_toward(at.x, goal, ferry_speed * delta)
		if is_equal_approx(at.x, goal):
			_way = -_way
	elif not is_zero_approx(drift) and water.is_low:
		var goal := _home.x + (drift if water.turns % 2 == 0 else 0.0)
		at.x = move_toward(at.x, goal, absf(drift) / drift_time * delta)
	global_position = at
	sprite.rotation = sin(_time * 1.5) * (0.0 if is_beached and at.y >= _home.y else 0.018)
