class_name Atmosphere
extends Node2D
## Bölgenin havası: uzaklık pusu, ay huzmeleri, alçak sis, ışıma ve renk ayarı. Arka plan sahnesinde durur.
## Örtüler kamerayı izler ama desenleri dünyaya bağlıdır. HUD ayrı katmandadır, hiçbiri onu örtmez.
## Efekt düzeyi Düşük iken tam ekran örtülerin hepsi kapanır.

const MARGIN := 48.0 ## Sarsıntıda kenar açılmasın diye pay, px
const CHILL := Color(0.47, 0.46, 0.5)
const MIST_RISE := 5.0 ## Sis zeminden kaç karo yükselir

@export var surface: AtmosphereData
@export var deep: AtmosphereData ## Boşsa yeraltı yüzey gibidir
@export var moon_color := Color(0.62, 0.72, 1.0) ## Bölüm kendi ayınınkini yazar
@export var shade_reach := 0.0 ## Örtünün gölgesi kaç karo aşağıda dağılır; 0 ise dibe kadar iner (mağara). Dikey bölümde dalların gölgesi duvar gibi görünmesin
@export var deep_rim_color := Color(0.72, 0.7, 0.76)

var depth := 0.0: ## 0 yüzey, 1 yeraltı
	set(value):
		depth = value
		_apply()
var blend := 1.0: ## Kat değişirken önceki havadan yenisine geçiş
	set(value):
		blend = value
		_apply()
var chill := 0.0: ## 1 iken renk ayarı soğur: ateşi sönmüş otağda mavi ışık kızıla karışmasın
	set(value):
		chill = value
		_apply()
var rim_color: Color
var rim_strength: float
var wind_strength: float

var _before: AtmosphereData
var _blend_tween: Tween
var _tween: Tween
var _fields: Array[StringName] = []

@onready var veils: Array[ColorRect] = [$Distance, $Behind, $Front, $Final]
@onready var screen_copy: BackBufferCopy = $Copy
@onready var final: ColorRect = $Final


func _ready() -> void:
	process_priority = 100 # Kameradan sonra
	if surface == null:
		surface = AtmosphereData.new()
	for property: Dictionary in (surface.get_script() as Script).get_script_property_list():
		if property.usage & PROPERTY_USAGE_STORAGE:
			_fields.append(property.name)
	GraphicsSettings.changed.connect(_refresh_quality)
	_refresh_quality()
	_apply()


