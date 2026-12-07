class_name Pickup
extends Area2D
## Yerden bir kez alınan kalıcı eşya. Ne verdiğini ve kayıt adını türeyen sınıf belirler.

@export var title := ""
@export_multiline var description := ""


func _ready() -> void:
	if GameManager.has_flag(flag()):
		queue_free()
		return
	body_entered.connect(_on_body_entered)


func flag() -> String:
	return ""


func grant(_player: Player) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body is not Player or body.is_dead():
		return
	GameManager.set_flag(flag())
	grant(body)
	SaveManager.save_game()
	var hud := (owner as Level).hud
	hud.show_title(title)
	hud.show_subtitle(description)
	AudioManager.play(&"level_up")
	queue_free()
