class_name FullscreenButton
extends Button
## Tam ekran satırı: sağ / sol ya da basmak açar, kapatır. Anında saklanır.


func _ready() -> void:
	pressed.connect(_toggle)
	GraphicsSettings.changed.connect(_refresh)
	UI.language_changed.connect(_refresh)
	_refresh()


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
		accept_event()
		_toggle()
		AudioManager.play(&"ui_select")


func _toggle() -> void:
	GraphicsSettings.fullscreen = not GraphicsSettings.fullscreen
	GraphicsSettings.save_settings()


func _refresh() -> void:
	text = tr("Tam ekran:  %s") % tr("Açık" if GraphicsSettings.fullscreen else "Kapalı")
