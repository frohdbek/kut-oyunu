class_name BoilingSpill
extends Projectile
## Kazancı'nın döktüğü kaynar çorba. Uçmaz: yere yayılır, bir süre durup basanı haşlar.
## Kalkan da parry de işe yaramaz; takla içinden geçirir ama içinde kalan yine yanar.

@export var width := 56.0
@export var repeat_delay := 0.7 ## Aynı hedefi yeniden haşlama aralığı, sn
@export var fade_time := 0.5

var _age := 0.0
var _total := 0.0
var _last_hits: Dictionary[Hurtbox, float] = {}
var _bubbles: Array[Vector3] = [] ## x, evre, boy


func launch(new_attack: AttackData, _direction: Vector2) -> void:
	attack = new_attack
	_settle_on_floor()
	_total = lifetime
	var rng := RandomNumberGenerator.new()
	for i in 9:
		_bubbles.append(Vector3(rng.randf_range(-0.45, 0.45) * width, rng.randf(), rng.randf_range(1.0, 2.0)))
	AudioManager.play_at(&"broth_pour", global_position)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_age += delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
	queue_redraw()
	if lifetime < fade_time:
		return # Soğuyan çorba artık yakmaz.
	for area in get_overlapping_areas():
		var hurtbox := area as Hurtbox
		if hurtbox == null or _age - _last_hits.get(hurtbox, -INF) < repeat_delay:
			continue
		if _scald(hurtbox):
			_last_hits[hurtbox] = _age


func _scald(hurtbox: Hurtbox) -> bool:
	var hit := HitInfo.new()
	hit.attack = attack
	hit.damage = attack.damage
	hit.direction = 1 if hurtbox.global_position.x >= global_position.x else -1
	var result := hurtbox.receive(hit)
	if result == Hurtbox.Result.IGNORED:
		return false
	GameFeel.play_hit(get_parent(), hurtbox.global_position, hit, result)
	return true


## Atıldığı yerden aşağıdaki zemine iner.
func _settle_on_floor() -> void:
	var query := PhysicsRayQueryParameters2D.create(global_position + Vector2(0, -12), global_position + Vector2(0, 60), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(query)
	if not found.is_empty():
		global_position.y = found.position.y


func _draw() -> void:
	var fade := clampf(lifetime / fade_time, 0.0, 1.0)
	var spread := minf(_age / 0.25, 1.0) # Önce yayılır
	var half := width * 0.5 * spread
	# Gölcük: kenarı koyu, ortası ışıklı
	draw_rect(Rect2(-half, -2.0, half * 2.0, 2.0), Color(0.16, 0.08, 0.05, 0.9 * fade))
	draw_rect(Rect2(-half + 3.0, -3.0, half * 2.0 - 6.0, 1.0), Color(0.56, 0.35, 0.14, 0.95 * fade))
	draw_rect(Rect2(-half * 0.6, -3.0, half * 1.2, 1.0), Color(0.79, 0.58, 0.28, fade))
	# Kabarcıklar ve buhar
	for bubble in _bubbles:
		if absf(bubble.x) > half:
			continue
		var phase := fposmod(bubble.y + _age * 1.3, 1.0)
		if phase < 0.35:
			draw_rect(Rect2(bubble.x, -4.0 - bubble.z, bubble.z, bubble.z), Color(0.86, 0.66, 0.36, fade))
		var rise := phase * 22.0
		var drift := sin((phase + bubble.y) * TAU) * 3.0
		var mist := (1.0 - phase) * 0.35 * fade * spread
		draw_rect(Rect2(bubble.x + drift, -6.0 - rise, 2.0, 2.0), Color(0.82, 0.8, 0.78, mist))
