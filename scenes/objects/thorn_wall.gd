class_name ThornWall
extends StaticBody2D
## Diken duvarı: bedeni durdurur, ruhu geçirir. Ardındaki düğüm (SpiritSeal) çözülünce kuruyup dökülür.

@export var wither_time := 1.2
@export var wither_drop := 46.0

@export var height := 400.0 ## Bedeni durduran yükseklik; dar geçitte azaltılır, üstündeki yolu kapatmasın

var is_open := false

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	var rect := (shape.shape as RectangleShape2D).duplicate()
	rect.size.y = height
	shape.shape = rect
	shape.position.y = -height * 0.5
	add_to_group(&"cuttable")


func open(instant := false) -> void:
	is_open = true
	shape.set_deferred("disabled", true)
	if instant:
		hide()
		return
	AudioManager.play_at(&"root_grow", global_position)
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "position:y", wither_drop, wither_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(sprite, "modulate", Color(0.4, 0.35, 0.35, 0.0), wither_time)
	tween.chain().tween_callback(hide)


## Ruh kılıcı (Spirit.slash) bunu keser.
func can_be_cut() -> bool:
	return not is_open


func cut_point(from: Vector2) -> Vector2:
	return Geometry2D.get_closest_point_to_segment(from, global_position, global_position + Vector2(0, -90))


func cut() -> void:
	open()
