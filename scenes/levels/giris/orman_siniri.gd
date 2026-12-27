class_name OrmanSiniri
extends Node2D
## Alp'in çadırının doğusundaki sık orman: akşam yol vermez. Sokulan alp durur, döner (NobetYeri'nin batıda yaptığı gibi).
## Gece aynı yerde ağaçlar devrilmiş, yakılmış, ortada bir yarık açılmıştır.

@export var turn_at := 70.0 ## Düğümden doğuya bu kadar sokulan döner, px
@export var turn_to := 6.0

var _is_turning := false
var _turns := 0

@onready var level: Level = owner


func _physics_process(_delta: float) -> void:
	var player := level.player
	if _is_turning or player.global_position.x < global_position.x + turn_at or player.input_locked or player.is_dead() or not player.is_on_floor():
		return
	_is_turning = true
	player.input_locked = true
	AudioManager.play_at(&"dal_kirilma", global_position + Vector2(turn_at + 110.0, -20.0))
	await get_tree().create_timer(0.6, false).timeout
	level.hud.show_subtitle(GirisMetni.DOGU_ORMANI[mini(_turns, GirisMetni.DOGU_ORMANI.size() - 1)])
	_turns += 1
	await get_tree().create_timer(0.8, false).timeout
	player.guided = -1.0
	while is_inside_tree() and player.global_position.x > global_position.x + turn_to and not player.is_dead():
		await get_tree().physics_frame
	player.guided = 0.0
	player.input_locked = false
	_is_turning = false
