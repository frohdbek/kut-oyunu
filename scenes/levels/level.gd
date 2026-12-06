class_name Level
extends Node2D
## Bölüm tabanı: kamera sınırları, ölüm ve diriliş, kutsal ağaçlar, yere düşen Kut.

const KUT_PILE := preload("res://scenes/objects/kut_pile.tscn")

@export var display_name := "" ## Girişte ekranda beliren bölge adı
@export var fall_margin := 64.0 ## Haritanın altından kaç px düşünce ölünür

var _bounds: Rect2i
var _kut_pile: KutPile

@onready var tiles: TileMapLayer = $Tiles
@onready var player: Player = $Player
@onready var hud: HUD = $HUD
@onready var rest_menu: RestMenu = $RestMenu
@onready var death_screen: DeathScreen = $DeathScreen
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var spawn_point: Marker2D = $SpawnPoint


func _ready() -> void:
	var used := tiles.get_used_rect()
	var tile_size := tiles.tile_set.tile_size
	_bounds = Rect2i(used.position * tile_size, used.size * tile_size)
	player.camera.limit_left = _bounds.position.x
	player.camera.limit_top = _bounds.position.y
	player.camera.limit_right = _bounds.end.x
	player.camera.limit_bottom = _bounds.end.y
	hud.bind(player)
	player.died.connect(_on_player_died)
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		enemy.died.connect(_on_enemy_died)
	for tree: SacredTree in get_tree().get_nodes_in_group(&"sacred_trees"):
		tree.rest_requested.connect(rest)
		tree.asena.spoke.connect(hud.show_subtitle)
	restart()
	if not display_name.is_empty():
		hud.show_title(display_name)


func _physics_process(_delta: float) -> void:
	var fall_limit := _bounds.end.y + fall_margin
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if enemy.global_position.y > fall_limit:
			enemy.die()
	if player.global_position.y > fall_limit:
		player.die()


# Pencereyi kapatmak, ana menüye dönmek gibi davranır: kazanılan Kut kaybolmaz.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveManager.save_game()


## Oyuncuyu son ağaçta diriltir, düşmanları yeniden doğurur.
func restart() -> void:
	var tree := _checkpoint_tree()
	player.respawn(tree.global_position if tree else spawn_point.global_position)
	_reset_enemies()
	_update_active_tree()
	_place_kut_pile()


func rest(tree: SacredTree) -> void:
	GameManager.set_checkpoint(scene_file_path, tree.tree_id)
	player.restore()
	_reset_enemies()
	_update_active_tree()
	SaveManager.save_game()
	rest_menu.open(player)


func _reset_enemies() -> void:
	get_tree().call_group(&"enemies", &"reset")
	get_tree().call_group(&"projectiles", &"queue_free")
	get_tree().call_group(&"boss_arenas", &"reset")


func _checkpoint_tree() -> SacredTree:
	if GameManager.checkpoint_level != scene_file_path:
		return null
	for tree: SacredTree in get_tree().get_nodes_in_group(&"sacred_trees"):
		if tree.tree_id == GameManager.checkpoint_tree:
			return tree
	return null


func _update_active_tree() -> void:
	var active := _checkpoint_tree()
	for tree: SacredTree in get_tree().get_nodes_in_group(&"sacred_trees"):
		tree.set_active(tree == active)


func _place_kut_pile() -> void:
	if is_instance_valid(_kut_pile):
		_kut_pile.queue_free()
	_kut_pile = null
	if GameManager.dropped_amount <= 0 or GameManager.dropped_level != scene_file_path:
		return
	_kut_pile = KUT_PILE.instantiate()
	_kut_pile.position = GameManager.dropped_position
	_kut_pile.collected.connect(_on_kut_collected)
	add_child(_kut_pile)


func _on_enemy_died(enemy: Enemy) -> void:
	GameManager.add_kut(enemy.stats.kut_reward)


func _on_kut_collected() -> void:
	GameManager.recover_kut()
	SaveManager.save_game()


func _on_player_died() -> void:
	GameManager.drop_kut(scene_file_path, player.last_ground_position)
	SaveManager.save_game()
	await death_screen.play()
	restart()
	death_screen.finish()
