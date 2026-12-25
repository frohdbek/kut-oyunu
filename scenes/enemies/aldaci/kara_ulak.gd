class_name KaraUlak
extends Projectile
## Aldaçı'nın yolladığı ölü yüzü: ağır süzülür, alp'e doğru yavaşça döner. Kalkan tutar, takla içinden geçer,
## Yel Soluğu geri çevirir. Değdiğini ağırlaştırır.

@export var turn_rate := 1.15 ## Dönebildiği açı, radyan/sn
@export var steer_time := 2.2 ## Bundan sonra düz gider
@export var slow_time := 1.6

var _age := 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	super()
	_sprite.play(&"Idle")


func launch(new_attack: AttackData, direction: Vector2) -> void:
	super(new_attack, direction)
	_upright()


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_age += delta
		var player := _player()
		if player != null and _age < steer_time and not collision_mask & ENEMY_LAYER:
			var wanted: float = (player.hurtbox.global_position - global_position).angle()
			_velocity = Vector2.from_angle(rotate_toward(_velocity.angle(), wanted, turn_rate * delta)) * speed
			_upright()
		_sprite.modulate.a = clampf(minf(_age * 5.0, lifetime * 2.0), 0.0, 1.0)
	super(delta)


func turn_back(side: int) -> void:
	super(side)
	_upright()


## Yüz hiçbir zaman baş aşağı durmaz.
func _upright() -> void:
	rotation = _velocity.angle()
	scale.y = -1.0 if _velocity.x < 0.0 else 1.0


func _player() -> Player:
	return get_tree().get_first_node_in_group(&"player") as Player


func _try_hit(hurtbox: Hurtbox) -> bool:
	var player := hurtbox.owner as Player
	var before := player.health.current if player != null else 0.0
	if not super(hurtbox):
		return false
	if player != null and player.health.current < before:
		player.slow(slow_time)
	return true
