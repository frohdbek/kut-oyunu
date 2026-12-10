class_name Intro
extends Node2D
## Yeni oyunun başındaki kısa açılış: beş kare, her birinde tek satır. Bir tuşla atlanır,
## yalnızca ilk kez gösterilir (UI.intro_seen). Bitince ilk bölge açılır.
## Kareler bölgelerin arka plan çizimlerinden kurulur; yazılar hikâyeyi söylemez, sezdirir.

const BACKGROUNDS := "res://assets/backgrounds/"

## Her kare: katmanlar [çizim, kayma çarpanı, yükseklik, ölçek], yazı, renk tonu, karakterler.
const SHOTS := [
	{
		layers = [["yazi_gece_sky", 0.0, 0, 1.0], ["bayterek", 0.25, -6, 0.4], ["yazi_gece_far", 0.5, 0, 1.0]],
		tree_x = 200.0,
		line = "Bayterek'in dallarında kutlar doğar.",
		tint = Color(1, 1, 1),
	},
	{
		layers = [["yazi_gece_sky", 0.0, 0, 1.0], ["bayterek", 0.3, 60, 0.75], ["yazi_gece_near", 0.8, 0, 1.0]],
		tree_x = 150.0,
		line = "Kökü çürüdü. Kutlar dallarından düştü.",
		tint = Color(0.85, 0.7, 0.75),
	},
	{
		layers = [["oba_sky", 0.0, 0, 1.0], ["oba_mountains", 0.3, 0, 1.0], ["oba_steppe", 0.6, 0, 1.0], ["oba_ridge", 1.0, 0, 1.0]],
		line = "Bir oba yandı. Bir alp düştü, ölmedi.",
		tint = Color(1, 0.78, 0.7),
	},
	{
		layers = [["oba_sky", 0.0, 0, 1.0], ["oba_steppe", 0.4, 0, 1.0], ["oba_ridge", 0.7, 0, 1.0]],
		line = "Kutu bedeninden kopmuştu.",
		tint = Color(0.62, 0.72, 0.95),
		alp = true,
	},
	{
		layers = [["oba_sky", 0.0, 0, 1.0], ["oba_steppe", 0.4, 0, 1.0], ["oba_ridge", 0.7, 0, 1.0]],
		line = "Kalk. Yol uzun, kök derinde.",
		tint = Color(0.62, 0.72, 0.95),
		alp = true,
		asena = true,
		speaker = true,
	},
]

@export var shot_time := 5.2 ## Bir karenin ekranda kalma süresi, sn
@export var blend_time := 0.9 ## Kareler arası geçiş
@export var drift := 36.0 ## Bir karede en öndeki katmanın kayma yolu, px
@export var line_delay := 0.6
@export var ambience: AudioStream

var shot_index := -1
var is_done := false

var _shot: Node2D
var _elapsed := 0.0

@onready var stage: Node2D = $Stage
@onready var line_label: Label = %Line
@onready var line_panel: Control = %LinePanel
@onready var hint_label: Label = %Hint


func _ready() -> void:
	AudioManager.stop_music()
	AudioManager.play_ambience(ambience)
	UI.device_changed.connect(_show_hint)
	_show_hint()
	_next_shot()


func _process(delta: float) -> void:
	if is_done or GameFeel.is_frozen():
		return
	_elapsed += delta
	if _shot != null and not UI.is_calm():
		var t := _elapsed / shot_time
		for layer: Node2D in _shot.get_children():
			if layer.has_meta(&"drift"):
				layer.position.x = layer.get_meta(&"base_x") - float(layer.get_meta(&"drift")) * drift * t
	if _elapsed >= shot_time:
		_next_shot()


func _unhandled_input(event: InputEvent) -> void:
	if is_done or event.is_echo():
		return
	for action: StringName in [&"ui_accept", &"ui_cancel", &"pause"]:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			skip()
			return


## Açılışı bitirir ve ilk bölgeyi açar.
func skip() -> void:
	if is_done:
		return
	is_done = true
	UI.mark_intro_seen()
	AudioManager.play(&"ui_select")
	ScreenFade.change_scene(GameManager.current_level())


func _next_shot() -> void:
	shot_index += 1
	_elapsed = 0.0
	if shot_index >= SHOTS.size():
		skip()
		return
	var old := _shot
	_shot = _build(SHOTS[shot_index])
	stage.add_child(_shot)
	AudioManager.play(&"intro_drum")
	_show_line(SHOTS[shot_index])
	if UI.is_calm():
		if old != null:
			old.queue_free()
		return
	_shot.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_shot, "modulate:a", 1.0, blend_time)
	if old != null:
		tween.tween_callback(old.queue_free)


func _build(shot: Dictionary) -> Node2D:
	var root := Node2D.new()
	root.modulate = shot.tint
	for spec: Array in shot.layers:
		var sprite := Sprite2D.new()
		sprite.texture = load(BACKGROUNDS + spec[0] + ".png")
		sprite.centered = false
		sprite.scale = Vector2.ONE * float(spec[3])
		var x := 0.0
		if spec[0] == "bayterek":
			var size := sprite.texture.get_size() * float(spec[3])
			x = float(shot.tree_x) - size.x * 0.5
			sprite.position.y = 236.0 - size.y + float(spec[2])
		sprite.position.x = x
		if float(spec[1]) > 0.0:
			sprite.set_meta(&"drift", spec[1])
			sprite.set_meta(&"base_x", x)
		root.add_child(sprite)
	if shot.get("alp", false):
		root.add_child(_figure("res://assets/sprites/alp_frames.tres", &"Spirit", Vector2(250, 212), Vector2(48, 76)))
	if shot.get("asena", false):
		var wolf := _figure("res://assets/sprites/asena_frames.tres", &"Appear", Vector2(300, 212), Vector2(48, 76), true)
		wolf.modulate = Color(1.3, 1.4, 1.6)
		root.add_child(wolf)
	return root


func _figure(frames_path: String, animation: StringName, at: Vector2, foot: Vector2, flip := false) -> AnimatedSprite2D:
	var figure := AnimatedSprite2D.new()
	figure.sprite_frames = load(frames_path)
	figure.centered = false
	figure.offset = -foot
	figure.position = at
	figure.flip_h = flip
	if figure.sprite_frames.has_animation(animation):
		figure.play(animation)
	return figure


func _show_line(shot: Dictionary) -> void:
	line_label.text = ("— " if shot.get("speaker", false) else "") + String(shot.line)
	line_label.theme_type_variation = &"StatLabel" if shot.get("speaker", false) else &"LoreLabel"
	if UI.is_calm():
		line_panel.modulate.a = 1.0
		return
	line_panel.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_interval(line_delay)
	tween.tween_property(line_panel, "modulate:a", 1.0, 0.8)
	tween.tween_interval(shot_time - line_delay - 1.8)
	tween.tween_property(line_panel, "modulate:a", 0.0, 0.6)


func _show_hint() -> void:
	hint_label.text = UI.hint([["accept", "atla"]])
