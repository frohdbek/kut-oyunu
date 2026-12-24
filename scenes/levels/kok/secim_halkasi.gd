class_name SecimHalkasi
extends Node2D
## Basılı tutulan seçimin halkası: dolana kadar hiçbir şey olmaz, bırakınca geri boşalır.

@export var radius := 15.0
@export var color := Color(0.96, 0.83, 0.43)

var progress := 0.0:
	set(value):
		progress = value
		visible = value > 0.0
		queue_redraw()


func _ready() -> void:
	z_index = 12
	hide()
	var unlit := CanvasItemMaterial.new()
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unlit


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(0.03, 0.03, 0.06, 0.75), 5.0)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(color, 0.25), 2.0)
	draw_arc(Vector2.ZERO, radius, -PI * 0.5, -PI * 0.5 + TAU * progress, 32, color, 3.0)
