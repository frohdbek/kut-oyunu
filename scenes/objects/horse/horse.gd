class_name Horse
extends Node2D
## Boz At. Kutu koparılmış, bozkırda başıboş otlar; ruh düğümünü çözünce (SpiritSeal → open) alp'i tanır.
## Kazığının yanında bekler, E ile binilir. Alp inince ya da düşünce kazığına döner.
## needs_seal kapalı atlar (öteki bölgelerdeki kazıklar) yalnızca at bulunmuşsa görünür.

signal freed

enum Mode { WILD, WAITING, RIDDEN, RETURNING, ABSENT }

const FLAG := "at:boz_at" ## Atın bulunduğu; bütün bölgelerdeki kazıklar bunu okur

@export var zone: HorseZone
@export var needs_seal := true ## Açıksa bulunmadan önce ruh düğümüyle bağlı otlar
@export var return_speed := 150.0
@export var wild_tint := Color(0.62, 0.66, 0.82, 0.8) ## Kutsuz atın soluk rengi
@export var start_facing := -1

var mode := Mode.ABSENT
var home := Vector2.ZERO
var rider: Player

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


func is_free() -> bool:
	return GameManager.has_flag(FLAG)


func mount(player: Player) -> void:
	rider = player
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


func _ground_at(point: Vector2) -> float:
	var query := PhysicsRayQueryParameters2D.create(point + Vector2(0, -32), point + Vector2(0, 64), 1)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return hit.position.y if not hit.is_empty() else point.y


func _on_take() -> void:
	if mode == Mode.WAITING and take.player != null:
		take.player.mount_horse(self)


# Resim aynalanmaz, ölçek çevrilir: karakter boyası bölgeyi aynalanmış resimde yanlış okur.
func _face(direction: int) -> void:
	sprite.scale.x = -1.0 if direction < 0 else 1.0
