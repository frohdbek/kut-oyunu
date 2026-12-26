class_name Abirga
extends Enemy
## Abırga: hayat ağacının yılanı. Dalın altına dolanır, kabuk gibi durur; düğümün yeri dalın alt kıyısıdır. Altından
## geçeni görünce gözü açılır, kabuk dökülür, boynunu geri çekip alttaki dala vurur. Hedefini vuruştan önce kilitler:
## yana çekilen kurtulur. Vuran baş bir süre aşağıda kalır, kılıç o zaman yetişir.
## Üstündeki dalda, iki yanında duranı kuyruğu karşılar: kuyruk dalın önünden yükselir, titrer, bakılan yana boylu boyunca
## çarpar; zıplanır, takla ya da kalkanla karşılanır. Kuyruk yukarıdayken kılıç ona değer.

@export var reach := 160.0 ## Boynun en uzun erişimi, px
@export var side_reach := 104.0 ## Altında, iki yanda bu kadar uzağı görür
@export var lock_time := 0.3 ## Vuruşa bu kadar kala nişan donar, sn
@export var lash_attack: AttackData ## Dalın üstündekine kuyruk
@export var lash_reach := 128.0 ## Üstte, iki yanda bu kadar uzağı görür
@export var coil: Texture2D
@export var skin: Texture2D

const REST := Vector2(16, 26)
const PIECES := 18
const TAIL_PIECES := 14
const TAIL_HIDDEN := Vector2(0, 10) ## Kuyruk dalın altında dururken

var head := REST ## Başın düğüme göre yeri

var _aim := Vector2.ZERO
var _time := 0.0
var _shed := 0.0
var _surface := 0.0 ## Üstündeki dalın yüzü, düğüme göre; 0 ise üstü yok
var _tail_tip := TAIL_HIDDEN
var _tail_side := 1 ## Kuyruğun ineceği yan
var _lash_combo: Array[AttackData] = []

@onready var body: Line2D = $Body
@onready var tail: Line2D = $Tail
@onready var coils: Sprite2D = $Coils


func _ready() -> void:
	super()
	body.texture = skin
	coils.texture = coil
	tail.texture = skin
	_lash_combo = [lash_attack]


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if target == null:
		target = get_tree().get_first_node_in_group(&"player")
	_time += delta
	_cooldown_left -= delta
	_poise_reset_left -= delta
	if _poise_reset_left <= 0.0:
		_poise_left = stats.poise
	if _surface == 0.0:
		_find_surface()
	velocity = Vector2.ZERO
	state_machine.physics_update(delta)
	global_position = _spawn_position
	_move_head(delta)
	_move_tail(delta)
	_place()


func reset() -> void:
	super()
	head = Vector2(REST.x * facing, REST.y)
	_aim = head
	_tail_tip = TAIL_HIDDEN
	if is_node_ready():
		_place()


## Hedef altında ve boynun yettiği yerde mi? Yalnızca yere basan alp'e saldırır.
func can_sense_target(distance: float) -> bool:
	if target == null or target.is_dead():
		return false
	if is_target_above():
		return true
	var offset := target.hurtbox.global_position - global_position
	return offset.y > 40.0 and absf(offset.x) <= minf(distance, side_reach) and offset.length() <= reach + 12.0


## Hedef, yılanın dolandığı dalın üstünde ve kuyruğun yettiği yerde mi?
func is_target_above() -> bool:
	if _surface == 0.0 or target == null or target.is_dead():
		return false
	var offset := target.global_position - global_position
	return absf(offset.x) <= lash_reach and offset.y > _surface - 40.0 and offset.y < _surface + 12.0


func current_combo() -> Array[AttackData]:
	return _lash_combo if is_target_above() else stats.combo


## Kuyruk dalın üstünde mi? O sırada vurulacak yer odur.
func is_tail_out() -> bool:
	return _surface != 0.0 and _tail_tip.y < _surface + 4.0


func can_attack() -> bool:
	return target != null and target.is_on_floor() and super()


func is_in_attack_position(_range_ratio: float) -> bool:
	return is_target_above() or (can_sense_target(side_reach) and _has_line_of_sight())


func is_facing_target() -> bool:
	return true


