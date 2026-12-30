class_name KulYagmuru
extends Node2D
## Yangının külü (OT-209): ormanın çıkışında başlar, Oba'ya varışta seyrelip diner. Yavaş, dönerek düşen iri taneler ve
## aralarında sönmekte olan birkaç kor. Ekranı doldurur, kamera yürüdükçe derinliğine göre kayar.

const COUNT := 95
const SCREEN := Vector2(520, 300)

var amount := 0.0 ## 0 yok, 1 yoğun

var _time := 0.0
var _seeds: PackedVector4Array = []


func _init() -> void:
	z_index = 6
	process_priority = 210 # Kameradan sonra
	material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var random := RandomNumberGenerator.new()
	random.seed = 209
	for i in COUNT:
		_seeds.append(Vector4(random.randf(), random.randf(), random.randf(), random.randf()))


func _process(delta: float) -> void:
	_time += delta
	visible = amount > 0.01
	if visible:
		var camera := get_viewport().get_camera_2d()
		global_position = Vector2.ZERO if camera == null else camera.get_screen_center_position()
		queue_redraw()


func _draw() -> void:
	var shown := COUNT * amount * (0.45 if UI.is_calm() else 1.0)
	for i in ceili(shown):
		var pick := _seeds[i]
		var depth := 0.35 + pick.z * 0.9 # Yakındaki iri, hızlı ve silik
		var fall := _time * (9.0 + 15.0 * depth)
		var sway := sin(_time * (0.7 + pick.w) + i) * 7.0
		var at := Vector2(pick.x * SCREEN.x + _time * 11.0 * depth + sway - global_position.x * depth, pick.y * SCREEN.y + fall - global_position.y * depth)
		at = Vector2(fposmod(at.x, SCREEN.x), fposmod(at.y, SCREEN.y)) - SCREEN * 0.5
		var alpha := clampf(shown - i, 0.0, 1.0) * lerpf(0.34, 0.62, pick.w)
		var tint := Color(0.66, 0.63, 0.66, alpha)
		if i % 13 == 0: # Sönen kor
			tint = Color(1.0, 0.5, 0.2, alpha * (0.6 + 0.4 * sin(_time * 5.0 + i)))
		var turn := absf(sin(_time * (1.1 + pick.x) + i * 2.0)) # Döndükçe inceliyor
		var wide := 1.0 + float(depth > 0.75) + float(depth > 1.1)
		draw_rect(Rect2(at.round(), Vector2(wide, maxf(1.0, roundf(wide * turn)))), tint)
