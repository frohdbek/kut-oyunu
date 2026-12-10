class_name KinsizKilic
extends Node2D
## Tepegöz'ün ölümünü getiren kınsız kılıç: mağarada zincire asılı, kendi kendine iner kalkar (Dede Korkut).
## Dev diz çökünce zincirin düğümü ruhla çözülür; kılıç düşüp yere saplanır. Alınır,
## diz çökmüş devin yanında hafif saldırı tuşuyla başı kesilir.

enum Mode { HANGING, FALLING, STUCK, CARRIED }

@export var chain_length := 96.0 ## Tavandan kılıcın kabzasına, px
@export var bob := 8.0 ## Asılıyken inip kalkma, px
@export var fall_speed := 420.0
@export var behead_range := 70.0 ## Taşıyan, dev bu kadar yakınken başını keser, px
@export var blade_color := Color("c9d2dc")
@export var chain_color := Color("595b72")

var mode := Mode.HANGING

var _time := 0.0
var _rest := Vector2.ZERO
var _ground_y := 0.0
var _player: Player

@onready var knot: SwordKnot = $Knot
@onready var take: Interactable = $Take


func _ready() -> void:
	_rest = position
	take.interacted.connect(_on_taken)
	restore()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	match mode:
		Mode.HANGING:
			position = _rest + Vector2(0, sin(_time * 1.6) * bob)
		Mode.FALLING:
			position.y = minf(position.y + fall_speed * delta, _ground_y)
			if position.y >= _ground_y:
				_stick()
		Mode.CARRIED:
			global_position = _player.global_position + Vector2(-_player.facing * 6.0, -30.0)
			if Input.is_action_just_pressed(&"light_attack"):
				_try_behead()
	queue_redraw()


func set_knot_ready(ready: bool) -> void:
	knot.is_ready = ready and mode == Mode.HANGING


func restore() -> void:
	mode = Mode.HANGING
	position = _rest
	_player = null
	knot.is_ready = false
	knot.show()
	take.enabled = false
	take.position = Vector2.ZERO


## Düğüm çözüldü: kılıç düşer.
func drop() -> void:
	mode = Mode.FALLING
	knot.hide()
	_ground_y = _floor_below()


func _stick() -> void:
	mode = Mode.STUCK
	take.enabled = true
	GameFeel.shake(3.0)
	GameFeel.spawn_dust(get_parent(), global_position, 0.8)
	AudioManager.play_at(&"axe_ground", global_position)


func _on_taken() -> void:
	if mode != Mode.STUCK:
		return
	_player = take.player
	mode = Mode.CARRIED
	take.enabled = false
	AudioManager.play_at(&"equip", global_position)


func _try_behead() -> void:
	var boss := get_tree().get_first_node_in_group(&"tepegoz") as Tepegoz
	if boss == null or not boss.can_be_beheaded():
		return
	var offset := boss.global_position.x - _player.global_position.x
	if absf(offset) > behead_range:
		return
	boss.behead(1 if offset > 0.0 else -1)
	mode = Mode.STUCK
	_player = null
	hide()


func _floor_below() -> float:
	var from := global_position
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 400), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(query)
	return (found.position.y - get_parent().global_position.y - 34.0) if not found.is_empty() else position.y + 100.0


func _draw() -> void:
	var outline := Color(0.04, 0.035, 0.07)
	if mode == Mode.HANGING or mode == Mode.FALLING:
		var top := Vector2(0, -chain_length - (position.y - _rest.y))
		if mode == Mode.HANGING:
			for i in int(-top.y / 5.0):
				var at := Vector2(0, top.y + i * 5.0)
				draw_rect(Rect2(at + Vector2(-1, 0), Vector2(2, 3) if i % 2 else Vector2(3, 2)), chain_color)
	var tilt := 0.0
	if mode == Mode.STUCK:
		tilt = 0.12
	elif mode == Mode.CARRIED:
		tilt = -2.4 * (_player.facing if _player != null else 1)
	draw_set_transform(Vector2.ZERO, tilt)
	# Kabza yukarıda, ağız aşağıda; kınsız, çıplak demir
	draw_rect(Rect2(-1.5, 0, 3, 8), Color("5e3d2e"))
	draw_rect(Rect2(-5, 8, 10, 2), Color("9a7130"))
	draw_rect(Rect2(-2.5, 10, 5, 30), outline)
	draw_rect(Rect2(-1.5, 10, 3, 29), blade_color)
	draw_line(Vector2(-0.5, 11), Vector2(-0.5, 37), Color.WHITE, 1.0)
	draw_set_transform(Vector2.ZERO)
