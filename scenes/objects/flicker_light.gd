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
@export var casts_shadow := false ## Karakterler bu ışığı keser, gölgeleri ondan öteye uzar (ateşler)
@export var back_energy := 2.6 ## Gölge düşüren ateşin arkadaki yüzeylere gücü, energy çarpanı; arka duvar çok koyudur
@export_range(0.0, 1.0) var shadow_darkness := 0.75
@export_range(0.0, 1.0) var lit := 1.0 ## 0 sönük: hale ve ışık yok (Kindling yakar)

var _time := randf() * 10.0
var _lights: Dictionary[PointLight2D, float] = {} ## Işık → gücü

@onready var _brightness := modulate.a


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if energy <= 0.0:
		return
	if not casts_shadow:
		_add_light(LIT_FROM, LIT_TO, energy)
		return
	# Gölge yalnızca karakterlerin arkasındaki yüzeylere düşer; kendi bedenini karartmaz.
	light_mask = 0 # Hale kendi ışığıyla yeniden parlayıp sararmasın
	add_to_group(&"shadow_fires")
	_add_light(0, LIT_TO, energy)
	var behind := _add_light(LIT_FROM, -1, energy * back_energy)
	behind.shadow_color = Color(0, 0, 0, shadow_darkness)
	behind.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	behind.shadow_filter_smooth = 5.0
	behind.shadow_item_cull_mask = GroundShadow.OCCLUDER_MASK
	var settings := get_node_or_null(^"/root/GraphicsSettings")
	var apply := func() -> void: behind.shadow_enabled = LivingWorld.effects(self) > 0
	if settings != null:
		settings.changed.connect(apply)
	apply.call()


func _process(delta: float) -> void:
	_time += delta * speed
	var strength := (1.0 - flicker * (0.5 + 0.25 * sin(_time) + 0.25 * sin(_time * 2.3))) * lit
	modulate.a = _brightness * strength
	for light in _lights:
		light.energy = _lights[light] * strength


func _add_light(from: int, to: int, power: float) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = texture
	light.texture_scale = reach
	light.color = Color(modulate, 1.0)
	light.height = height
	light.range_z_min = from
	light.range_z_max = to
	add_child(light)
	_lights[light] = power
	return light
