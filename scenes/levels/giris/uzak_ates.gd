class_name UzakAtes
extends Node2D
## Uzaktan görünen gözcü ateşi: ufuktaki sırtın üstünde tek bir ışık ve dumanı. Alp yaklaştıkça büyür,
## kaya geçidine girince gerçeğine bırakır.

const LIGHT := preload("res://assets/sprites/light.png")

const KINDLE_TIME := 2.2 ## Tutuşması, sn

@export var tint := Color(1.0, 0.62, 0.26)
@export var from := Vector2(-168, 10) ## Ekran ortasına göre yeri: göründüğünde ve geçide varınca
@export var to := Vector2(-112, 2)
@export var hill := Color8(40, 36, 58)

var share := 0.0 ## 0 en uzak, 1 geçidin ağzı
var strength := 0.0 ## Görünürlüğü

var _time := 0.0
var _glow := Sprite2D.new()


func _ready() -> void:
	process_priority = 201
	z_index = -19
	_glow.texture = LIGHT
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.material = add
	_glow.position.y = -4
	add_child(_glow)


func appear() -> void:
	create_tween().tween_property(self, "strength", 1.0, KINDLE_TIME).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	visible = strength > 0.01
	var camera := get_viewport().get_camera_2d()
	if not visible or camera == null:
		return
	_time += delta
	global_position = (camera.get_screen_center_position() + from.lerp(to, share)).round()
	modulate.a = strength
	var beat := 1.0 if UI.is_calm() else 0.84 + 0.1 * sin(_time * 9.0) + 0.06 * sin(_time * 21.0)
	_glow.modulate = Color(tint, beat)
	_glow.scale = Vector2.ONE * lerpf(0.55, 0.9, share) * lerpf(0.94, 1.0, beat)
	queue_redraw()


func _draw() -> void:
	var size := lerpf(1.8, 3.2, share)
	for i in 60: # Üstünde yandığı sırt
		var x := (i - 30) * 4.0
		var top := 1.0 + x * x * 0.0032 * (1.0 if x > 0.0 else 0.55)
		draw_rect(Rect2(x, roundf(top), 4, 160), hill)
	for i in 16: # Duman
		var rise := fposmod(i / 16.0 + _time * 0.05, 1.0)
		draw_rect(Rect2(roundf(sin(rise * 5.0 + _time * 0.3) * 3.0 + rise * 13.0), roundf(-6.0 - rise * 46.0 * size), 1.0 + rise * 2.0, 2.0), Color(0.5, 0.48, 0.58, 0.32 * (1.0 - rise)))
	draw_line(Vector2(9, 2), Vector2(9, -11 * size), Color(hill.darkened(0.35)), 1.0) # Tuğ
	draw_rect(Rect2(8, -11 * size, 3, 4 * size), hill.darkened(0.35))
	var high := 3.0 + size * 2.0 + (0.0 if UI.is_calm() else roundf(sin(_time * 11.0)))
	draw_rect(Rect2(-size - 1, -2, size * 2 + 2, 2), Color(1.0, 0.5, 0.16))
	draw_rect(Rect2(-size, -high, size * 2, high), Color(1.0, 0.72, 0.3))
	draw_rect(Rect2(-size * 0.5, -high * 0.6, size, high * 0.6), Color(1.0, 0.94, 0.72))
