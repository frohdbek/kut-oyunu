class_name YukselenCan
extends AnimatableBody2D
## Albastı ölünce göğe dönen canlar: kuyuda ağır ağır yükselir, alp üstüne basar. Yolunun sonunda söner,
## dipten yeniden doğar. Yolu noktalarla, varacağı yer halkayla görünür. Albastı yaşarken yoktur. Düğüm yolun dibidir.

@export var rise := 150.0 ## Yükseldiği yol, px
@export var speed := 46.0 ## px/sn
@export var phase := 0.0 ## 0–1
@export var rest_time := 0.9 ## Yolun başında ve sonunda bekleyiş, sn

var _time := 0.0
var _from := Vector2.ZERO

@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var lights: Node2D = $Lights


func _ready() -> void:
	add_to_group(&"yukselen")
	_from = global_position
	_time = phase * _period()
	if not AlbastiIzi.is_gone():
		hide()
		shape.disabled = true


func _period() -> float:
	return rise / speed + rest_time * 2.0 + 0.8


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen() or not AlbastiIzi.is_gone():
		return
	if not visible:
		show()
	_time = fposmod(_time + delta, _period())
	var travel := rise / speed
	var climbed := clampf((_time - rest_time) / travel, 0.0, 1.0)
	global_position = _from - Vector2(0, rise * climbed)
	var end := rest_time * 2.0 + travel
	var strength := clampf(_time / 0.4, 0.0, 1.0) if _time < end else 1.0 - (_time - end) / 0.8
	# Sönmeden önce titrer: üstündeki inmeyi bilir
	if _time > end - 0.7 and _time < end:
		strength = 0.72 + 0.28 * sin(_time * 34.0)
	lights.modulate.a = strength
	var gone := _time > end + 0.25
	if shape.disabled != gone:
		shape.set_deferred("disabled", gone)
	lights.position.y = sin(_time * 2.2) * 1.5
	queue_redraw()


func _draw() -> void:
	if AlbastiIzi.is_gone():
		_draw_way()
	var glow := lights.modulate.a if AlbastiIzi.is_gone() else 0.0
	for i in 5:
		var age := fposmod(_time * 0.8 + i * 0.2, 1.0)
		draw_rect(Rect2(-18.0 + i * 9.0, 8.0 + age * 30.0, 1, 3), Color(1.0, 0.7, 0.35, (1.0 - age) * 0.6 * glow))
	draw_rect(Rect2(-21, 0, 42, 1), Color(1.0, 0.86, 0.55, 0.75 * glow))
	draw_rect(Rect2(-18, 1, 36, 2), Color(0.95, 0.5, 0.25, 0.45 * glow))


## Işığın yolu: yukarı akan noktalar ve tepesinde söneceği yer. Söndüğünde de görünür.
func _draw_way() -> void:
	var dip := _from.y - global_position.y
	for i in int(rise / 12.0) + 1:
		var up := fposmod(i * 12.0 + _time * 16.0, rise)
		var fade := minf(minf(up, rise - up) / 18.0, 1.0)
		draw_rect(Rect2(-0.5, dip - up + 6.0, 1, 3), Color(1.0, 0.74, 0.42, 0.34 * fade))
	for i in 9: # Söneceği yerde asılı kalan közler
		var x := -20.0 + i * 5.0
		draw_rect(Rect2(x - 0.5, dip - rise + 0.06 * x * x * 0.2 + sin(_time * 1.6 + i) * 0.8, 1, 1 + i % 2), Color(1.0, 0.8, 0.5, 0.55 + 0.25 * sin(_time * 3.0 + i * 1.9)))
