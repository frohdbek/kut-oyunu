extends "res://scenes/enemies/states/enemy_attack.gd"
## Yeri döven tokmak iki yana toz ve titreşim yayar. Atılma, duyduğu yeri geçince, isabetle, uçurumda ya da duvarda biter.

const BRAKE_REACH := 30.0

@export var overshoot := 46.0 ## Duyduğu yeri bu kadar geçer
@export var wave_reach := 58.0

var _goal := 0.0


## Hazırlık bitince sesin son yeri kesinleşir; atılma artık yön değiştirmez.
func _strike(attack: AttackData) -> void:
	super(attack)
	var giant := enemy as Kulakli
	_goal = giant.heard_at.x + giant.facing * overshoot
	if attack != giant.charge_attack:
		GameFeel.slam(giant.get_parent(), giant.global_position + Vector2(giant.facing * 26.0, 0.0), 1.4)
		for side: int in [-1, 1]:
			for step in 3:
				GameFeel.puff(giant.get_parent(), giant.global_position + Vector2(side * wave_reach * (step + 1) / 3.0, 0.0), side, 3, 0.8)


func physics_update(delta: float) -> void:
	super(delta)
	var giant := enemy as Kulakli
	var hitbox := giant.hitbox
	if machine.current != self or hitbox.attack != giant.charge_attack or hitbox.phase != Hitbox.Phase.ACTIVE:
		return
	if hitbox.has_connected() or (giant.global_position.x - _goal) * giant.facing >= 0.0:
		giant.velocity.x *= 0.3
		hitbox.interrupt()
	elif not giant.has_ground_ahead(BRAKE_REACH):
		giant.velocity.x = 0.0
		hitbox.interrupt()
	elif giant.is_on_wall() and giant.get_wall_normal().x * giant.facing < 0.0:
		giant.velocity.x = 0.0
		giant.stun_time = giant.wall_stun
		GameFeel.slam(giant.get_parent(), giant.global_position + Vector2(giant.facing * 18, 0), 1.6)
		machine.transition_to(&"Stunned")
