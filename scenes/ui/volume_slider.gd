class_name VolumeSlider
extends HSlider
## Bir ses kanalının gürlük ayarı. Değişiklik anında duyulur ve saklanır.

@export var bus := &"Music"


func _ready() -> void:
	set_value_no_signal(AudioManager.get_volume(bus) * max_value)
	value_changed.connect(_on_value_changed)


func _on_value_changed(new_value: float) -> void:
	AudioManager.set_volume(bus, new_value / max_value)
	AudioManager.save_settings()
	AudioManager.play(&"ui_select")