func _process(_delta: float) -> void:
	var view := (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(MARGIN)
	for veil in veils:
		veil.global_position = view.position
		veil.size = view.size


## Bölüm, haritası hazır olunca çağırır: sis zemine oturur, huzmeler göğü görmeyen yere girmez.
## `wall` arka duvardır: önünde gök yoktur, göğün huzmesi de düşmez.
func set_ground(ground: TileMapLayer, wall: TileMapLayer = null) -> void:
	var cell := Vector2(ground.tile_set.tile_size)
	var area := ground.get_used_rect().grow_side(SIDE_TOP, int(MIST_RISE) + 1)
	var map := ImageTexture.create_from_image(_map_air(ground, area, wall))
	for veil in veils:
		_set_uniform(veil, &"air_map", map)
		_set_uniform(veil, &"air_origin", ground.global_position + Vector2(area.position) * cell)
		_set_uniform(veil, &"air_size", Vector2(area.size) * cell)


func set_moon(color: Color) -> void:
	moon_color = color
	_apply()


func set_deep(is_deep: bool, duration: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "depth", 1.0 if is_deep else 0.0, duration)


func set_chill(amount: float, duration: float) -> void:
	create_tween().tween_property(self, "chill", amount, duration)


## Yüzeyin havasını yumuşakça değiştirir (katlı bölüm).
func set_surface(data: AtmosphereData, moon: Color, duration: float) -> void:
	_before = surface
	surface = data
	if _blend_tween != null:
		_blend_tween.kill()
	blend = 0.0
	_blend_tween = create_tween().set_parallel()
	_blend_tween.tween_property(self, "blend", 1.0, maxf(duration, 0.01))
	_blend_tween.tween_property(self, "moon_color", moon, maxf(duration, 0.01))


func _on_surface(field: StringName) -> Variant:
	if _before == null or blend >= 1.0:
		return surface.get(field)
	# Göğün ışığı yerinden kaymaz: eskisi söner, yenisi kendi yerinde yanar
	var nearer := _before if blend < 0.5 else surface
	if field in [&"moon_at", &"moon_hole"]:
		return nearer.get(field)
	if field in [&"moon_glow", &"shaft_behind", &"shaft_front"]:
		return nearer.get(field) * absf(blend * 2.0 - 1.0)
	return lerp(_before.get(field), surface.get(field), blend)


func _refresh_quality() -> void:
	for veil in veils:
		veil.visible = GraphicsSettings.effects >= GraphicsSettings.Effects.MEDIUM
	final.visible = GraphicsSettings.effects >= GraphicsSettings.Effects.HIGH
	screen_copy.visible = final.visible
	set_process(GraphicsSettings.effects > GraphicsSettings.Effects.LOW)


func _apply() -> void:
	if not is_node_ready():
		return
	var target := deep if deep != null else surface
	for field in _fields:
		var value: Variant = lerp(_on_surface(field), target.get(field), depth)
		if chill > 0.0 and field in [&"shadow_tint", &"light_tint"]:
			value = lerp(value, CHILL, chill)
		for veil in veils:
			_set_uniform(veil, field, value)
	rim_color = moon_color.lerp(deep_rim_color, depth)
	rim_strength = lerpf(_on_surface(&"rim_strength"), target.rim_strength, depth)
	wind_strength = lerpf(_on_surface(&"wind_strength"), target.wind_strength, depth)
	RenderingServer.global_shader_parameter_set(&"rim_color", rim_color)
	RenderingServer.global_shader_parameter_set(&"rim_strength", rim_strength)
	RenderingServer.global_shader_parameter_set(&"wind_strength", wind_strength)
	RenderingServer.global_shader_parameter_set(&"wind_wave", lerpf(_on_surface(&"wind_wave"), target.wind_wave, depth))


func _set_uniform(veil: ColorRect, uniform_name: StringName, value: Variant) -> void:
	(veil.material as ShaderMaterial).set_shader_parameter(uniform_name, value)


## Karo başına bir piksel. Kırmızı: zemine yakınlık, yeşil: göğe açıklık.
func _map_air(ground: TileMapLayer, area: Rect2i, wall: TileMapLayer) -> Image:
	var image := Image.create_empty(area.size.x, area.size.y, false, Image.FORMAT_RGB8)
	for x in area.size.x:
		var solid: Array[bool] = []
		for y in area.size.y:
			solid.append(_is_solid(ground, area.position + Vector2i(x, y)))
		var mist := 0.0 # Altında zemin yoksa sis de yoktur.
		for y in range(area.size.y - 1, -1, -1):
			mist = 1.0 if solid[y] else maxf(mist - 1.0 / MIST_RISE, 0.0)
			# Toprağın içi sisli değildir, yüzeyi yumuşakça kaybolur.
			var shown := mist if not solid[y] else 0.5 if y > 0 and not solid[y - 1] else 0.0
			image.set_pixel(x, y, Color(shown, 0.0, 0.0))
		var sky := 1.0
		for y in area.size.y:
			if solid[y]:
				sky = maxf(sky - 0.5, 0.0)
			elif shade_reach > 0.0:
				sky = minf(sky + 1.0 / shade_reach, 1.0)
			var is_walled := wall != null and wall.get_cell_source_id(area.position + Vector2i(x, y)) != -1
			image.set_pixel(x, y, Color(image.get_pixel(x, y).r, 0.0 if is_walled else sky, 0.0))
	return image


# Tek yönlü tahta platformlar boşluk sayılır.
func _is_solid(ground: TileMapLayer, cell: Vector2i) -> bool:
	var data := ground.get_cell_tile_data(cell)
	return data != null and data.get_collision_polygons_count(0) > 0 and not data.is_collision_polygon_one_way(0, 0)
