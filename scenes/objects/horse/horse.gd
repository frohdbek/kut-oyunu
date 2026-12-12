class_name Horse
extends Node2D
## Boz At. Kutu koparılmış, bozkırda başıboş otlar; ruh düğümünü çözünce (SpiritSeal → open) alp'i tanır.
## Kazığının yanında bekler, E ile binilir. Alp inince ya da düşünce kazığına döner.
## Bulunduktan sonra alp ıslık çalınca (call_horse) bozkırda (HorseZone) koşup yanına gelir, orada bekler;
## alp uzaklaşırsa kazığına döner.
## needs_seal kapalı atlar (öteki bölgelerdeki kazıklar) yalnızca at bulunmuşsa görünür.

signal freed

enum Mode { WILD, WAITING, RIDDEN, RETURNING, ABSENT, CALLED }

const STEP := 20.0 ## At ile alp arasında binmeye engel olmayan yükselti, px
const GROUND_UP := 112.0
const GROUND_DOWN := 160.0
const FLAG := "at:boz_at" ## Atın bulunduğu; bütün bölgelerdeki kazıklar bunu okur

@export var zone: HorseZone
@export var needs_seal := true ## Açıksa bulunmadan önce ruh düğümüyle bağlı otlar
@export var return_speed := 150.0
@export var call_speed := 230.0 ## Çağrılınca koşusu, px/sn
@export var call_side := 30.0 ## Alp'in ne kadar yanında durur, px
@export var call_reach := 320.0 ## Daha uzaktaysa at ekranın hemen dışından koşarak gelir, px
@export var stray_distance := 640.0 ## Çağrıldığı yerde beklerken alp bu kadar uzaklaşırsa kazığına döner
@export var wild_tint := Color(0.62, 0.66, 0.82, 0.8) ## Kutsuz atın soluk rengi
@export var start_facing := -1

var mode := Mode.ABSENT
var home := Vector2.ZERO
var rider: Player
var _caller: Player
var _hoof_left := 0.0
var _breath_left := 2.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var take: Interactable = $Take


func _ready() -> void:
	add_to_group(&"horses")
	process_priority = 100
	# Karakterler gibi kenar ışığı alır ki gecede seçilsin.
	var paint := ShaderMaterial.new()
	paint.shader = SpriteVisual.SHADER
	sprite.material = paint
	home = global_position
	take.interacted.connect(_on_take)
	reset()


# Dörtnalda atın adımı binenin iniş kalkışıyla aynı karede kalır. Binenin karesi ilerledikten sonra okunur.
func _process(_delta: float) -> void:
	var synced := mode == Mode.RIDDEN and sprite.animation == &"Gallop" and rider.visual.sprite.animation == &"Ride_move"
	sprite.speed_scale = 0.0 if synced or GameFeel.is_frozen() else 1.0
	if synced:
		sprite.frame = rider.visual.sprite.frame


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	match mode:
		Mode.RIDDEN:
			_follow_rider()
		Mode.RETURNING:
			_return_home(delta)
		Mode.CALLED:
			_answer(delta)
		Mode.WAITING:
			_watch_caller()


## Düğüm çözülünce: at kutuna kavuşur, şahlanır ve kazığında beklemeye başlar.
func open(instant := false) -> void:
	if mode not in [Mode.WILD, Mode.ABSENT]:
		return
	GameManager.set_flag(FLAG)
	_wait()
	if not instant:
		sprite.play(&"Rear")
		sprite.animation_finished.connect(_wait, CONNECT_ONE_SHOT)
		AudioManager.play_at(&"seal_untie", global_position)
		freed.emit()


## Islığa gelebilir mi: bulunmuş, boşta ve alp kendi bölgesinin içinde.
func can_answer(player: Player) -> bool:
	return is_free() and visible and mode in [Mode.WAITING, Mode.RETURNING, Mode.CALLED] \
			and zone != null and zone.contains(player.global_position) and zone.contains(global_position)


func summon(player: Player) -> void:
	_caller = player
	mode = Mode.CALLED
	take.enabled = false
	_come_closer()
	AudioManager.play_at(&"horse_neigh", global_position)



# Bozkırın öbür ucundaki at beklenmesin: kendi yönünden, ekranın hemen dışından girer.
func _come_closer() -> void:
	var gap := global_position.x - _caller.global_position.x
	if absf(gap) <= call_reach:
		return
	var left := zone.global_position.x - zone.size.x * 0.5
	var near := Vector2(clampf(_caller.global_position.x + signf(gap) * call_reach, left, left + zone.size.x), _caller.global_position.y)
	near.y = _ground_at(near)
	global_position = near


func is_free() -> bool:
	return GameManager.has_flag(FLAG)


