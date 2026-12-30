class_name HitGlint
extends Node2D
## Vuruştan hemen önce silahta veya gözde çakan uyarı. Altın dört kollu yıldız savuşturulur, buz mavisi olanı yalnızca
## kalkanla tutulur; kızıl, halkalı ve daha uzun olanı ikisini de dinlemez: takla atılmalı.

const SHADER := preload("res://scenes/objects/hit_spark.gdshader")

@export var safe_color := Color(1.0, 0.66, 0.14)
@export var block_color := Color(0.3, 0.56, 1.0)
@export var danger_color := Color(1.0, 0.12, 0.08)
@export_range(0.0, 1.0) var core_white := 0.45
@export var safe_time := 0.2
@export var danger_time := 0.34
@export var safe_reach := 8.0
@export var danger_reach := 15.0

var is_danger := false

var _size := 1.0
var _time := 0.0
var _left := 0.0
var _material := ShaderMaterial.new()


func _ready() -> void:
	z_index = 9
	_material.shader = SHADER
	material = _material
	hide()


func _process(delta: float) -> void:
	if not visible or GameFeel.is_frozen():
		return
	_left -= delta
	if _left <= 0.0:
		hide()
		return
	# Açılıp kapanan parıltı: ortasında en parlak.
	var peak := sin(PI * _left / _time)
	_material.set_shader_parameter(&"reach", (danger_reach if is_danger else safe_reach) * (0.4 + 0.6 * peak) * _size)
	_material.set_shader_parameter(&"width", 1.0 + 2.6 * peak * _size)


func play(warning: AttackData.Warning, size := 1.0) -> void:
	var danger := warning == AttackData.Warning.ROLL
	_size = size
	is_danger = danger
	_time = danger_time if danger else safe_time
	_left = _time
	_material.set_shader_parameter(&"life", 0.9)
	_material.set_shader_parameter(&"along", Vector2.RIGHT)
	_material.set_shader_parameter(&"cross_arm", 1.0)
	_material.set_shader_parameter(&"ring", 1.5 if danger else 0.0)
	_material.set_shader_parameter(&"rays", 0.0)
	var color := danger_color if danger else block_color if warning == AttackData.Warning.BLOCK else safe_color
	_material.set_shader_parameter(&"color", color)
	_material.set_shader_parameter(&"core", color.lerp(Color.WHITE, core_white)) # Çekirdek de renginde: altın ile mavi karışmasın
	show()
	queue_redraw()


func _draw() -> void:
	var half := Vector2.ONE * (danger_reach * 2.0 * _size + 2.0)
	draw_rect(Rect2(-half, half * 2.0), Color.WHITE)
