class_name ShakeCamera
extends Camera2D
## Oyuncunun kamerası: GameFeel'in sarsıntısı ve yaklaşması, koşulan yöne hafif öne bakış.
## Arkada uyanık düşman varsa öne bakmaz ki tehdit ekran dışında kalmasın.

@export var look_ahead := 26.0 ## Koşarken öne kayma, px
@export var look_speed := 1.6 ## Öne kaymanın hızı; büyüdükçe çabuk yetişir
@export var threat_range := 260.0 ## Arkadaki düşmanın tehdit sayıldığı uzaklık, px

const CLOSE_ZOOM := 1.5
const CLOSE_FRAME := Vector2(0, -30) ## Yakın çekimde ekranın ortası, alp'in ayağına göre

var close_up := 0.0 ## Kısa sahnede alp'e yaklaşma payı, 0–1; kamera nerede olursa olsun alp'i ortalar
var _look := 0.0

@onready var _player: Player = owner


func _physics_process(delta: float) -> void:
	_look = lerpf(_look, _wanted_look(), 1.0 - exp(-look_speed * delta))
	var center := get_screen_center_position() - offset
	offset = GameFeel.shake_offset + Vector2(_inside_limits(_look), 0)
	if close_up > 0.0:
		offset = GameFeel.shake_offset + (_player.global_position + CLOSE_FRAME - center) * close_up
	zoom = Vector2.ONE * (lerpf(1.0, CLOSE_ZOOM, close_up) + GameFeel.zoom_punch)


func _wanted_look() -> float:
	if _player.state_machine.current.name == &"Spirit" or _player.is_dead():
		return 0.0
	var is_moving := absf(_player.velocity.x) > _player.stats.move_speed * 0.5
	var wish := signf(_player.velocity.x) * look_ahead if is_moving else _look
	return 0.0 if _has_threat(-signf(wish)) else wish


func _has_threat(side: float) -> bool:
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		var away := enemy.global_position - _player.global_position
		if (
			away.x * side > 0.0 and absf(away.x) < threat_range and absf(away.y) < threat_range * 0.5
			and not enemy.is_dead() and enemy.state_machine.current.name != &"Idle"
		):
			return true
	return false


# Camera2D sınırları offset'e uygulamaz; bölümün dışı görünmesin.
func _inside_limits(look: float) -> float:
	var center := get_screen_center_position().x - offset.x
	var half := get_viewport_rect().size.x * 0.5
	return clampf(look, minf(limit_left + half - center, 0.0), maxf(limit_right - half - center, 0.0))
