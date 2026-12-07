class_name FlickerLight
extends Sprite2D
## Titreyen ışık halesi (light.png, toplamalı karışım). Çevredeki yüzeyleri de gerçek ışıkla aydınlatır.

const LIT_FROM := -6 ## Arka plan ve ön plan ışık almaz
const LIT_TO := 6

@export_range(0.0, 1.0) var flicker := 0.25 ## Parlaklığın ne kadarı oynar
@export var speed := 9.0
@export var energy := 1.1 ## Yüzeylere düşen ışık; 0 ise yalnızca hale
@export var reach := 2.2 ## Işığın haleye göre genişliği
@export var height := 22.0 ## Işığın yüzeyden uzaklığı: küçükse kabartılar sert görünür

var _time := randf() * 10.0
var _light: PointLight2D

@onready var _brightness := modulate.a


func _ready() -> void:
	if energy <= 0.0:
		return
	_light = PointLight2D.new()
	_light.texture = texture
	_light.texture_scale = reach
	_light.color = Color(modulate, 1.0)
	_light.height = height
	_light.range_z_min = LIT_FROM
	_light.range_z_max = LIT_TO
	add_child(_light)


func _process(delta: float) -> void:
	_time += delta * speed
	var strength := 1.0 - flicker * (0.5 + 0.25 * sin(_time) + 0.25 * sin(_time * 2.3))
	modulate.a = _brightness * strength
	if _light != null:
		_light.energy = energy * strength
