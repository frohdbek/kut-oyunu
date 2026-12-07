extends Node
## Vuruş hissi: hit-stop, ekran sarsıntısı, parçacıklar ve çarpma sesi.
## Hit-stop oyunu duraklatmaz; karakterler is_frozen() iken ilerlemez, girdi okunmaya devam eder.

const SPARK := preload("res://scenes/objects/hit_spark.tscn")
const PARTICLES := preload("res://scenes/objects/hit_particles.tscn")

@export var hit_color := Color(0.7, 0.12, 0.14)
@export var block_color := Color(0.85, 0.66, 0.25)
@export var parry_color := Color(1.0, 0.97, 0.85)
@export var parry_hit_stop_frames := 6
@export var particle_counts: Array[int] = [10, 18, 28] ## AttackData.Force sırasıyla
@export var dust_color := Color(0.42, 0.38, 0.36, 0.8)
@export var kick_ratio := 1.4 ## Ekranın darbe yönüne itilmesi, sarsıntıya oranla
@export var kick_decay := 45.0 ## İtilmenin saniyede azalan miktarı, px
@export var shake_decay := 18.0 ## Sarsıntının saniyede azalan miktarı, px

var shake_offset := Vector2.ZERO

var _freeze_frames := 0
var _shake := 0.0
var _kick := 0.0


func _physics_process(delta: float) -> void:
	_freeze_frames = maxi(_freeze_frames - 1, 0)
	_shake = move_toward(_shake, 0.0, shake_decay * delta)
	_kick = move_toward(_kick, 0.0, kick_decay * delta)
	shake_offset = Vector2(_kick + randf_range(-_shake, _shake), randf_range(-_shake, _shake)).round()


func is_frozen() -> bool:
	return _freeze_frames > 0


func hit_stop(frames: int) -> void:
	_freeze_frames = maxi(_freeze_frames, frames + 1)


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


## Bir vuruşun sonucuna göre hit-stop, sarsıntı, parçacık ve sesi birlikte oynatır.
func play_hit(parent: Node, at: Vector2, hit: HitInfo, result: Hurtbox.Result) -> void:
	var color := hit_color
	var frames := hit.attack.hit_stop_frames
	var sound := hit.attack.hit_sound
	match result:
		Hurtbox.Result.BLOCKED:
			color = block_color
			sound = &"block"
		Hurtbox.Result.PARRIED:
			color = parry_color
			sound = &"parry"
			frames = parry_hit_stop_frames
		Hurtbox.Result.GUARD_BROKEN:
			color = block_color
			sound = &"guard_break"
	hit_stop(frames)
	shake(hit.attack.shake)
	_kick = hit.direction * hit.attack.shake * kick_ratio
	AudioManager.play_at(sound, at)
	# Blok ve parry kıvılcımları saldırana doğru sıçrar.
	var direction := hit.direction if result == Hurtbox.Result.HIT else -hit.direction
	spawn_particles(parent, at, direction, color, particle_counts[hit.attack.force])
	_spawn_spark(parent, at, direction, color, hit.attack.force)


func spawn_particles(parent: Node, at: Vector2, direction: int, color: Color, amount := 10) -> void:
	var particles: CPUParticles2D = PARTICLES.instantiate()
	particles.amount = amount
	particles.direction.x = direction
	particles.color = color
	particles.finished.connect(particles.queue_free)
	parent.add_child(particles)
	particles.global_position = at
	particles.emitting = true


## Ağır silahın toprağa inişi.
func slam(parent: Node, at: Vector2, strength: float) -> void:
	shake(strength)
	spawn_dust(parent, at)
	AudioManager.play_at(&"axe_ground", at)


## Yere çarpınca iki yana kalkan toz.
func spawn_dust(parent: Node, at: Vector2) -> void:
	for side: int in [-1, 1]:
		spawn_particles(parent, at, side, dust_color, 8)


func _spawn_spark(parent: Node, at: Vector2, direction: int, color: Color, force: int) -> void:
	var spark: HitSpark = SPARK.instantiate()
	spark.color = color
	spark.force = force
	spark.direction = direction
	parent.add_child(spark)
	spark.global_position = at
