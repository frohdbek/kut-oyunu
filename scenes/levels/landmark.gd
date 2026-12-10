class_name Landmark
extends Node2D
## Ufukta hep görünen işaret: Bayterek. Arka plan sahnesinde durur, kamerayı izler.
## Bölgenin ağaca yakınlığı (near_from → near_to) oyuncu bölümün batısından doğusuna ilerledikçe artar;
## ağaç büyür, ayağı ufkun altına iner. Yeraltında söner.

@export_range(0.0, 1.0) var near_from := 0.0 ## Bölümün batı ucunda ağaca yakınlık
@export_range(0.0, 1.0) var near_to := 0.1 ## Doğu ucunda
@export var far_height := 70.0 ## En uzaktayken ekrandaki boyu, px
@export var near_height := 560.0 ## Dibindeyken
@export var horizon := 0.68 ## Uzaktayken ayağının ekrandaki yüksekliği, ekran boyuna oranla
@export var foot_drop := 0.5 ## Yaklaştıkça ayağı bu kadar aşağı iner
@export var east_from := 0.8 ## Ekrandaki yatay yeri, uzaktayken
@export var east_to := 0.64 ## Dibindeyken
@export var fade_time := 0.8

var near := 0.0 ## Şu anki yakınlık; testler okur

var _span := Vector2(0, 1) ## Bölümün batı ve doğu ucu, px
var _tween: Tween
var _alpha := 1.0 ## Yüzeydeki saydamlığı; sahnedeki modulate verir

@onready var image: Sprite2D = $Image


func _ready() -> void:
	add_to_group(&"landmarks")
	process_priority = 100 # Kameradan sonra
	_alpha = modulate.a
	var level := _level()
	if level != null: # Bölümün @onready değerleri henüz dolmadı
		var tiles: TileMapLayer = level.get_node(^"Tiles")
		var used := tiles.get_used_rect()
		var tile := float(tiles.tile_set.tile_size.x)
		_span = Vector2(used.position.x * tile, used.end.x * tile)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var view := get_viewport_rect().size / camera.zoom
	var center := camera.get_screen_center_position()
	near = near_at(center.x)
	var height := lerpf(far_height, near_height, near * near)
	image.scale = Vector2.ONE * height / image.texture.get_height()
	var top_left := center - view * 0.5
	global_position = top_left + Vector2(view.x * lerpf(east_from, east_to, near), view.y * (horizon + foot_drop * near * near))


## Dünyadaki bir x için ağaca yakınlık.
func near_at(x: float) -> float:
	var progress := clampf(inverse_lerp(_span.x, _span.y, x), 0.0, 1.0)
	return lerpf(near_from, near_to, progress)


## Bölüm yeraltına inince çağırır.
func show_depth(deep: bool) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 0.0 if deep else _alpha, fade_time)


func _level() -> Level:
	var node := get_parent()
	while node != null and node is not Level:
		node = node.get_parent()
	return node as Level
