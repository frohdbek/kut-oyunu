extends "res://scenes/enemies/states/enemy_attack.gd"
## Omuz alp'e dayanınca durur; ayağını basınca yer sarsılır; atılan çokmar dönene dek kolu uzanık bekler.

@export var body_gap := 38.0


func _strike(attack: AttackData) -> void:
	super(attack)
	if attack.animation == "stomp":
		GameFeel.slam(enemy.get_parent(), enemy.global_position + Vector2(enemy.facing * 24.0, 0.0), 1.0)


func physics_update(delta: float) -> void:
	super(delta)
	var hitbox := enemy.hitbox
	if hitbox.phase == Hitbox.Phase.ACTIVE and enemy.is_facing_target() and (enemy as TemirKan).gap() < body_gap:
		enemy.velocity.x = 0.0
	if machine.current == self and hitbox.phase == Hitbox.Phase.ACTIVE and hitbox.attack == (enemy as TemirKan).throw_attack:
		if get_tree().get_nodes_in_group(&"cokmar").is_empty():
			hitbox.interrupt()
