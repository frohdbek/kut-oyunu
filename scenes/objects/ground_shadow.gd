class_name GroundShadow
extends RayCast2D
## Karakterin ayak altındaki gölge: zeminde kalır, havadayken küçülüp solar. Yakında ateş varsa ondan öteye uzar
## ve beden, ateşin arkadaki yüzeylere düşen ışığını keser.

const OCCLUDER_MASK := 2 ## Yalnızca gölge düşüren ateşler (FlickerLight.casts_shadow) bu katmanı görür
const SKIP := 4 ## Yakındaki ateş kaç karede bir aranır

@export var half_width := 11.0
@export var color := Color(0.0, 0.01, 0.03, 0.5)
@export var max_height := 70.0
@export var fire_reach := 170.0 ## Ateş bu uzaklıktan gölgeyi uzatır, px
@export var fire_stretch := 52.0 ## Uzayan gölgenin en büyük boyu, px
@export_range(0.0, 1.0) var fire_strength := 0.5

var _height := -1.0
var _lean := 0.0 ## Uzayan gölgenin yönü ve gücü, -1..1
var _lean_drawn := 0.0
var _target_lean := 0.0
var _ticks := randi() % SKIP
var _occluder: LightOccluder2D

@onready var _body: CollisionObject2D = get_parent()
@onready var _visual: CanvasItem = get_node_or_null(^"../Visual")


func _ready() -> void:
	# Karakterin çiziminden önce çizilsin diye ilk çocuk olarak konur.
	position = Vector2(0, -4)
	target_position = Vector2(0, max_height + 4.0)
	hit_from_inside = false
	add_to_group(&"ground_shadows")
	_occluder = LightOccluder2D.new()
	_occluder.occluder = _body_outline()
	_occluder.occluder_light_mask = OCCLUDER_MASK
	_occluder.position = Vector2(0, 4)
	_occluder.visible = false
	add_child(_occluder)


func _physics_process(delta: float) -> void:
	var height := get_collision_point().y - global_position.y - 4.0 if is_colliding() else max_height
	_ticks += 1
	if _ticks % SKIP == 0:
		_find_fire()
	_lean = move_toward(_lean, _target_lean, delta * 3.0)
	if not is_equal_approx(height, _height) or absf(_lean - _lean_drawn) > 0.02:
		_height = height
		_lean_drawn = _lean
		queue_redraw()


func is_grounded() -> bool:
	return _height < 6.0 and is_colliding() and _body.is_visible_in_tree()


func _draw() -> void:
	var near := clampf(1.0 - _height / max_height, 0.0, 1.0)
	if _height < 0.0 and _height < -4.0 or near <= 0.0:
		return
	_draw_stretch(near)
	for layer: Array in [[1.0, 0.45], [0.66, 0.55]]:
		var half := Vector2(half_width * lerpf(0.55, 1.0, near), 3.4) * float(layer[0])
		for y in range(-ceili(half.y), ceili(half.y) + 1):
			var across := 1.0 - pow(y / half.y, 2.0)
			if across > 0.0:
				var width := roundf(half.x * sqrt(across))
				draw_rect(Rect2(-width, roundf(_height + 5.0) + y, width * 2.0, 1.0), Color(color, color.a * layer[1] * near))


## Ateşten öteye uzayıp sönen gölge.
func _draw_stretch(near: float) -> void:
	var strength := absf(_lean) * near * fire_strength
	if strength < 0.02:
		return
	var y := roundf(_height + 5.0)
	var side := signf(_lean)
	var start := -side * half_width * 0.3
	var end := side * (half_width + fire_stretch * (1.25 - absf(_lean)))
	var dark := Color(color, strength)
	var clear := Color(color, 0.0)
	draw_polygon([Vector2(start, y - 3), Vector2(end, y - 6), Vector2(end, y + 4), Vector2(start, y + 4)], [dark, clear, clear, dark])


func _find_fire() -> void:
	_target_lean = 0.0
	var closest := fire_reach
	for fire: FlickerLight in get_tree().get_nodes_in_group(&"shadow_fires"):
		var offset := global_position - fire.global_position
		if offset.length() < closest and fire.is_visible_in_tree():
			closest = offset.length()
			# Tam ateşin yanında yön kararsızdır; gölge orada kısalır.
			_target_lean = (1.0 - closest / fire_reach) * clampf(offset.x / 14.0, -1.0, 1.0)
	_occluder.visible = closest < fire_reach and (_visual == null or _visual.visible and _visual.modulate.a > 0.4)


func _body_outline() -> OccluderPolygon2D:
	var shape: CollisionShape2D = get_node_or_null(^"../CollisionShape2D")
	var size := shape.shape.get_rect().size if shape != null else Vector2(half_width * 2.0, 40.0)
	var half := size.x * 0.4
	var outline := OccluderPolygon2D.new()
	outline.polygon = PackedVector2Array([
			Vector2(-half * 0.5, -size.y - 3), Vector2(half * 0.5, -size.y - 3), Vector2(half, -size.y * 0.7), Vector2(half * 0.8, -1),
			Vector2(-half * 0.8, -1), Vector2(-half, -size.y * 0.7)])
	return outline
