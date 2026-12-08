class_name HitTrail
extends Node2D
## Silahın havadaki izi. CharacterVisual oluşturur ve saldırı boyunca follow() ile sürer.
## Vuruş bitince kuyruğu ucuna yetişip söner; hit-stop sırasında olduğu yerde asılı kalır.

const SHADER := preload("res://scenes/objects/hit_trail.gdshader")

var fade_time := 0.1
var cool_time := 0.12 ## Akkor ucun soğuması; hit-stop'ta da sürer

var _progress := 0.0 ## Vuruş fazının son görülen oranı; geri düşerse yeni savuruştur
var _left := 0.0
var _heat := 0.0
var _attack: AttackData
var _half := Vector2.ONE
var _material := ShaderMaterial.new()


func _ready() -> void:
	z_index = 2
	_material.shader = SHADER
	material = _material
	hide()


func _process(delta: float) -> void:
	if _attack == null:
		return
	_heat = move_toward(_heat, 0.0, delta / cool_time)
	_material.set_shader_parameter(&"heat_left", _heat)
	if GameFeel.is_frozen():
		return
	_left -= delta
	if _left <= 0.0:
		_attack = null
		hide()
		return
	_material.set_shader_parameter(&"tail", 1.0 - _left / fade_time)


## progress: vuruş fazının oranı. İlk yarısında tamamlanır ki silah hızlı görünsün.
func follow(attack: AttackData, progress: float, color: Color, thickness: float, marks: int) -> void:
	if _attack != attack or progress < _progress:
		_begin(attack, color, thickness, marks)
	_progress = progress
	_left = fade_time
	_material.set_shader_parameter(&"head", minf(0.45 + progress * 1.5, 1.0))
	_material.set_shader_parameter(&"tail", 0.0)


func cancel() -> void:
	_attack = null
	hide()


func _begin(attack: AttackData, color: Color, thickness: float, marks: int) -> void:
	_attack = attack
	_heat = 1.0
	var reach := attack.offset.x + attack.size.x * 0.5 + 2.0
	var radius := Vector2(reach, maxf(attack.size.y * 0.5, reach * 0.66))
	position = Vector2(0, attack.offset.y - 3.0)
	if attack.slash_thrust:
		radius = Vector2(reach + 10.0, attack.size.y * 0.4)
		thickness = 0.5
		position.x = 2.0
	var angles := attack.slash_angles * (PI / 180.0)
	_half = radius + Vector2(2, 2)
	_material.set_shader_parameter(&"radius", radius)
	_material.set_shader_parameter(&"angles", Vector2(angles.y, angles.x) if attack.slash_reverse else angles)
	_material.set_shader_parameter(&"thrust", attack.slash_thrust)
	_material.set_shader_parameter(&"thickness", thickness)
	_material.set_shader_parameter(&"marks", marks)
	_material.set_shader_parameter(&"color", color)
	_material.set_shader_parameter(&"core", color.lerp(Color.WHITE, 0.82) * Color(1, 1, 1, 0) + Color(0, 0, 0, 0.95))
	_material.set_shader_parameter(&"seed", randf() * 100.0)
	show()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-_half, _half * 2.0), Color.WHITE)
