class_name UluArcura
extends Enemy
## Ulu Arçura: dikenli duvarın önündeki büyük kütük, ormanın eski iyesi. Arçura gibi uzun kollarla vurur;
## uzaktakinin altından kök fırlatır (zıplanır). Ruh kutunu koparırsa kökleri kurur, bir daha fırlatamaz.

@export var root_attack: AttackData
@export var root_cooldown := 3.5
@export var melee_range := 52.0

var has_roots := true

var _root_left := 0.0
var _combo: Array[AttackData] = []


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_root_left -= delta
	super(delta)


func reset() -> void:
	super()
	has_roots = true
	_root_left = 0.0
	visual.modulate = Color.WHITE


func rip_kut(duration: float) -> void:
	super(duration)
	has_roots = false
	visual.modulate = Color(0.8, 0.75, 0.65)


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


func _can_root() -> bool:
	return has_roots and root_attack != null and _root_left <= 0.0
