extends "res://scenes/enemies/kazanci/kazanci_attack.gd"
## Dil boşa giderse yumruk gelmez: dilini toplar, açık kalır.


func physics_update(delta: float) -> void:
	var dilli := enemy as GokDilli
	var hitbox := dilli.hitbox
	var missed := hitbox.attack == dilli.spear_combo[0] and hitbox.phase == Hitbox.Phase.RECOVERY and not hitbox.has_connected()
	super(delta)
	if missed and machine.current == self and hitbox.phase == Hitbox.Phase.WINDUP:
		_finish()
