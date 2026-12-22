class_name TilkiBagi
extends Node2D
## Siyah Tilki'nin bağı: toprağa çakılı kara kazık ve kürke giden örme ip. Ruh dışarıdayken düğümü ışır.

const STAKE: Array[Color] = [Color("0d0a0f"), Color("2b2228"), Color("55444a")]
const CORD := Color("1a141c")
const KNOT := 14.0 ## Düğümün yerden yüksekliği; düğümün konumu burasıdır
const GLOW := Color(0.6, 0.92, 1.0)

@export var stake_offset := 26.0 ## Kazığın tilkiden uzaklığı, px

var is_seen := false

var _is_tied := false
var _loose := 0.0 ## Kopan ipin yere düşüşü
var _time := 0.0


func _ready() -> void:
	top_level = true
	hide()


func can_be_untied() -> bool:
	return (owner as SiyahTilki).can_be_untied()


func untie() -> void:
	(owner as SiyahTilki).untie()


func show_spirit(active: bool) -> void:
	is_seen = active
	(owner as SiyahTilki).show_spirit(active)


func tie(at: Vector2) -> void:
	if _is_tied:
		return
	_is_tied = true
	_loose = 0.0
	global_position = at + Vector2(stake_offset, -KNOT)
	modulate.a = 1.0
	show()


func snap() -> void:
	_is_tied = false


func _process(delta: float) -> void:
	_time += delta
	if not _is_tied:
		_loose = minf(_loose + delta * 1.6, 1.0)
		modulate.a = 1.0 - _loose
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(0, KNOT))
	draw_rect(Rect2(-3, -19, 6, 20), STAKE[0])
	draw_rect(Rect2(-2, -18, 4, 18), STAKE[1])
	draw_rect(Rect2(-2, -18, 1, 18), STAKE[2])
	draw_rect(Rect2(-4, -15, 8, 3), STAKE[0])
	var neck := Vector2(-stake_offset + 8.0, -11.0 + _loose * 10.0)
	var last := Vector2(0, -14)
	for i in range(1, 9):
		var t := i / 8.0
		var at := Vector2(0, -14).lerp(neck, t) + Vector2(0, sin(t * PI) * (3.0 + _loose * 8.0))
		draw_line(last, at, CORD, 2.0)
		if i % 2 == 0:
			draw_rect(Rect2(at - Vector2.ONE, Vector2(2, 2)), Color("7a1f22"))
		last = at
	if not _is_tied:
		return
	var strength := 1.0 if is_seen else 0.22
	for ring: Array in [[9.0, 0.12], [6.0, 0.3], [2.5, 0.9]]:
		draw_circle(Vector2(0, -14), ring[0] + sin(_time * 5.0) * 0.8, Color(GLOW, ring[1] * strength))
