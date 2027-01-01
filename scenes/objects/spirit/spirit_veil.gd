class_name SpiritVeil
extends StaticBody2D
## Ruh geçidi: bedeni durdurur, ruhu geçirir. Köklerden bir kemerin içini dolduran ışıktan zardır (`spirit_veil.gdshader`):
## içinde öte yanın yansıması, dönen ışık ve tamgalar vardır; yaklaşan ruha parlar, ruh geçince halka halka açılır.
## Dayanan beden önünde kalır, zar parlayıp onu geri iter. Bağlı mührü (SpiritSeal) çözülünce zar ortasından açılır,
## boş kemer kalır; süreli mühürde geri örülür.
## Kemer yola çapraz durur: bir yarısı (`On`) alp'in ve ruhun önünde, öbürü arkasında çizilir; geçen arasından geçer.
## Öndeki yarı alp'in geldiği yönün karşısındadır (`from_left`), yoksa perdeye dayanan beden onun ardında kalır.

const PAINT := preload("res://scenes/objects/spirit/spirit_veil.gdshader")
const HUM := preload("res://assets/audio/ambience/perde_ugultu.wav")
const LIGHT := preload("res://assets/sprites/light.png")
const FRONT_LAYER := 6 ## Ruhun (5) önünde; ışık bu katmana kadar düşer
const RINGS := 4
const RING_LIFE := 1.6
const LETTERS := [ ## Göktürk harfleri
	["...#", "...#", "...#", "#..#", ".###", ".#.#", ".#.#", "#..#"], ["#...", ".#..", "..#.", "...#", "...#", "..#.", ".#..", "#..."],
	["..#..", ".###.", "#.#.#", "..#..", ".#.#.", "#...#", ".#.#.", "..#.."], ["..#", "..#", "..#", "..#", "..#", "#.#", ".##", "..#"],
	["..#", ".##", "#.#", "..#", "..#", "..#", "..#", "..#"], ["##..", "..##", "##.#", "..##", "...#", "...#", "...#", "...#"],
	["#..#", "##.#", "#.##", "#..#", "#...", "#...", "#...", "#..."],
]

static var _letters: ImageTexture

@export var size := Vector2(52, 64) ## Bedeni durduran kutu; alt kenarı zemine oturur
@export var arch: Texture2D = preload("res://assets/sprites/perde_kemeri_lit.tres")
@export var arch_foot := Vector2(56, 98)
@export var from_left := false ## Alp perdeye soldan gelir: kemer aynadaki gibi durur, sağ ayağı öne geçer
@export var opening := Vector2(19, 56) ## Kemerin açıklığı: yarı eni ve boyu (perde_kemeri.gd)
@export var crown := 22.0
@export var open_time := 0.9
@export var color := Color(0.4, 0.72, 0.95)
@export var reach := 90.0 ## Ruhu bu uzaklıkta sezer, px
@export var push := 150.0 ## Değen bedeni geri itişi, px/sn
@export var push_time := 0.18
@export var glow := 0.55 ## Kemere vuran ışık; ruh yaklaşınca artar
@export var hum_quiet := -30.0 ## Uğultusu: ruh uzakta, dB
@export var hum_loud := -15.0 ## Ruh dibinde, dB

var is_open := false

var _awake := 0.0
var _last := Vector2(9999, 0) ## Ruhun önceki yeri, perdeye göre
var _rings: Array[Vector4] = []
var _touch_wait := 0.0
var _push_left := 0.0
var _flash := 0.0
var _beyond := 0.0
var _light := PointLight2D.new()
var _tween: Tween
var _gone := 0.0
var _paint := ShaderMaterial.new()
var _front_paint: ShaderMaterial
var _front := Node2D.new()
var _hum := AudioStreamPlayer2D.new()

@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position.y = -size.y * 0.5
	_paint.shader = PAINT
	_paint.set_shader_parameter(&"half_width", opening.x)
	_paint.set_shader_parameter(&"height", opening.y)
	_paint.set_shader_parameter(&"crown", crown)
	_paint.set_shader_parameter(&"tint", color)
	_paint.set_shader_parameter(&"letters", _sheet())
	_paint.set_shader_parameter(&"letter_count", float(LETTERS.size()))
	material = _paint
	_paint.set_shader_parameter(&"near_side", -1.0 if from_left else 1.0)
	_front_paint = _paint.duplicate()
	_front_paint.set_shader_parameter(&"front", 1.0)
	for i in RINGS:
		_rings.append(Vector4(0, 0, -1, 0))
	_build_arch()
	_hum.stream = HUM
	_hum.bus = &"World"
	_hum.max_distance = 260.0
	_hum.position.y = -size.y * 0.5
	_hum.volume_db = hum_quiet
	add_child(_hum)


func _build_arch() -> void:
	_front.name = "On"
	_front.z_as_relative = false
	_front.z_index = FRONT_LAYER
	add_child(_front)
	var skin := Node2D.new()
	skin.name = "Zar"
	skin.material = _front_paint
	skin.draw.connect(func() -> void: skin.draw_rect(_skin_box(), Color.WHITE))
	_front.add_child(skin)
	_front.add_child(_half_arch(0.0, arch_foot.x))
	add_child(_half_arch(arch_foot.x, arch.get_width() - arch_foot.x))
	_light.texture = LIGHT
	_light.texture_scale = 1.9
	_light.color = color
	_light.height = 14.0
	_light.position.y = -opening.y * 0.5
	_light.range_z_min = -6
	_light.range_z_max = 6
	add_child(_light)


