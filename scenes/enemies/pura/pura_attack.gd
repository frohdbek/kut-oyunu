extends "res://scenes/enemies/states/enemy_attack.gd"
## Koşu isabetle, dalın ucunda ya da duvarda biter; duvara toslayan koç sersemler.

const BRAKE_REACH := 34.0


func physics_update(delta: float) -> void:
	super(delta)
	if machine.current != self:
		return
	var pura := enemy as Pura
	var hitbox := pura.hitbox
	if hitbox.attack != pura.ram_attack or hitbox.phase != Hitbox.Phase.ACTIVE:
		return
	if hitbox.has_connected(): # Vurduğunun önünde durur, içinden geçmez
		pura.velocity.x = 0.0
		hitbox.interrupt()
	elif not pura.has_ground_ahead(BRAKE_REACH):
		pura.velocity.x = 0.0
		hitbox.interrupt()
		GameFeel.puff(pura.get_parent(), pura.global_position + Vector2(pura.facing * 22, 0), -pura.facing, 5, 1.0)
	elif pura.is_on_wall() and pura.get_wall_normal().x * pura.facing < 0.0:
		pura.velocity.x = 0.0
		pura.stun_time = pura.wall_stun
		GameFeel.slam(pura.get_parent(), pura.global_position + Vector2(pura.facing * 22, 0), 2.0)
		machine.transition_to(&"Stunned")
