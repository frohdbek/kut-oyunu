class_name Water
extends Node2D
## Yansıtan su. Ayak çizgisine (zeminin üst kenarı) konur, çarpışması yoktur.
## Gölet zeminin önünde, birikinti yürünen yüzeyin üstündedir; birikintiye basan halka ve damla çıkarır.

const REEDS := preload("res://scenes/objects/decor/reeds.tscn")
const REED_PLACES: Array[Vector3] = [Vector3(-0.5, 0.5, 34), Vector3(-0.5, 0.82, 6), Vector3(0.5, 0.42, -40), Vector3(0.5, 0.78, -10)] ## Genişlik oranı, derinlik oranı, uçtan içeri px
const SHADER := preload("res://scenes/objects/world/water.gdshader")
const MAX_RINGS := 8 ## water.gdshader ile aynı
const RING_LIFE := 1.1
const POND_ORDER := 6 ## Zeminin ve otun önünde, ön plan karaltılarının gerisinde
const PUDDLE_ORDER := 2 ## Ayakların önünde: basan bileğine kadar suya girer

@export var size := Vector2(300, 90) ## Birikintide yükseklik 10–14 px olmalı
@export var is_puddle := false
@export_range(0.0, 1.0) var clarity := 0.85
@export var deep := Color(0.012, 0.03, 0.055)
@export var tint := Color(0.62, 0.8, 0.94) ## Yansımanın rengi
@export var shine := Color(0.42, 0.66, 0.8)
@export var reed_tint := Color(0.5, 0.56, 0.58) ## Göletin uçlarındaki sazlar
@export var drip_interval := 0.0 ## Tavandan damlayan su, sn; 0 ise damlamaz
@export_group("Basınca")
@export var step_interval := 0.24 ## Yürürken halkaların arası, sn
@export var min_speed := 18.0 ## Bundan yavaş duranın çevresi durulur
@export var splash_speed := 120.0 ## Bundan hızlı giren veya düşen su sıçratır

var _rings: Array[Vector4] = []
var _bodies: Dictionary[Node2D, float] = {} ## İçindeki beden → sonraki halkaya kalan süre
var _airborne: Dictionary[Node2D, float] = {} ## Havadaki beden → düşüş hızı
var _drip_left := 0.0

var _surface: Polygon2D
var _copy: BackBufferCopy
var _drops: CPUParticles2D
var _material := ShaderMaterial.new()


func _ready() -> void:
	add_to_group(&"waters")
	var top := -4.0 if is_puddle else 10.0
	var area := Rect2(-size.x * 0.5, top, size.x, size.y)
	z_index = PUDDLE_ORDER if is_puddle else POND_ORDER
	z_as_relative = false
	_make_surface(area, top)
	if is_puddle:
		_make_trigger()
		_make_drops()
	else:
		_plant_reeds()
	var notifier := VisibleOnScreenNotifier2D.new()
	# Su yüzü görünmüyorsa (tünelden bakış) göletin dibi de sazları da görünmez.
	notifier.rect = area if is_puddle else Rect2(area.position - Vector2(0, 20), Vector2(area.size.x, 28))
	notifier.screen_entered.connect(_set_active.bind(true))
	notifier.screen_exited.connect(_set_active.bind(false))
	add_child(notifier)
	_set_active(false)
	var settings := get_node_or_null(^"/root/GraphicsSettings")
	if settings != null:
		settings.changed.connect(_apply_effects)
	_apply_effects()


func _physics_process(delta: float) -> void:
	for i in _rings.size():
		_rings[i].z += delta
	_rings = _rings.filter(func(ring: Vector4) -> bool: return ring.z < RING_LIFE)
	if drip_interval > 0.0:
		_drip_left -= delta
		if _drip_left <= 0.0:
			_drip_left = drip_interval * randf_range(0.6, 1.5)
			add_ring(Vector2(randf_range(-0.35, 0.35) * size.x, randf_range(0.15, 0.5) * size.y), 0.8)
	for body: CharacterBody2D in _bodies:
		_follow(body, delta)
	var sent := PackedVector4Array(_rings)
	sent.resize(MAX_RINGS)
	_material.set_shader_parameter(&"rings", sent)


