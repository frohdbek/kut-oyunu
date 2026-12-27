class_name AsiliSuret
extends KefeTasi
## Zincire asılı duran ve ruhla düşürülen yük. Kara denizin üstünde zincire asılı kalmış suret: Abra'nın alamadığı hakkı. Ruh ipini çözünce suya düşer, Abra yoluna
## devam eder (Abra.gaze). Düğümün yeri zincirin ucudur; suya düşen kayda geçer.

signal landed

const FOAM := Color(0.72, 0.36, 0.28)

@export var suret_id := ""
@export var chain := 200.0 ## Tavana kadar, px
@export var drop := 120.0 ## Suya kadar, px
@export var is_owed := true ## Kapalıysa Abra'nın payı değildir (TasKefesi'nin taşı) ve kayda geçmez

var floor_of := Callable() ## Verilirse düştüğü yerin y'si buradan sorulur

var _floor := 0.0


func _ready() -> void:
	super()
	if not is_owed:
		return
	add_to_group(&"abra_payi")
	if GameManager.has_flag(_flag()):
		queue_free()


func _flag() -> String:
	return "abra_payi:" + suret_id


func _draw() -> void:
	if is_cut:
		return
	for i in int(chain / 4.0):
		draw_rect(Rect2(-1 if i % 2 else 0, -i * 4.0 - 6.0, 1 if i % 2 == 0 else 3, 3), Color(0.36, 0.34, 0.42).darkened(i * 4.0 / chain * 0.6))


func _physics_process(delta: float) -> void:
	if not is_cut:
		super(delta)
		return
	if GameFeel.is_frozen():
		return
	_speed += 620.0 * delta
	position.y += _speed * delta
	rotation += delta * (0.8 if is_owed else 0.0)
	if global_position.y > (floor_of.call() if floor_of.is_valid() else _floor):
		if is_owed:
			AudioManager.play_at(&"abra_dalar", global_position)
			GameFeel.spawn_particles(get_parent(), Vector2(global_position.x, _floor), 0, FOAM, 22)
		landed.emit()
		queue_free()


func cut() -> void:
	if is_cut:
		return
	if is_owed:
		GameManager.set_flag(_flag())
	_floor = global_position.y + drop
	super()
	queue_redraw()
