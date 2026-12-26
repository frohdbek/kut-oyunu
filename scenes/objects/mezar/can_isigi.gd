class_name CanIsigi
extends Node2D
## Suya atılmış, çalınmış bir can. Bedendeyken suyun altında belli belirsiz atar; ruh tutar, taşır, boş bir kandile
## koyar. Ruh dönerse can geldiği yere süzülür. Aynı anda bir can taşınır.

const CARRY_DRAIN := 0.45 ## Can taşırken Tin'in giden payı

@export var untie_time := 0.4
@export var dormant_alpha := 0.55
@export var follow := 7.0 ## Taşınırken ruhun ardından gelişi

var lamp: CanKandili ## İçinde yandığı kandil
var is_carried := false

var _home := Vector2.ZERO
var _time := randf() * 6.0

@onready var glow: FlickerLight = $Glow


func _ready() -> void:
	add_to_group(&"spirit_seals")
	add_to_group(&"traps")
	add_to_group(&"canlar")
	add_to_group(&"spirit_sight")
	_home = global_position
	modulate.a = dormant_alpha


func _physics_process(delta: float) -> void:
	_time += delta
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if is_carried and (player == null or not player.is_spirit_out()):
		is_carried = false
		if lamp != null:
			lamp.take_in(self)
	var goal := _home + Vector2(0, sin(_time * 1.4) * 3.0)
	if is_carried:
		goal = player.spirit.global_position + Vector2(-player.spirit._facing * 13.0, -8.0 + sin(_time * 3.0) * 2.0)
	elif lamp != null:
		goal = lamp.flame_point()
	global_position = global_position.lerp(goal, 1.0 - exp(-(follow if is_carried or lamp != null else 2.4) * delta))


## Dinlenince ya da ölünce can suya döner; kandil çözülmüşse yerinde kalır.
func reset() -> void:
	if lamp != null and lamp.is_settled:
		return
	is_carried = false
	if lamp != null:
		lamp.let_go()
	lamp = null
	global_position = _home


func show_spirit(active: bool) -> void:
	modulate.a = 1.0 if active or lamp != null else dormant_alpha


func can_be_untied() -> bool:
	return not is_carried and lamp == null and carried(get_tree()) == null


func untie() -> void:
	is_carried = true
	modulate.a = 1.0
	AudioManager.play_at(&"can_al", global_position)
	GameFeel.spawn_particles(get_parent(), global_position, 0, Color(1.0, 0.66, 0.3), 8)


## Taşınan can ruhu ısıtır: Tin ağır gider.
static func warmth(tree: SceneTree) -> float:
	return 1.0 if carried(tree) == null else CARRY_DRAIN


static func carried(tree: SceneTree) -> CanIsigi:
	for node: CanIsigi in tree.get_nodes_in_group(&"canlar"):
		if node.is_carried:
			return node
	return null
