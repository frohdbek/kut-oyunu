class_name Feather
extends Projectile
## Kuşların fırlattığı tüy: demir gibi sert, oktan çok hızlı, ıslık çalarak gelir. Yalnızca kalkan durdurur;
## takladan ancak ilk anında sıyrılınır (`AttackData.outruns_roll`). Zemine saplanıp bir süre kalır.


## Yelpaze: hedefin yönünde `count` tüy, aralarında `spread` derece.
static func volley(thrower: Node2D, from: Vector2, attack: AttackData, aim: Vector2, count: int, spread: float) -> void:
	for i in count:
		var feather: Feather = attack.projectile.instantiate()
		thrower.get_parent().add_child(feather)
		feather.global_position = from
		feather.launch(attack, aim.rotated(deg_to_rad((i - (count - 1) * 0.5) * spread)))
	AudioManager.play_at(&"feather_whistle", from)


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
