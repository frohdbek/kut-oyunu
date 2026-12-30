class_name KorYarik
extends Node2D
## Ulu Arçura'nın göğsündeki kor yarık (OT-216): çizimde en açık hâliyle durur, burada canı azaldıkça açılır, parlar ve
## çevresini aydınlatır. Kutu koparılınca (kabuk tutmazken) ağzına kadar açıktır; uyurken kapalıdır.

const SHUT := 0.14 ## Tam canlıyken aralık
const TAKE := 0.7 ## Canın bu kadarı gidince ağzına kadar açıktır
const SPEED := 0.9
const EMBER := Color(1.0, 0.5, 0.16)

@export var points: SpritePoints ## Yarığın her karedeki yeri

var open := 0.0

var _time := 0.0
var _light := PointLight2D.new()
var _glow := GradientTexture2D.new()

@onready var ulu: UluArcura = owner


func _ready() -> void:
	z_index = 1
	light_mask = 0
	var added := CanvasItemMaterial.new()
	added.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	added.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = added
	_glow.width = 96
	_glow.height = 96
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_glow.gradient = Gradient.new()
	_glow.gradient.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	_glow.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.3), Color(1, 1, 1, 0)])
	_light.texture = _glow
	_light.texture_scale = 2.6
	_light.color = EMBER
	_light.height = 20.0
	add_child(_light)


## Yarığın olması gereken açıklığı.
func goal() -> float:
	if ulu.state_machine.current.name == &"Idle":
		return 0.0
	if not ulu.has_roots:
		return 1.0
	return lerpf(SHUT, 1.0, clampf((1.0 - ulu.health.current / ulu.health.max_health) / TAKE, 0.0, 1.0))


func _process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_time += delta
		open = move_toward(open, goal(), delta * SPEED)
	var sprite := ulu.visual.sprite as AnimatedSprite2D
	position = points.point(sprite.animation, sprite.frame)
	var paint := sprite.material as ShaderMaterial
	paint.set_shader_parameter(&"ember", open)
	paint.set_shader_parameter(&"ember_gain", GameFeel.ambient_gain())
	visible = position.y < -8.0 # Gömülüyken ışığı da toprağın altında
	_light.energy = power() * 0.75
	queue_redraw()


func power() -> float:
	return open * (0.82 + 0.18 * sin(_time * 5.0) * sin(_time * 2.1)) * (1.0 - ulu.visual.dissolve)


func _draw() -> void:
	var glow := power()
	var size := Vector2.ONE * (46.0 + 40.0 * open)
	draw_texture_rect(_glow, Rect2(-size * 0.5, size), false, Color(EMBER, 0.15 * glow))
	for i in int(open * 7.0): # Yarıktan yükselen közler
		var age := fposmod(_time * (0.45 + i * 0.05) + i * 0.37, 1.0)
		var at := Vector2(-5.0 + fposmod(i * 7.3, 12.0) + sin(_time * 2.0 + i * 2.0) * 3.0 * age, 8.0 - age * 40.0)
		draw_rect(Rect2(at.floor(), Vector2.ONE), Color(EMBER.lightened(0.3), (1.0 - age) * glow))
