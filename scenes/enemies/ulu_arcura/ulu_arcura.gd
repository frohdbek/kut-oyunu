class_name UluArcura
extends Enemy
## Ulu Arçura (OT-19): ormanın kızıl yapraklı, kambur eski iyesi. Yumruklarıyla biçer ve ezer; uzaktakinin altından
## ve iki yanından kök fırlatır; toprağa gömülüp alp'in altından çıkar (Burrow). Kalın kabuğu kılıcı yarı yarıya tutar.
## Ruh kutunu koparınca göğsündeki kor yürek açılır: bir süre kabuk tutmaz, kökler kurur, gömülemez.

signal yielded ## Canı arenanın payına indi: ölmez, diz çöker

@export var root_attack: AttackData
@export var erupt_attack: AttackData
@export var root_cooldown := 5.0
@export var root_spread := 46.0 ## Yandaki köklerin ortadakinden uzaklığı, px
@export var burrow_cooldown := 9.0
@export var burrow_reach := 260.0 ## Doğduğu yerden en çok bu kadar uzakta çıkar, px
@export var burrow_speed := 190.0
@export var melee_range := 84.0
@export_range(0.0, 1.0) var bark_ratio := 0.5 ## Kabuk kılıcın bu kadarını geçirir
@export var open_time := 7.0 ## Kor yüreğin açık kaldığı süre, sn

var has_roots: bool:
	get:
		return _open_left <= 0.0

var _arena: BossArena
var _floor_ratio := 0.0 ## Canı tam canın bu payından aşağı inmez
var _has_yielded := false

var _open_left := 0.0
var _root_left := 0.0
var _burrow_left := 3.0
var _combo: Array[AttackData] = []


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_root_left -= delta
		_burrow_left -= delta
		_open_left -= delta
		visual.modulate = Color.WHITE if has_roots else Color(1.18, 0.95, 0.85)
		if state_machine.current.name == &"Chase" and _burrow_left <= 0.0 and has_roots and can_sense_target(stats.attack_range + 60.0):
			_burrow_left = burrow_cooldown
			state_machine.transition_to(&"Burrow")
	super(delta)


## Yelbegen'in arenasında dövüşülür: savaş başlayana kadar bekler, canı `ratio` payına inince çöker.
func keep(arena: BossArena, ratio: float) -> void:
	_arena = arena
	_floor_ratio = ratio
	if not is_node_ready():
		await ready
	if health_bar != null:
		health_bar.queue_free() # Canı arenanın barında
		health_bar = null


func is_waiting() -> bool:
	return _arena != null and not _arena.is_fighting


func wake() -> void:
	notice_target()


func notice_target() -> void:
	if not is_waiting():
		super()


## Yelbegen inmeden önce: diz çökmüş, kıpırdamadan yukarıyı bekler.
func face_down() -> void:
	velocity = Vector2.ZERO
	hitbox.cancel()
	stun_time = 60.0
	state_machine.transition_to(&"Stunned")
	visual.tint = Color(0.82, 0.8, 0.86) # Altın açıklık rengi değil: gölge düşüyor
	set_physics_process(false)


func reset() -> void:
	super()
	_has_yielded = false
	_open_left = 0.0
	_root_left = 0.0
	_burrow_left = 3.0


func is_buried() -> bool:
	return state_machine.current.name == &"Burrow" and state_machine.current.is_under


func blocks_body() -> bool:
	return super() and state_machine.current.name != &"Burrow"


func can_be_ripped() -> bool:
	return super() and not is_buried() and not is_waiting() and not _has_yielded


func rip_kut(duration: float) -> void:
	super(duration)
	_open_left = open_time


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if not super():
		return false
	if _can_root() and not can_sense_target(melee_range):
		_combo = [root_attack]
		_root_left = root_cooldown
	else:
		_combo = stats.combo
	return true


func is_in_attack_position(range_ratio: float) -> bool:
	return can_sense_target((stats.attack_range if _can_root() else melee_range) * range_ratio)


## Biri hedefin altından, ikisi yanlarından: geri çekilmek değil zıplamak kurtarır.
func shoot(attack: AttackData) -> void:
	for side: float in [0.0, -1.0, 1.0]:
		var spike: RootSpike = attack.projectile.instantiate()
		spike.seeks_target = false
		spike.position = Vector2(target.position.x + side * root_spread, position.y)
		get_parent().add_child(spike)
		spike.launch(attack, Vector2.RIGHT)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	if is_buried() or is_waiting() or _has_yielded:
		return Hurtbox.Result.IGNORED
	if has_roots and state_machine.current.name != &"Stunned":
		hit.damage *= bark_ratio
		hit.is_glancing = true
	if _arena == null:
		return super(hit)
	var scale := hit.critical_multiplier if state_machine.current.name == &"Stunned" else 1.0
	hit.damage = minf(hit.damage, maxf(health.current - health.max_health * _floor_ratio, 0.0) / maxf(scale, 1.0))
	var result := super(hit)
	if health.current <= health.max_health * _floor_ratio + 0.5:
		_has_yielded = true
		yielded.emit()
	return result


func _can_root() -> bool:
	return has_roots and root_attack != null and _root_left <= 0.0
