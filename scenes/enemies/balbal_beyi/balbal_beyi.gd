class_name BalbalBeyi
extends Enemy
## Gizli mezar salonunun beyi: hanın ilk öldürdüğü bey, balbalların başı. Kara Gölge gibi döğüşür,
## canı eşiklere inince yere vurur ve odadaki uyuyan balbalları (SleepingBalbal) uyandırır.
## Bir kez yenilir: kayda geçer, bir daha doğmaz; ödülleri (needs_flag) o an belirir.

@export var call_attack: AttackData ## Yere vuruş; vurduğu an balballar uyanır
@export var call_at: PackedFloat32Array = [0.66, 0.33] ## Can oranı bu eşiklere inince çağırır
@export var defeat_id := "balbal_beyi"

var _calls_done := 0
var _called := false
var _combo: Array[AttackData] = []


func _physics_process(delta: float) -> void:
	super(delta)
	if hitbox.attack == call_attack and hitbox.phase == Hitbox.Phase.ACTIVE:
		if not _called:
			_called = true
			_wake_balbals()
	else:
		_called = false


func defeat_flag() -> String:
	return "%s:%s" % [owner.scene_file_path if owner != null else "", defeat_id]


func reset() -> void:
	if GameManager.has_flag(defeat_flag()):
		_vanish()
		return
	super()
	_calls_done = 0
	_combo = []
	for balbal: SleepingBalbal in _balbals():
		balbal.reset()


func die() -> void:
	super()
	GameManager.set_flag(defeat_flag())
	for balbal: SleepingBalbal in _balbals():
		if balbal.risen != null and is_instance_valid(balbal.risen) and not balbal.risen.is_dead():
			balbal.risen.die()


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if not super():
		return false
	if _calls_done < call_at.size() and health.current <= health.max_health * call_at[_calls_done]:
		_calls_done += 1
		_combo = [call_attack]
	else:
		_combo = stats.combo
	return true


func _balbals() -> Array[Node]:
	return get_tree().get_nodes_in_group(&"sleeping_balbals")


## Yalnızca hedefe yakın, uyanabilecek iki balbal kalkar.
func _wake_balbals() -> void:
	var sleepers := _balbals().filter(func(b: SleepingBalbal) -> bool: return not b.is_calm and b.risen == null)
	sleepers.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return a.global_position.distance_to(global_position) < b.global_position.distance_to(global_position))
	for balbal: SleepingBalbal in sleepers.slice(0, 2):
		balbal.awaken()


## Yenilmiş bey: görünmez, çarpışmaz, düşman sayılmaz.
func _vanish() -> void:
	remove_from_group(&"enemies")
	hide()
	set_physics_process(false)
	process_mode = Node.PROCESS_MODE_DISABLED
	$CollisionShape2D.set_deferred(&"disabled", true)
