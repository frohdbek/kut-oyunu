class_name ChickKnot
extends Node2D
## Kara Kuş'un yuvadaki yavrusu; boynunda kara bir düğüm. Ruh görür ve çözer (SpiritSeal gibi davranır):
## ana yavrusuna iner, diz çöker. Düğüm bir süre sonra yeniden bağlanır; ruh onu o arada kartal suretine
## (`EagleEffigy`) taşırsa surette kalır: yavru bu savaşta kurtulur, ananın havadaki tüyü incelir (`KaraKus.free_chick`).

@export var retie_time := 9.0
@export var dormant_alpha := 0.35
@export var color := Color(0.55, 0.3, 0.7)

var _retie_left := 0.0
var _time := 0.0
var is_freed := false
var _is_carried := false ## Ruh düğümü taşıyor
var _is_seen := false

@onready var arena: BossArena = get_parent()
@onready var sprite: AnimatedSprite2D = $Sprite


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	_retie_left -= delta
	if _is_carried:
		_carry()
	queue_redraw()


func _draw() -> void:
	if _is_carried and _spirit() != null:
		var hand := to_local(_spirit().global_position + Vector2(0, 10))
		for ring: Array in [[7.0, 0.2], [4.5, 0.45], [2.5, 1.0]]:
			draw_circle(hand, ring[0], Color(color, ring[1]))
	if _retie_left > 0.0 or is_freed:
		return
	var alpha := 1.0 if _is_seen else dormant_alpha
	var at := Vector2(1, -9)
	for ring: Array in [[8.0, 0.15], [5.0, 0.35], [2.5, 1.0]]:
		draw_circle(at, ring[0] + sin(_time * 4.0) * 0.6, Color(color, ring[1] * alpha))


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	var boss: KaraKus = arena.get_node_or_null(^"Boss")
	return not is_freed and _retie_left <= 0.0 and arena.is_fighting and boss != null and boss.can_descend()


func untie() -> void:
	_retie_left = retie_time
	var player: Player = get_tree().get_first_node_in_group(&"player")
	player.tin.drain(player.rip_cost())
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake)
	GameFeel.spawn_particles(arena, global_position + Vector2(0, -9), 1, color, 14)
	AudioManager.play_at(&"seal_untie", global_position)
	(arena.get_node(^"Boss") as KaraKus).descend()
	_is_carried = true
	sprite.play(&"Chirp")


## Düğüm ruhun elinde: ruh bedene dönerse ya da süre biterse düşer, surete varırsa orada kalır.
func _carry() -> void:
	var spirit := _spirit()
	if spirit == null or _retie_left <= 0.0:
		_is_carried = false
		return
	for effigy: EagleEffigy in get_tree().get_nodes_in_group(&"eagle_effigies"):
		if effigy.takes(spirit.global_position):
			effigy.bind_knot()
			_is_carried = false
			is_freed = true
			(arena.get_node(^"Boss") as KaraKus).free_chick()
			return


func _spirit() -> Spirit:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	return player.spirit if player != null and player.is_spirit_out() else null


func reset() -> void:
	_retie_left = 0.0
	_is_carried = false
	is_freed = false
	sprite.play(&"Idle")
