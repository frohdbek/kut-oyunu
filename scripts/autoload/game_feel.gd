extends Node
## Vuruş hissi: hit-stop, ekran sarsıntısı, parçacıklar ve çarpma sesi.
## Hit-stop oyunu duraklatmaz; karakterler is_frozen() iken ilerlemez, girdi okunmaya devam eder.

const PARTICLES := preload("res://scenes/objects/hit_particles.tscn")

@export var hit_color := Color(0.7, 0.12, 0.14)
@export var block_color := Color(0.85, 0.66, 0.25)
@export var parry_color := Color(1.0, 0.97, 0.85)
@export var parry_hit_stop_frames := 6
@export var shake_decay := 18.0 ## Sarsıntının saniyede azalan miktarı, px

var shake_offset := Vector2.ZERO

var _freeze_frames := 0
var _shake := 0.0


func _physics_process(delta: float) -> void:
	_freeze_frames = maxi(_freeze_frames - 1, 0)
	_shake = move_toward(_shake, 0.0, shake_decay * delta)
	shake_offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake)).round()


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
	hit_stop(frames)
	shake(hit.attack.shake)
	AudioManager.play_at(sound, at)
	# Blok ve parry kıvılcımları saldırana doğru sıçrar.
	var direction := hit.direction if result == Hurtbox.Result.HIT else -hit.direction
	spawn_particles(parent, at, direction, color)


func spawn_particles(parent: Node, at: Vector2, direction: int, color: Color) -> void:
	var particles: CPUParticles2D = PARTICLES.instantiate()
	particles.direction.x = direction
	particles.color = color
	particles.finished.connect(particles.queue_free)
	parent.add_child(particles)
	particles.global_position = at
	particles.emitting = true
