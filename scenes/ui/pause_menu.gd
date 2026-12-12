class_name PauseMenu
extends CanvasLayer
## Duraklatma menüsü. Başka bir menü oyunu zaten durdurmuşsa açılmaz. Ayarlar buradan da açılır.

signal map_requested

const MAIN_MENU := "res://scenes/ui/main_menu.tscn"

@onready var panel: Control = $Center
@onready var resume_button: Button = %ResumeButton
@onready var map_button: Button = %MapButton
@onready var settings_button: Button = %SettingsButton
@onready var main_menu_button: Button = %MainMenuButton
@onready var settings_menu: SettingsMenu = $SettingsMenu


func _ready() -> void:
	hide()
	resume_button.pressed.connect(close)
	map_button.pressed.connect(_open_map)
	settings_button.pressed.connect(_open_settings)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	settings_menu.closed.connect(_on_settings_closed)


func _input(event: InputEvent) -> void:
	if not visible or ScreenFade.is_busy or settings_menu.visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		AudioManager.play(&"ui_back")
		close()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not get_tree().paused:
		get_viewport().set_input_as_handled()
		open()


func open() -> void:
	get_tree().paused = true
	show()
	panel.show()
	UI.pop_in(panel)
	AudioManager.play(&"ui_open")
	resume_button.grab_focus()


func close() -> void:
	settings_menu.hide()
	hide()
	get_tree().paused = false


func _open_map() -> void:
	close()
	map_requested.emit()


func _open_settings() -> void:
	panel.hide()
	settings_menu.open()


func _on_settings_closed() -> void:
	panel.show()
	UI.pop_in(panel)
	settings_button.grab_focus()


func _on_main_menu_pressed() -> void:
	SaveManager.save_game()
	ScreenFade.change_scene(MAIN_MENU)
