class_name SallananBesik
extends AnimatableBody2D
## Tavandan asılı beşik: ninniyle sallanır, ninni kesilince durur; üstüne basılır. Düğüm ipin bağlandığı yerdir.
## Çukurun üstünden ancak bunlarla geçilir. Ninni salonu yoksa ya da sustuysa ortada durur.

const HANGER := 72.0 ## Resimdeki ipin boyu: tepesinden beşiğin kenarına, px

@export var rope := 180.0 ## İpin ucundan beşiğin kenarına, px
@export var swing := 46.0 ## Yana savruluş, px
@export var period := 3.4 ## Bir gidiş dönüş, sn
@export var phase := 0.0 ## 0–1
@export var is_solid := true ## Kapalıysa yalnızca süs: gövdesi yok

var _time := 0.0
var _hall: NinniSalonu
var _anchor := Vector2.ZERO

@onready var sprite: Node2D = $Sprite
@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_time = phase * period
	_anchor = global_position
	shape.disabled = not is_solid
	shape.position.y = 3.0
	_place()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	if _hall == null:
		_hall = get_tree().get_first_node_in_group(&"ninni")
	var tempo: float = _hall.tempo if _hall != null else 0.0
	var half := floori(_time * 2.0 / period + 0.5)
	_time += delta * tempo
	if is_solid and tempo > 0.3 and floori(_time * 2.0 / period + 0.5) != half: # Ucunda gıcırdar
		AudioManager.play_at(&"besik_gicir", global_position)
	_place()


# Gövde beşiğin kenarındadır ve yatay kalır; resim ipin bağlandığı yerden eğilir.
func _place() -> void:
	var lean := asin(clampf(sin(_time * TAU / period) * swing / rope, -0.95, 0.95))
	var reach := Vector2(sin(lean), cos(lean))
	global_position = _anchor + reach * rope
	sprite.position = -reach * HANGER
	sprite.rotation = -lean
	queue_redraw()


func _draw() -> void:
	var top := sprite.position.normalized() * rope
	for side: float in [-10.0, 10.0]:
		var foot := sprite.position + Vector2(side, 0).rotated(sprite.rotation)
		draw_line(top + Vector2(side * 0.4, 0), foot, Color("4e453d"), 1.0)
		draw_line(top + Vector2(side * 0.4 + 1, 0), foot + Vector2(1, 0), Color("776a56"), 1.0)
