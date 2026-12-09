class_name RockPlug
extends StaticBody2D
## Kaya tıkacı: geçidi kapatan taş. Düğümü (SpiritSeal) çözülünce yuvarlanıp yolu açar.
## Geçidin ağzına, zemin hizasına konur; yuvarlandığı yer boş olmalı.

@export var roll_distance := 60.0 ## Artı sağa, eksi sola, px
@export var roll_time := 1.3
@export var radius := 25.0 ## Dönüşü yola uydurmak için

var is_open := false

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var pivot: Node2D = $Pivot


func open(instant := false) -> void:
	is_open = true
	shape.set_deferred("disabled", true)
	if instant:
		_roll(1.0)
		return
	AudioManager.play_at(&"boulder_roll", global_position)
	GameFeel.shake(3.0)
	GameFeel.spawn_dust(get_parent(), global_position, 1.2)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(_roll, 0.0, 1.0, roll_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(GameFeel.shake.bind(2.0))


func _roll(amount: float) -> void:
	pivot.position.x = roll_distance * amount
	pivot.rotation = roll_distance * amount / radius
