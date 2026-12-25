class_name TalimKazigi
extends Node2D
## Obanın gençlerinin talim hedefi: keçe başlı kazık. Yolu kesmez; at üstünde geçerken vurulur, başı uçar.

signal struck

@export var drop_time := 0.5

var is_struck := false

@onready var sprite: Sprite2D = $Sprite
@onready var hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	hurtbox.handler = _receive_hit


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_struck:
		return Hurtbox.Result.IGNORED
	is_struck = true
	hurtbox.set_deferred(&"monitorable", false)
	AudioManager.play_at(&"straw_burst", global_position)
	GameFeel.spawn_particles(get_parent(), global_position + Vector2(0, -40), hit.direction, Color(0.86, 0.68, 0.36), 16)
	var tween := create_tween().set_parallel()
	tween.tween_property(sprite, "rotation_degrees", hit.direction * 82.0, drop_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(sprite, "modulate:a", 0.75, drop_time)
	struck.emit()
	return Hurtbox.Result.HIT
