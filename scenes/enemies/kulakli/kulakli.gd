class_name Kulakli
extends Enemy
## Yerin dibinin kulaklı devi (Ögel M1 s. 540, 544–545): gözüyle değil kulağıyla bekler ve avlanır.
## Dinlerken yürüyen alp'i duymaz; koşan, takla atan, vuran ya da kımız içen alp'i uzaktan duyar
## ve sesin geldiği yerde bir halka belirir (kör Tepegöz'ün ses halkası). Ruh sessizdir.
## Uyanınca da alp'i değil son duyduğu yeri bilir (`heard_at`): uzaktaki sese körlemesine atılır, sessizce kenara
## çekileni ıskalar, duvara toslarsa sersemler. Yakınındaki sese tokmağıyla yeri döver: dalga alçaktır, zıplanır.

const NOISY_STATES: Array[StringName] = [
	&"Sprint", &"Roll", &"LightAttack", &"HeavyAttack", &"AirAttack", &"SpecialAttack", &"Execute", &"Heal", &"Cast",
]

@export var hearing_range := 300.0 ## Sesi duyduğu en uzak yatay mesafe
@export var touch_range := 30.0 ## Bu kadar yakına gelen sessiz alp'i de sezer
@export var awake_range := 62.0 ## Uyanıkken sessizi bu yakınlıkta sezer (soluğunu duyar)
@export var charge_attack: AttackData ## Sese doğru atılma
@export var charge_near := 60.0 ## Bundan yakındaki sese atılmaz, yeri döver
@export var charge_range := 200.0
@export var wall_stun := 1.6
@export var noise_ring: PackedScene = preload("res://scenes/bosses/tepegoz/noise_ring.tscn")

var heard_at := Vector2.INF ## Son duyduğu yer
var silence := 0.0 ## Son sesten beri geçen süre, sn
var _ring_left := 0.0
var _combo: Array[AttackData] = []


func reset() -> void:
	heard_at = Vector2.INF
	silence = 0.0
	super()


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_ring_left -= delta
		if state_machine.current.name != &"Idle":
			_listen(delta)
	super(delta)


func notice_target() -> void:
	heard_at = target.global_position
	silence = 0.0
	super()


func can_sense_target(distance: float) -> bool:
	if state_machine.current == null or state_machine.current.name != &"Idle":
		return super(distance)
	return hears_target()


## Dinlerken: sessiz alp ancak dibine gelince, sesli alp duyma menzilinde sezilir.
func hears_target() -> bool:
	if not super.can_sense_target(hearing_range):
		return false
	if super.can_sense_target(touch_range):
		return true
	if is_target_noisy():
		_show_ring()
		return true
	return false


func is_target_noisy() -> bool:
	return target.state_machine.current.name in NOISY_STATES


func _listen(delta: float) -> void:
	silence += delta
	if target == null or target.is_dead() or not super.can_sense_target(hearing_range):
		return
	if is_target_noisy():
		_show_ring()
	elif not super.can_sense_target(awake_range):
		return
	heard_at = target.global_position
	silence = 0.0


func _show_ring() -> void:
	if _ring_left > 0.0:
		return
	_ring_left = 0.45
	var ring: Node2D = noise_ring.instantiate()
	ring.position = target.global_position - get_parent().global_position
	get_parent().add_child(ring)


func heard_gap() -> float:
	return absf(heard_at.x - global_position.x) if heard_at != Vector2.INF else INF


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if _cooldown_left > 0.0 or heard_at == Vector2.INF or not is_facing_target() or heard_gap() > charge_range:
		return false
	_combo = stats.combo
	if heard_gap() > charge_near:
		_combo = [charge_attack]
	return true


func is_facing_target() -> bool:
	if heard_at == Vector2.INF or state_machine.current.name == &"Idle":
		return super()
	return (heard_at.x - global_position.x) * facing > -4.0


func has_ground_ahead(reach: float) -> bool:
	var from := global_position + Vector2(facing * reach, -4)
	return not get_world_2d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 14), collision_mask)).is_empty()
