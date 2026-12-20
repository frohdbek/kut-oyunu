class_name Whirlwind
extends SpellEffect
## Yel Soluğu: alp'in ağzından çıkıp yerde yürüyen ince hortum. Önüne çıkan düşmanı menzilinin sonuna kadar taşır,
## duvara çarpanı ezer, okları geri çevirir, yel düğümlerini ve Hollotuk'u dağıtır. Boss ve mini boss taşınmaz, sarsılır.

const FRAMES := preload("res://assets/sprites/kam_hortumu_frames.tres")
const HALF := 20.0
const TALL := 78.0
const LEAVES: Array[Color] = [Color(0.55, 0.5, 0.3), Color(0.42, 0.46, 0.28), Color(0.72, 0.6, 0.38)]

var direction := 1

var _travelled := 0.0
var _met: Array[Enemy] = []
var _carried: Array[Enemy] = []
var _sprite := AnimatedSprite2D.new()


func _ready() -> void:
	z_index = 3
	direction = player.facing
	_sprite.sprite_frames = FRAMES
	_sprite.centered = false
	_sprite.offset = Vector2(-36, -86)
	_sprite.modulate = Color(shine(Color(0.86, 0.94, 1.0), 0.12), 0.8)
	add_child(_sprite)
	_sprite.play(&"Idle")
	_sprite.scale = Vector2(0.3, 0.2)
	create_tween().tween_property(_sprite, "scale", Vector2.ONE, 0.22)
	add_glow(Color(0.7, 0.88, 1.0, 0.1), 1.1, Vector2(0, -34), 0.25)


func tick(delta: float) -> void:
	var step := minf(spell.speed * delta, spell.radius - _travelled)
	var chest := global_position + Vector2(0, -14)
	var ahead := PhysicsRayQueryParameters2D.create(chest, chest + Vector2(direction * (step + 8.0), 0), 1)
	if step <= 0.0 or not get_world_2d().direct_space_state.intersect_ray(ahead).is_empty():
		_end()
		return
	_travelled += step
	global_position.x += direction * step
	var ground := ground_below(global_position + Vector2(0, -18), 60.0)
	if not is_nan(ground):
		global_position.y = move_toward(global_position.y, ground, 300.0 * delta)
	_gather()
	_carry(step)
	_turn_arrows()
	for thing: Node2D in get_tree().get_nodes_in_group(&"wind_things"):
		var away: Vector2 = thing.blow_point() - global_position
		if absf(away.x) <= HALF + 14.0 and absf(away.y + TALL * 0.4) <= TALL:
			thing.be_blown()
	queue_redraw()


func _gather() -> void:
	for enemy in foes():
		if enemy in _met:
			continue
		var away := enemy.hurtbox.global_position - global_position
		if absf(away.x) > HALF + enemy.body_size().x * 0.5 or away.y > 14.0 or away.y < -TALL:
			continue
		_met.append(enemy)
		strike(enemy, spell.attack, direction)
		if enemy is not Boss and enemy.once_id.is_empty() and not enemy.is_dead():
			_carried.append(enemy)


func _carry(step: float) -> void:
	_carried = _carried.filter(func(enemy: Variant) -> bool: return is_instance_valid(enemy) and not enemy.is_dead())
	for enemy in _carried.duplicate():
		var bump: KinematicCollision2D = enemy.move_and_collide(Vector2(direction * step, 0.0))
		if bump != null and bump.get_normal().x * direction < -0.5:
			_carried.erase(enemy)
			strike(enemy, spell.follow_attacks[0], direction)


func _turn_arrows() -> void:
	for node in get_tree().get_nodes_in_group(&"projectiles"):
		if node is not Node2D:
			continue
		var away: Vector2 = node.global_position - global_position
		if absf(away.x) > HALF + 8.0 or away.y > 12.0 or away.y < -TALL:
			continue
		if node is Projectile:
			node.turn_back(direction)
		else:
			node.queue_free()


func _end() -> void:
	GameFeel.spawn_dust(get_parent(), global_position, 1.0)
	create_tween().tween_property(_sprite, "scale", Vector2(1.7, 0.5), 0.3)
	fade(0.3)


## Hortumda dönen yaprak ve otlar.
func _draw() -> void:
	for i in 4 if is_calm() else 12:
		var t := fposmod(i * 0.37 + age * 0.9, 1.0)
		var angle := age * 11.0 + i * 2.4
		var half := lerpf(8.0, 32.0, t)
		var at := Vector2(cos(angle) * half, -4.0 - t * TALL + sin(angle) * 4.0)
		draw_rect(Rect2(at.round(), Vector2(3, 2) if i % 3 else Vector2(2, 2)), shine(LEAVES[i % 3], 0.2))
