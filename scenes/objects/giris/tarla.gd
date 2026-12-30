class_name Tarla
extends Node2D
## Azılı domuzun eşelediği ekili tarla (OT-210): sürülmüş toprak, arkada ekin duvarı, domuzun geldiği doğudan burnunun dibine
## kadar yatırılmış ekin ve açılmış oyuklar. Yalnızca görüntüdür; zeminin üstündeki otları kaldırır. Çizimler: tarla.gd (tools).

const STRIPS: Array[Texture2D] = [preload("res://assets/sprites/tarla_serit1_lit.tres"), preload("res://assets/sprites/tarla_serit2_lit.tres"), preload("res://assets/sprites/tarla_serit3_lit.tres")]
const ROWS: Array[Texture2D] = [preload("res://assets/sprites/tarla_sira1_lit.tres"), preload("res://assets/sprites/tarla_sira2_lit.tres")]
const STALKS: Array[Texture2D] = [preload("res://assets/sprites/tarla_ekin1_lit.tres"), preload("res://assets/sprites/tarla_ekin2_lit.tres"), preload("res://assets/sprites/tarla_ekin3_lit.tres")]
const FLAT: Array[Texture2D] = [preload("res://assets/sprites/tarla_ezik1_lit.tres"), preload("res://assets/sprites/tarla_ezik2_lit.tres")]
const PITS: Array[Texture2D] = [preload("res://assets/sprites/tarla_cukur1_lit.tres"), preload("res://assets/sprites/tarla_cukur2_lit.tres")]
const WIND := preload("res://scenes/objects/world/wind_prop.gdshader")
const STRIP := 160.0

@export var length := 1280.0 ## Tarlanın boyu, px; 160'ın katı
@export var pits: Array[float] = [] ## Oyukların yeri, px
@export var trampled := Vector2(400, 900) ## Ekinin yatırıldığı yol, px

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 210
	for i in int(length / STRIP):
		_put(STRIPS[i % STRIPS.size()], Vector2(i * STRIP, 6), Vector2(0, 30), 0)
		_put(ROWS[i % ROWS.size()], Vector2(i * STRIP, -16), Vector2(0, 32), -3).material = _wind(Vector2(160, 34), Vector2(80, 32), 0.3)
	var x := 8.0
	while x < length - 8.0:
		var is_bare := x > trampled.x and x < trampled.y
		var near_pit := pits.any(func(pit: float) -> bool: return absf(pit - x) < 34.0)
		if not is_bare:
			var stalk := _put(STALKS[_random.randi() % 3], Vector2(x, -9.0 + _random.randf() * 3.0), Vector2(17, 38), -2)
			stalk.material = _wind(Vector2(34, 40), Vector2(17, 38), 1.0)
			x += _random.randf_range(11.0, 26.0)
		else:
			if not near_pit:
				_put(FLAT[_random.randi() % 2], Vector2(x, -4.0 - _random.randf() * 7.0), Vector2(28, 11), 0)
			x += _random.randf_range(26.0, 48.0)
	for i in pits.size():
		_put(PITS[i % PITS.size()], Vector2(pits[i], 1), Vector2(42, 30), 0)
	_clear_grass.call_deferred()


func _put(texture: Texture2D, at: Vector2, foot: Vector2, order: int) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = -foot
	sprite.position = at.round()
	sprite.z_index = order
	add_child(sprite)
	return sprite


func _wind(frame: Vector2, foot: Vector2, power: float) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = WIND
	paint.set_shader_parameter(&"frame", frame)
	paint.set_shader_parameter(&"foot", foot)
	paint.set_shader_parameter(&"stiff", -1.0)
	paint.set_shader_parameter(&"high", 30.0)
	paint.set_shader_parameter(&"bend", Vector2(3.0, 1.0) * power)
	paint.set_shader_parameter(&"ripple", 0.03)
	return paint


## Sürülmüş yerde ot olmaz: karoların ot ve kaya süsleri tarla boyunca kalkar.
func _clear_grass() -> void:
	for id: String in ["Grass", "Weeds", "Tops", "Lips"]:
		var layer: TileMapLayer = get_parent().get_node_or_null(id)
		if layer == null:
			continue
		var from := layer.local_to_map(layer.to_local(global_position)).x
		for cell in layer.get_used_cells():
			if cell.x >= from and cell.x < from + int(length / 16.0):
				layer.erase_cell(cell)
