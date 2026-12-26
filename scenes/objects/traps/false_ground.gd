class_name FalseGround
extends StaticBody2D
## Altı boş toprak: yaya basınca oynar, sonra çöker; atlıyı her zaman taşır (`RiderBridge`). Alttan tırmanan da açar.
## `by_foot` kapalıysa ayakla çökmez, yalnızca `open` çökertir (Siyah Tilki'nin ini). Düğümün yeri ağzın orta üstüdür.

## Çevredeki zeminin ağızda süren katmanları: [bölümdeki katman, karo satırı, üst kenara göre satır]
const LAYERS := [["Bank", 19, -2], ["Bank", 20, -1], ["Tops", 14, -1], ["Lips", 15, 0]]
const PHASES := 8
const TOP_TILE := 31 ## Karo resminde üstü açık, çevresi dolu toprak
const LOW_TILE := 36 ## Karo resminde altı açık toprak
const TILE := 16

@export var columns := 4 ## Ağzın genişliği, karo
@export var by_foot := true
@export var one_way := true ## Kapalıysa çökene dek iki yandan da sağlamdır: alttan geçilmez, üstünden inilmez
@export var plate: Texture2D ## Doluysa ağzı toprak değil bu çizim örter (demir kapak)
@export var loosen_time := 0.4 ## Basıldıktan sonra dayandığı süre, sn
@export var fall_distance := 150.0
@export var fall_time := 0.55

var is_open := false

var _tween: Tween

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var sensor: Area2D = $Sensor
@onready var turf: Node2D = $Turf


func _ready() -> void:
	var width := columns * TILE
	shape.shape = shape.shape.duplicate()
	shape.shape.size.x = width
	shape.one_way_collision = one_way
	var reach: CollisionShape2D = sensor.get_node("CollisionShape2D")
	reach.shape = reach.shape.duplicate()
	reach.shape.size.x = width - 6
	if by_foot:
		add_to_group(&"traps")
	if plate != null:
		var cover := Sprite2D.new()
		cover.texture = plate
		cover.offset.y = plate.get_height() * 0.5 - 6.0
		turf.add_child(cover)
		return
	for entry: Array in LAYERS:
		_extend(owner.get_node(NodePath(entry[0])), entry[1], entry[2])
	var ground := _layer(owner.get_node("Tiles"))
	for x in columns:
		ground.set_cell(Vector2i(x, 0), 0, Vector2i(TOP_TILE, 0))
		ground.set_cell(Vector2i(x, 1), 0, Vector2i(LOW_TILE, 0))


func _physics_process(_delta: float) -> void:
	var player: Player = (owner as Level).player
	if is_open:
		RiderBridge.apply(shape, player)
	elif by_foot and _tween == null and player != null and player.horse == null and sensor.overlaps_body(player):
		_loosen()


func open(instant := false) -> void:
	if is_open:
		return
	if instant:
		is_open = true
		turf.hide()
		return
	_loosen()


## Dinlenince toprak yerine oturur; kalıcı açılan (`by_foot` kapalı) açık kalır.
func reset() -> void:
	if not by_foot:
		return
	if _tween != null:
		_tween.kill()
	_tween = null
	is_open = false
	shape.set_deferred("disabled", false)
	turf.show()
	turf.position = Vector2.ZERO
	turf.modulate.a = 1.0


func _loosen() -> void:
	AudioManager.play_at(&"stone_crack", global_position)
	GameFeel.spawn_dust(get_parent(), global_position, 0.8)
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_method(func(_t: float) -> void: turf.position.x = randi_range(-1, 1), 0.0, 1.0, loosen_time)
	_tween.tween_callback(_collapse)
	_tween.tween_property(turf, "position:y", fall_distance, fall_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_tween.parallel().tween_property(turf, "modulate:a", 0.0, fall_time)


func _collapse() -> void:
	is_open = true
	AudioManager.play_at(&"stone_shatter", global_position)
	GameFeel.shake(4.0)
	for side: int in [-1, 1]:
		GameFeel.spawn_dust(get_parent(), global_position + Vector2(side * columns * TILE * 0.3, 4), 1.6)


func _extend(source: TileMapLayer, strip: int, row: int) -> void:
	var layer := _layer(source)
	var first := roundi(global_position.x / TILE - columns * 0.5)
	for x in columns:
		layer.set_cell(Vector2i(x, row), 0, Vector2i(posmod(first + x, PHASES), strip))


func _layer(source: TileMapLayer) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.tile_set = source.tile_set
	layer.material = source.material
	layer.position = Vector2(-columns * TILE * 0.5, 0)
	layer.collision_enabled = false
	layer.z_as_relative = false
	layer.z_index = source.z_index
	turf.add_child(layer)
	return layer
