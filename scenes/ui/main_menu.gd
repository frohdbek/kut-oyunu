class_name MainMenu
extends Node2D
## Açılış ekranı: logo ve menü. "Devam Et" yalnızca kayıt varken görünür.
## Yeni oyun ilk kez başlarken önce açılış sahnesi oynar (UI.intro_seen). Giriş bölümünü bir kez bitirene atlaması sorulur.

const INTRO := "res://scenes/ui/intro.tscn"

const ERASE := ["Eski kaydın silinecek.", "Kut'un da, yolun da geri gelmez.", "Vazgeç", "Sil ve Baştan Başla"]
const SKIP := ["O akşamı ve geceyi biliyorsun.", "Atlarsan Oba'nın önünde uyanırsın. Tulumun dolu, at seni tanır.", "Baştan Oyna", "Girişi Atla"]

@export var music: AudioStream
@export var ambience: AudioStream
@export var logo_fade := 1.2

@onready var menu_box: Control = %Center
@onready var main_buttons: Control = %MainButtons
@onready var continue_button: Button = %ContinueButton
@onready var new_game_button: Button = %NewGameButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton
@onready var confirm_panel: Control = %ConfirmPanel
@onready var confirm_button: Button = %ConfirmButton
@onready var cancel_button: Button = %CancelButton
@onready var logo: Control = %Logo
@onready var difficulty_panel: Control = %DifficultyPanel
@onready var difficulty_buttons: Array[Button] = [$UI/Center/DifficultyPanel/Rows/Easy, $UI/Center/DifficultyPanel/Rows/Normal, $UI/Center/DifficultyPanel/Rows/Hard]
@onready var question: Label = %Question
@onready var warning: Label = %Warning
@onready var hint_label: Label = %Hint
@onready var settings_menu: SettingsMenu = $SettingsMenu
@onready var atmosphere: Atmosphere = $Background/Atmosphere
@onready var tree: SacredTree = $Scenery/SacredTree


var _asks_skip := false ## Açık soru: girişi atla
var _skips := false ## Zorluk seçilince giriş atlanacak


func _ready() -> void:
	if GameManager.is_released:
		SaveManager.load_game()
	var interrupted := SaveManager.take_travel()
	if not interrupted.is_empty():
		ScreenFade.change_scene.call_deferred(interrupted)
	AudioManager.play_music(music)
	AudioManager.play_ambience(ambience)
	AudioManager.set_echo(false)
	atmosphere.set_ground($Scenery/Ground/Tiles)
	tree.set_active(true)
	tree.asena.appear()
	continue_button.pressed.connect(_continue_game)
	new_game_button.pressed.connect(_on_new_game_pressed)
	settings_button.pressed.connect(_open_settings)
	quit_button.pressed.connect(ScreenFade.close_game)
	confirm_button.pressed.connect(_on_confirmed)
	cancel_button.pressed.connect(_on_cancelled)
	settings_menu.closed.connect(_on_settings_closed)
	for level in difficulty_buttons.size():
		var rules: DifficultyData = GameManager.RULES[level]
		difficulty_buttons[level].text = rules.display_name
		difficulty_buttons[level].pressed.connect(_start_new_game.bind(level))
		difficulty_buttons[level].focus_entered.connect(func() -> void: %Lore.text = rules.description)
	continue_button.visible = SaveManager.has_save()
	UI.device_changed.connect(_show_hint)
	if not UI.is_calm():
		logo.modulate.a = 0.0
		create_tween().tween_property(logo, "modulate:a", 1.0, logo_fade)
	_show_main()


func _input(event: InputEvent) -> void:
	if (confirm_panel.visible or difficulty_panel.visible) and not ScreenFade.is_busy and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		_show_main()


func _show_main() -> void:
	confirm_panel.hide()
	difficulty_panel.hide()
	main_buttons.show()
	UI.pop_in(menu_box)
	if continue_button.visible:
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()
	_show_hint()


func _show_hint() -> void:
	hint_label.text = UI.hint([["move", "seç"], ["accept", "onayla"]])


func _open_settings() -> void:
	main_buttons.hide()
	hint_label.hide()
	settings_menu.open()


func _on_settings_closed() -> void:
	main_buttons.show()
	hint_label.show()
	UI.pop_in(menu_box)
	settings_button.grab_focus()


func _on_new_game_pressed() -> void:
	if SaveManager.has_save():
		_ask(ERASE, false)
	else:
		_ask_skip()


func _ask(texts: Array, skip: bool) -> void:
	_asks_skip = skip
	question.text = texts[0]
	warning.text = texts[1]
	cancel_button.text = texts[2]
	confirm_button.text = texts[3]
	main_buttons.hide()
	confirm_panel.show()
	UI.pop_in(menu_box)
	cancel_button.grab_focus()


## Girişi daha önce bitirmeyen doğrudan başlar.
func _ask_skip() -> void:
	if UI.giris_seen:
		_ask(SKIP, true)
	else:
		_ask_difficulty(false)


## Son soru: Orta seçili gelir.
func _ask_difficulty(skips_giris: bool) -> void:
	_skips = skips_giris
	main_buttons.hide()
	confirm_panel.hide()
	difficulty_panel.show()
	UI.pop_in(menu_box)
	difficulty_buttons[GameManager.Difficulty.NORMAL].grab_focus()


func _on_confirmed() -> void:
	if _asks_skip:
		_ask_difficulty(true)
	else:
		_ask_skip()


func _on_cancelled() -> void:
	if _asks_skip:
		_ask_difficulty(false)
	else:
		_show_main()


func _continue_game() -> void:
	SaveManager.load_game()
	ScreenFade.change_scene(GameManager.current_level())


func _start_new_game(level: int) -> void:
	SaveManager.delete_save()
	GameManager.new_game(level)
	if _skips:
		GameManager.leave_giris()
	ScreenFade.change_scene(GameManager.current_level() if UI.intro_seen else INTRO)
