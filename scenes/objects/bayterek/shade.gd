class_name Shade
extends Node2D
## Gölge: yapraklı bir taç ve altına düşen serinlik. Güneş dalında (`SunZone`) içindekini ışık yakmaz.
## Kenarı yumuşaktır, aşağı indikçe seyrelir; yaprakların arasından yere ışık benekleri düşer.
## `is_furled` ise dal kıvrıktır; ruh düğümünü çözünce açılır (`open`), süreli düğümde yeniden kapanır (`close`).

const CROWN_WIDTH := 96.0
const FEATHER := 14.0 ## Kenarın eriyen payı, px
const ROWS := 6

@export var size := Vector2(80, 88) ## Gölgenin genişliği ve tacın zeminden yüksekliği; düğümün yeri zemindedir
@export var is_furled := false
@export var color := Color(0.13, 0.17, 0.32)
@export var depth := 0.48 ## Tacın dibindeki koyuluk
@export var fleck := Color(1.0, 0.9, 0.62)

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
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for row in ROWS + 1: # Dört sütun: dışı saydam, içi koyu
		var t := row / float(ROWS)
		var half := size.x * lerpf(0.36, 0.5, t) # Taç altında dar, yerde tam genişlik
		var alpha := depth * lerpf(1.0, 0.42, t) * smoothstep(0.0, 0.18, t + 0.04)
		for x: float in [-half - 2.0, -half + FEATHER, half - FEATHER, half + 2.0]:
			points.append(Vector2(x, lerpf(-size.y + 4.0, 0.0, t)))
			colors.append(Color(color, alpha if absf(x) < half - 1.0 else 0.0))
		if row == ROWS:
			break
		for column in 3:
			var at := row * 4 + column
			indices.append_array([at, at + 1, at + 4, at + 1, at + 5, at + 4])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)
	_draw_pool()
	if GameFeel.effects_level() == 0:
		return
	var salt := int(global_position.x)
	for i in int(size.x / 13.0): # Yaprakların arasından düşen benekler
		var x := (i + 0.5) * 13.0 - size.x * 0.5 + (salt + i * 37) % 7 - 3.0
		draw_rect(Rect2(roundf(x), -2 + (salt + i * 5) % 3, 2 + (salt + i * 3) % 4, 1), Color(fleck, 0.5))


## Yerdeki gölge: basık, ortası koyu, kenarı eriyen.
func _draw_pool() -> void:
	var points := PackedVector2Array([Vector2(0, 1)])
	var colors := PackedColorArray([Color(color, depth * 1.2)])
	var indices := PackedInt32Array()
	for i in 24:
		points.append(Vector2(0, 1) + Vector2(size.x * 0.54, 6.0) * Vector2.from_angle(i * TAU / 24.0))
		colors.append(Color(color, 0.0))
		indices.append_array([0, i + 1, (i + 1) % 24 + 1])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)
