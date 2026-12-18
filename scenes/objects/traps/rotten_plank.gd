class_name RottenPlank
extends StaticBody2D
## Çürük köprü: basınca çatırdar, kısa süre sonra düşer, bir süre sonra yerine gelir.

@export var hold_time := 0.5 ## Basıldıktan sonra dayandığı süre, sn
@export var return_time := 3.0
@export var fall_distance := 60.0
@export var fall_time := 0.45
@export var crack_sound := &"plank_crack"

var is_fallen := false

var _tween: Tween

@onready var sprite: Node2D = $Sprite
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var sensor: Area2D = $Sensor


func _physics_process(_delta: float) -> void:
	if _tween != null or is_fallen:
		return
	for body in sensor.get_overlapping_bodies():
		if body is CharacterBody2D and body.is_on_floor():
			_collapse()
			return


func reset() -> void:
	if _tween != null:
		_tween.kill()
	_tween = null
	is_fallen = false
	shape.set_deferred("disabled", false)
	sprite.position = Vector2.ZERO
	sprite.modulate.a = 1.0


func _collapse() -> void:
	AudioManager.play_at(crack_sound, global_position)
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_method(_shake, 0.0, 1.0, hold_time)
	_tween.tween_callback(_drop)
	_tween.tween_property(sprite, "position:y", fall_distance, fall_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_tween.parallel().tween_property(sprite, "modulate:a", 0.0, fall_time)
	_tween.tween_interval(return_time)
	_tween.tween_callback(reset)


func _shake(_progress: float) -> void:
	sprite.position = Vector2(randi_range(-1, 1), randi_range(0, 1))


func _drop() -> void:
	is_fallen = true
	shape.disabled = true
