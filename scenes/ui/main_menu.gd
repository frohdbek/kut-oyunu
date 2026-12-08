class_name MainMenu
extends Node2D
## Açılış ekranı. "Devam Et" yalnızca kayıt varken görünür.

@export var music: AudioStream
@export var ambience: AudioStream

@onready var main_buttons: Control = %MainButtons
@onready var continue_button: Button = %ContinueButton
@onready var new_game_button: Button = %NewGameButton
@onready var quit_button: Button = %QuitButton
@onready var confirm_panel: Control = %ConfirmPanel
@onready var confirm_button: Button = %ConfirmButton
@onready var cancel_button: Button = %CancelButton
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
	quit_button.pressed.connect(get_tree().quit)
	confirm_button.pressed.connect(_start_new_game)
	cancel_button.pressed.connect(_show_main)
	continue_button.visible = SaveManager.has_save()
	_show_main()


func _input(event: InputEvent) -> void:
	if confirm_panel.visible and not ScreenFade.is_busy and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_show_main()


func _show_main() -> void:
	confirm_panel.hide()
	main_buttons.show()
	if continue_button.visible:
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()


func _on_new_game_pressed() -> void:
	if not SaveManager.has_save():
		_start_new_game()
		return
	main_buttons.hide()
	confirm_panel.show()
	cancel_button.grab_focus()


func _continue_game() -> void:
	SaveManager.load_game()
	ScreenFade.change_scene(GameManager.current_level())


func _start_new_game() -> void:
	SaveManager.delete_save()
	GameManager.new_game()
	ScreenFade.change_scene(GameManager.current_level())
