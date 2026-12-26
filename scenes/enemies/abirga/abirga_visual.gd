class_name AbirgaVisual
extends SpriteVisual
## Yılanın başı bedenin ucunda gezer; sarsılma (`_jolt`) bu yerin üstüne eklenir.

var home := Vector2.ZERO
var glint_at := Vector2.INF ## Kuyruk vururken parıltı ucunda çakar (düğüme göre)


func _process(delta: float) -> void:
	super(delta)
	position = home + Vector2(position.x, 0)


func warn(attack: AttackData) -> void:
	super(attack)
	if glint_at != Vector2.INF:
		glint.global_position = (get_parent() as Node2D).to_global(glint_at)
		glint.play(not attack.can_be_parried, glint_scale)
