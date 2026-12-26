class_name Horse
extends Node2D
## Boz At. Kutu koparılmış, bozkırda başıboş otlar; ruh düğümünü çözünce (SpiritSeal → open) alp'i tanır.
## E ile binilir. Alp inince ya da düşünce olduğu yerde kalır, bekler, sıkılınca otlar.
## Bulunduktan sonra alp ıslık çalınca (call_horse) bozkırda (HorseZone) koşup yanına gelir.
## needs_seal kapalı atlar (öteki bozkırlar) bölüme girince görünmez; ıslığa ya da kazık yoluna gelir.

signal freed

enum Mode { WILD, WAITING, RIDDEN, ABSENT, CALLED, LED }

const STEP := 20.0 ## At ile alp arasında binmeye engel olmayan yükselti, px
const GROUND_UP := 112.0
const GROUND_DOWN := 160.0
const GAITS: Array[StringName] = [&"Walk", &"Trot", &"Gallop"] ## Binenin "Ride_move" karesiyle eş giden adımlar
const FLAG := "at:boz_at" ## Atın bulunduğu; bütün bölgelerdeki kazıklar bunu okur

@export var zone: HorseZone
@export var needs_seal := true ## Açıksa bulunmadan önce ruh düğümüyle bağlı otlar
@export var trot_speed := 60.0 ## Bu hızın üstünde tırısa, gallop_speed üstünde dörtnala kalkar, px/sn
@export var gallop_speed := 150.0
@export var graze_after := 7.0 ## Bekleyen at bu kadar sonra otlamaya başlar, sn
@export var leave_time := 0.7 ## Bozkırın dışında bırakılan atın gözden kaybolma süresi, sn
@export var call_speed := 230.0 ## Çağrılınca koşusu, px/sn
@export var call_side := 26.0 ## Alp'in ne kadar yanında durur, px
@export var call_reach := 320.0 ## Daha uzaktaysa at ekranın hemen dışından koşarak gelir, px
@export var wild_tint := Color(0.62, 0.66, 0.82, 0.8) ## Kutsuz atın soluk rengi
@export var start_facing := -1
@export var flag := FLAG ## Bulunduğunu tutan kayıt; gün batımında at henüz yalnızca o akşamın atıdır (`GunBatimi`)

var mode := Mode.ABSENT
var home := Vector2.ZERO
var rider: Player
var _caller: Player
var is_bucking := false ## Binicisini atmaya çalışıyor: karesini `AtAlistirma` verir
var _goal_x := 0.0 ## Kendi başına gittiği yer (lead)
var _lead_speed := 0.0
var _after_lead := Callable()
var _hoof_left := 0.0
var _waited := 0.0
var _last_speed := 0.0
var _breath_left := 2.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var take: Interactable = $Take


func _ready() -> void:
	add_to_group(&"horses")
	process_priority = 100
	process_physics_priority = 100 # Alp yürüdükten sonra: at bir kare geride kalmasın
	# Karakterler gibi kenar ışığı alır ki gecede seçilsin.
	var paint := ShaderMaterial.new()
	paint.shader = SpriteVisual.SHADER
	sprite.material = paint
	home = global_position
	take.interacted.connect(_on_take)
	_start()


# Dörtnalda atın adımı binenin iniş kalkışıyla aynı karede kalır. Binenin karesi ilerledikten sonra okunur.
func _process(_delta: float) -> void:
	var synced := mode == Mode.RIDDEN and sprite.animation in GAITS and rider.visual.sprite.animation == &"Ride_move"
	sprite.speed_scale = 0.0 if synced or sprite.animation == &"Jump" or GameFeel.is_frozen() else 1.0
	if synced:
		sprite.frame = rider.visual.sprite.frame


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	match mode:
		Mode.RIDDEN:
			_follow_rider()
		Mode.CALLED:
			_answer(delta)
		Mode.WAITING:
			_rest(delta)
		Mode.LED:
			_run_lead(delta)