func mount(player: Player) -> void:
	rider = player
	_caller = null
	if randf() < 0.35:
		AudioManager.play_at(&"horse_snort", global_position)
	mode = Mode.RIDDEN
	take.enabled = false
	z_index = player.z_index - 1


## Alp inince ya da düşünce at kazığına döner.
func dismount() -> void:
	rider = null
	z_index = 0
	mode = Mode.RETURNING


## Dinlenince ve dirilince at kazığına döner.
func reset() -> void:
	rider = null
	_caller = null
	global_position = home
	z_index = 0
	if is_free():
		_wait()
	elif needs_seal:
		mode = Mode.WILD
		show()
		take.enabled = false
		sprite.modulate = wild_tint
		sprite.play(&"Graze")
		_face(start_facing)
	else:
		mode = Mode.ABSENT
		hide()
		take.enabled = false


func _wait() -> void:
	mode = Mode.WAITING
	show()
	take.enabled = true
	sprite.modulate = Color.WHITE
	sprite.play(&"Idle")
	_face(start_facing)


func _answer(delta: float) -> void:
	if not is_instance_valid(_caller) or _caller.is_dead() or not zone.contains(_caller.global_position):
		mode = Mode.RETURNING
		return
	var goal := _stand_x()
	var gap := goal - global_position.x
	if absf(gap) < 3.0:
		_wait()
		_face(1 if _caller.global_position.x > global_position.x else -1)
		AudioManager.play_at(&"horse_snort", global_position)
		return
	var step := signf(gap) * minf(call_speed * delta, absf(gap))
	var next := global_position + Vector2(step, 0.0)
	next.y = _ground_at(next)
	global_position = next
	_face(-1 if gap < 0.0 else 1)
	if sprite.animation != &"Gallop":
		sprite.play(&"Gallop")
	_gallop_sound(delta)


## Alp'in ardı; orası yüksekte ya da çukurdaysa önü, o da olmazsa tam yanı. Binmek için aynı düzeyde durmalı.
func _stand_x() -> float:
	var at := _caller.global_position
	for side: int in [-_caller.facing, _caller.facing]:
		if absf(_ground_at(at + Vector2(side * call_side, 0.0)) - at.y) < STEP:
			return at.x + side * call_side
	return at.x


# Çağrıldığı yerde bekleyen at, alp uzaklaşınca kazığına döner.
func _watch_caller() -> void:
	if not is_instance_valid(_caller) or global_position.distance_to(home) < 2.0:
		return
	if _caller.horse == self:
		return
	if _caller.global_position.distance_to(global_position) > stray_distance or not zone.contains(_caller.global_position):
		_caller = null
		take.enabled = false
		mode = Mode.RETURNING


func _follow_rider() -> void:
	global_position = rider.global_position
	_face(rider.facing)
	var animation := &"Idle"
	if not rider.is_on_floor():
		animation = &"Jump"
	elif absf(rider.velocity.x) > 20.0:
		animation = &"Gallop"
	if sprite.animation != animation:
		sprite.play(animation)
	# Dörtnalda arada bir soluk
	if animation == &"Gallop":
		_breath_left -= get_physics_process_delta_time()
		if _breath_left <= 0.0:
			_breath_left = randf_range(2.0, 3.5)
			AudioManager.play_at(&"horse_breath", global_position)


func _return_home(delta: float) -> void:
	var gap := home.x - global_position.x
	if absf(gap) < 2.0:
		global_position = home
		_wait()
		return
	var step := signf(gap) * minf(return_speed * delta, absf(gap))
	var next := global_position + Vector2(step, 0.0)
	next.y = _ground_at(next)
	global_position = next
	_face(-1 if gap < 0.0 else 1)
	if sprite.animation != &"Gallop":
		sprite.play(&"Gallop")
	_gallop_sound(delta)


func _gallop_sound(delta: float) -> void:
	_hoof_left -= delta
	if _hoof_left <= 0.0:
		_hoof_left = 0.32
		AudioManager.play_at(&"hoof", global_position)


# Hendeğin duvarında toprağın içine girmesin diye zemin yukarıdan aranır.
func _ground_at(point: Vector2) -> float:
	var query := PhysicsRayQueryParameters2D.create(point + Vector2(0, -GROUND_UP), point + Vector2(0, GROUND_DOWN), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return hit.position.y if not hit.is_empty() else point.y


func _on_take() -> void:
	if mode == Mode.WAITING and take.player != null:
		take.player.mount_horse(self)


# Resim aynalanmaz, ölçek çevrilir: karakter boyası bölgeyi aynalanmış resimde yanlış okur.
func _face(direction: int) -> void:
	sprite.scale.x = -1.0 if direction < 0 else 1.0
