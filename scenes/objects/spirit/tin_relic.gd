class_name TinRelic
extends Area2D
## Ata tılsımı: alınınca Tin kalıcı olarak artar.

@export var relic_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var title := "ATA TILSIMI"
@export_multiline var description := ""
@export var hover_height := 18.0

var _time := 0.0

@onready var visual: Node2D = $Visual


func _ready() -> void:
	if GameManager.has_flag(_flag()):
		queue_free()
		return
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_time += delta
	visual.position.y = roundf(-hover_height + sin(_time * 2.2) * 2.0)


func _on_body_entered(body: Node2D) -> void:
	if body is not Player or body.is_dead():
		return
	GameManager.set_flag(_flag())
	SaveManager.save_game()
	body.refresh_tin()
	var hud := (owner as Level).hud
	hud.show_title(title)
	hud.show_subtitle(description)
	AudioManager.play(&"level_up")
	queue_free()


func _flag() -> String:
	return "%s%s:%s" % [GameManager.TIN_RELIC, owner.scene_file_path, relic_id]
