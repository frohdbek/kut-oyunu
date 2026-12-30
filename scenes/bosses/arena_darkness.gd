class_name ArenaDarkness
extends ColorRect
## Arenayı karartır; yalnızca ateşlerin ve oyuncunun çevresi aydınlık kalır.
## "hidden_in_dark" grubundaki karakterler ışık dışında görünmez olur.

const MAX_LIGHTS := 8 # darkness.gdshader ile aynı olmalı.

@export var braziers: Node2D ## Her çocuğu bir ışık kaynağıdır
@export var brazier_radius := 92.0
@export var player_radius := 48.0
@export var flame_offset := Vector2(0, -30)
@export var fade_time := 1.2

var strength := 0.0

var _lights := PackedVector3Array() # x, y, yarıçap
var _tween: Tween


func _process(_delta: float) -> void:
	visible = strength > 0.0
	_collect_lights()
	for character in get_tree().get_nodes_in_group(&"hidden_in_dark"):
		var light := light_at(character.global_position - Vector2(0, character.lit_height))
		character.visual.visibility = 1.0 - strength * (1.0 - light)
		var shade = character.get(&"shade") # Form geçişinde Albastı'yı ateşin dibinde de örter
		if shade != null:
			character.visual.visibility *= 1.0 - shade
	if visible:
		var shader_material := material as ShaderMaterial
		shader_material.set_shader_parameter("strength", strength)
		shader_material.set_shader_parameter("light_count", _lights.size())
		shader_material.set_shader_parameter("lights", _lights)


func fade_to(value: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "strength", value, fade_time)


## 0 karanlık, 1 aydınlık. Hesap darkness.gdshader ile aynıdır.
func light_at(at: Vector2) -> float:
	var result := 0.0
	for light in _lights:
		var distance := at.distance_to(Vector2(light.x, light.y))
		result = maxf(result, 1.0 - smoothstep(light.z * 0.55, light.z, distance))
	return result


func _collect_lights() -> void:
	_lights.clear()
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player != null:
		_lights.append(_make_light(player.hurtbox.global_position, player_radius))
	for brazier: Node2D in braziers.get_children():
		if _lights.size() < MAX_LIGHTS:
			var glow := brazier.get_node_or_null(^"Glow") as FlickerLight # Sönen ateş çevresini aydınlatmaz
			_lights.append(_make_light(brazier.global_position + flame_offset, brazier_radius * maxf(glow.lit if glow != null else 1.0, 0.01)))


func _make_light(at: Vector2, radius: float) -> Vector3:
	return Vector3(at.x, at.y, radius)
