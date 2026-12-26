class_name YilkiSurusu
extends Node2D
## Yılkı: otlar, alp'in yanında koşar, ürküp kaçar. Çarpışması yoktur, kimse binemez.
## Sürü alp'in gerisinde ve önünde, iki sırada durur; önüne çıkan hendeği kenarından sıçrayıp kavisle aşar.

enum Mode { GRAZE, RUN, BOLT, GONE }

const REACH := 24.0 ## Zemine bu genişlikte bakılır: basamağı yumuşak çıkar
const DROP := 14.0 ## Önündeki zemin bundan derine iniyorsa hendektir, px
const TAKEOFF := 30.0 ## Hendeğin kenarına bu kadar kala sıçrar, karşı kenardan bu kadar öteye iner, px
const WIDEST := 230.0 ## Bundan geniş alçalma hendek değil yamaçtır, px
const LEAP_SPEED := 190.0 ## Havadaki at bundan yavaşlayamaz, px/sn

@export var sheets: Array[SpriteFrames] = []
@export var count := 9
@export var span := 560.0 ## Otlarken yayıldığı genişlik, px
@export var follow := 1.5 ## Alp'in yanındaki yerine dönme hızı
@export var top_speed := 325.0
@export var bolt_speed := 330.0

var mode := Mode.GRAZE

var _heads: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _way := -1
var _hoof_left := 0.0
var _player: Player


func _ready() -> void:
	_rng.seed = 11
	for i in count:
		var sprite := AnimatedSprite2D.new()
		var paint := ShaderMaterial.new()
		paint.shader = SpriteVisual.SHADER
		sprite.material = paint
		sprite.sprite_frames = sheets[i % sheets.size()]
		sprite.centered = false
		sprite.offset = -Vector2(48, 76)
		var is_front := i % 4 == 3
		sprite.z_index = 3 if is_front else -1
		add_child(sprite)
		_heads.append({sprite = sprite, x = 0.0, y = 0.0, speed = 0.0, lift = 3.0 if is_front else -2.0 - i % 3,
			size = _rng.randf_range(0.8, 0.96) if i % 5 == 1 else _rng.randf_range(0.95, 1.04), leap = {}, gap = 0.0, wait = _rng.randf() * 4.0})
	graze(global_position.x)


func is_busy() -> bool:
	return mode in [Mode.RUN, Mode.BOLT]


## `at` çevresinde dağılıp otlar.
func graze(at: float) -> void:
	mode = Mode.GRAZE
	show()
	for i in _heads.size():
		var head := _heads[i]
		head.x = at + ((i + 0.5) / _heads.size() - 0.5) * span + _rng.randf_range(-22.0, 22.0)
		head.speed = 0.0
		head.leap = {}
		head.sprite.play(&"Graze" if i % 3 else &"Idle")
		head.sprite.frame = _rng.randi() % 3
		_face(head, 1 if _rng.randf() < 0.4 else -1)
		_settle(head)


## Alp'in yanına katılır ve onunla koşar. `from` verilirse sürü önce oraya konur (ekranın dışı).
func run_with(player: Player, way: int, from := INF) -> void:
	mode = Mode.RUN
	_player = player
	_way = way
	show()
	for i in _heads.size():
		var head := _heads[i]
		head.gap = (i / float(_heads.size() - 1) - 0.5) * 400.0 + _rng.randf_range(-16.0, 16.0)
		if from != INF:
			head.x = from + head.gap * 0.7
			_settle(head)


## Sürü bu yöne kaçar; ekrandan çıkınca kaybolur.
func bolt(way: int, from := INF) -> void:
	mode = Mode.BOLT
	_way = way
	show()
	for i in _heads.size():
		var head := _heads[i]
		head.gap = _rng.randf_range(0.9, 1.12)
		if from != INF:
			head.x = from - way * i * 46.0
			head.speed = way * bolt_speed
			_settle(head)


func vanish() -> void:
	mode = Mode.GONE
	hide()


