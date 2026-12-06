class_name Level
extends Node2D
## Bölüm tabanı: kamera sınırlarını tile haritasından çıkarır, boşluğa düşeni başa alır.

@export var fall_margin := 64.0 ## Haritanın altından kaç px düşünce yeniden doğulur

var _bounds: Rect2i

@onready var tiles: TileMapLayer = $Tiles
@onready var player: Player = $Player
@onready var hud: HUD = $HUD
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
	player.respawn(spawn_point.global_position)


func _physics_process(_delta: float) -> void:
	if player.global_position.y > _bounds.end.y + fall_margin:
		player.respawn(spawn_point.global_position)
