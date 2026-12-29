class_name EffectsButton
extends Button
## Efekt düzeyi satırı: sağ / sol değiştirir, basmak sıradakine geçer. Değişiklik anında görünür ve saklanır.

const NAMES: Array[String] = ["Düşük", "Orta", "Yüksek"]


func _ready() -> void:
	pressed.connect(_on_pressed)
	GraphicsSettings.changed.connect(_refresh)
	UI.language_changed.connect(_refresh)
	_refresh()


func _gui_input(event: InputEvent) -> void:
	for action: StringName in [&"ui_left", &"ui_right"]:
		if event.is_action_pressed(action):
			accept_event()
			_choose(GraphicsSettings.effects + (1 if action == &"ui_right" else -1))
			AudioManager.play(&"ui_select")


func _on_pressed() -> void:
	_choose((GraphicsSettings.effects + 1) % NAMES.size())


func _choose(level: int) -> void:
	GraphicsSettings.effects = level
	GraphicsSettings.save_settings()


func _refresh() -> void:
	text = tr("Efektler:  ‹ %s ›") % tr(NAMES[GraphicsSettings.effects])
