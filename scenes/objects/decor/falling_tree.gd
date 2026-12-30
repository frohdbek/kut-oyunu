class_name FallingTree
extends Node2D
## Devrilebilen ağaç: Yelbegen kükreyince kökünden yatar, gövdesi yerde kalır. Boss sıfırlanınca yine ayaktadır.

@export var fall_time := 1.1
@export var fall_angle := 86.0 ## Derece
@export var fallen_shade := Color(0.62, 0.6, 0.66)

var is_fallen := false

var _tween: Tween


## direction: yattığı yön. delay: kökünün kopmasına kadar, sn.
func fall(direction: int, delay := 0.0) -> void:
	if is_fallen:
		return
	is_fallen = true
	if UI.is_calm():
		_settle(direction)
		return
	_tween = create_tween()
	_tween.tween_interval(delay)
	_tween.tween_callback(func() -> void: AudioManager.play_at(&"log_creak", global_position))
	_tween.tween_property(self, "rotation_degrees", direction * fall_angle, fall_time) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_tween.tween_callback(_land.bind(direction))
	# Yere vurunca bir kez seker.
	_tween.tween_property(self, "rotation_degrees", direction * (fall_angle - 5.0), 0.12)
	_tween.tween_property(self, "rotation_degrees", direction * fall_angle, 0.14)
	_tween.parallel().tween_property(self, "modulate", fallen_shade, 0.5)


## Ardındaki bir şey gövdeye çarpar: kısa bir yaylanma, ağaç yerinde kalır. Derece.
func sway(angle: float, time: float) -> void:
	if is_fallen or UI.is_calm():
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "rotation_degrees", angle, time * 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(self, "rotation_degrees", 0.0, time * 0.65).set_trans(Tween.TRANS_SINE)


func stand() -> void:
	if not is_fallen:
		return
	is_fallen = false
	if _tween != null:
		_tween.kill()
	rotation = 0.0
	modulate = Color.WHITE


func _settle(direction: int) -> void:
	rotation_degrees = direction * fall_angle
	modulate = fallen_shade


func _land(direction: int) -> void:
	GameFeel.shake(7.0)
	AudioManager.play_at(&"log_fall", global_position)
	for i in 4:
		GameFeel.spawn_dust(get_parent(), global_position + Vector2(direction * (30.0 + i * 45.0), 0.0), 1.6)
