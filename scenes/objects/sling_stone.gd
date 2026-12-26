extends Projectile
## Sapan taşı (OT-141): hafif kavisle uçar, dönerek gider; değdiği yerde un ufak olur.

@export var drop := 90.0 ## Düşüş ivmesi, px/sn²
@export var colors: Array[Color] = [Color("17120f"), Color("564438"), Color("7d6653"), Color("a4905f")]

var _spin := 0.0


func launch(new_attack: AttackData, direction: Vector2) -> void:
	super(new_attack, direction)
	# Hedefe varana kadar düşeceği kadar yukarı atılır
	_velocity.y -= drop * direction.length() / speed * 0.5
	rotation = 0.0


func _physics_process(delta: float) -> void:
	if not GameFeel.is_frozen():
		_velocity.y += drop * delta
		_spin += delta * 14.0 * signf(_velocity.x)
		queue_redraw()
	super(delta)
	rotation = 0.0
	if is_queued_for_deletion():
		GameFeel.puff(get_parent(), global_position, -1 if _velocity.x > 0.0 else 1, 4, 0.7)
		AudioManager.play_at(&"sling_stone_break", global_position)


func _draw() -> void:
	var back := -_velocity.normalized()
	for i in 4: # Ardında kalan toz
		draw_rect(Rect2((back * (6.0 + i * 5.0)).round(), Vector2.ONE * (2.0 if i < 2 else 1.0)), Color(colors[3], 0.4 - i * 0.09))
	draw_circle(Vector2.ZERO, 4.5, colors[0])
	draw_circle(Vector2.ZERO, 3.5, colors[1])
	draw_circle(Vector2(-0.6, -0.8), 2.4, colors[2])
	var chip := Vector2.from_angle(_spin) * 2.0
	draw_rect(Rect2(chip.round() - Vector2(0.5, 0.5), Vector2(1, 1)), colors[3])
	draw_rect(Rect2((-chip).round() - Vector2(0.5, 0.5), Vector2(1, 1)), colors[0])
