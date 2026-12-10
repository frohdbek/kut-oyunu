class_name LevelExit
extends Area2D
## İki bölge arasındaki geçit. Oyuncu girince hedef bölge açılır ve oradaki aynı adlı geçitten çıkar.
## Atlı giren alp, öbür yanda ata binilen yere çıkarsa yine atlı başlar.
## Alp yaklaşınca hedef bölüm arka planda yüklenir; geçişte ekran kararmaz, süpürülür (`ScreenFade.sweep_scene`)
## ve alp öbür yanda aynı hızla, aynı yöne giderek belirir.

@export_file("*.tscn") var target_level := ""
@export var exit_id := "" ## İki bölgedeki karşılıklı geçitlerde aynı olmalı
@export var arrival_offset := Vector2(40, 0) ## Buradan çıkan oyuncunun yeri; alanın dışında olmalı
@export var preload_reach := 960.0 ## Alp bu kadar yaklaşınca hedef bölüm yüklenmeye başlar, px

var _player: Player


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group(&"player") as Player
		if _player == null:
			return
	if _player.global_position.distance_to(global_position) < preload_reach:
		ScreenFade.preload_scene(target_level)
		set_physics_process(false)


func _on_body_entered(body: Node2D) -> void:
	if body is not Player or body.is_dead() or ScreenFade.is_busy:
		return
	# Geçide giriş yönü: varış yerinin tersi (buradan çıkan oyuncu geçitten uzaklaşır).
	var heading := -signf(arrival_offset.x) if not is_zero_approx(arrival_offset.x) else float(body.facing)
	GameManager.start_travel(exit_id, body.health.current, body.flask.charges, body.horse != null)
	GameManager.travel_speed = absf(body.velocity.x) if signf(body.velocity.x) == heading else 0.0
	SaveManager.save_game()
	get_tree().paused = true # Geçerken oyuncu ölmesin; geçiş duraklatmayı kaldırır.
	ScreenFade.sweep_scene(target_level, int(heading))
