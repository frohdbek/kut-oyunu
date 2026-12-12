class_name KapakTasi
extends RockPlug
## Kuyunun ağzını zeminle aynı hizada örten, üstünü ot bürümüş yassı taş: üstünden yürünür, atla geçilir. Düğümü çözülünce toprağın içine kayar.
## Açıkken kuyuya yalnızca yaya düşer; atlı alp ve başıboş at ağzın üstünden atlayıp geçer.

const FOOT_REACH := 220.0 ## Yaya alp bu kadar yakınken ağız açıktır, px

## Zeminin derinlik katmanları: [bölümdeki katman, karo satırı (ground_tiles.gd STRIPS), taşın üstüne göre satır]
const TURF := [["Bank", 19, -2], ["Bank", 20, -1], ["Tops", 14, -1], ["Lips", 15, 0], ["Grass", 10, -1]]
const PHASES := 8

var _turf: Array[TileMapLayer] = []


func _ready() -> void:
	for entry: Array in TURF:
		_grow(owner.get_node(NodePath(entry[0])), entry[1], entry[2])


## Çevredeki otlu yüzü taşın üstünde sürdürür; böylece taş zeminden ayrılmaz.
func _grow(source: TileMapLayer, strip: int, row: int) -> void:
	var layer := TileMapLayer.new()
	layer.tile_set = source.tile_set
	layer.material = source.material
	layer.position = source.position
	layer.collision_enabled = false
	layer.z_as_relative = false
	layer.z_index = source.z_index
	var first := floori(global_position.x / layer.tile_set.tile_size.x)
	var is_grass := strip == 10
	for x: int in [-1, 0] if is_grass else [-2, -1, 0, 1]: # Komşu uçlarda dikiş görünmesin
		layer.set_cell(Vector2i(x, row), 0, Vector2i(posmod(first + x, 6 if is_grass else PHASES), strip))
	pivot.add_child(layer)
	_turf.append(layer)


func _physics_process(_delta: float) -> void:
	if not is_open:
		return
	var player := (owner as Level).player
	var on_foot := player.horse == null and player.global_position.distance_to(global_position) < FOOT_REACH
	if shape.disabled != on_foot:
		shape.set_deferred("disabled", on_foot)


func _roll(amount: float) -> void:
	pivot.position.x = roll_distance * amount
	for layer in _turf: # Üstündeki toprak dökülür
		layer.modulate.a = 1.0 - minf(amount * 2.0, 1.0)
