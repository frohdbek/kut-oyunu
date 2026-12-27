@tool
class_name YerAlevi
extends Node2D
## Yangından kalan alev: yakmaz, yalnızca aydınlatır. `is_big` ağacı saran büyük alevdir.

@export var has_glow := true ## Kapalıysa yalnız alev: yan yana duranların halesi üst üste binmesin
@export var is_big := false:
	set(value):
		is_big = value
		_dress()


func _ready() -> void:
	_dress()


func _dress() -> void:
	if not has_node(^"Alev"):
		return
	var fire: AlevKutlesi = $Alev
	fire.width = 58.0 if is_big else 30.0
	fire.height = 62.0 if is_big else 23.0
	fire.shoulder = 0.25 if is_big else 0.4
	fire.seed = fposmod(position.x * 0.61, 23.0)
	$Glow.visible = has_glow
	$Glow.scale = Vector2.ONE * (1.35 if is_big else 0.7)
	$Glow.position.y = -28.0 if is_big else -12.0
