class_name Projectile
extends Area2D
## Ok gibi düz giden mermi. Takla atan hedefin içinden geçer, blok ve parry ile durur.

const ENEMY_LAYER := 16 ## Düşman Hurtbox'larının katmanı

@export var speed := 210.0
@export var lifetime := 3.0

var attack: AttackData
var power := 1.0 ## Atanın hasar çarpanı (oyuncunun oku: Güç, kademe, şarj, at hızı)

var _velocity := Vector2.ZERO


func _ready() -> void:
	add_to_group(&"projectiles")


func launch(new_attack: AttackData, direction: Vector2) -> void:
	attack = new_attack
	_velocity = direction.normalized() * speed
	rotation = _velocity.angle()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	lifetime -= delta
	if lifetime <= 0.0 or has_overlapping_bodies():
		queue_free()
		return
	for area in get_overlapping_areas():
		if area is Hurtbox and _try_hit(area):
			queue_free()
			return
	position += _velocity * delta


## Yel oku geri savurur: artık alp'in oku gibi düşmana değer.
func turn_back(side: int) -> void:
	if collision_mask & ENEMY_LAYER:
		return
	collision_mask = (collision_mask & 1) | ENEMY_LAYER
	_velocity = Vector2(side * maxf(absf(_velocity.x), speed), minf(_velocity.y, 0.0) * 0.4)
	rotation = _velocity.angle()
	lifetime = maxf(lifetime, 1.5)


func _hit_direction(hurtbox: Hurtbox) -> int:
	if absf(_velocity.x) < 1.0: # Dümdüz yukarı atılan ok
		return 1 if hurtbox.global_position.x >= global_position.x else -1
	return 1 if _velocity.x > 0.0 else -1


func _try_hit(hurtbox: Hurtbox) -> bool:
	var hit := HitInfo.new()
	hit.attack = attack
	hit.damage = attack.damage * power
	hit.direction = _hit_direction(hurtbox)
	var result := hurtbox.receive(hit)
	if result == Hurtbox.Result.IGNORED:
		return false
	GameFeel.play_hit(get_parent(), global_position, hit, result)
	return true
