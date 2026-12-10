class_name GooseFlock
extends Node2D
## Göç eden yaban kazları: Kuş Yolu'nu izleyip doğuya, Bayterek'e doğru V düzeninde uçar.
## Arka plan sahnesinde durur, kamerayı izler; arada gökten geçer, sonra bir süre görünmez.

@export var count := 9
@export var period := 46.0 ## Bir geçiş ve ardındaki sessizlik, sn
@export var crossing := 28.0 ## Gökten geçiş süresi, sn
@export var height := 0.22 ## Ekran boyuna oranla
@export var spacing := Vector2(9, 4) ## V'nin kolları, px
@export var color := Color(0.06, 0.07, 0.12, 0.9)
@export var offset := 0.0 ## Döngünün başlangıcı, sn

var _time := 0.0


func _ready() -> void:
	z_index = -20
	process_priority = 100 # Kameradan sonra
	_time = offset
	visible = LivingWorld.effects(self) > 0


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var view := get_viewport_rect().size / camera.zoom
	var top_left := camera.get_screen_center_position() - view * 0.5
	var t := fposmod(_time, period) / crossing
	var drift := sin(_time * 0.21) * 6.0
	global_position = top_left + Vector2(lerpf(-60.0, view.x + 60.0, t), view.y * height + drift - t * 18.0)
	queue_redraw()


## Kazların gökteki yeri; 1'den büyükse görünmez.
func progress() -> float:
	return fposmod(_time, period) / crossing


func _draw() -> void:
	if progress() > 1.0:
		return
	for i in count:
		var arm := (i + 1) / 2
		var side := 1 if i % 2 else -1
		var at := Vector2(-arm * spacing.x, arm * spacing.y * side) if i > 0 else Vector2.ZERO
		var flap := sin(_time * 7.0 + i * 0.9)
		var wing := Vector2(2.5, -1.5 * flap)
		draw_line(at - wing, at, color, 1.0)
		draw_line(at, at + Vector2(wing.x, wing.y), color, 1.0)
		draw_rect(Rect2(at + Vector2(0, 0), Vector2(1, 1)), color)
