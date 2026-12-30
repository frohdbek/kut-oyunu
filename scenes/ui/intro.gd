class_name Intro
extends Node2D
## Yeni oyunun başındaki kısa açılış: tek uzun tablo (tools/environment/acilis_cizimi.gd), iki söz. Önce Bayterek'in
## dallarında kutlar doğar; sonra kamera gövde boyunca toprağın altına iner, kutlar yanından birer birer düşer ve kök
## aşağıdan yukarı çürür. Bir tuşla atlanır, her yeni oyunda gösterilir. Bitince ilk bölge açılır.
## Yazılar hikâyeyi söylemez, sezdirir. Düşük efektte kamera kaymaz: iki durağan kare olur.

const LIGHT := preload("res://assets/sprites/light.png")
const GROUND := 520.0 ## Tabloda yerin çizgisi, px

## Her kare: söz, sözün gecikmesi, kameranın başı ve sonu (tablonun üstünden, px).
const SHOTS := [
	{line = "Bayterek'in dallarında kutlar doğar.", delay = 0.8, from = 8.0, to = 34.0},
	{line = "Kökü çürüyor. Kutlar birer birer düşüyor.", delay = 2.6, from = 34.0, to = 566.0},
]
## Kutların tuttuğu dal uçları
const TIPS: Array[Vector2] = [Vector2(196, 66), Vector2(294, 72), Vector2(84, 57), Vector2(328, 96), Vector2(61, 106), Vector2(252, 105),
	Vector2(124, 118), Vector2(361, 112), Vector2(155, 86), Vector2(299, 140), Vector2(95, 146), Vector2(263, 148), Vector2(172, 162), Vector2(370, 171),
	Vector2(312, 182), Vector2(106, 198), Vector2(438, 202), Vector2(26, 214), Vector2(365, 214), Vector2(56, 236), Vector2(395, 238), Vector2(122, 252)]
const KUT := Color(0.56, 0.86, 1.0)
const FALLING := 13 ## Dallardakilerin ardından, yukarıdan düşenler; sonuncusu tek başına iner
const SPENT := Color(0.62, 0.3, 0.3)

@export var shot_time := 5.2 ## Bir karenin en az ekranda kalma süresi, sn
@export var drift := 22.0 ## İki kare boyunca yana kayış, px
@export var descent := 4.4 ## Kameranın köke inişi, sn
@export var bloom := 1.5 ## Bir kutun dalda büyümesi, sn
@export var ambience: AudioStream
@export var voices: Array[AudioStream] = [] ## Her karenin sesi: doğan kutlar, düşen kutlar. Atlanınca susar

var shot_index := -1
var is_done := false
var view := 0.0 ## Kameranın tablodaki yeri, px

var _length := 0.0 ## Bu karenin süresi, sn
var _elapsed := 0.0
var _time := 0.0

@onready var stage: Node2D = $Stage
@onready var tree: Node2D = $Stage/Tree
@onready var roots: Sprite2D = $Stage/Tree/Roots
@onready var lights: Node2D = $Stage/Lights
@onready var voice: AudioStreamPlayer = $Voice
@onready var line_label: Label = %Line
@onready var line_panel: Control = %LinePanel
@onready var hint_label: Label = %Hint


func _ready() -> void:
	AudioManager.stop_music()
	AudioManager.play_ambience(ambience)
	UI.device_changed.connect(_show_hint)
	lights.draw.connect(_draw_lights)
	_show_hint()
	_next_shot()
	_place()


func _process(delta: float) -> void:
	if is_done or GameFeel.is_frozen():
		return
	_elapsed += delta
	_time += delta
	if _elapsed >= _length:
		_next_shot()
	_place()


func _unhandled_input(event: InputEvent) -> void:
	if is_done or event.is_echo():
		return
	for action: StringName in [&"ui_accept", &"ui_cancel", &"pause"]:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			AudioManager.play(&"ui_select")
			skip()
			return


## Açılışı bitirir ve ilk bölgeyi açar.
func skip() -> void:
	if is_done:
		return
	is_done = true
	ScreenFade.change_scene(GameManager.current_level())


func _next_shot() -> void:
	if shot_index + 1 >= SHOTS.size():
		skip()
		return
	shot_index += 1
	_elapsed = 0.0
	var shot: Dictionary = SHOTS[shot_index]
	_length = UI.read_time(shot.line, shot_time - 1.8) + shot.delay + 1.0 # Uzun çeviride kare de uzar
	AudioManager.play(&"intro_drum")
	if shot_index == 1:
		AudioManager.play(&"root_grow")
	voice.stream = voices[shot_index]
	voice.play()
	_show_line(shot)


## Kamera, katmanlar ve çürüme zamandan okunur.
func _place() -> void:
	var shot: Dictionary = SHOTS[shot_index]
	var calm := UI.is_calm()
	if calm:
		view = shot.to
	elif shot_index == 0:
		view = lerpf(shot.from, shot.to, smoothstep(0.0, 1.0, _elapsed / _length))
	else:
		view = lerpf(shot.from, shot.to, smoothstep(0.0, 1.0, _elapsed / descent)) + 6.0 * smoothstep(descent, _length, _elapsed)
	var side := -14.0 - (0.0 if calm else drift * _time / 12.0)
	tree.position = Vector2(side, -view).round()
	lights.position = tree.position
	$Stage/Back.position = Vector2(side * 0.6 - 6.0, -view * 0.72).round()
	$Stage/Sky.position.y = roundf(-view * 0.04)
	for layer: Node2D in [$Stage/Far, $Stage/Near]: # Ufuk, ağacın dibi görününce yerine oturur
		var near: float = layer.get_meta(&"near")
		layer.position = Vector2(side * near, GROUND - 262.0 - view + (view - 330.0) * (1.0 - near)).round()
	var rot := 0.0
	if shot_index == 1:
		rot = 1.0 if calm else clampf((_elapsed - 1.6) / (_length - 2.6), 0.0, 1.0)
	(roots.material as ShaderMaterial).set_shader_parameter(&"rot", rot)
	$Stage/Tree/Wood.modulate = Color.WHITE.lerp(Color(0.62, 0.5, 0.52), rot)
	lights.queue_redraw()


