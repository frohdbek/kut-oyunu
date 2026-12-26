class_name LightningMark
extends Node2D
## İşaretli yıldırım: düştüğü yer önce parıldayıp ısınır, sonra şimşek iner. Bloklanmaz; işaretin dışı güvenlidir.
## Düğümün yeri vurduğu zemindir.

enum Beat { WAITING, MARKED, STRUCK }

@export var wait_time := 2.2
@export var mark_time := 0.95
@export var strike_time := 0.16
@export var phase := 0.0
@export var width := 34.0
@export var height := 300.0
@export var wake := 420.0 ## Alp bundan uzaktayken ses çıkarmaz, px
@export var color := Color(0.66, 0.82, 1.0)

var state := Beat.WAITING

var _left := 0.0
var _flash := 0.0
var _bolt := PackedVector2Array()

@onready var hazard: Hazard = $Hazard


func _ready() -> void:
	reset()


func reset() -> void:
	state = Beat.WAITING
	_left = wait_time + phase
	_flash = 0.0


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_left -= delta
	_flash = maxf(_flash - delta * 3.0, 0.0)
	match state:
		Beat.WAITING:
			if _left <= 0.0:
				_enter(Beat.MARKED, GameManager.warn_time(mark_time))
		Beat.MARKED:
			if _left <= 0.0:
				_strike()
		Beat.STRUCK:
			hazard.strike()
			if _left <= 0.0:
				_enter(Beat.WAITING, wait_time)
	queue_redraw()


func _enter(next: Beat, duration: float) -> void:
	state = next
	_left = duration


func _strike() -> void:
	_enter(Beat.STRUCK, strike_time)
	_flash = 1.0
	_bolt.clear()
	var at := Vector2(randf_range(-40.0, 40.0), -height)
	while at.y < -12.0:
		_bolt.append(at)
		at.y += randf_range(14.0, 26.0)
		at.x = lerpf(at.x, 0.0, 0.25) + randf_range(-11.0, 11.0)
	_bolt.append(Vector2.ZERO)
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player != null and player.global_position.distance_to(global_position) < wake:
		AudioManager.play_at(&"thunder", global_position)
		GameFeel.shake(1.8)
		GameFeel.spawn_dust(get_parent(), global_position, 0.7)


func _draw() -> void:
	if state == Beat.MARKED:
		var heat := 1.0 - _left / GameManager.warn_time(mark_time)
		var half := width * 0.5
		for i in 3: # Zeminde daralan halka
			var spread := half * (1.0 + (1.0 - heat) * 0.6) - i * 4.0
			draw_line(Vector2(-spread, -1 - i), Vector2(spread, -1 - i), Color(color, (0.25 + heat * 0.6) / (i + 1)), 1.0)
		draw_rect(Rect2(-half * 0.5, -height, half, height), Color(color, 0.04 + 0.1 * heat))
		for i in 5:
			var rise := fposmod(heat * 2.0 + i * 0.21, 1.0)
			draw_rect(Rect2(-half + fposmod(i * 11.7, width), -rise * 34.0, 1, 3), Color(color, (1.0 - rise) * heat))
	if _flash > 0.0 and _bolt.size() > 1:
		draw_polyline(_bolt, Color(color, 0.45 * _flash), 7.0)
		draw_polyline(_bolt, Color(0.96, 0.98, 1.0, _flash), 2.0)
		draw_circle(Vector2(0, -2), 16.0 * _flash, Color(color, 0.4 * _flash))
