class_name HitSpark
extends Node2D
## Vuruş anında çakan iz ve kısa ışığı. Biçimi ImpactData'dan gelir, çizimi hit_spark.gdshader yapar.
## Hit-stop sırasında da sönmeye devam eder.

const SHADER := preload("res://scenes/objects/hit_spark.gdshader")
const LIGHT := preload("res://assets/sprites/light.png")

var impact: ImpactData
var color := Color.WHITE
var direction := 1
var has_light := true

var _left := 0.0
var _light: PointLight2D
var _material := ShaderMaterial.new()


func _ready() -> void:
	_left = impact.duration
	_material.shader = SHADER
	material = _material
	var tilt := randf_range(-0.5, 0.2)
	_material.set_shader_parameter(&"along", Vector2(cos(tilt) * direction, sin(tilt)))
	_material.set_shader_parameter(&"reach", impact.reach)
	_material.set_shader_parameter(&"width", impact.width)
	_material.set_shader_parameter(&"cross_arm", impact.cross_arm)
	_material.set_shader_parameter(&"rays", float(impact.rays))
	_material.set_shader_parameter(&"ring", impact.ring)
	_material.set_shader_parameter(&"seed", randf() * 100.0)
	_material.set_shader_parameter(&"color", color)
	if has_light and impact.light_energy > 0.0:
		_add_light()


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		queue_free()
		return
	var life := _left / impact.duration
	_material.set_shader_parameter(&"life", life)
	if _light != null:
		_light.energy = impact.light_energy * life * life


func _draw() -> void:
	var half := Vector2.ONE * ceilf(impact.reach * maxf(1.6, impact.ring * 1.2) + 2.0)
	draw_rect(Rect2(-half, half * 2.0), Color.WHITE)


func _add_light() -> void:
	_light = PointLight2D.new()
	_light.texture = LIGHT
	_light.texture_scale = impact.light_scale
	_light.color = color.lerp(Color(1.0, 0.92, 0.8), 0.6)
	_light.energy = impact.light_energy
	_light.height = 18.0
	_light.range_z_min = FlickerLight.LIT_FROM
	_light.range_z_max = FlickerLight.LIT_TO
	add_child(_light)
