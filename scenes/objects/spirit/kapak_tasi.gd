class_name KapakTasi
extends RockPlug
## Kuyunun ağzına oturmuş yuvarlak kaya. Düz tepesi zeminle aynı hizadadır: üstünden yürünür, atla geçilir.
## Düğümü çözülünce oynar, kuyudan aşağı düşer, yeri sarsar ve dipteki zemini kırıp içine gömülür.
## Açıkken kuyuya yalnızca yaya düşer; atlı alp ve başıboş at ağzın üstünden atlayıp geçer.

const FOOT_REACH := 220.0 ## Yaya alp bu kadar yakınken ağız açıktır, px

## Ağzın ardında süren zemin katmanları: [bölümdeki katman, karo satırı (ground_tiles.gd STRIPS), tepeye göre satır]
const BEHIND := [["Bank", 19, -2], ["Bank", 20, -1], ["Tops", 14, -1]]
const PHASES := 8

@export var depth := 208.0 ## Ağızdan dibe, px
@export var rock_height := 41.0 ## Kayanın tepesinden dibine, px
@export var sink := 20.0 ## Kayanın dipteki zemine gömülen payı, px
@export var loosen_time := 0.5 ## Düşmeden önce yerinde oynadığı süre, sn
@export var fall_gravity := 900.0
@export var impact_shake := 9.0
@export_range(0.0, 45.0) var landed_tilt := 9.0 ## Dipte yan yatışı, derece
@export var columns := 3 ## Ağzın genişliği, karo

var has_landed := false
var _loosen_left := 0.0
var _speed := 0.0
var _path: TileMapLayer ## Ayakların gerisindeki üst yüzey; kayayla birlikte çöker

@onready var cracks: Sprite2D = $Cracks


func _ready() -> void:
	cracks.position.y = depth
	cracks.hide()
	for entry: Array in BEHIND:
		_path = _extend(owner.get_node(NodePath(entry[0])), entry[1], entry[2])


func open(instant := false) -> void:
	is_open = true
	if instant:
		_settle()
		return
	_loosen_left = loosen_time
	AudioManager.play_at(&"stone_crack", global_position)
	GameFeel.shake(2.5)
	GameFeel.spawn_dust(get_parent(), global_position, 1.0)


func _physics_process(delta: float) -> void:
	if not is_open or GameFeel.is_frozen():
		return
	if _loosen_left > 0.0:
		_loosen_left -= delta
		pivot.position.x = sin(_loosen_left * 70.0)
		if _loosen_left <= 0.0:
			AudioManager.play_at(&"boulder_roll", global_position)
		return
	_update_mouth()
	if not has_landed:
		_fall(delta)


func _fall(delta: float) -> void:
	_speed += fall_gravity * delta
	pivot.position = Vector2(0.0, pivot.position.y + _speed * delta)
	_path.modulate.a = move_toward(_path.modulate.a, 0.0, delta * 5.0)
	if pivot.position.y < _rest_y():
		return
	_settle()
	var floor_at := global_position + Vector2(0, depth)
	AudioManager.play_at(&"tepegoz_slam", floor_at)
	AudioManager.play_at(&"stone_shatter", floor_at)
	GameFeel.shake(impact_shake)
	GameFeel.rumble(Vector2(0.5, 1.0), 0.4)
	for side: int in [-1, 1]:
		GameFeel.spawn_dust(get_parent(), floor_at + Vector2(side * 24, 0), 2.0)
	GameFeel.spawn_dust(get_parent(), global_position, 1.4) # Kuyunun ağzından da toz kalkar


func _settle() -> void:
	has_landed = true
	pivot.position = Vector2(0.0, _rest_y())
	pivot.rotation = deg_to_rad(landed_tilt)
	_path.hide()
	cracks.show()


func _rest_y() -> float:
	return depth + sink - rock_height


func _update_mouth() -> void:
	var player := (owner as Level).player
	var on_foot := player.horse == null and player.global_position.distance_to(global_position) < FOOT_REACH
	if shape.disabled != on_foot:
		shape.set_deferred("disabled", on_foot)


## Çevredeki sırtı ve yolu ağzın ardında sürdürür; iki yanda birer karo taşar ki dikiş görünmesin.
func _extend(source: TileMapLayer, strip: int, row: int) -> TileMapLayer:
	var layer := TileMapLayer.new()
	var tile := source.tile_set.tile_size.x
	layer.tile_set = source.tile_set
	layer.material = source.material
	layer.position = source.position + Vector2(-columns * tile * 0.5, 0)
	layer.collision_enabled = false
	layer.z_as_relative = false
	layer.z_index = source.z_index
	var first := roundi(global_position.x / tile - columns * 0.5)
	for x in range(-1, columns + 1):
		layer.set_cell(Vector2i(x, row), 0, Vector2i(posmod(first + x, PHASES), strip))
	add_child(layer)
	move_child(layer, 0)
	return layer
