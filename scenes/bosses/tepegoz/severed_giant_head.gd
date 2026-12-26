class_name SeveredGiantHead
extends Sprite2D
## Tepegöz'ün kesilen başı (OT-144): havada döner, yere vurup seker, yuvarlanıp yan yatar, sonra küle döner.

var velocity := Vector2.ZERO
var floor_y := 0.0

var _radius := 25.0
var _spin := 5.5
var _bounces := 0
var _rest_left := 2.2


func _ready() -> void:
	# Dönüş başın kendi ortasındandır; karede nerede çizildiğini kırpma payı söyler
	centered = false
	var atlas := texture as AtlasTexture
	var middle := atlas.margin.position + atlas.region.size * 0.5
	_radius = atlas.region.size.y * 0.5
	offset = -middle if not flip_h else Vector2(middle.x - texture.get_width(), -middle.y)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if _bounces >= 3:
		_rest_left -= delta
		modulate.a = clampf(_rest_left, 0.0, 1.0)
		if _rest_left <= 0.0:
			queue_free()
		return
	velocity.y += 620.0 * delta
	position += velocity * delta
	if _bounces < 2:
		rotation += _spin * signf(velocity.x) * delta
	if global_position.y >= floor_y - _radius and velocity.y > 0.0:
		global_position.y = floor_y - _radius
		_bounces += 1
		if _bounces == 2: # Son sekişte kesik boynunun üstüne oturur
			var way := signf(velocity.x)
			var settle := create_tween()
			settle.tween_property(self, "rotation", (floorf(absf(rotation) / TAU) + 1.0) * TAU * way + way * 0.16, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		velocity = Vector2(velocity.x * 0.55, -velocity.y * 0.38)
		_spin *= 0.6
		GameFeel.shake(5.0 - _bounces)
		GameFeel.spawn_dust(get_parent(), Vector2(global_position.x, floor_y), 1.6 - _bounces * 0.4)
		GameFeel.spawn_particles(get_parent(), global_position, 1 if velocity.x > 0.0 else -1, Color(0.62, 0.1, 0.08), 10)
		AudioManager.play_at(&"head_thud", global_position)
