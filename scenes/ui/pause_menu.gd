class_name PauseMenu
extends CanvasLayer
## Duraklatma menüsü. Başka bir menü oyunu zaten durdurmuşsa açılmaz.

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"

@onready var resume_button: Button = %ResumeButton
@onready var effects_button: EffectsButton = %EffectsButton
@onready var main_menu_button: Button = %MainMenuButton


func _ready() -> void:
	hide()
	resume_button.pressed.connect(close)
	main_menu_button.pressed.connect(_on_main_menu_pressed)


func _input(event: InputEvent) -> void:
	if not visible or ScreenFade.is_busy:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not get_tree().paused:
		get_viewport().set_input_as_handled()
		open()


func open() -> void:
	get_tree().paused = true
	show()
	resume_button.grab_focus()


func close() -> void:
	hide()
	get_tree().paused = false


func _on_main_menu_pressed() -> void:
	SaveManager.save_game()
	ScreenFade.change_scene(MAIN_MENU)
