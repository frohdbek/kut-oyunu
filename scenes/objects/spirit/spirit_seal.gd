class_name SpiritSeal
extends Node2D
## Yalnızca ruhun çözebildiği düğüm. Çözülünce perdesi açılır ve kayıtta açık kalır.

@export var seal_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var veil: SpiritVeil
@export var dormant_alpha := 0.3 ## Bedendeyken belli belirsiz görünür
@export var untie_time := 0.5

var is_untied := false

@onready var visual: Node2D = $Visual


func _ready() -> void:
	visual.modulate.a = dormant_alpha
	if GameManager.has_flag(_flag()):
		is_untied = true
		hide()
		veil.open.call_deferred(true)


func show_spirit(active: bool) -> void:
	visual.modulate.a = 1.0 if active else dormant_alpha


func can_be_untied() -> bool:
	return not is_untied


func untie() -> void:
	is_untied = true
	GameManager.set_flag(_flag())
	SaveManager.save_game()
	AudioManager.play_at(&"seal_untie", global_position)
	veil.open()
	create_tween().tween_property(self, "modulate:a", 0.0, untie_time)


func _flag() -> String:
	return "%s:%s" % [owner.scene_file_path, seal_id]
