class_name Pura
extends Enemy
## Pura: göğün üç boynuzlu koçu. Yakındakini boynuzuyla kaldırır (parry edilir). Uzaktakine toynağını iki kez vurup
## koşar: kalkan durdurur, takla içinden geçer. Dalın ucunda toynaklarını saplayıp durur, duvara toslarsa sersemler.
## Yalnızca kendi dalına basan alp'e saldırır, basamaktakine değil.

@export var ram_attack: AttackData
@export var ram_range := 190.0
@export var ram_near := 58.0 ## Bundan yakındakine koşmaz, boynuz atar
@export var ram_cooldown := 3.6
@export var wall_stun := 1.8

var _ram_left := 0.0
var _combo: Array[AttackData] = []


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_ram_left -= delta
	super(delta)


func reset() -> void:
	super()
	_ram_left = 0.0


func current_combo() -> Array[AttackData]:
	return _combo if not _combo.is_empty() else stats.combo


func can_attack() -> bool:
	if target == null or not target.is_on_floor() or not super():
		return false
	if _can_ram() and _gap() > ram_near:
		_combo = [ram_attack]
		_ram_left = ram_cooldown
	else:
		_combo = stats.combo
	return true


func is_in_attack_position(range_ratio: float) -> bool:
	if not can_sense_target((ram_range if _can_ram() else stats.attack_range) * range_ratio):
		return false
	return _has_line_of_sight()


## Önündeki dal bitiyor mu? Koşarken her karede sorulur.
func has_ground_ahead(reach: float) -> bool:
	var from := global_position + Vector2(facing * reach, -4)
	return not get_world_2d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 14), collision_mask)).is_empty()


func _can_ram() -> bool:
	return ram_attack != null and _ram_left <= 0.0


func _gap() -> float:
	return absf(target.global_position.x - global_position.x) if target != null else INF
