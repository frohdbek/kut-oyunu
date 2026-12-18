class_name Shade
extends Node2D
## Gölge: yapraklı bir taç ve altına düşen serinlik. Güneş dalında (`SunZone`) içindekini ışık yakmaz.
## `is_furled` ise dal kıvrıktır; ruh düğümünü çözünce açılır (`open`), süreli düğümde yeniden kapanır (`close`).

const CROWN_WIDTH := 96.0

@export var size := Vector2(80, 88) ## Gölgenin genişliği ve tacın zeminden yüksekliği; düğümün yeri zemindedir
@export var is_furled := false

var is_open := true

@onready var sprite: Node2D = $Sprite


func _ready() -> void:
	add_to_group(&"shades")
	sprite.position.y = -size.y
	_set_open(not is_furled, true)


func open(instant := false) -> void:
	_set_open(true, instant)


func close() -> void:
	_set_open(false, false)


func covers(at: Vector2) -> bool:
	return is_open and Rect2(global_position + Vector2(-size.x * 0.5, -size.y), Vector2(size.x, size.y + 8.0)).has_point(at)


func _set_open(value: bool, instant: bool) -> void:
	is_open = value
	queue_redraw()
	var wide := size.x / CROWN_WIDTH * (1.0 if value else 0.25)
	if instant:
		sprite.scale.x = wide
		return
	AudioManager.play_at(&"root_grow", global_position + Vector2(0, -size.y))
	create_tween().tween_property(sprite, "scale:x", wide, 0.4).set_trans(Tween.TRANS_BACK)


func _draw() -> void:
	if not is_open:
		return
	for i in 12: # Yukarıda koyu, aşağıda seyrelen serinlik
		draw_rect(Rect2(-size.x * 0.5 + 4.0, -size.y + size.y * i / 12.0, size.x - 8.0, size.y / 12.0), Color(0.16, 0.2, 0.34, 0.34 - 0.012 * i))