func face_target() -> void:
	if target != null and absf(target.global_position.x - global_position.x) > 6.0:
		facing = 1 if target.global_position.x > global_position.x else -1


func _move_head(delta: float) -> void:
	var calm := Vector2(REST.x * facing, REST.y)
	match state_machine.current.name:
		&"Idle":
			head = head.lerp(calm + Vector2(0, sin(_time * 1.1)), 1.0 - exp(-5.0 * delta))
		&"Chase", &"Hurt":
			face_target()
			var watch := Vector2(34.0 * facing + sin(_time * 1.7) * 8.0, 46.0 + sin(_time * 2.3) * 4.0)
			head = head.lerp(watch, 1.0 - exp(-4.0 * delta))
		&"Attack":
			_strike_path(delta)
		&"Stunned", &"Dead":
			head = head.lerp(Vector2(sin(_time * 1.5) * 4.0 + 6.0 * facing, _drop()), 1.0 - exp(-7.0 * delta))


## Dalın kalınlığını bir kez ölçer.
func _find_surface() -> void:
	var from := global_position + Vector2(0, -72)
	var hit := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, global_position, 1))
	if not hit.is_empty() and hit.normal.y < -0.5:
		_surface = hit.position.y - global_position.y


func _is_lashing() -> bool:
	return hitbox.phase != Hitbox.Phase.IDLE and hitbox.attack == lash_attack


## Yukarıda biri varken kuyruk dalın önünden çıkıp salınır; vuracağı yanın tersine gerilir, sonra boylu boyunca iner.
func _move_tail(delta: float) -> void:
	var goal := TAIL_HIDDEN
	var speed := 5.0
	var top := Vector2(0, _surface)
	match state_machine.current.name:
		&"Chase", &"Hurt":
			if is_target_above():
				_tail_side = 1 if target.global_position.x > global_position.x else -1
				goal = top + Vector2(sin(_time * 2.1) * 16.0, -44.0 + sin(_time * 3.4) * 4.0)
		&"Stunned", &"Dead":
			if is_tail_out():
				goal = top + Vector2(54.0 * _tail_side, -5.0)
		&"Attack":
			if _is_lashing():
				match hitbox.phase:
					Hitbox.Phase.WINDUP:
						if hitbox.windup_left() > lock_time:
							_tail_side = 1 if target.global_position.x > global_position.x else -1
						goal = top + Vector2(-46.0 * _tail_side, -74.0) + _shiver() * 2.0
						speed = 7.0
						hitbox.position = Vector2(lash_attack.offset.x * _tail_side, _surface + lash_attack.offset.y)
					Hitbox.Phase.ACTIVE:
						var t := minf(hitbox.progress() * 2.4, 1.0)
						var angle := lerpf(-2.13, -0.04, t) # Tepeden yere yay
						_tail_tip = top + Vector2(cos(angle) * _tail_side, sin(angle)) * lerpf(88.0, 126.0, t) + Vector2(0, -3)
						return
					Hitbox.Phase.RECOVERY:
						goal = _tail_tip if hitbox.progress() < 0.65 else top + Vector2(20.0 * _tail_side, -34.0)
						speed = 6.0
	_tail_tip = _tail_tip.lerp(goal, 1.0 - exp(-speed * delta))


## Hazırlıkta geri çekilir, vuruşta kilitli noktaya fırlar, toparlanmada önce orada kalır.
func _strike_path(delta: float) -> void:
	if _is_lashing():
		head = head.lerp(Vector2(REST.x * _tail_side, REST.y + 6.0) + _shiver(), 1.0 - exp(-6.0 * delta))
		return
	match hitbox.phase:
		Hitbox.Phase.WINDUP:
			if hitbox.windup_left() > lock_time or _aim == Vector2.ZERO:
				var way := target.hurtbox.global_position + Vector2(0, 2) - global_position
				_aim = way.limit_length(reach)
				facing = 1 if way.x >= 0.0 else -1
			var back := Vector2(-20.0 * facing, 24.0) + _shiver()
			head = head.lerp(back, 1.0 - exp(-6.0 * delta))
			_shed -= delta
			if _shed <= 0.0: # Kabuk dökülür: başını kaldırmayan da görsün
				_shed = 0.14
				GameFeel.puff(get_parent(), global_position + Vector2(randf_range(-20, 20), 8), facing, 1, 0.5)
		Hitbox.Phase.ACTIVE:
			head = head.lerp(_aim - Vector2(20.0 * facing, 0), minf(hitbox.progress() * 1.6 + 0.2, 1.0))
		Hitbox.Phase.RECOVERY:
			if hitbox.progress() > 0.6:
				head = head.lerp(Vector2(30.0 * facing, 44.0), 1.0 - exp(-5.0 * delta))