## Yerel noktada büyüyen halka. power 0–1.
func add_ring(at: Vector2, power: float) -> void:
	if _rings.size() >= MAX_RINGS:
		_rings.pop_front()
	_rings.append(Vector4(at.x, at.y, 0.0, power))


func ring_count() -> int:
	return _rings.size()


func _follow(body: CharacterBody2D, delta: float) -> void:
	var at := Vector2(to_local(body.global_position).x, 1.0)
	if not body.is_on_floor():
		_airborne[body] = body.velocity.y
		return
	if _airborne.get(body, 0.0) > splash_speed:
		_splash(at, 1.0)
	_airborne.erase(body)
	_bodies[body] -= delta * absf(body.velocity.x) / splash_speed
	if absf(body.velocity.x) > min_speed and _bodies[body] <= 0.0:
		_bodies[body] = step_interval
		add_ring(at, 0.7)
		if absf(body.velocity.x) > splash_speed:
			_splash(at, 0.5)


func _splash(at: Vector2, power: float) -> void:
	add_ring(at, power)
	_drops.position = at
	_drops.initial_velocity_max = 50.0 + 60.0 * power
	_drops.restart()


func _make_surface(area: Rect2, top: float) -> void:
	_copy = BackBufferCopy.new()
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(_copy)
	_material.shader = SHADER
	var values := {size = size, top = top, is_puddle = is_puddle, clarity = clarity, deep = deep, tint = tint, shine = shine,
			mirror = 0.0 if is_puddle else 3.0, stretch = 2.4 if is_puddle else 1.3, waves = 0.6 if is_puddle else 1.0, seed = fposmod(global_position.x, 97.0)}
	for id: String in values:
		_material.set_shader_parameter(id, values[id])
	# Çokgen, düğümün kendi koordinatlarıyla çizilir ki gölgelendirici ayak çizgisini bilsin.
	_surface = Polygon2D.new()
	_surface.polygon = PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)])
	_surface.material = _material
	add_child(_surface)


func _plant_reeds() -> void:
	for place in REED_PLACES:
		var reeds: Node2D = REEDS.instantiate()
		reeds.position = Vector2(size.x * place.x + place.z, 10.0 + size.y * place.y)
		reeds.scale.x = signf(place.z)
		reeds.modulate = reed_tint.darkened(place.y * 0.6) # Öndekiler daha karaltı
		reeds.z_index = 0
		add_child(reeds)


func _make_trigger() -> void:
	var trigger := Area2D.new()
	trigger.collision_layer = 0
	trigger.collision_mask = 2 | 4 # Oyuncu ve düşmanlar
	trigger.monitorable = false
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(size.x * 0.85, 16)
	shape.position.y = -8
	trigger.add_child(shape)
	trigger.body_entered.connect(func(body: Node2D) -> void:
		if body is CharacterBody2D:
			_bodies[body] = 0.0)
	trigger.body_exited.connect(func(body: Node2D) -> void:
		_bodies.erase(body)
		_airborne.erase(body))
	add_child(trigger)


func _make_drops() -> void:
	_drops = CPUParticles2D.new()
	_drops.emitting = false
	_drops.one_shot = true
	_drops.explosiveness = 0.9
	_drops.amount = 9
	_drops.lifetime = 0.45
	_drops.direction = Vector2(0, -1)
	_drops.spread = 42.0
	_drops.gravity = Vector2(0, 420)
	_drops.initial_velocity_min = 30.0
	_drops.color = Color(shine.lightened(0.25), 0.85)
	add_child(_drops)


# Ekran kopyası görünmeyen suda boşuna alınmasın.
func _set_active(active: bool) -> void:
	for child in get_children():
		if child is CanvasItem and child is not VisibleOnScreenNotifier2D and child is not Area2D:
			child.visible = active
	set_physics_process(active)


func _apply_effects() -> void:
	var reflects := LivingWorld.effects(self) > 0
	_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT if reflects else BackBufferCopy.COPY_MODE_DISABLED
	_material.set_shader_parameter(&"reflects", reflects)
