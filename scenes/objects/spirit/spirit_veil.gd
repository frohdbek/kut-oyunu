class_name SpiritVeil
extends StaticBody2D
## Ruh perdesi: bedeni durdurur, ruhu geçirir. Bağlı mührü (SpiritSeal) çözülünce dağılır, süreli mühürde geri örülür.

@export var size := Vector2(10, 64) ## Alt kenarı zemine oturur
@export var open_time := 0.8
@export var color := Color(0.4, 0.72, 0.95)

var is_open := false

var _time := 0.0
var _tween: Tween

@onready var shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position.y = -size.y * 0.5


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-size.x * 0.5, -size.y, size.x, size.y), Color(color, 0.16))
	for x in int(size.x):
		for i in 4:
			var top := fposmod(x * 23.0 + i * size.y / 4.0 + _time * (9.0 + x % 3 * 5.0), size.y)
			var length := minf(6.0 + (x * 7 + i * 5) % 9, top)
			draw_rect(Rect2(x - size.x * 0.5, -roundf(top), 1, roundf(length)), Color(color.lightened(0.35), 0.2 + 0.12 * ((x + i) % 4)))


func open(instant := false) -> void:
	is_open = true
	shape.set_deferred("disabled", true)
	if instant:
		hide()
		return
	_fade(0.0)
	_tween.tween_callback(hide)


func close() -> void:
	is_open = false
	shape.set_deferred("disabled", false)
	show()
	_fade(1.0)


func _fade(alpha: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", alpha, open_time)
