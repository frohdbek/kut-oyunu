class_name FireRing
extends SpellEffect
## Alazlamanın ateş çemberi: yapıldığı yerde bir süre yanar. Kenarından geçen yanar; ruhani yaratık ateşten
## geçemez, içerideyse dışarı itilir (bosslar hariç). Alevler zemini izler, arkadakiler alp'in gerisinde kalır.

const FLAME := preload("res://assets/sprites/alaz_alev_frames.tres")
const DEPTH := 7.0 ## Çemberin önünün ve arkasının zeminden kayması, px
const EDGE := 13.0 ## Kenarın yakan kalınlığı, px
const TALL := 64.0
const PUSH_SPEED := 260.0

var _burnt: Dictionary[int, float] = {} ## Düşman → yeniden yanabileceği an
var _flames: Array[AnimatedSprite2D] = []


func _ready() -> void:
	var count := 16 if is_calm() else 34
	for i in count:
		var angle := TAU * i / count
		var at := Vector2(cos(angle) * spell.radius, 0)
		var ground := ground_below(global_position + at + Vector2(0, -28), 56.0)
		if is_nan(ground):
			continue
		var is_front := sin(angle) > 0.0
		var flame := AnimatedSprite2D.new()
		flame.sprite_frames = FLAME
		flame.centered = false
		flame.offset = Vector2(-14, -43)
		flame.position = Vector2(roundf(at.x), ground - global_position.y + sin(angle) * DEPTH * (1.0 if is_front else 0.6))
		flame.z_index = 4 if is_front else -1
		flame.flip_h = i % 2 == 0
		flame.modulate = shine(Color.WHITE if is_front else Color(0.72, 0.5, 0.46), 0.12)
		add_child(flame)
		flame.play(&"Idle")
		flame.set_frame_and_progress(i * 3 % 8, 0.0)
		# Çember tokmağın dolandığı yönde sırayla tutuşur
		flame.scale = Vector2(randf_range(0.9, 1.5), 0.0)
		create_tween().tween_property(flame, "scale:y", 0.55 + 0.4 * absf(cos(angle)) + randf() * 0.35, 0.16).set_delay(0.25 * i / count)
		_flames.append(flame)
	for x: float in [-spell.radius, spell.radius]:
		add_glow(Color(1.0, 0.42, 0.12, 0.24), 1.5, Vector2(x, -16), 0.5)


func tick(delta: float) -> void:
	if age >= spell.duration:
		AudioManager.play_at(&"broth_sizzle", global_position)
		fade(0.5)
		return
	for enemy in foes():
		var away := enemy.hurtbox.global_position - global_position
		if away.y > 20.0 or away.y < -TALL - 20.0:
			continue
		var side := 1 if away.x >= 0.0 else -1
		if absf(absf(away.x) - spell.radius) <= EDGE + enemy.body_size().x * 0.5 and _burnt.get(enemy.get_instance_id(), 0.0) <= age:
			_burnt[enemy.get_instance_id()] = age + spell.tick_time
			strike(enemy, spell.follow_attacks[0], side, spell.spirit_bonus if enemy.stats.is_spirit and enemy is not Boss else 1.0)
		if enemy.stats.is_spirit and enemy is not Boss and not enemy.is_dead() and absf(away.x) < spell.radius + EDGE:
			enemy.move_and_collide(Vector2(side * PUSH_SPEED * delta, 0.0))
	if not is_calm() and randf() < delta * 14.0:
		var flame: AnimatedSprite2D = _flames.pick_random() if not _flames.is_empty() else null
		if flame != null:
			GameFeel.spawn_particles(get_parent(), flame.global_position + Vector2(0, -16), [-1, 1].pick_random(), Color(1.0, 0.6, 0.22), 1)


## Alevler sönerken kısalır.
func fade(duration := 0.35) -> void:
	for flame in _flames:
		create_tween().tween_property(flame, "scale:y", 0.0, duration * randf_range(0.5, 1.0))
	super(duration)