## Kutun yeri ve parlaklığı (z): dalda büyür, ikinci karede sırası gelince düşer ve kökün arasında söner.
func _kut(i: int) -> Vector3:
	var tip := TIPS[i]
	var born := 0.3 + fposmod(i * 0.618, 1.0) * 2.6
	var bright := 1.0 if UI.is_calm() else smoothstep(born, born + bloom, _time)
	var hang := tip + Vector2(sin(_time * 1.1 + i * 2.0) * 1.5, 3.0 + bright * 3.0)
	if shot_index == 0:
		return Vector3(hang.x, hang.y, bright)
	var order := fposmod(i * 0.382 + 0.1, 1.0)
	var end := GROUND + 60.0 + 190.0 * fposmod(i * 0.29, 1.0)
	if UI.is_calm():
		return Vector3(tip.x, lerpf(GROUND + 70.0, end, order), 0.5 * order)
	var age := _elapsed - 0.25 - order * (_length - 4.1)
	if age <= 0.0:
		return Vector3(hang.x, hang.y, bright)
	var fall := hang.y + 46.0 * age * age + 60.0 * age
	if fall > GROUND: # Toprağın içinde ağırlaşır
		fall = GROUND + (end - GROUND) * (1.0 - exp(-(fall - GROUND) / 130.0))
	var spent := clampf((fall - GROUND) / (end - GROUND) , 0.0, 1.0)
	return Vector3(hang.x + sin(age * 2.4 + i) * 5.0 * minf(age, 1.0), fall, 1.0 - smoothstep(0.45, 0.93, spent))


## Kamera kökteyken yukarıdan düşen kutlar. Sonuncusu ortada, ağır ağır iner ve kare biterken söner.
func _late_kut(i: int) -> Vector3:
	var last := i == FALLING - 1
	var from := Vector2(236.0 if last else 40.0 + 440.0 * fposmod(i * 0.618 + 0.2, 1.0), GROUND - 20.0)
	var life := 2.6 if last else 1.7
	var age := _elapsed - (_length - 0.7 - life if last else 2.3 + (_length - 6.1) * i / (FALLING - 2.0))
	if age <= 0.0 or age >= life:
		return Vector3.ZERO
	var t := age / life
	var fall := (200.0 if last else 90.0 + 150.0 * fposmod(i * 0.37, 1.0)) * (1.0 - pow(1.0 - t, 1.7))
	return Vector3(from.x + sin(age * 2.4 + i) * 5.0, from.y + fall, 1.0 - smoothstep(0.5, 1.0, t))


func _draw_lights() -> void:
	var late := FALLING if shot_index == 1 and not UI.is_calm() else 0
	for i in TIPS.size() + late:
		var kut := _kut(i) if i < TIPS.size() else _late_kut(i - TIPS.size())
		if kut.z <= 0.01 or absf(kut.y - view - 114.0) > 170.0:
			continue
		var at := Vector2(kut.x, kut.y)
		var tint := SPENT.lerp(KUT, clampf(kut.z * 1.6 - 0.2, 0.0, 1.0)) if shot_index == 1 and kut.y > GROUND else KUT
		var beat := 1.0 + 0.12 * sin(_time * 2.6 + i * 1.7)
		var wide := (10.0 + 22.0 * kut.z) * beat
		lights.draw_texture_rect(LIGHT, Rect2(at - Vector2(wide, wide), Vector2(wide, wide) * 2.0), false, Color(tint, 0.42 * kut.z))
		lights.draw_texture_rect(LIGHT, Rect2(at - Vector2(9, 9), Vector2(18, 18)), false, Color(tint, 0.8 * kut.z))
		if shot_index == 1 and (i >= TIPS.size() or kut.y > TIPS[i].y + 9.0) and not UI.is_calm():
			for k in 16: # Düşenin izi
				lights.draw_rect(Rect2((at + Vector2(sin(k * 0.5 + i) * 0.8, -k * 2.2)).round(), Vector2(1, 2)), Color(tint, kut.z * 0.6 * (1.0 - k / 16.0)))
		lights.draw_rect(Rect2(at.round() - Vector2(1, 2), Vector2(2, 4)), Color(0.92, 0.98, 1.0, kut.z))
		lights.draw_rect(Rect2(at.round() - Vector2(2, 1), Vector2(4, 2)), Color(0.92, 0.98, 1.0, kut.z))


func _show_line(shot: Dictionary) -> void:
	line_label.text = tr(shot.line)
	if UI.is_calm():
		line_panel.modulate.a = 1.0
		return
	line_panel.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_interval(shot.delay)
	tween.tween_property(line_panel, "modulate:a", 1.0, 0.7)
	tween.tween_interval(_length - shot.delay - 1.3)
	tween.tween_property(line_panel, "modulate:a", 0.0, 0.5)


func _show_hint() -> void:
	hint_label.text = UI.hint([["accept", "atla"]])
