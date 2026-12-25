extends EnemyState
## Son duyduğu yere yürür. Vardığında ses yoksa durup dinler; sessizlik uzarsa yerine döner gibi yeniden dinlemeye oturur.

@export var patience := 3.2 ## Bu kadar ses duymazsa vazgeçer, sn


func physics_update(delta: float) -> void:
	var giant := enemy as Kulakli
	if giant.silence > patience or giant.target == null or giant.target.is_dead():
		giant.apply_friction(delta)
		machine.transition_to(&"Idle")
		return
	giant.face_target()
	if giant.silence < 1.2 and giant.can_attack():
		machine.transition_to(&"Attack")
	elif giant.is_facing_target() and giant.heard_gap() > 26.0:
		giant.walk_forward(delta)
	else:
		giant.apply_friction(delta)
