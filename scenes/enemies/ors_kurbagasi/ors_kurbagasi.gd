class_name OrsKurbagasi
extends Enemy
## Erlik'in örsünden doğan kurbağa (İnan s. 17–18; Ögel M1 s. 462): sıçrayıp üstüne iner.
## Ölünce kızgın demire döner; yerde bir süre yanar, basanı yakar.

@export var iron_attack: AttackData ## Ölünce kalan kızgın demirin vuruşu; mermisi yanan iz


func die() -> void:
	var was_alive := state_machine.current.name != &"Dead"
	super()
	if was_alive and iron_attack != null and iron_attack.projectile != null:
		var iron: Node2D = iron_attack.projectile.instantiate()
		iron.position = position
		get_parent().add_child.call_deferred(iron)
		iron.launch.call_deferred(iron_attack, Vector2(facing, 0))
