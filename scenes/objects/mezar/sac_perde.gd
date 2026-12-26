class_name SacPerde
extends StaticBody2D
## Albastı'nın yolu kaplayan saçı: bedeni durdurur, ruhu geçirir. Yanındaki kandile bir can konunca çekilir,
## can alınınca yeniden uzanır.

@export var draw_time := 0.7
@export var tail := 0.14 ## Çekilince tavanda kalan payı

var is_open := false

var _tween: Tween

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var hair: Node2D = $Hair


func _ready() -> void:
	set_physics_process(false)


# Perdenin tam altındaki beden sıkışmasın: o çekilene dek kapı kurulmaz.
func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if not is_open and player != null and absf(player.global_position.x - global_position.x) < 24.0 and absf(player.global_position.y - global_position.y) < 110.0:
		return
	shape.disabled = is_open
	set_physics_process(false)


func open(instant := false) -> void:
	if is_open:
		return
	is_open = true
	shape.set_deferred("disabled", true)
	_draw_to(tail, instant)
	if not instant:
		AudioManager.play_at(&"sac_cekil", global_position + Vector2(0, -50))


func close() -> void:
	if not is_open:
		return
	is_open = false
	set_physics_process(true)
	_draw_to(1.0, false)
	AudioManager.play_at(&"sac_gerilme", global_position + Vector2(0, -50))


func _draw_to(length: float, instant: bool) -> void:
	if _tween != null:
		_tween.kill()
	if instant:
		hair.scale.y = length
		return
	_tween = create_tween()
	_tween.tween_property(hair, "scale:y", length, draw_time).set_trans(Tween.TRANS_BACK if length < 1.0 else Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
