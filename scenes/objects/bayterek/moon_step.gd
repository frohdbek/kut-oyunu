class_name MoonStep
extends StaticBody2D
## Ay basamağı: yalnızca ay ışığı vurunca vardır. Bulut ayı örtünce söner, üstündeki düşer; sönmeden önce titrer.
## Ayın düğümü çözülünce (`MoonCloud`) bulut çekilir, basamak o sürece hiç sönmez.

@export var lit_time := 3.4
@export var dark_time := 1.9
@export var blink_time := 0.7
@export var phase := 0.0
@export var dim := 0.1

var is_held := false
var is_lit := true

var _time := 0.0

@onready var sprite: Node2D = $Sprite
@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_time = phase


func hold(held: bool) -> void:
	is_held = held
	_time = 0.0


func reset() -> void:
	_time = phase


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	var t := fposmod(_time, lit_time + dark_time)
	var lit := is_held or t < lit_time
	if lit != is_lit:
		is_lit = lit
		shape.set_deferred(&"disabled", not lit)
	var glow := 1.0 if lit else dim
	if lit and not is_held and t > lit_time - blink_time:
		glow = 0.45 + 0.55 * absf(sin(t * 18.0))
	elif not lit and t > lit_time + dark_time - 0.5:
		glow = 0.35 # Işık geri geliyor
	sprite.modulate.a = move_toward(sprite.modulate.a, glow, delta * 8.0)
