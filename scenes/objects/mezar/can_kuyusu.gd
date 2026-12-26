class_name CanKuyusu
extends Node2D
## Dönen canlar düşeni tutar: kuyuda uzun düşen alp'in altına toplanır, ağır ağır indirir, iniş yaralamaz.
## Albastı yaşarken işlemez. Düğüm kuyunun sol alt köşesidir.

@export var size := Vector2(192, 992)
@export var catch_speed := 330.0 ## Bundan hızlı düşen tutulur, px/sn
@export var glide_speed := 120.0
@export var brake := 1400.0 ## px/sn²

var _hold := 0.0 ## Işıkların belirginliği, 0–1
var _is_catching := false
var _time := 0.0
var _at := Vector2.ZERO


func _physics_process(delta: float) -> void:
	_time += delta
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or not AlbastiIzi.is_gone():
		return
	var is_inside := Rect2(0, -size.y, size.x, size.y).has_point(to_local(player.global_position))
	var is_falling := is_inside and not player.is_on_floor() and not player.is_dead()
	if is_falling and player.velocity.y > catch_speed and not _is_catching:
		_is_catching = true
		AudioManager.play_at(&"can_al", player.global_position)
	if not is_falling or player.velocity.y < 0.0:
		_is_catching = false
	if _is_catching:
		player.velocity.y = move_toward(player.velocity.y, glide_speed, brake * delta)
		player.soften_fall()
	if _is_catching or _hold > 0.0:
		_at = to_local(player.global_position)
		_hold = move_toward(_hold, 1.0 if _is_catching else 0.0, delta * (6.0 if _is_catching else 2.0))
		queue_redraw()


func _draw() -> void:
	if _hold <= 0.0:
		return
	for i in 9:
		var turn := _time * 2.6 + i * TAU / 9.0
		var spot := _at + Vector2(cos(turn) * 20.0, 4.0 + sin(turn) * 5.0 + i % 3 * 3.0)
		draw_circle(spot, 5.0, Color(1.0, 0.55, 0.22, 0.16 * _hold))
		draw_rect(Rect2(spot - Vector2(1.5, 1.5), Vector2(3, 3)), Color(1.0, 0.82, 0.45, 0.95 * _hold))
		draw_rect(Rect2(spot + Vector2(-0.5, 2.0), Vector2(1, 5)), Color(0.95, 0.45, 0.25, 0.5 * _hold))