## Kemerin `from` sütunundan başlayan yarısı.
func _half_arch(from: float, wide: float) -> Sprite2D:
	var half := Sprite2D.new()
	half.name = "Kemer"
	half.texture = arch
	half.centered = false
	half.region_enabled = true
	half.region_rect = Rect2(from, 0, wide, arch.get_height())
	half.offset = Vector2(from, 0) - arch_foot
	if from_left:
		half.flip_h = true
		half.offset.x = arch_foot.x - from - wide
	return half


func _skin_box() -> Rect2:
	return Rect2(-opening.x - 4.0, -opening.y - 4.0, opening.x * 2.0 + 8.0, opening.y + 9.0)


func _draw() -> void:
	draw_rect(_skin_box(), Color.WHITE)


func _dye(key: StringName, value: Variant) -> void:
	_paint.set_shader_parameter(key, value)
	_front_paint.set_shader_parameter(key, value)


static func _sheet() -> ImageTexture:
	if _letters == null:
		var image := Image.create_empty(LETTERS.size() * 8, 10, false, Image.FORMAT_RGBA8)
		for i in LETTERS.size():
			for y in LETTERS[i].size():
				var row: String = LETTERS[i][y]
				for x in row.length():
					if row[x] == "#":
						image.set_pixel(i * 8 + x + (8 - row.length()) / 2, y + 1, Color.WHITE)
		_letters = ImageTexture.create_from_image(image)
	return _letters


func _process(delta: float) -> void:
	if _gone >= 1.0:
		return
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var at := Vector2(9999, 0)
	if player != null and not is_open:
		if player.is_spirit_out():
			at = to_local(player.spirit.global_position)
			if _last.x < 9000.0 and signf(at.x) != signf(_last.x) and absf(at.x - _last.x) < 60.0 and at.y < 8.0 and at.y > -size.y - 8.0:
				_pass(at)
		else:
			_touch(player, delta)
	var gap := Vector2(at.x, at.y - clampf(at.y, -size.y, 0.0)).length()
	_awake = move_toward(_awake, 1.0 - smoothstep(18.0, reach, gap), delta * 3.5)
	_last = at
	_flash = move_toward(_flash, 0.0, delta * 1.6)
	if player != null: # Yansıma bedenin karşı yanından gelir; ruh geçince değişmez
		_beyond = move_toward(_beyond, -1.0 if player.global_position.x > global_position.x else 1.0, delta * 6.0 if _beyond != 0.0 else 1.0)
	_light.energy = (glow * (1.0 + _awake * 1.2) + _flash * 1.4) * (1.0 - _gone)
	for i in RINGS:
		if _rings[i].z >= 0.0:
			_rings[i].z += delta
			if _rings[i].z > RING_LIFE:
				_rings[i].z = -1.0
	_dye(&"beyond", _beyond)
	_dye(&"spirit", at)
	_dye(&"awake", _awake)
	_dye(&"rings", PackedVector4Array(_rings))
	_sound()


func _sound() -> void:
	var is_near := not is_open and get_viewport().get_camera_2d() != null and absf(get_viewport().get_camera_2d().get_screen_center_position().x - global_position.x) < 320.0
	if is_near != _hum.playing:
		_hum.playing = is_near
	_hum.volume_db = lerpf(hum_quiet, hum_loud, _awake)


## Ruh içinden geçti: zar değdiği yerden açılır, halkalar yayılır.
func _pass(at: Vector2) -> void:
	_ring(Vector2(0, clampf(at.y, -opening.y + 12.0, -8.0)), 1.0)
	_flash = 1.0
	AudioManager.play_at(&"perde_gecis", global_position + Vector2(0, at.y))


## Dayanan bedene yol vermez: parlar, geri iter.
func _touch(player: Player, delta: float) -> void:
	_touch_wait = maxf(_touch_wait - delta, 0.0)
	var gap := global_position.x - player.global_position.x
	if _push_left > 0.0:
		_push_left -= delta
		player.move_and_collide(Vector2(-signf(gap) * push * maxf(_push_left / push_time, 0.0) * delta, 0))
	var way := Input.get_axis(&"move_left", &"move_right")
	if _touch_wait > 0.0 or player.input_locked or absf(gap) > size.x * 0.5 + 14.0 or absf(player.global_position.y - global_position.y) > size.y or way * gap <= 0.0:
		return
	_touch_wait = 0.9
	_push_left = push_time
	_flash = 0.8
	_ring(Vector2(-signf(gap) * (opening.x - 4.0), clampf(to_local(player.global_position).y - 26.0, -opening.y + 8.0, -8.0)), 0.5)
	AudioManager.play_at(&"perde_dokun", global_position)


func _ring(at: Vector2, power: float) -> void:
	var oldest := 0
	for i in RINGS:
		if _rings[i].z < 0.0 or _rings[i].z > _rings[oldest].z and _rings[oldest].z >= 0.0:
			oldest = i
	_rings[oldest] = Vector4(at.x, at.y, 0.0, power)


func open(instant := false) -> void:
	is_open = true
	shape.set_deferred("disabled", true)
	if instant:
		_set_gone(1.0)
		return
	_flash = 1.0
	_ring(Vector2(0, -opening.y * 0.5), 0.5)
	AudioManager.play_at(&"perde_gecis", global_position + Vector2(0, -size.y * 0.5))
	_weave(1.0)


func close() -> void:
	is_open = false
	shape.set_deferred("disabled", false)
	_weave(0.0)


func _weave(to: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_gone, _gone, to, open_time)


func _set_gone(value: float) -> void:
	_gone = value
	if value >= 1.0: # Boş kemer kalır
		_light.energy = 0.0
		_hum.stop()
	_dye(&"gone", value)
