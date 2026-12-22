class_name KinsizKilic
extends Node2D
## Tepegöz'ün ölümünü getiren kınsız kılıç: mağarada zincire asılı, kendi kendine iner kalkar (Dede Korkut).
## Dev diz çökünce zincirin düğümünü ruh çözer ve kılıcı eline alır (`Spirit.carries_blade`); beden ona dokunamaz.
## Ruh devin boynuna inip başını keser, kılıç o an ruha geçer (`GameManager.SPIRIT_BLADE`).

enum Mode { HANGING, CARRIED }

@export var chain_length := 96.0 ## Tavandan kılıcın kabzasına, px
@export var bob := 8.0 ## Asılıyken inip kalkma, px
@export var behead_range := 96.0 ## Ruh, dev bu kadar yakınken başını keser, px
@export var chain_color := Color("595b72")

var mode := Mode.HANGING

var _time := 0.0
var _rest := Vector2.ZERO
var _player: Player
var _glow := 0.0 ## Düğüm hazır olunca kılıç ışıldar

@onready var knot: SwordKnot = $Knot
@onready var blade: AnimatedSprite2D = $Blade
@onready var light: FlickerLight = $Glow
@onready var prompt: Label = $Prompt


func _ready() -> void:
	_rest = position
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
		Mode.CARRIED:
			global_position = _player.spirit.global_position if _player.is_spirit_out() else _player.global_position + Vector2(0, -24)
			_show_prompt()
	queue_redraw()


func set_knot_ready(ready: bool) -> void:
	knot.is_ready = ready and mode == Mode.HANGING
	if knot.is_ready:
		_shine(true)


func restore() -> void:
	mode = Mode.HANGING
	position = _rest
	if _player != null:
		_player.spirit.carries_blade = false
	_player = null
	blade.show()
	_shine(false)
	blade.rotation = 0.0
	knot.is_ready = false
	knot.show()


## Düğüm çözüldü: kılıç zincirinden sıyrılıp ruhun eline geçer.
func give() -> void:
	_player = get_tree().get_first_node_in_group(&"player") as Player
	mode = Mode.CARRIED
	knot.hide()
	blade.hide()
	_player.spirit.carries_blade = true
	GameFeel.burst(get_parent(), global_position, light.modulate)
	GameFeel.shake(3.0)
	AudioManager.play_at(&"equip", global_position)
	var arena := get_parent() as TepegozArena
	if arena != null:
		arena.hint(&"carried")


## Ruh diz çökmüş devin yanındaysa başını keser.
func try_behead(spirit: Spirit) -> bool:
	var boss := get_tree().get_first_node_in_group(&"tepegoz") as Tepegoz
	if mode != Mode.CARRIED or boss == null or not boss.can_be_beheaded():
		return false
	var offset := boss.eye.global_position - spirit.global_position
	if offset.length() > behead_range:
		return false
	spirit.slash()
	boss.behead(1 if offset.x > 0.0 else -1)
	restore()
	hide()
	return true


func _shine(on: bool) -> void:
	_glow = float(on)
	blade.play(&"Ready" if on else &"Idle")


func _show_prompt() -> void:
	var boss := get_tree().get_first_node_in_group(&"tepegoz") as Tepegoz
	prompt.visible = boss != null and boss.can_be_beheaded()
	if prompt.visible:
		prompt.global_position = boss.eye.global_position + Vector2(-70.0, -60.0)


func _draw() -> void:
	if mode != Mode.HANGING:
		return
	var top := -chain_length - (position.y - _rest.y)
	for i in int((-top - 8.0) / 5.0):
		draw_rect(Rect2(Vector2(-1.5, top + i * 5.0), Vector2(2, 4) if i % 2 else Vector2(4, 3)), Color(0.04, 0.035, 0.07))
		draw_rect(Rect2(Vector2(-1, top + i * 5.0), Vector2(1, 3) if i % 2 else Vector2(3, 2)), chain_color)
