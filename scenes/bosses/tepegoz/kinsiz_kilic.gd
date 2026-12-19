class_name KinsizKilic
extends Node2D
## Tepegöz'ün ölümünü getiren kınsız kılıç: mağarada zincire asılı, kendi kendine iner kalkar (Dede Korkut).
## Dev diz çökünce zincirin düğümü ruhla çözülür; kılıç düşüp yere saplanır. Alınır,
## diz çökmüş devin yanında hafif saldırı tuşuyla başı kesilir.

enum Mode { HANGING, FALLING, STUCK, CARRIED }

@export var chain_length := 96.0 ## Tavandan kılıcın kabzasına, px
@export var bob := 8.0 ## Asılıyken inip kalkma, px
@export var fall_speed := 420.0
@export var behead_range := 96.0 ## Taşıyan, dev bu kadar yakınken başını keser, px
@export var chain_color := Color("595b72")

var mode := Mode.HANGING

var _time := 0.0
var _rest := Vector2.ZERO
var _ground_y := 0.0
var _player: Player
var _glow := 0.0 ## Düğüm hazır olunca kılıç ışıldar

@onready var knot: SwordKnot = $Knot
@onready var take: Interactable = $Take
@onready var blade: AnimatedSprite2D = $Blade
@onready var light: FlickerLight = $Glow
@onready var prompt: Label = $Prompt


func _ready() -> void:
	_rest = position
	take.interacted.connect(_on_taken)
	restore()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	light.lit = move_toward(light.lit, 1.0 if _glow > 0.0 else 0.12, delta * 1.5)
	prompt.hide()
	match mode:
		Mode.HANGING:
			position = _rest + Vector2(sin(_time * 34.0) * 1.2 * float(knot.is_ready), sin(_time * 1.6) * bob)
		Mode.FALLING:
			position.y = minf(position.y + fall_speed * delta, _ground_y)
			if position.y >= _ground_y:
				_stick()
		Mode.CARRIED:
			global_position = _player.global_position + Vector2(-_player.facing * 4.0, -24.0)
			blade.rotation = -2.5 * _player.facing
			_show_prompt()
			if Input.is_action_just_pressed(&"light_attack"):
				_try_behead()
	queue_redraw()


func set_knot_ready(ready: bool) -> void:
	knot.is_ready = ready and mode == Mode.HANGING
	if knot.is_ready:
		_shine(true)


func restore() -> void:
	mode = Mode.HANGING
	position = _rest
	_player = null
	show()
	_shine(false)
	blade.rotation = 0.0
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
	blade.rotation = 0.1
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


func _shine(on: bool) -> void:
	_glow = float(on)
	blade.play(&"Ready" if on else &"Idle")


func _show_prompt() -> void:
	var boss := get_tree().get_first_node_in_group(&"tepegoz") as Tepegoz
	prompt.visible = boss != null and boss.can_be_beheaded()
	if prompt.visible:
		prompt.global_position = boss.eye.global_position + Vector2(-70.0, -60.0)


func _floor_below() -> float:
	var from := global_position
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 400), 1)
	var found := get_world_2d().direct_space_state.intersect_ray(query)
	return (found.position.y - get_parent().global_position.y - 54.0) if not found.is_empty() else position.y + 100.0


func _draw() -> void:
	if mode != Mode.HANGING:
		return
	var top := -chain_length - (position.y - _rest.y)
	for i in int((-top - 8.0) / 5.0):
		draw_rect(Rect2(Vector2(-1.5, top + i * 5.0), Vector2(2, 4) if i % 2 else Vector2(4, 3)), Color(0.04, 0.035, 0.07))
		draw_rect(Rect2(Vector2(-1, top + i * 5.0), Vector2(1, 3) if i % 2 else Vector2(3, 2)), chain_color)