func _physics_process(delta: float) -> void:
	if mode == Mode.GONE or GameFeel.is_frozen():
		return
	_time += delta
	var center := get_viewport().get_camera_2d().get_screen_center_position().x
	var nearest := INF
	var is_out := true
	for i in _heads.size():
		var head := _heads[i]
		match mode:
			Mode.GRAZE:
				_wander(head, delta)
			Mode.RUN:
				var goal: float = _player.global_position.x + head.gap + sin(_time * 0.7 + i * 1.9) * 34.0
				head.speed = move_toward(head.speed, clampf(_player.velocity.x + (goal - head.x) * follow, -top_speed, top_speed), 420.0 * delta)
			Mode.BOLT:
				head.speed = move_toward(head.speed, _way * bolt_speed * head.gap, 420.0 * delta)
		_watch_ditch(head)
		head.x += head.speed * delta
		_settle(head, delta)
		_show(head)
		nearest = minf(nearest, absf(head.x - center))
		is_out = is_out and (head.x - center) * _way > 420.0
	if mode == Mode.BOLT and is_out:
		vanish()
	_hoof_left -= delta
	if is_busy() and nearest < 300.0 and _hoof_left <= 0.0:
		_hoof_left = 0.17
		AudioManager.play_at(&"hoof", Vector2(center + signf(_heads[0].x - center) * minf(nearest, 200.0), global_position.y))


func _wander(head: Dictionary, delta: float) -> void:
	head.wait -= delta
	head.speed = move_toward(head.speed, 0.0, 30.0 * delta) if head.wait > 0.0 else head.speed
	if head.wait <= 0.0:
		head.wait = _rng.randf_range(3.0, 8.0)
		head.speed = (1.0 if _rng.randf() < 0.5 else -1.0) * 22.0 if _rng.randf() < 0.45 else 0.0


# Koşan at önündeki hendeği görünce kenarında sıçrar; ineceği yer karşı kenarın ötesidir.
func _watch_ditch(head: Dictionary) -> void:
	if not head.leap.is_empty():
		var way := signf(head.leap.to - head.leap.from)
		if (head.x - head.leap.to) * way >= 0.0:
			head.leap = {}
			if _is_seen(head.x):
				AudioManager.play_at(&"hoof", Vector2(head.x, head.y))
		else:
			head.speed = way * maxf(absf(head.speed), LEAP_SPEED)
		return
	if absf(head.speed) < 120.0:
		return
	var side := signf(head.speed)
	var here := _ground(head.x)
	if _ground(head.x + side * TAKEOFF) - here < DROP:
		return
	var reach := TAKEOFF + 8.0
	while reach < WIDEST:
		if _ground(head.x + side * reach) - here < DROP:
			var to: float = head.x + side * (reach + TAKEOFF)
			head.leap = {from = head.x, to = to, low = here, high = _ground(to), rise = clampf(reach * 0.32, 22.0, 46.0)}
			return
		reach += 8.0


func _is_seen(x: float) -> bool:
	return absf(x - get_viewport().get_camera_2d().get_screen_center_position().x) < 280.0


# Havadayken kavisi izler; yerdeyken çevresindeki en yüksek zemine oturur.
func _settle(head: Dictionary, delta := 0.0) -> void:
	if not head.leap.is_empty():
		var part := clampf((head.x - head.leap.from) / (head.leap.to - head.leap.from), 0.0, 1.0)
		head.part = part
		head.y = lerpf(head.leap.low, head.leap.high, part) - 4.0 * head.leap.rise * part * (1.0 - part)
		head.sprite.global_position = Vector2(head.x, head.y + head.lift)
		return
	var here := _ground(head.x)
	var top := minf(here, minf(_ground(head.x - REACH), _ground(head.x + REACH))) if absf(head.speed) > 120.0 else here
	head.y = top if delta <= 0.0 else move_toward(head.y, top, 150.0 * delta)
	head.sprite.global_position = Vector2(head.x, head.y + head.lift)


func _ground(x: float) -> float:
	var from := Vector2(x, global_position.y - 220.0)
	var hit := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 460), 1))
	return hit.position.y if not hit.is_empty() else global_position.y


func _show(head: Dictionary) -> void:
	var sprite: AnimatedSprite2D = head.sprite
	var speed := absf(head.speed)
	if speed > 6.0:
		_face(head, 1 if head.speed > 0.0 else -1)
	if not head.leap.is_empty():
		sprite.play(&"Jump")
		sprite.pause()
		sprite.frame = clampi(int(head.get("part", 0.0) * sprite.sprite_frames.get_frame_count(&"Jump")), 0, sprite.sprite_frames.get_frame_count(&"Jump") - 1)
		return
	var animation := &"Gallop" if speed > 110.0 else &"Walk" if speed > 6.0 else sprite.animation if sprite.animation in [&"Idle", &"Graze"] else &"Graze"
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)
	sprite.speed_scale = 0.94 + head.size * 0.1


func _face(head: Dictionary, way: int) -> void:
	head.sprite.scale = Vector2(way * head.size, head.size)
