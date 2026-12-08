class_name LivingWorld
extends Node2D
## Bölümün canlılığı: otlara rüzgârı ve yürüyenleri duyurur, havada uçuşanları (Swarm çocukları) kameranın çevresinde tutar.

const WIND := preload("res://scenes/objects/world/wind_tiles.gdshader")
const WIND_LAYERS: Array[String] = ["Weeds", "Grass", "Lips", "Bank"]
const MAX_WALKERS := 6 ## wind_tiles.gdshader ile aynı
const VIEW_REACH := Vector2(290, 170) ## Kameradan bu kadar uzaktakiler otu eğmez, px
const LOW_AIR := 9.0 ## Zemine yakın sayılan yükseklik, karo

@export var has_fern := false ## Ormanın son ot karosu eğreltidir
@export var walker_reach := 1.5 ## Otun eğildiği yarıçap, karakter gölgesinin yarı genişliğine göre
@export var full_speed := 170.0 ## Bu hızda ot en çok yatar, px/sn

var _grass: ShaderMaterial

@onready var _tiles: TileMapLayer = get_node(^"../Tiles")
@onready var _back: TileMapLayer = get_node(^"../BackTiles")


func _ready() -> void:
	_grass = ShaderMaterial.new()
	_grass.shader = WIND
	_grass.set_shader_parameter(&"has_fern", has_fern)
	_grass.set_shader_parameter(&"still_y", get_parent().deep_y)
	for layer in WIND_LAYERS:
		get_parent().get_node(layer).material = _grass
	var area := _tiles.get_used_rect()
	var tile := Vector2(_tiles.tile_set.tile_size)
	var map := ImageTexture.create_from_image(_open_map(area))
	for swarm: Swarm in find_children("*", "Swarm", false):
		swarm.material.set_shader_parameter(&"open_map", map)
		swarm.material.set_shader_parameter(&"map_area", Vector4(area.position.x * tile.x, area.position.y * tile.y, area.size.x * tile.x, area.size.y * tile.y))
	var settings := get_node_or_null(^"/root/GraphicsSettings")
	if settings != null:
		settings.changed.connect(_apply_effects)
	_apply_effects()


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	global_position = camera.get_screen_center_position().round()
	_grass.set_shader_parameter(&"walkers", walkers())


## Kameranın yakınında yere basanlar: ayak noktası, otu eğdiği yarıçap ve hız oranı.
func walkers() -> PackedVector4Array:
	var near: Array[GroundShadow] = []
	for shadow: GroundShadow in get_tree().get_nodes_in_group(&"ground_shadows"):
		var offset := (shadow.global_position - global_position).abs()
		if offset.x < VIEW_REACH.x and offset.y < VIEW_REACH.y and shadow.is_grounded():
			near.append(shadow)
	if near.size() > MAX_WALKERS:
		near.sort_custom(func(a: GroundShadow, b: GroundShadow) -> bool:
			return a.global_position.distance_squared_to(global_position) < b.global_position.distance_squared_to(global_position))
	var found := PackedVector4Array()
	for shadow in near.slice(0, MAX_WALKERS):
		var body: CharacterBody2D = shadow.get_parent()
		found.append(Vector4(body.global_position.x, body.global_position.y, shadow.half_width * walker_reach,
				clampf(body.velocity.x / full_speed, -1.0, 1.0)))
	found.resize(MAX_WALKERS)
	return found


## 0 düşük, 1 orta, 2 yüksek. Ayar yoksa yüksek.
static func effects(node: Node) -> int:
	var settings := node.get_node_or_null(^"/root/GraphicsSettings")
	return settings.effects if settings != null else 2


func _apply_effects() -> void:
	visible = effects(self) > 0


## Karo başına bir piksel. r: açık hava, g: arka duvarı olan boşluk, b: zemine yakınlık.
func _open_map(area: Rect2i) -> Image:
	var image := Image.create_empty(area.size.x, area.size.y, false, Image.FORMAT_RGBA8)
	for x in area.size.x:
		var height := LOW_AIR
		for y in range(area.size.y - 1, -1, -1):
			var cell := area.position + Vector2i(x, y)
			if _tiles.get_cell_source_id(cell) != -1:
				height = 0.0
				continue
			var is_indoors: bool = _back.get_cell_source_id(cell) != -1 and _back.get_cell_tile_data(cell).get_custom_data("kind") != &"post"
			image.set_pixel(x, y, Color(float(not is_indoors), float(is_indoors), 1.0 - minf(height / LOW_AIR, 1.0)))
			height += 1.0
	return image
