class_name OluDomuz
extends Node2D
## Gün batımında yenilen domuz, o gece: yattığı yerde duruyor, derisinin altındaki korlar hâlâ sönmemiş.

@export var bright := Color(4.4, 3.0, 1.9)
@export var beat := 0.32 ## Korların sönüp parlaması, 1/sn

var _time := 0.0

@onready var embers: AnimatedSprite2D = $Kor
@onready var halo: Sprite2D = $Hale


func _ready() -> void:
	for layer: AnimatedSprite2D in [$Beden, embers]:
		layer.animation = &"Dead"
		layer.frame = layer.sprite_frames.get_frame_count(&"Dead") - 1


func _process(delta: float) -> void:
	_time += delta
	var breath := 1.0 if UI.is_calm() else 0.8 + 0.2 * sin(_time * TAU * beat)
	embers.modulate = Color(bright, breath)
	halo.modulate.a = 0.22 * breath
