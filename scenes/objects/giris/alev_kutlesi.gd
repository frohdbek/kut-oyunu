@tool
class_name AlevKutlesi
extends Node2D
## Tek kütle alev (alev_kutlesi.gdshader). Düğümün yeri tabanın ortasıdır.

const SHADER := preload("res://scenes/objects/giris/alev_kutlesi.gdshader")
const DOT := preload("res://assets/sprites/nokta.tres")

@export var width := 40.0: ## Taban, px
	set(value):
		width = value
		_dress()
@export var height := 50.0: ## Dillerin boyu, px
	set(value):
		height = value
		_dress()
@export_range(0.0, 1.0) var shoulder := 0.5: ## 0 tek sivri tepe, 1 düz sırt
	set(value):
		shoulder = value
		_dress()
@export var lean := 0.34:
	set(value):
		lean = value
		_dress()
@export var seed := 0.0:
	set(value):
		seed = value
		_dress()
var strength := 1.0:
	set(value):
		strength = value
		if _paint != null:
			_paint.set_shader_parameter(&"strength", value)

var _paint: ShaderMaterial
var _size := Vector2.ZERO


func _ready() -> void:
	_dress()


func _dress() -> void:
	if not is_inside_tree():
		return
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = SHADER
		material = _paint
	_size = Vector2(ceilf(width * 0.5 + height * 0.75 + 8.0) * 2.0, ceilf(height * 1.55))
	for key: StringName in [&"width", &"height", &"shoulder", &"lean", &"strength"]:
		_paint.set_shader_parameter(key, get(key))
	_paint.set_shader_parameter(&"size", _size)
	_paint.set_shader_parameter(&"seed", seed + fposmod(position.x * 0.37, 17.0))
	queue_redraw()


func _draw() -> void:
	draw_texture_rect(DOT, Rect2(-_size.x * 0.5, -_size.y, _size.x, _size.y), false)
