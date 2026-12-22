class_name AsmaKopru
extends StaticBody2D
## Yarığın üstünde iplerle asılı köprü. Bütün ipleri (KopruIpi) kesilince yerine iner ve üstünde yürünür.

signal lowered

@export var width := 192.0
@export var lift := 104.0 ## Asılıyken yerinden ne kadar yukarıda, px
@export var ropes: Array[KopruIpi]
@export var drop_time := 0.7
@export var plank := Color("4b3427")
@export var edge := Color("6d4f36")
@export var dark := Color("150e13")

var is_down := false

var _height := 0.0
var _tilt := 0.0

@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_height = lift
	var rect := RectangleShape2D.new()
	rect.size = Vector2(width, 8)
	shape.shape = rect
	shape.position.y = 4.0
	shape.disabled = true
	for rope in ropes:
		rope.cut.connect(_on_rope_cut)


func _draw() -> void:
	draw_set_transform(Vector2(0, -_height), _tilt)
	var x := -width * 0.5
	var i := 0
	while x < width * 0.5:
		draw_rect(Rect2(x, 0, 11, 7), dark)
		draw_rect(Rect2(x, 0, 10, 6), plank.lightened(0.05 * (i % 3)))
		draw_rect(Rect2(x, 0, 10, 1), edge)
		x += 11.0
		i += 1
	draw_rect(Rect2(-width * 0.5, 7, width, 3), dark)


func cuts() -> int:
	return ropes.filter(func(rope: KopruIpi) -> bool: return rope.is_cut).size()


func open(instant := false) -> void:
	is_down = true
	shape.set_deferred(&"disabled", false)
	if instant:
		_height = 0.0
		_tilt = 0.0
		queue_redraw()
		return
	var tween := create_tween()
	tween.tween_method(_pose, Vector2(_height, _tilt), Vector2.ZERO, drop_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_land)


func _pose(value: Vector2) -> void:
	_height = value.x
	_tilt = value.y
	queue_redraw()


func _land() -> void:
	AudioManager.play_at(&"log_fall", global_position)
	GameFeel.shake(5.0)
	for i in 5:
		GameFeel.spawn_dust(get_parent(), global_position + Vector2((i - 2) * width * 0.23, 0), 1.2)
	lowered.emit()


func _on_rope_cut() -> void:
	var count := cuts()
	if count >= ropes.size():
		open()
		return
	AudioManager.play_at(&"log_creak", global_position)
	var target := Vector2(lift - count * 10.0, [0.0, 0.05, -0.04][count % 3])
	create_tween().tween_method(_pose, Vector2(_height, _tilt), target, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
