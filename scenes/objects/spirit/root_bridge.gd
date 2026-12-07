class_name RootBridge
extends StaticBody2D
## Kök köprü: düğümü (SpiritSeal) çözülünce kökler iki yandan uzanıp boşluğu örter.
## Kökü boşluğun ortasına, zemin hizasına konur; genişliği çizimindedir.

@export var grow_time := 1.1
@export_range(0.0, 1.0) var rest_length := 0.24 ## Düğümlüyken görünen uçların oranı: burada bir yol olabilir

var is_open := false

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var left: Sprite2D = $Left
@onready var right: Sprite2D = $Right


func _ready() -> void:
	_grow(rest_length)


func open(instant := false) -> void:
	is_open = true
	if instant:
		_finish()
		return
	AudioManager.play_at(&"root_grow", global_position)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(_grow, rest_length, 1.0, grow_time).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_finish)


func _finish() -> void:
	_grow(1.0)
	shape.set_deferred("disabled", false)


func _grow(amount: float) -> void:
	var size := left.texture.get_size()
	var length := roundf(size.x * 0.5 * amount)
	left.region_rect = Rect2(0, 0, length, size.y)
	right.region_rect = Rect2(size.x - length, 0, length, size.y)
	right.offset.x = size.x * 0.5 - length
