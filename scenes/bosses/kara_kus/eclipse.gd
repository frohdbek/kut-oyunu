class_name Eclipse
extends Node2D
## Kara Kuş'un üçüncü formunun göğü: güneşle ay üst üste biner, yuva alacakaranlıkta kalır. Ana ay kanadını kapayınca
## gece iner (`night`). Düşük efektte taç kıpırdamaz, yıldızlar yoktur.

@export var sky_color := Color(0.035, 0.025, 0.1, 0.93)
@export var sun_color := Color(1.0, 0.78, 0.36)
@export var moon_color := Color(0.78, 0.88, 1.0)
@export var fade := 1.4
@export var night_strength := 0.42

var is_up := false
var night := 0.0 ## Ay kanadı kapandıkça 1'e yaklaşır

var _amount := 0.0
var _time := 0.0
var _tween: Tween
var _night_tween: Tween

@onready var sky: CanvasLayer = $Sky
@onready var disc: Node2D = $Sky/Disc


func _ready() -> void:
	z_index = 4
	sky.hide()
	disc.draw.connect(_draw_sky)
	set_process(false)


func start() -> void:
	is_up = true
	sky.show()
	set_process(true)
	_fade_to(1.0)
	_set_weather(true)


func stop() -> void:
	if not is_up:
		return
	is_up = false
	set_night(false, 0.4)
	_set_weather(false)
	_fade_to(0.0)
	_tween.tween_callback(func() -> void:
		sky.hide()
		set_process(false))


func set_night(dark: bool, time := 0.45) -> void:
	if _night_tween != null:
		_night_tween.kill()
	_night_tween = create_tween()
	_night_tween.tween_property(self, "night", 1.0 if dark else 0.0, time)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	disc.queue_redraw()


## Gecenin örtüsü: dünyanın önünde, alp'in çevresinde seyrek.
func _draw() -> void:
	if night <= 0.0:
		return
	var view := (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(20.0)
	draw_rect(Rect2(to_local(view.position), view.size), Color(0.01, 0.015, 0.06, night_strength * night))


func _draw_sky() -> void:
	var view := get_viewport_rect().size
	var lit := _amount * (1.0 - night * 0.75)
	disc.draw_rect(Rect2(Vector2.ZERO, view), Color(sky_color, sky_color.a * _amount))
	var middle := Vector2(view.x * 0.5, view.y * 0.36)
	var radius := view.y * 0.16
	var lively := GameFeel.effects_level() > 0
	if lively:
		for i in 60:
			var at := Vector2(fposmod(i * 97.7, view.x), fposmod(i * 53.3, view.y * 0.8))
			disc.draw_rect(Rect2(at, Vector2.ONE), Color(0.9, 0.92, 1.0, _amount * (0.35 + 0.3 * sin(_time * 1.3 + i))))
	for i in 26: # Hale
		disc.draw_circle(middle, radius * (2.5 - i * 0.055), Color(sun_color.lerp(moon_color, 0.35), 0.012 * lit))
	for i in 72: # Taç: sağı güneşin altını, solu ayın gümüşü
		var angle := i / 72.0 * TAU
		var dir := Vector2.from_angle(angle)
		var long := radius * (0.25 + 0.95 * pow(absf(sin(angle * 1.5 + 0.9)), 3.0) + 0.2 * absf(sin(i * 2.7 + (_time * 0.7 if lively else 0.0))))
		var tone := moon_color.lerp(sun_color, smoothstep(-0.35, 0.35, dir.x))
		var wide := dir.orthogonal() * radius * 0.11
		disc.draw_polygon(PackedVector2Array([middle + dir * radius * 0.96 - wide, middle + dir * radius * 0.96 + wide, middle + dir * (radius + long)]),
				PackedColorArray([Color(tone, 0.4 * lit), Color(tone, 0.4 * lit), Color(tone, 0.0)]))
	disc.draw_circle(middle, radius * 1.04, Color(1.0, 0.95, 0.82, lit))
	disc.draw_circle(middle, radius, Color(0.015, 0.012, 0.04, _amount))
	disc.draw_circle(middle + Vector2(radius * 0.72, -radius * 0.72), radius * 0.1, Color(1.0, 0.98, 0.9, lit)) # Elmas yüzük


func _fade_to(amount: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "_amount", amount, fade)


func _set_weather(dark: bool) -> void:
	var level := get_parent().owner as Level
	if level != null and level.is_node_ready():
		level.set_storm(dark, fade)