## Düğüm çözülünce: at kutuna kavuşur, şahlanır ve kazığında beklemeye başlar.
func open(instant := false) -> void:
	if mode not in [Mode.WILD, Mode.ABSENT]:
		return
	accept()
	if not instant:
		_rear()
		AudioManager.play_at(&"seal_untie", global_position)
		freed.emit()


## Alp'i kabul eder: kayda geçer ve beklemeye başlar.
func accept() -> void:
	GameManager.set_flag(flag)
	_wait()


## Islığa gelebilir mi: bulunmuş, boşta ve alp kendi bölgesinin içinde.
func can_answer(player: Player) -> bool:
	return is_free() and mode in [Mode.WAITING, Mode.CALLED, Mode.ABSENT] \
			and zone != null and zone.contains(player.global_position)


func summon(player: Player) -> void:
	_caller = player
	if mode == Mode.ABSENT:
		global_position = Vector2(player.global_position.x - player.facing * call_reach * 2.0, player.global_position.y)
	mode = Mode.CALLED
	take.enabled = false
	show()
	modulate.a = 1.0
	sprite.modulate = Color.WHITE
	_come_closer()
	AudioManager.play_at(&"horse_neigh", global_position)


# Bozkırın öbür ucundaki at beklenmesin: kendi yönünden, ekranın hemen dışından girer.
func _come_closer() -> void:
	var gap := global_position.x - _caller.global_position.x
	var left := zone.global_position.x - zone.size.x * 0.5
	if absf(gap) > call_reach or not zone.contains(global_position):
		var side := signf(gap) if not is_zero_approx(gap) else 1.0
		var at := _caller.global_position.x + side * call_reach
		if at < left or at > left + zone.size.x: # O yanda bozkır bitiyor: öbür yandan gelir
			at = _caller.global_position.x - side * call_reach
		global_position = Vector2(clampf(at, left, left + zone.size.x), _caller.global_position.y)
	global_position.y = _ground_at(global_position)


## At kendi başına verilen yere gider (ürküp kaçma, çekilme); varınca `after` çağrılır.
func lead(goal_x: float, speed: float, after: Callable) -> void:
	mode = Mode.LED
	take.enabled = false
	_goal_x = goal_x
	_lead_speed = speed
	_after_lead = after


func _run_lead(delta: float) -> void:
	var gap := _goal_x - global_position.x
	if absf(gap) < 2.0:
		_after_lead.call()
		return
	var next := global_position + Vector2(signf(gap) * minf(_lead_speed * delta, absf(gap)), 0.0)
	next.y = _ground_at(next)
	global_position = next
	_face(-1 if gap < 0.0 else 1)
	_show(_gait(_lead_speed))
	_gallop_sound(delta)


## Kutsuz at olduğu yerde otlamaya döner.
func settle_wild() -> void:
	mode = Mode.WILD
	sprite.play(&"Graze")


## Bir daha gelmemek üzere gözden kaybolur (Gözcü Sırtı'nın sonu).
func leave() -> void:
	mode = Mode.ABSENT
	zone = null
	hide()


func is_free() -> bool:
	return GameManager.has_flag(flag)


func mount(player: Player) -> void:
	rider = player
	_caller = null
	if randf() < 0.35:
		AudioManager.play_at(&"horse_snort", global_position)
	mode = Mode.RIDDEN
	take.enabled = false
	_draw_under_rider()


## At ile binicisi tek katmandır: at çizim sırasında alp'in hemen gerisine girer, araya hiçbir şey giremez.
func _draw_under_rider() -> void:
	z_index = rider.z_index
	if rider.get_parent() == get_parent():
		var at := rider.get_index()
		get_parent().move_child.call_deferred(self, at - 1 if get_index() < at else at)


