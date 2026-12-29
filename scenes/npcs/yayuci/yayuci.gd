class_name Yayuci
extends Node2D
## Yayuçı: beşinci göğün yaratıcı hatunu (İnan s. 106). Geçene soyunu sorar; sözlerin hepsi doğruysa `bound` kapısı açılır (kalıcı).
## Yanlış sözde susar, kapı kapalı kalır; alp dinlenince yeniden sorar.
## İlk yaklaşmada kamera ona döner, adı belirir (`BossIntro`), sonra seslenir. Soru sorarken kamera yine ondadır.
## Tezgâhının iplikleri göğe çıkar; kızıl olanı, yaklaşan alp'in soy ipliğidir.

const MEET_FLAG := "giris:yayuci"
const NAME := "Yayuçı"
const THREAD := Color(0.86, 0.2, 0.18)
const LOOM := Vector2(59, -60) ## Tezgâhın kirişi, düğüme göre

@export var questions: Array[RiddleQuestion] = []
@export var bound: Node2D ## open(instant) bilen kapı
@export var flag_name := "yayuci" ## Doğru cevaplanınca kayda geçen ad
@export_multiline var greeting := ""
@export_multiline var silence_words := ""
@export_multiline var pass_words := ""
@export_group("Tanışma")
@export var epithet := "Göğün beşinci katında soyları dokur"
@export var runes: Texture2D
@export var meet_range := 200.0 ## Alp bundan yakına gelince kamera döner, px
@export var meet_time := 3.6
@export var focus := Vector2(20, -58) ## Kameranın baktığı yer
@export var ask_view := Vector2(130, -44) ## Sorarken ekranın ortası: hatun solda, sorular sağda kalır
@export var ask_pan := 0.55

var is_silent := false

var _time := 0.0
var _is_meeting := false
var _near := 0.0 ## Kızıl ipliğin uzaması, 0–1

@onready var look: Interactable = $Look
@onready var menu: RiddleMenu = $RiddleMenu
@onready var threads: Node2D = $Threads


func _ready() -> void:
	UI.write(look.prompt, "{interact}: Konuş")
	look.interacted.connect(_on_look)
	menu.finished.connect(_on_finished)
	threads.draw.connect(_draw_threads)


func _process(delta: float) -> void:
	_time += delta
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var away := absf(player.global_position.x - global_position.x) if absf(player.global_position.y - global_position.y) < 40.0 else INF
	_near = move_toward(_near, 1.0 if away < meet_range else 0.0, delta * 0.9)
	threads.queue_redraw()
	if away < meet_range and not _is_meeting and not GameManager.has_flag(MEET_FLAG) and not is_passed() \
			and player.is_on_floor() and not player.is_spirit_out() and not player.input_locked:
		_meet(player)


func is_passed() -> bool:
	return GameManager.has_flag(flag_name)


## Dinlenince yeniden sorar (`traps` grubunda).
func reset() -> void:
	is_silent = false


func _meet(player: Player) -> void:
	GameManager.set_flag(MEET_FLAG)
	if GameManager.skip_boss_intros:
		return
	_is_meeting = true
	player.shelter(meet_time + 1.0)
	var intro: BossIntro = load("res://scenes/ui/boss_intro.tscn").instantiate()
	add_child(intro)
	intro.focus = focus
	intro.play(self, player, runes, NAME, epithet, true, meet_time)
	await intro.finished
	_say(greeting)
	_is_meeting = false


func _on_look() -> void:
	if _is_meeting:
		return
	if is_passed():
		_say(pass_words)
	elif is_silent:
		_say(silence_words)
	else:
		_ask()


## Kamera hatunu ekranın soluna alır, sorular sağında açılır.
func _ask() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if not GameManager.skip_boss_intros:
		_is_meeting = true
		player.input_locked = true
		var pan := create_tween()
		pan.tween_property(player.camera, "global_position", global_position + ask_view, 0.01 if UI.is_calm() else ask_pan) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await pan.finished
		await get_tree().create_timer(0.25).timeout
		_is_meeting = false
	menu.open(questions)
	await menu.closed
	if GameManager.skip_boss_intros:
		return
	player.input_locked = false
	create_tween().tween_property(player.camera, "position", player.camera_rest, 0.01 if UI.is_calm() else 0.4)


func _on_finished(right: bool) -> void:
	if right:
		GameManager.set_flag(flag_name)
		bound.open()
		SaveManager.save_game()
		_say(pass_words)
		AudioManager.play(&"seal_untie")
		return
	is_silent = true
	_say(silence_words)
	AudioManager.play(&"thunder")
	GameFeel.shake(2.5)


func _say(words: String) -> void:
	if owner is Level and not words.is_empty():
		(owner as Level).hud.show_subtitle("%s: %s" % [tr(NAME), tr(words)])


## İplikler kirişten göğe çıkıp söner. Kızılı kirişten alp'in göğsüne sarkar.
func _draw_threads() -> void:
	for i in 7:
		var from := LOOM + Vector2(-18 + i * 6, 0)
		var tone: Color = [Color(0.95, 0.8, 0.45), Color(0.75, 0.85, 1.0), Color(0.95, 0.95, 0.9)][i % 3]
		var last := from
		for j in range(1, 15):
			var at := from + Vector2(sin(_time * 0.7 + j * 0.45 + i) * j * 0.7 + (i - 3) * j * 1.1, -j * 13.0)
			threads.draw_line(last, at, Color(tone, 0.75 * (1.0 - j / 15.0)), 1.0)
			last = at
	if _near <= 0.0:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var chest := to_local(player.global_position) + Vector2(0, -26)
	var start := LOOM + Vector2(6, 0)
	var sag := Vector2(0, 26.0 + sin(_time * 1.6) * 3.0)
	var last := start
	for j in range(1, 25):
		var t := j / 24.0
		if t > _near:
			break
		var at := start.lerp(chest, t) + sag * sin(t * PI)
		threads.draw_line(last, at, Color(THREAD, 0.9), 1.0)
		last = at
