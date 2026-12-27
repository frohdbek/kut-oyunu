@tool
class_name YerAlevi
extends Node2D
## Yangından kalan alev: yakmaz, yalnızca aydınlatır. `is_big` ağacı saran büyük alevdir.

const SMALL := preload("res://assets/sprites/yg_alev_frames.tres")
const BIG := preload("res://assets/sprites/yg_alev_buyuk_frames.tres")

@export var has_glow := true ## Kapalıysa yalnız alev: yan yana duranların halesi üst üste binmesin
@export var is_big := false:
	set(value):
		is_big = value
		_dress()


func _ready() -> void:
	_dress()
	if not Engine.is_editor_hint():
		$Sprite.frame = int(absf(position.x)) % 8


func _dress() -> void:
	if not has_node(^"Sprite"):
		return
	var sprite: AnimatedSprite2D = $Sprite
	sprite.sprite_frames = BIG if is_big else SMALL
	sprite.offset = Vector2(-28, -82) if is_big else Vector2(-18, -44)
	sprite.play(&"Idle")
	$Glow.visible = has_glow
	$Glow.scale = Vector2.ONE * (1.35 if is_big else 0.7)
	$Glow.position.y = -28.0 if is_big else -12.0