func _shiver() -> Vector2:
	return Vector2(sin(_time * 40.0), cos(_time * 33.0)) * (0.8 if hitbox.windup_left() < lock_time else 0.0)


## Sersem baş alttaki dala yakın sarkar ki kılıç yetişsin.
func _drop() -> float:
	var hit := get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(
			global_position + Vector2(0, 6), global_position + Vector2(0, reach + 24.0), 1))
	return (hit.position.y - global_position.y - 26.0) if not hit.is_empty() else reach * 0.8


func _place() -> void:
	(visual as AbirgaVisual).home = head
	visual.position = head
	hurtbox.position = head + Vector2(6 * facing, 0)
	if is_tail_out(): # Yerdeki kuyruk boyunca, havadaki kuyruğun dibinde
		hurtbox.position = Vector2(clampf(_tail_tip.x * 0.6, -60.0, 60.0), _surface - 14.0)
	if hitbox.phase != Hitbox.Phase.IDLE and not _is_lashing():
		hitbox.position = head + Vector2(hitbox.attack.offset.x * facing, hitbox.attack.offset.y)
	# Boyun: dalın altından çıkar, başın ensesine arkadan girer; bükümü boşta kalan boyu kadardır.
	var root := Vector2(-10.0 * facing, 2.0)
	var slack := clampf(1.0 - root.distance_to(head) / reach, 0.0, 1.0)
	var first := root + Vector2(-26.0 * facing * slack, 30.0 + 26.0 * slack)
	var last := head + Vector2(-(18.0 + 22.0 * slack) * facing, 4.0 * slack)
	var points := PackedVector2Array()
	for i in PIECES + 1:
		var t := i / float(PIECES)
		var at := root.bezier_interpolate(first, last, head, t)
		at.x += sin(t * 7.0 - _time * 2.6) * 2.4 * sin(t * PI)
		points.append(at)
	body.points = points
	_place_tail()
	body.modulate = Color(visual.tint, 1.0 - visual.dissolve)
	coils.modulate = body.modulate
	coils.flip_h = facing < 0
	visual.rotation = _tilt()
	visual.set_facing(facing)
	visual.show_attack(hitbox)


func _place_tail() -> void:
	tail.visible = _tail_tip.y < _surface + 24.0 and _surface != 0.0
	(visual as AbirgaVisual).glint_at = _tail_tip if _is_lashing() else Vector2.INF
	if not tail.visible:
		return
	var root := Vector2(-6.0 * _tail_side, 6.0)
	var lies := clampf((_tail_tip.y - _surface + 30.0) / 26.0, 0.0, 1.0) # Yere yattıkça dalın yüzünü izler
	var first := Vector2(root.x, _surface - 34.0 + 6.0 * lies)
	var last := _tail_tip + (Vector2(-14.0 * signf(_tail_tip.x), 26.0)).lerp(Vector2(-60.0 * _tail_side, -2.0), lies)
	var points := PackedVector2Array()
	for i in TAIL_PIECES + 1:
		var t := i / float(TAIL_PIECES)
		var at := root.bezier_interpolate(first, last, _tail_tip, t)
		at.x += sin(t * 6.0 - _time * 5.0) * 2.0 * t * (1.0 - lies)
		points.append(at)
	tail.points = points
	tail.modulate = body.modulate


func _tilt() -> float:
	if state_machine.current.name in [&"Stunned", &"Dead"]:
		return 0.7 * facing
	if hitbox.phase == Hitbox.Phase.IDLE:
		return 0.25 * facing
	var way := _aim - head if hitbox.phase == Hitbox.Phase.WINDUP else _aim - Vector2(-10.0 * facing, 2.0)
	return clampf(atan2(way.y, absf(way.x)), -0.3, 0.7) * facing
