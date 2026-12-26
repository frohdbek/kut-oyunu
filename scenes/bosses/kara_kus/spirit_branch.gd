class_name SpiritBranch
extends StaticBody2D
## Kara Kuş'un yuvasındaki tomurcuklu dal. Kapalıyken yalnızca hayali ve ışıyan tomurcuğu görünür, basılmaz. Ruh birine dokununca
## o yandaki bütün dallar (`side`) sırayla uzar, `hold_time` kadar bedeni taşır, sonra kurur. Sönmeden titrer.

@export var side := 0 ## Aynı yandaki dallar birlikte açılır
@export var hold_time := 15.0
@export var warn_time := 3.0 ## Kapanmadan önceki titreme, sn
@export var grow_gap := 0.14 ## Komşu dalın uzamaya başlaması arasındaki süre, sn
@export var ghost := Color(0.3, 0.62, 0.95, 0.26) ## Kapalı dalın hayali
@export var ghost_seen := Color(0.6, 0.95, 1.3, 0.6) ## Ruh dışarıdayken
@export var length := 88.0
@export var glow := Color(0.12, 0.62, 0.95)

var is_open := false

var _left := 0.0
var _delay := 0.0
var _time := 0.0
var _is_seen := false

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	reset()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	if _delay > 0.0:
		_delay -= delta
		if _delay <= 0.0:
			_grow()
	elif not is_open:
		sprite.modulate = sprite.modulate.lerp(ghost_seen if _is_seen else ghost, minf(delta * 6.0, 1.0))
	else:
		_left -= delta
		sprite.modulate = Color.WHITE if _left > warn_time else Color(1, 1, 1, 0.45 + 0.55 * absf(sin(_left * 9.0)))
		if _left <= 0.0:
			_wither()
	queue_redraw()


## Kapalıyken tomurcuğun ışığı; açıkken dalın altında kalan süre.
func _draw() -> void:
	if is_open:
		var half := length * 0.5 * clampf(_left / hold_time, 0.0, 1.0)
		draw_line(Vector2(-half, 10), Vector2(half, 10), glow, 2.0)
		return
	var pulse := sin(_time * 3.0)
	var alpha := (1.0 if _is_seen else 0.7) * (0.8 + 0.2 * pulse)
	for ring: Array in [[12.0 + pulse, 0.14], [8.0, 0.25], [4.5, 0.6], [2.0, 1.0]]:
		draw_circle(Vector2(0, 2), ring[0], Color(glow.lerp(Color.WHITE, 0.8) if ring[0] <= 2.0 else glow, ring[1] * alpha))


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	return not is_open and _delay <= 0.0


## Ruh dokundu: bu yandaki dallar dokunulandan başlayarak uzar.
func untie() -> void:
	AudioManager.play_at(&"seal_untie", global_position)
	for branch: SpiritBranch in get_tree().get_nodes_in_group(&"spirit_branches"):
		if branch.side == side and branch.can_be_untied():
			branch.open_after(absf(branch.position.x - position.x) / 130.0 * grow_gap)


func open_after(delay: float) -> void:
	_delay = maxf(delay, 0.01)


func reset() -> void:
	is_open = false
	_delay = 0.0
	_left = 0.0
	shape.set_deferred(&"disabled", true)
	sprite.modulate = ghost
	sprite.play(&"Bud")


func _grow() -> void:
	is_open = true
	sprite.modulate = Color.WHITE
	_left = hold_time
	shape.set_deferred(&"disabled", false)
	sprite.play(&"Grow")
	sprite.animation_finished.connect(func() -> void:
		if is_open:
			sprite.play(&"Idle"), CONNECT_ONE_SHOT)
	AudioManager.play_at(&"root_grow", global_position)
	GameFeel.spawn_particles(get_parent(), global_position, 1, glow, 8)


func _wither() -> void:
	GameFeel.spawn_dust(get_parent(), global_position + Vector2(0, 4), 0.5)
	AudioManager.play_at(&"seal_tie", global_position)
	reset()
