class_name MainMenu
extends Node2D
## Açılış ekranı: logo ve menü. "Devam Et" yalnızca kayıt varken görünür.
## Yeni oyun ilk kez başlarken önce açılış sahnesi oynar (UI.intro_seen).

const INTRO := "res://scenes/ui/intro.tscn"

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
@onready var hint_label: Label = %Hint
@onready var settings_menu: SettingsMenu = $SettingsMenu
@onready var atmosphere: Atmosphere = $Background/Atmosphere
@onready var tree: SacredTree = $Scenery/SacredTree


func _ready() -> void:
	AudioManager.play_music(music)
	AudioManager.play_ambience(ambience)
	AudioManager.set_echo(false)
	atmosphere.set_ground($Scenery/Ground/Tiles)
	tree.set_active(true)
	tree.asena.appear()
	continue_button.pressed.connect(_continue_game)
	new_game_button.pressed.connect(_on_new_game_pressed)
	settings_button.pressed.connect(_open_settings)
	quit_button.pressed.connect(get_tree().quit)
	confirm_button.pressed.connect(_start_new_game)
	cancel_button.pressed.connect(_show_main)
	settings_menu.closed.connect(_on_settings_closed)
	continue_button.visible = SaveManager.has_save()
	UI.device_changed.connect(_show_hint)
	if not UI.is_calm():
		logo.modulate.a = 0.0
		create_tween().tween_property(logo, "modulate:a", 1.0, logo_fade)
	_show_main()


func _input(event: InputEvent) -> void:
	if confirm_panel.visible and not ScreenFade.is_busy and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		_show_main()


func _show_main() -> void:
	confirm_panel.hide()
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
	if not SaveManager.has_save():
		_start_new_game()
		return
	main_buttons.hide()
	confirm_panel.show()
	UI.pop_in(menu_box)
	cancel_button.grab_focus()


func _continue_game() -> void:
	SaveManager.load_game()
	ScreenFade.change_scene(GameManager.current_level())


func _start_new_game() -> void:
	SaveManager.delete_save()
	GameManager.new_game()
	ScreenFade.change_scene(GameManager.current_level() if UI.intro_seen else INTRO)
