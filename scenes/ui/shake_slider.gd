class_name ShakeSlider
extends HSlider
## Ekran sarsıntısının gücü; 0 kapatır. Değişiklik anında saklanır.


func _ready() -> void:
	set_value_no_signal(GraphicsSettings.shake * max_value)
	value_changed.connect(_on_value_changed)


func _on_value_changed(new_value: float) -> void:
	GraphicsSettings.shake = new_value / max_value
	GraphicsSettings.save_settings()
	AudioManager.play(&"ui_select")
