class_name FloorSky
extends Node
## Katlı bölümün göğü: alp hangi kattaysa gök, ışık ve hava ona döner. Bölümün altında durur, katlar yukarıdan
## aşağıya sıralıdır. Boss fırtınası sürerken kat değişmez.

const MARGIN := 24.0 ## Sınırda gidip gelmesin diye pay, px

@export var floors: Array[FloorLook] = []
@export var fade := 1.4

var current: FloorLook

var _front: Sprite2D
var _back: Sprite2D
var _tween: Tween

@onready var level: Level = owner


func _ready() -> void:
	await level.ready
	_back = level.get_node(^"Background/SkyLayer/Sky")
	_front = _back.duplicate()
	_back.add_sibling(_front)
	_show(_floor_at(level.player.global_position.y, 0.0), 0.0)


func _physics_process(_delta: float) -> void:
	if current == null or level.atmosphere.depth > 0.0:
		return
	var next := _floor_at(level.player.global_position.y, MARGIN)
	if next != current:
		_show(next, fade)


## Işınlanan alp (diriliş, geçit) için beklemeden geçer.
func _floor_at(y: float, margin: float) -> FloorLook:
	var tile := float(level.tiles.tile_set.tile_size.y)
	var found := floors[0]
	for look in floors:
		var edge := look.top_row * tile
		if current != null and margin > 0.0: # Bulunduğu kattan çıkmak için sınırı biraz aşmalı
			edge += margin if look.top_row > current.top_row else -margin
		if y >= edge:
			found = look
	return found


func _show(look: FloorLook, duration: float) -> void:
	current = look
	if _tween != null:
		_tween.kill()
		_back.texture = _front.texture
	var background := level.get_node(^"Background")
	_front.texture = look.sky
	_front.modulate.a = 0.0
	level.set_floor_light(look, maxf(duration, 0.01))
	_tween = create_tween().set_parallel()
	var time := maxf(duration, 0.01)
	_tween.tween_property(_front, "modulate:a", 1.0, time)
	for path: NodePath in [^"Far/Image", ^"Near/Image", ^"Front/Image"]:
		_tween.tween_property(background.get_node(path), "modulate:a", look.ground_share, time)
	_tween.tween_property(background.get_node(^"MistBehind"), "modulate", look.mist, time)
	_tween.chain().tween_callback(func() -> void: _back.texture = look.sky)
