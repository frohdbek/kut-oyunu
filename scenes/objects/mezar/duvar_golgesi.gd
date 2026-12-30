class_name DuvarGolgesi
extends AnimatedSprite2D
## Albastı'nın arka duvardaki gölgesi (OT-182): kendisi yoktur, yalnızca ateşin duvara düşürdüğü uzun karaltısı görünür.
## Düğümün yeri gölgenin yerdeki ayağıdır. `strength` koyuluğu, `length` boyunu verir.

const FRAMES := "res://assets/sprites/albasti_frames.tres"
const FOOT := Vector2(165, 186)
const TONE := Color(0.02, 0.01, 0.04)

@export_range(0.0, 1.0) var strength := 0.0
@export var length := 1.0 ## Gölgenin boyu, bedenin katı
@export var width := 1.15

@export_range(0.0, 1.0) var wall := 0.0 ## Gölgeyle birlikte aydınlanan duvar: karanlık yerde gölge ancak böyle seçilir

var look := 1 ## Baktığı yön
var _light := wall_light()


## Duvara vuran sıcak ışık.
static func wall_light() -> Sprite2D:
	var light := Sprite2D.new()
	light.texture = load("res://assets/sprites/light.png")
	light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	light.material = CanvasItemMaterial.new()
	(light.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	light.light_mask = 0
	light.modulate = Color(0.9, 0.42, 0.16)
	return light


func _init() -> void:
	centered = false
	offset = -FOOT
	z_index = -4 # Arka duvarın önünde, ateşlerin ve alp'in ardında
	light_mask = 0
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = load("res://scenes/objects/mezar/duvar_golgesi.gdshader")


func _ready() -> void:
	sprite_frames = load(FRAMES)
	play(&"Idle")
	_light.show_behind_parent = true
	_light.position = Vector2(-10, -56)
	_light.scale = Vector2(2.7, 1.9)
	add_child(_light)
	_process(0.0)


func _process(_delta: float) -> void:
	self_modulate = Color(TONE, strength)
	_light.modulate.a = strength * wall
	visible = strength > 0.01
	scale = Vector2(width * look, length)


func grow(to_strength: float, to_length: float, time: float) -> Tween:
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "strength", to_strength, time).set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "length", to_length, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return tween
