extends "res://scenes/enemies/states/enemy_attack.gd"
## Sıçrayış duvarda tutunmayla, düşüş yere değince biter. Tavanda hazırlanırken yere toz dökülür: düşeceği yer görünür.

@export var fall_speed := 330.0
@export var crumb_every := 0.09

var _crumbs := 0.0


func enter() -> void:
	_crumbs = 0.0
	super()


func exit() -> void:
	super()
	(enemy as Yek).pounced_ago = 0.0


func physics_update(delta: float) -> void:
	var yek := enemy as Yek
	if yek.on_ceiling:
		yek.velocity = Vector2.ZERO
		_crumbs -= delta
		if _crumbs <= 0.0:
			_crumbs = crumb_every
			GameFeel.puff(yek.get_parent(), yek.global_position + Vector2(randf_range(-9.0, 9.0), 4.0), yek.facing, 1, 0.35)
	super(delta)
	if machine.current != self:
		return
	var hitbox := yek.hitbox
	if hitbox.phase != Hitbox.Phase.ACTIVE:
		return
	if hitbox.attack == yek.drop_attack:
		yek.velocity = Vector2(0.0, fall_speed)
		if not yek.on_ceiling and yek.is_on_floor():
			GameFeel.slam(yek.get_parent(), yek.global_position, 0.8)
			hitbox.interrupt()
	elif yek.is_on_wall() and yek.get_wall_normal().x * yek.facing < 0.0:
		machine.transition_to(&"Wall")


func _strike(attack: AttackData) -> void:
	(enemy as Yek).pounced_ago = 0.0
	(enemy as Yek).let_go()
	super(attack)
