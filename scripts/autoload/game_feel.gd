extends Node
## Vuruş hissi: hit-stop, ekran sarsıntısı ve parçacıklar.
## Hit-stop oyunu duraklatmaz; karakterler is_frozen() iken ilerlemez, girdi okunmaya devam eder.

const PARTICLES := preload("res://scenes/objects/hit_particles.tscn")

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


func spawn_particles(parent: Node, at: Vector2, direction: int, color: Color) -> void:
	var particles: CPUParticles2D = PARTICLES.instantiate()
	particles.direction.x = direction
	particles.color = color
	particles.finished.connect(particles.queue_free)
	parent.add_child(particles)
	particles.global_position = at
	particles.emitting = true
