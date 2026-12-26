class_name GokDilli
extends Enemy
## Gök Dilli: Erlik'in kapıcısı. Dilini ok gibi fırlatır (parry edilir), değdiğini önüne çeker ve demir yumruğunu indirir;
## değmezse yumruk gelmez. Ya da dilini başının üstünden savurup yere serer: alçaktır, zıplanır (parry edilmez).
## Dil yerde yatarken kesilir: gövdesinden uzakta da vurulur (`TongueShape`).

@export var spear_combo: Array[AttackData] = [] ## Dil, sonra yumruk
@export var lash_attack: AttackData
@export var close_range := 50.0 ## Bundan yakındakine yumruk
@export var far_cooldown := 2.2

var _far_left := 0.0
var _turn := 0 ## Uzak hamleler sırayla: dil, savurma
var _combo: Array[AttackData] = []

@onready var _tongue_shape: CollisionShape2D = $Hurtbox/TongueShape


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_far_left -= delta
	super(delta)
	var lies := state_machine.current.name == &"Attack" and hitbox.phase == Hitbox.Phase.RECOVERY \
			and hitbox.attack in [spear_combo[0], lash_attack] and hitbox.progress() < 0.65
	_tongue_shape.disabled = not lies
	_tongue_shape.position.x = 76.0 * facing


func reset() -> void:
	super()
	_far_left = 0.0
	_turn = 0


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if not super():
		return false
	if _far_left <= 0.0 and absf(target.global_position.x - global_position.x) > close_range:
		_combo = spear_combo if _turn % 2 == 0 else ([lash_attack] as Array[AttackData])
		_turn += 1
		_far_left = far_cooldown
	else:
		_combo = stats.combo
	return true


func is_in_attack_position(range_ratio: float) -> bool:
	return can_sense_target((stats.attack_range if _far_left <= 0.0 else close_range) * range_ratio) and _has_line_of_sight()
