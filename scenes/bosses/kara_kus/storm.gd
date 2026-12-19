class_name Storm
extends Node2D
## Kara Kuş'un fırtınası: gök kararır, bulutların ardında dev bir gölge süzülür, şimşek çakar, yel yağmuru savurur.
## Düşük efektte şimşek ve yağmur çizgileri yoktur; ışık ve gölge yine döner.

@export var frames: SpriteFrames ## Gölgenin kanat çırpışı
@export var sky_tint := Color(0.05, 0.07, 0.15, 0.8)
@export var shadow_color := Color(0.01, 0.015, 0.04, 0.85)
@export var shadow_scale := 2.0
@export var fade := 1.6
@export var bolt_every := Vector2(3.5, 7.0)
@export var streaks: Array[int] = [0, 26, 46] ## Efekt düzeyine göre yağmur çizgisi

var is_raging := false
var wind := 0.0 ## Yelin yönü ve gücü; kasırga saldırısı değiştirir

var _time := 0.0
var _bolt_left := 3.0
var _flash := 0.0
var _bolt := PackedVector2Array()
var _tween: Tween

@onready var sky: CanvasLayer = $Sky
@onready var tint: ColorRect = $Sky/Tint
@onready var shadow: AnimatedSprite2D = $Sky/Shadow
@onready var lightning: Node2D = $Sky/Lightning


func _ready() -> void:
	z_index = 6
	sky.hide()
	shadow.sprite_frames = frames
	shadow.scale = Vector2.ONE * shadow_scale
	lightning.draw.connect(_draw_lightning)
	set_process(false)


func start() -> void:
	if is_raging:
		return
	is_raging = true
	sky.show()
	set_process(true)
	shadow.play(&"Unfurl")
	_fade_to(1.0)
	_set_weather(true)
	strike()


func stop() -> void:
	if not is_raging:
		return
	is_raging = false
	wind = 0.0
	_set_weather(false)
	_fade_to(0.0)
	_tween.tween_callback(_clear)


## Şimşek: gök kısa süre ağarır, gürler.
func strike() -> void:
	_bolt_left = randf_range(bolt_every.x, bolt_every.y)
	if GameFeel.effects_level() > 0:
		_flash = 1.0
		var at := Vector2(randf_range(80.0, 400.0), 0.0)
		_bolt.clear()
		while at.y < 170.0:
			_bolt.append(at)
			at += Vector2(randf_range(-16.0, 16.0), randf_range(9.0, 22.0))
	AudioManager.play(&"thunder")


func _process(delta: float) -> void:
	_time += delta
	_flash = maxf(_flash - delta * 2.6, 0.0)
	_bolt_left -= delta
	if is_raging and _bolt_left <= 0.0:
		strike()
	var view := get_viewport_rect().size
	shadow.position = Vector2(view.x * (0.5 + 0.42 * sin(_time * 0.23)), view.y * 0.5 + 10.0 * sin(_time * 0.5))
	shadow.flip_h = cos(_time * 0.23) < 0.0
	lightning.queue_redraw()
	queue_redraw()


func _draw() -> void:
	if not is_raging:
		return
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var push := wind if not is_zero_approx(wind) else 0.35
	var slope := Vector2(push * 1.5, 1.0).normalized()
	for i in streaks[clampi(GameFeel.effects_level(), 0, streaks.size() - 1)]:
		var pace := 420.0 + fposmod(i * 97.3, 160.0)
		var at := Vector2(fposmod(i * 73.7 + _time * pace * slope.x, view.size.x), fposmod(i * 41.9 + _time * pace * slope.y, view.size.y))
		var start_at := to_local(view.position + at)
		draw_line(start_at, start_at + slope * (9.0 + i % 3 * 4.0), Color(0.7, 0.8, 1.0, 0.13 + 0.05 * (i % 3)), 1.0)


func _draw_lightning() -> void:
	if _flash <= 0.0:
		return
	lightning.draw_rect(Rect2(Vector2.ZERO, get_viewport_rect().size), Color(0.62, 0.74, 1.0, 0.3 * _flash))
	if _bolt.size() > 1:
		lightning.draw_polyline(_bolt, Color(0.55, 0.72, 1.0, 0.5 * _flash), 4.0)
		lightning.draw_polyline(_bolt, Color(0.95, 0.98, 1.0, _flash), 1.5)


func _fade_to(amount: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_tint_sky, 1.0 - amount, amount, fade)


func _tint_sky(amount: float) -> void:
	tint.color = Color(sky_tint, sky_tint.a * amount)
	shadow.modulate = Color(shadow_color, shadow_color.a * amount)


func _clear() -> void:
	sky.hide()
	set_process(false)
	queue_redraw()


func _set_weather(stormy: bool) -> void:
	var level := get_parent().owner as Level
	if level != null and level.is_node_ready():
		level.set_storm(stormy, fade)
