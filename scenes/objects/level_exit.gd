class_name LevelExit
extends Area2D
## İki bölge arasındaki geçit. Oyuncu girince hedef bölge açılır ve oradaki aynı adlı geçitten çıkar.
## Atlı giren alp, öbür yanda ata binilen yere çıkarsa yine atlı başlar.

@export_file("*.tscn") var target_level := ""
@export var exit_id := "" ## İki bölgedeki karşılıklı geçitlerde aynı olmalı
@export var arrival_offset := Vector2(40, 0) ## Buradan çıkan oyuncunun yeri; alanın dışında olmalı


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body is not Player or body.is_dead() or ScreenFade.is_busy:
		return
	GameManager.start_travel(exit_id, body.health.current, body.flask.charges, body.horse != null)
	SaveManager.save_game()
	get_tree().paused = true # Kararırken oyuncu ölmesin; change_scene duraklatmayı kaldırır.
	ScreenFade.change_scene(target_level)
