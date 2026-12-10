class_name ChickKnot
extends Node2D
## Kara Kuş'un yuvadaki yavrusu; boynunda kara bir düğüm. Ruh görür ve çözer (SpiritSeal gibi davranır):
## ana yavrusuna iner, diz çöker. Düğüm bir süre sonra yeniden bağlanır.

@export var retie_time := 9.0
@export var dormant_alpha := 0.35
@export var color := Color(0.55, 0.3, 0.7)

var _retie_left := 0.0
var _time := 0.0
var _is_seen := false

@onready var arena: BossArena = get_parent()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	_retie_left -= delta
	queue_redraw()


func _draw() -> void:
	# Yavru: tüysüz, kara gözlü; boynunda düğüm
	draw_circle(Vector2(0, -6), 6.0, Color(0.16, 0.13, 0.2))
	draw_circle(Vector2(3, -12), 4.0, Color(0.2, 0.16, 0.24))
	draw_line(Vector2(6, -12), Vector2(9, -11), Color(0.7, 0.6, 0.4), 1.0)
	if _retie_left > 0.0:
		return
	var alpha := 1.0 if _is_seen else dormant_alpha
	var at := Vector2(1, -9)
	for ring: Array in [[8.0, 0.15], [5.0, 0.35], [2.5, 1.0]]:
		draw_circle(at, ring[0] + sin(_time * 4.0) * 0.6, Color(color, ring[1] * alpha))


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	var boss: KaraKus = arena.get_node_or_null(^"Boss")
	return _retie_left <= 0.0 and arena.is_fighting and boss != null and not boss.is_grounded()


func untie() -> void:
	_retie_left = retie_time
	var player: Player = get_tree().get_first_node_in_group(&"player")
	player.tin.drain(player.rip_cost())
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake)
	GameFeel.spawn_particles(arena, global_position + Vector2(0, -9), 1, color, 14)
	AudioManager.play_at(&"seal_untie", global_position)
	(arena.get_node(^"Boss") as KaraKus).descend()


func reset() -> void:
	_retie_left = 0.0
