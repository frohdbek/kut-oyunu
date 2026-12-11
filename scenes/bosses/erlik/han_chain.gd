class_name HanChain
extends Node2D
## Hanın ruhu: Erlik'in otağında zincire vurulmuş, Erlik'e verdiğinin rehini. Ruh görür ve zinciri çözer
## (SpiritSeal gibi davranır): Erlik borcunu almaya döner, diz çöker. Zincir bir süre sonra yeniden bağlanır.

@export var rebind_time := 10.0
@export var dormant_alpha := 0.25
@export var color := Color(0.95, 0.35, 0.2)

var _rebind_left := 0.0
var _time := 0.0
var _is_seen := false

@onready var arena: BossArena = get_parent()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	_rebind_left -= delta
	queue_redraw()


func _draw() -> void:
	var alpha := 1.0 if _is_seen else dormant_alpha
	# Diz çökmüş bir ruh: soluk baş ve gövde
	var ghost := Color(0.7, 0.75, 0.9, 0.5 * alpha + 0.15)
	draw_circle(Vector2(0, -30), 5.0, ghost)
	draw_rect(Rect2(-6, -25, 12, 16), ghost)
	if _rebind_left > 0.0:
		return
	# Yerden yükselen zincir halkaları
	for i in 5:
		var at := Vector2(sin(_time * 2.0 + i) * 1.5, -4 - i * 6)
		draw_arc(at, 3.0, 0.0, TAU, 8, Color(color, alpha), 1.0)


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	var boss := arena.get_node_or_null(^"Boss") as ErlikHan
	return _rebind_left <= 0.0 and arena.is_fighting and boss != null and not boss.is_collecting() and not boss.is_dead()


func untie() -> void:
	_rebind_left = rebind_time
	var player: Player = get_tree().get_first_node_in_group(&"player")
	player.tin.drain(player.rip_cost())
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake * 1.5)
	GameFeel.spawn_particles(arena, global_position + Vector2(0, -20), 1, color, 16)
	AudioManager.play_at(&"seal_untie", global_position)
	(arena.get_node(^"Boss") as ErlikHan).collect()


func reset() -> void:
	_rebind_left = 0.0
