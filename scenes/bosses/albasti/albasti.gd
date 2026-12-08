class_name Albasti
extends Boss
## Faz 1: pençe kombosu, yere çakılma, ışınlanma.
## Faz 2: arena kararır, yalnızca ışıkta görünür ve gölge klonları çağırır.

var phase := 1
var is_casting := false

var _clones: Array[Enemy] = []
var _clone_cooldown_left := 0.0

@onready var eye_glow: AnimatedSprite2D = $EyeGlow
@onready var slam_marker: Node2D = $SlamMarker


func _physics_process(delta: float) -> void:
	super(delta)
	_clone_cooldown_left -= delta
	# Karanlıkta görünmese de saldırı hazırlığında gözleri parlar. Göz katmanı gövdeyle aynı kareyi gösterir.
	eye_glow.visible = phase == 2 and (hitbox.phase == Hitbox.Phase.WINDUP or is_casting)
	eye_glow.modulate.a = 1.0 - visual.dissolve
	eye_glow.scale = visual.sprite.scale * Vector2(facing, 1)
	eye_glow.animation = visual.sprite.animation
	eye_glow.frame = visual.sprite.frame


func boss_stats() -> AlbastiStats:
	return stats as AlbastiStats


func current_combo() -> Array[AttackData]:
	return stats.combo if phase == 1 else boss_stats().phase_two_combo


func think_time() -> float:
	var limits := boss_stats().think_time if phase == 1 else boss_stats().phase_two_think_time
	return randf_range(limits.x, limits.y)


func floor_y() -> float:
	return _spawn_position.y


## Hedefin arkasında, arenanın içinde kalan bir nokta.
func teleport_behind_target() -> void:
	var offset := -target.facing * boss_stats().teleport_distance
	var x := target.global_position.x + offset
	if not is_equal_approx(arena.clamp_x(x, boss_stats().wall_margin), x):
		x = target.global_position.x - offset
	global_position = Vector2(arena.clamp_x(x, boss_stats().wall_margin), floor_y())
	facing = 1 if target.global_position.x > x else -1


func can_summon() -> bool:
	return phase == 2 and _clone_cooldown_left <= 0.0 and _clones.is_empty()


func summon_clones() -> void:
	_clone_cooldown_left = boss_stats().clone_cooldown
	for i in boss_stats().clone_count:
		var side := 1 if i % 2 == 0 else -1
		var x := target.global_position.x + side * boss_stats().clone_distance
		var clone: Enemy = boss_stats().clone_scene.instantiate()
		clone.position = Vector2(arena.clamp_x(x, boss_stats().wall_margin), floor_y()) - arena.global_position
		clone.start_facing = -side
		clone.died.connect(_clones.erase)
		_clones.append(clone)
		arena.add_child(clone)


func reset() -> void:
	super()
	if arena == null or arena.is_defeated():
		return
	phase = 1
	is_casting = false
	_clone_cooldown_left = 0.0
	_clear_clones()
	arena.set_darkness(false)


func die() -> void:
	super()
	_clear_clones()
	arena.set_darkness(false)


func _receive_hit(hit: HitInfo) -> Hurtbox.Result:
	var result := super(hit)
	if phase == 1 and not is_dead() and health.current <= health.max_health * boss_stats().phase_two_ratio:
		phase = 2
		state_machine.transition_to(&"PhaseShift")
	return result


func _clear_clones() -> void:
	for clone in _clones:
		clone.queue_free()
	_clones.clear()
