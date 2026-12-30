class_name SpiritVeil
extends StaticBody2D
## Ruh perdesi: bedeni durdurur, ruhu geçirir. Dalgalanan ışıktan bir zardır (`spirit_veil.gdshader`): içinde tamgalar akar,
## yaklaşan ruha doğru şişip parlar, ruh geçince halka halka açılır; dayanan beden onu yalnızca titretir.
## Bağlı mührü (SpiritSeal) çözülünce ortasından uçlarına çözülür, süreli mühürde geri örülür.

const PAINT := preload("res://scenes/objects/spirit/spirit_veil.gdshader")
const HUM := preload("res://assets/audio/ambience/perde_ugultu.wav")
const ROOM := Vector2(56, 24) ## Halkaların taştığı pay, px
const RINGS := 4
const RING_LIFE := 1.6
const LETTERS := [ ## Göktürk harfleri
	["...#", "...#", "...#", "#..#", ".###", ".#.#", ".#.#", "#..#"], ["#...", ".#..", "..#.", "...#", "...#", "..#.", ".#..", "#..."],
	["..#..", ".###.", "#.#.#", "..#..", ".#.#.", "#...#", ".#.#.", "..#.."], ["..#", "..#", "..#", "..#", "..#", "#.#", ".##", "..#"],
	["..#", ".##", "#.#", "..#", "..#", "..#", "..#", "..#"], ["##..", "..##", "##.#", "..##", "...#", "...#", "...#", "...#"],
	["#..#", "##.#", "#.##", "#..#", "#...", "#...", "#...", "#..."],
]

static var _letters: ImageTexture

@export var size := Vector2(10, 64) ## Alt kenarı zemine oturur
@export var open_time := 0.9
@export var color := Color(0.4, 0.72, 0.95)
@export var reach := 90.0 ## Ruhu bu uzaklıkta sezer, px
@export var hum_quiet := -30.0 ## Uğultusu: ruh uzakta, dB
@export var hum_loud := -15.0 ## Ruh dibinde, dB

var is_open := false

var _awake := 0.0
var _last := Vector2(9999, 0) ## Ruhun önceki yeri, perdeye göre
var _rings: Array[Vector3] = []
var _touch_wait := 0.0
var _tween: Tween
var _gone := 0.0
var _paint := ShaderMaterial.new()
var _hum := AudioStreamPlayer2D.new()

@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position.y = -size.y * 0.5
	_paint.shader = PAINT
	_paint.set_shader_parameter(&"size", size)
	_paint.set_shader_parameter(&"tint", color)
	_paint.set_shader_parameter(&"letters", _sheet())
	_paint.set_shader_parameter(&"letter_count", float(LETTERS.size()))
	material = _paint
	for i in RINGS:
		_rings.append(Vector3(0, -1, 0))
	_hum.stream = HUM
	_hum.bus = &"World"
	_hum.max_distance = 260.0
	_hum.position.y = -size.y * 0.5
	_hum.volume_db = hum_quiet
	add_child(_hum)
	_fit.call_deferred()


## Zar tavanda biter: engelin tavana gömülü kalan ucu çizilmez.
func _fit() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	var ray := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -8), global_position + Vector2(0, -size.y), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		_paint.set_shader_parameter(&"size", Vector2(size.x, global_position.y - hit.position.y + 2.0))


func _draw() -> void:
	draw_rect(Rect2(-ROOM.x, -size.y - ROOM.y, ROOM.x * 2.0, size.y + ROOM.y), Color.WHITE)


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
	if not visible:
		return
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var at := Vector2(9999, 0)
	if player != null and not is_open:
		if player.is_spirit_out():
			at = to_local(player.spirit.global_position)
			if _last.x < 9000.0 and signf(at.x) != signf(_last.x) and absf(at.x - _last.x) < 60.0 and at.y < 8.0 and at.y > -size.y - 8.0:
				_pass(at.y)
		else:
			_touch(player, delta)
	var gap := Vector2(at.x, at.y - clampf(at.y, -size.y, 0.0)).length()
	_awake = move_toward(_awake, 1.0 - smoothstep(18.0, reach, gap), delta * 3.5)
	_last = at
	for i in RINGS:
		if _rings[i].y >= 0.0:
			_rings[i].y += delta
			if _rings[i].y > RING_LIFE:
				_rings[i].y = -1.0
	_paint.set_shader_parameter(&"spirit", at)
	_paint.set_shader_parameter(&"awake", _awake)
	_paint.set_shader_parameter(&"rings", PackedVector3Array(_rings))
	_sound()


func _sound() -> void:
	var is_near := not is_open and get_viewport().get_camera_2d() != null and absf(get_viewport().get_camera_2d().get_screen_center_position().x - global_position.x) < 320.0
	if is_near != _hum.playing:
		_hum.playing = is_near
	_hum.volume_db = lerpf(hum_quiet, hum_loud, _awake)


## Ruh içinden geçti: zar değdiği yerden açılır, halkalar yayılır.
func _pass(y: float) -> void:
	_ring(y, 1.0)
	AudioManager.play_at(&"perde_gecis", global_position + Vector2(0, y))


## Dayanan bedene yol vermez, yalnızca titrer.
func _touch(player: Player, delta: float) -> void:
	_touch_wait = maxf(_touch_wait - delta, 0.0)
	var gap := global_position.x - player.global_position.x
	var way := Input.get_axis(&"move_left", &"move_right")
	if _touch_wait > 0.0 or player.input_locked or absf(gap) > size.x * 0.5 + 14.0 or absf(player.global_position.y - global_position.y) > size.y or way * gap <= 0.0:
		return
	_touch_wait = 0.9
	_ring(to_local(player.global_position).y - 24.0, 0.45)
	AudioManager.play_at(&"perde_dokun", global_position)


func _ring(y: float, power: float) -> void:
	var oldest := 0
	for i in RINGS:
		if _rings[i].y < 0.0 or _rings[i].y > _rings[oldest].y and _rings[oldest].y >= 0.0:
			oldest = i
	_rings[oldest] = Vector3(y, 0.0, power)


func open(instant := false) -> void:
	is_open = true
	shape.set_deferred("disabled", true)
	if instant:
		_set_gone(1.0)
		hide()
		return
	_ring(-size.y * 0.5, 1.0)
	AudioManager.play_at(&"perde_gecis", global_position + Vector2(0, -size.y * 0.5))
	_weave(1.0)
	_tween.tween_callback(hide)


func close() -> void:
	is_open = false
	shape.set_deferred("disabled", false)
	show()
	_weave(0.0)


func _weave(to: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_gone, _gone, to, open_time)


func _set_gone(value: float) -> void:
	_gone = value
	_paint.set_shader_parameter(&"gone", value)
