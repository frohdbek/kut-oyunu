class_name KorKozalak
extends Projectile
## Kor kozalak: yay çizerek gelir, değdiği yerde kıvılcım saçıp dağılır. Kalkan durdurur, Yel Soluğu geri çevirir.

@export var weight := 430.0 ## Yere çeken ivme
@export var flight_speed := 190.0 ## Yatay hız; uçuş süresini uzaklık belirler
@export var flight_least := 0.55 ## En kısa uçuş, sn: dibindekine de görülecek kadar yavaş gelir

@onready var sprite: AnimatedSprite2D = $Sprite


func lob(new_attack: AttackData, to: Vector2) -> void:
	attack = new_attack
	var way := to - global_position
	var time := maxf(absf(way.x) / flight_speed, flight_least)
	_velocity = Vector2(way.x / time, way.y / time - weight * time * 0.5)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_velocity.y += weight * delta
	sprite.rotation = _velocity.angle()
	var parent := get_parent()
	super(delta)
	if is_queued_for_deletion() and lifetime > 0.0:
		GameFeel.spawn_particles(parent, global_position, -1 if _velocity.x > 0.0 else 1, Color(1.0, 0.55, 0.15), 8)
		AudioManager.play_at(&"cone_burst", global_position)
