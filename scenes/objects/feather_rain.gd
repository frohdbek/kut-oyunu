class_name FeatherRain
extends Node2D
## Gökten inen tüy dalgası: önce düşeceği noktalar yerde belirir, sonra tüyler dikine iner. Aralar güvenlidir.

const MARK := Color(1.0, 0.16, 0.1)

var _attack: AttackData
var _spots: Array[float] = []
var _height := 0.0
var _delay := 0.0
var _elapsed := 0.0


## spots: dünya x'leri; düğümün yeri zemindir.
func fall(attack: AttackData, spots: Array[float], height: float, delay: float) -> void:
	_attack = attack
	_spots = spots
	_height = height
	_delay = delay


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_elapsed += delta
	queue_redraw()
	if _elapsed < _delay:
		return
	for x in _spots:
		Feather.volley(self, Vector2(x, global_position.y - _height), _attack, Vector2.DOWN, 1, 0.0)
	queue_free()


func _draw() -> void:
	var ready := clampf(_elapsed / _delay, 0.0, 1.0)
	for x in _spots:
		var at := Vector2(x - global_position.x, 0)
		draw_set_transform(at, 0.0, Vector2(1.0, 0.3))
		draw_arc(Vector2.ZERO, lerpf(16.0, 7.0, ready), 0.0, TAU, 20, Color(MARK, 0.35 + 0.6 * ready), 2.0)
		draw_set_transform(Vector2.ZERO)
		draw_line(at + Vector2(0, -_height * ready), at, Color(MARK, 0.07 + 0.12 * ready), 1.0)
