class_name Tiyin
extends Enemy
## Kara Tiyin: sincap kılığında şeytan. Yıldırım yemiş kütüğün kovuğuna saklanır; içerideyken kılıç kabuğa çarpar, yalnızca
## gözleri görünür. Aynı dala basan alp'e kor kozalak atar: çıkınca yaralanır. Kutu koparılınca kovuktan düşer.
## Kütük ölümünden sonra da yerinde kalır.

@export var stump: Texture2D
@export var stump_offset := Vector2(-32, -58)

var _stump: Sprite2D


func _ready() -> void:
	super()
	_stump = Sprite2D.new()
	_stump.texture = stump
	_stump.centered = false
	_stump.offset = stump_offset
	_stump.position = position
	_stump.name = "TiyinKutugu"
	_plant.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_stump) and _stump.get_parent() == null:
		_stump.free()


## Kovuğun içinde mi? Hazırlıkta başını çıkarır, artık vurulur.
func is_hidden() -> bool:
	return state_machine.current.name in [&"Idle", &"Chase"]


func can_attack() -> bool:
	return target != null and target.is_on_floor() and super()


## Kütüğünden ayrılmaz.
func walk_forward(delta: float, _speed := 0.0) -> bool:
	apply_friction(delta)
	return false


## Kozalak yay çizer: hedefin o an durduğu yere düşer.
func shoot(attack: AttackData) -> void:
	var cone: KorKozalak = attack.projectile.instantiate()
	cone.position = position + Vector2(attack.offset.x * facing, attack.offset.y)
	get_parent().add_child(cone)
	cone.lob(attack, target.hurtbox.global_position + Vector2(0, 6))


func _guards_against(hit: HitInfo) -> bool:
	return is_hidden() and hit.attack.can_be_blocked and not hit.attack.is_spell


func _throw(_hit: HitInfo) -> void:
	velocity.x = 0.0 # Kütüğünden kopmaz


func _plant() -> void:
	if not is_inside_tree():
		return
	get_parent().add_child(_stump)
	get_parent().move_child(_stump, get_index())
