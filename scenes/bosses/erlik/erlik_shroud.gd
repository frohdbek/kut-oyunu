extends Node2D
## Erlik'i kılıca kapatan kabuk. Form 2'de çevresinde dönen han kutunun zincirleri, form 3'te ocağının koru.
## Kılıç işleyecekse (Erlik.is_vulnerable) söner; seken vuruşta parlar.

@export var han_color := Color(0.62, 0.74, 1.0)
@export var ember_color := Color(1.0, 0.42, 0.16)
@export var links := 14

var _time := 0.0
var _shown := 0.0
var _ring := 0.0
var _sees_spirit := false

@onready var boss: ErlikHan = owner


func color() -> Color:
	return han_color if boss.phase == 2 else ember_color


func ring() -> void:
	_ring = 1.0
	AudioManager.play_at(&"ring_glance", global_position)


## Ruh çıkınca kabuk daha açık görünür: sökülecek yer belli olur.
func show_spirit(active: bool) -> void:
	_sees_spirit = active


func _physics_process(delta: float) -> void:
	_time += delta
	_ring = move_toward(_ring, 0.0, delta * 2.5)
	var closed := boss.phase > 1 and not boss.is_vulnerable() and not boss.is_dead() and not (boss.is_shifting() and boss.phase == 3)
	_shown = move_toward(_shown, 1.0 if closed else 0.0, delta * 3.0)
	visible = _shown > 0.0
	if visible:
		queue_redraw()


func _draw() -> void:
	var tone := color()
	var strength := _shown * (1.0 if _sees_spirit or _ring > 0.0 else 0.62)
	if _ring > 0.0:
		draw_arc(Vector2(0, -58), 34.0 + (1.0 - _ring) * 26.0, 0.0, TAU, 32, Color(tone.lightened(0.4), _ring), 2.0)
	for i in links:
		var turn := _time * 1.5 + i * TAU / links
		var depth := sin(turn)
		var at := Vector2(cos(turn) * 34.0, -60.0 + sin(turn * 2.0 + _time) * 22.0 + depth * 8.0)
		var shade := Color(tone, strength * (0.55 + 0.45 * depth))
		if boss.phase == 2:
			draw_arc(at, 3.6, 0.0, TAU, 9, shade, 1.5)
			draw_line(at + Vector2(3, 0), at + Vector2(6, 1), shade, 1.5)
		else:
			var rise := fposmod(_time * 0.9 + i * 0.37, 1.0)
			at.y = -8.0 - rise * 110.0
			draw_circle(at, 1.8 * (1.0 - rise) + 0.5, Color(tone, strength * (1.0 - rise)))
	if boss.phase == 2:
		# Üstüne giydiği hanın soluk yüzü
		var face := Vector2(0, -74 + sin(_time * 1.7) * 3.0)
		draw_circle(face, 7.0, Color(tone, 0.28 * strength))
		for side: int in [-1, 1]:
			draw_circle(face + Vector2(side * 2.5, -1), 1.2, Color(0.05, 0.05, 0.12, 0.8 * strength))
		draw_circle(face + Vector2(0, 3), 1.6, Color(0.05, 0.05, 0.12, 0.7 * strength))
