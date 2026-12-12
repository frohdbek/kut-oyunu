@tool
class_name StoneStair
extends StaticBody2D
## Taş merdiven: basamak basamak çizilir, alp zıplamadan yürüyerek çıkar (çarpışması düz rampadır).
## Kökü en alt basamağın dibine konur; altı dolu toprak ya da taş olmalıdır.

const STEP := Vector2(12, 8) ## Bir basamağın eni ve boyu, px
const TEXTURE := preload("res://assets/sprites/stair_step_lit.tres")

@export_range(1, 80) var steps := 20:
	set(value):
		steps = value
		_rebuild()
@export_enum("Sola:-1", "Sağa:1") var direction := 1: ## Yükseldiği yön
	set(value):
		direction = value
		_rebuild()


func _ready() -> void:
	_rebuild()
	# Karoların önünde, karakterlerin arkasında çizilir
	if not Engine.is_editor_hint():
		var lips := get_parent().get_node_or_null(^"Lips")
		if lips != null:
			get_parent().move_child.call_deferred(self, lips.get_index() + 1)


## Tepesi: son basamağın bittiği nokta, yerel.
func top() -> Vector2:
	return Vector2(steps * STEP.x * direction, -steps * STEP.y)


func _rebuild() -> void:
	queue_redraw()
	var shape := get_node_or_null(^"Ramp") as CollisionPolygon2D
	if shape == null:
		return
	var end := top()
	shape.polygon = PackedVector2Array([Vector2.ZERO, end, end + Vector2(0, 24), Vector2(24 * direction, 8)])


func _draw() -> void:
	var size := Vector2(STEP.x, TEXTURE.diffuse_texture.get_height())
	for i in steps:
		var x := i * STEP.x if direction > 0 else -(i + 1) * STEP.x
		var region := Rect2(Vector2((i * 7 % 4) * STEP.x, 0), size)
		var height := minf(size.y, (i + 1) * STEP.y)
		region.size.y = height
		draw_texture_rect_region(TEXTURE, Rect2(x, -(i + 1) * STEP.y, STEP.x, height), region)
