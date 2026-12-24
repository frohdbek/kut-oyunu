extends Node2D
## Kökün dibine çok yukarıdan inen gün ışığı: ataların bir zaman çıktığı delik. Yalnızca uzaktan görünür.

@export var top_width := 26.0
@export var bottom_width := 120.0
@export var length := 330.0
@export var color := Color(1.0, 0.9, 0.7, 0.42)


func _ready() -> void:
	var paint := CanvasItemMaterial.new()
	paint.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	paint.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = paint


func _draw() -> void:
	for layer in 3:
		var share := 1.0 - layer * 0.28
		draw_polygon(PackedVector2Array([Vector2(-top_width * share, 0), Vector2(top_width * share, 0), Vector2(bottom_width * share, length), Vector2(-bottom_width * share, length)]),
				PackedColorArray([Color(color, color.a * 0.7), Color(color, color.a * 0.7), Color(color, 0.0), Color(color, 0.0)]))
