class_name AbirgaVisual
extends SpriteVisual
## Yılanın başı bedenin ucunda gezer; sarsılma (`_jolt`) bu yerin üstüne eklenir.

var home := Vector2.ZERO


func _process(delta: float) -> void:
	super(delta)
	position = home + Vector2(position.x, 0)
