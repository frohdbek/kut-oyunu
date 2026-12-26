class_name Ucurum
extends Area2D
## Dibi görünmeyen yarık: düşen alp ve düşman karanlıkta kaybolur. Altından başka bir yol geçen yerlerde,
## haritanın dibine kadar açık çukurun yerini tutar. Yeri yarığın sol üst köşesidir.

@export var size := Vector2(128, 80) ## Karanlığın eni ve boyu, px
@export var fade := 64.0 ## Karanlığın üstündeki geçiş, px

const DARK := Color(0.02, 0.01, 0.015)


func _ready() -> void:
	z_index = 5
	collision_layer = 0
	collision_mask = 0b110
	var unlit := CanvasItemMaterial.new()
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = unlit
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = size - Vector2(0, 24)
	shape.shape = box
	shape.position = size * 0.5 + Vector2(0, 12)
	add_child(shape)
	body_entered.connect(_on_body_entered)


func _draw() -> void:
	var clear := Color(DARK, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0, -fade), Vector2(size.x, -fade), Vector2(size.x, 0), Vector2.ZERO]),
			PackedColorArray([clear, clear, DARK, DARK]))
	draw_rect(Rect2(Vector2.ZERO, size), DARK)


func _on_body_entered(body: Node2D) -> void:
	if (body is Player and not body.is_dead()) or body is Enemy:
		body.die()
