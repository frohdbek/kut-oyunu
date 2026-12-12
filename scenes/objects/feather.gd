class_name Feather
extends Projectile
## Kuşların fırlattığı tüy: demir gibi sert, oktan çok hızlı, ıslık çalarak gelir. Yalnızca kalkan durdurur;
## takladan ancak ilk anında sıyrılınır (`AttackData.outruns_roll`). Zemine saplanıp bir süre kalır.

@export var stuck_time := 1.6
@export var trail := 26.0 ## Ardındaki izin boyu, px

var _stuck_left := 0.0


## Yelpaze: hedefin yönünde `count` tüy, aralarında `spread` derece.
static func volley(thrower: Node2D, from: Vector2, attack: AttackData, aim: Vector2, count: int, spread: float) -> void:
	for i in count:
		var feather: Feather = attack.projectile.instantiate()
		thrower.get_parent().add_child(feather)
		feather.global_position = from
		feather.launch(attack, aim.rotated(deg_to_rad((i - (count - 1) * 0.5) * spread)))
	AudioManager.play_at(&"feather_whistle", from)


func _physics_process(delta: float) -> void:
	if _stuck_left > 0.0:
		_stuck_left -= delta
		modulate.a = clampf(_stuck_left * 2.5, 0.0, 1.0)
		if _stuck_left <= 0.0:
			queue_free()
		return
	if not GameFeel.is_frozen() and has_overlapping_bodies():
		_stick()
		return
	super(delta)


func _draw() -> void:
	if _stuck_left > 0.0:
		return
	for i in 3: # Hava yaran iz
		draw_line(Vector2(-12.0 - trail * (1.0 - i * 0.25), i - 1.0), Vector2(-10, i - 1.0), Color(0.8, 0.88, 1.0, 0.16 + 0.1 * i), 1.0)


# Tepeden inen tüyü kalkan ne yana bakarsa baksın tutar.
func _hit_direction(hurtbox: Hurtbox) -> int:
	if absf(_velocity.x) < absf(_velocity.y) * 0.2 and hurtbox.owner is Player:
		return -(hurtbox.owner as Player).facing
	return super(hurtbox)


func _stick() -> void:
	_stuck_left = stuck_time
	remove_from_group(&"projectiles")
	set_deferred(&"monitoring", false)
	queue_redraw()
	GameFeel.puff(get_parent(), global_position, -1 if _velocity.x > 0.0 else 1, 2, 0.5)
