class_name Yayuci
extends Node2D
## Yayuçı: beşinci göğün yaratıcı hatunu (İnan s. 106). Geçene soyunu sorar; sözlerin hepsi doğruysa `bound` kapısı açılır (kalıcı).
## Yanlış sözde susar, kapı kapalı kalır; alp dinlenince yeniden sorar.

@export var questions: Array[RiddleQuestion] = []
@export var bound: Node2D ## open(instant) bilen kapı
@export var flag_name := "yayuci" ## Doğru cevaplanınca kayda geçen ad
@export_multiline var greeting := ""
@export_multiline var silence_words := ""
@export_multiline var pass_words := ""

var is_silent := false

@onready var look: Interactable = $Look
@onready var menu: RiddleMenu = $RiddleMenu


func _ready() -> void:
	UI.write(look.prompt, "{interact}: Konuş")
	look.interacted.connect(_on_look)
	menu.finished.connect(_on_finished)


func is_passed() -> bool:
	return GameManager.has_flag(flag_name)


## Dinlenince yeniden sorar (`traps` grubunda).
func reset() -> void:
	is_silent = false


func _on_look() -> void:
	if is_passed():
		_say(pass_words)
	elif is_silent:
		_say(silence_words)
	else:
		_say(greeting)
		menu.open(questions)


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
		(owner as Level).hud.show_subtitle(words)
