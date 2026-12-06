class_name FlickerLight
extends Sprite2D
## Titreyen ışık halesi (light.png, toplamalı karışım).

@export_range(0.0, 1.0) var flicker := 0.25 ## Parlaklığın ne kadarı oynar
@export var speed := 9.0

var _time := randf() * 10.0

@onready var _brightness := modulate.a


func _process(delta: float) -> void:
	_time += delta * speed
	modulate.a = _brightness * (1.0 - flicker * (0.5 + 0.25 * sin(_time) + 0.25 * sin(_time * 2.3)))