## Alp inince ya da düşünce at olduğu yerde kalır. Bozkırın dışında (kuyunun dibinde) kalırsa kaybolur, ıslıkla gelir.
func dismount() -> void:
	if rider != null:
		global_position = rider.global_position
	rider = null
	if not is_inside_tree():
		return
	if zone != null and not zone.contains(global_position):
		mode = Mode.ABSENT
		take.enabled = false
		create_tween().tween_property(self, "modulate:a", 0.0, leave_time)
		return
	global_position.y = _ground_at(global_position)
	_wait()


## Binicisi vurulan at şahlanır ama kaçmaz.
func startle() -> void:
	if mode == Mode.WAITING:
		_rear()


func _rear() -> void:
	_waited = 0.0
	sprite.play(&"Rear")
	if not sprite.animation_finished.is_connected(_calm):
		sprite.animation_finished.connect(_calm, CONNECT_ONE_SHOT)


func _calm() -> void:
	if mode == Mode.WAITING:
		sprite.play(&"Idle")


## Dinlenince ve dirilince at bırakıldığı yerde bekler.
func reset() -> void:
	if mode == Mode.CALLED:
		_wait()


func _start() -> void:
	global_position = home
	if is_free() and needs_seal:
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
	_waited = 0.0
	show()
	modulate.a = 1.0
	take.enabled = true
	sprite.modulate = Color.WHITE
	sprite.play(&"Idle")


func _answer(delta: float) -> void:
	if not is_instance_valid(_caller) or _caller.is_dead() or not zone.contains(_caller.global_position):
		_wait()
		return
	var goal := _stand_x()
	var gap := goal - global_position.x
	if absf(gap) < 3.0:
		_wait()
		_face(1 if _caller.global_position.x > global_position.x else -1)
		AudioManager.play_at(&"horse_snort", global_position)
		return
	# Yaklaşınca dörtnaldan tırısa, sonra yürüyüşe iner
	var speed := minf(call_speed, 40.0 + absf(gap) * 2.4)
	var next := global_position + Vector2(signf(gap) * minf(speed * delta, absf(gap)), 0.0)
	next.y = _ground_at(next)
	global_position = next
	_face(-1 if gap < 0.0 else 1)
	_show(_gait(speed))
	_gallop_sound(delta)


## Alp'in ardı; orası yüksekte ya da çukurdaysa önü, o da olmazsa tam yanı. Binmek için aynı düzeyde durmalı.
func _stand_x() -> float:
	var at := _caller.global_position
	for side: int in [-_caller.facing, _caller.facing]:
		if absf(_ground_at(at + Vector2(side * call_side, 0.0)) - at.y) < STEP:
			return at.x + side * call_side
	return at.x


# Beklerken bir süre sonra başını indirip otlar.
func _rest(delta: float) -> void:
	_waited += delta
	if _waited > graze_after and sprite.animation == &"Idle":
		_show(&"Graze")


func _gait(speed: float) -> StringName:
	return GAITS[2 if speed > gallop_speed else 1 if speed > trot_speed else 0]


func _show(animation: StringName) -> void:
	if sprite.animation != animation:
		sprite.play(animation)


func _follow_rider() -> void:
	global_position = rider.global_position
	_face(rider.facing)
	if is_bucking:
		return
	var speed := absf(rider.velocity.x)
	var animation := &"Idle"
	if not rider.is_on_floor():
		animation = &"Jump"
	elif speed < _last_speed - 0.5 and speed > trot_speed: # Dizgin çekilince ayaklarını diker
		animation = &"Halt"
	elif speed > 12.0:
		animation = _gait(speed)
	_last_speed = speed
	_show(animation)
	if animation == &"Jump":
		sprite.frame = 0 if rider.velocity.y < -110.0 else 1 if rider.velocity.y < 110.0 else 2
	# Dörtnalda arada bir soluk
	if animation == &"Gallop":
		_breath_left -= get_physics_process_delta_time()
		if _breath_left <= 0.0:
			_breath_left = randf_range(2.0, 3.5)
			AudioManager.play_at(&"horse_breath", global_position)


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
