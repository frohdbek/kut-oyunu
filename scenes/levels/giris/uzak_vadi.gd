class_name UzakVadi
extends Node2D
## Gözcü Sırtı'nın ufku: vadideki ulu kayın ve obanın ışıkları. Kamerayı uzak dağlar gibi ağır izler.
## Kayın bir kez devrilir; oba tutuşunca ışıklar kızıla döner. Doğudaki sırta çıkarken yangın yakından açılır (`near`).

@export var tree_anchor := 1560.0 ## Kayın bu x'e bakınca ekranın ortasındadır, px
@export var tree_scroll := 0.14
@export var oba_anchor := 3900.0
@export var oba_scroll := 0.045
@export var horizon := 44.0 ## Ufkun ekran ortasından aşağıda oluşu, px
@export var fall_time := 2.4
@export var fire := Color(1.0, 0.36, 0.14)
@export var lamp := Color(1.0, 0.78, 0.45)

@export_group("Yakından")
@export var near: Node2D ## Yanan oba; sırta yaklaşınca ışıkların yerini alır
@export var near_anchor := 5830.0 ## Oba bu x'e bakınca ekranın ortasındadır, px
@export var near_scroll := 0.16
@export var near_horizon := 22.0 ## Ekran ortasından aşağıda oluşu: sırtın otları örtmesin, px
@export var near_from := 4700.0 ## Belirmeye başladığı ve tam göründüğü x, px
@export var near_to := 5300.0

var burning := 0.0 ## 0 ocak ışıkları, 1 yangın

var _time := 0.0

@onready var tree: Node2D = $Tree
@onready var oba: Node2D = $Oba


func _ready() -> void:
	process_priority = 200 # Kameradan sonra


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	_time += delta
	var center := camera.get_screen_center_position()
	tree.global_position = center + Vector2((tree_anchor - center.x) * tree_scroll, horizon)
	oba.global_position = center + Vector2((oba_anchor - center.x) * oba_scroll, horizon)
	var share := smoothstep(near_from, near_to, center.x) if near != null else 0.0
	oba.modulate.a = 1.0 - share
	if near != null:
		near.visible = share > 0.0
		near.modulate.a = share
		near.global_position = center + Vector2((near_anchor - center.x) * near_scroll, near_horizon)
	for i in oba.get_child_count():
		var light: Sprite2D = oba.get_child(i)
		var flicker := 1.0 if UI.is_calm() else 0.86 + 0.14 * sin(_time * (5.0 + i) + i * 2.3)
		light.modulate = Color(lamp.lerp(fire, burning), lerpf(0.55, 0.9, burning) * flicker)
		var size := lerpf(0.09, 0.34 + 0.1 * (i % 3), burning)
		light.scale = Vector2(size, size * lerpf(1.0, 1.5, burning))


func fell(instant := false) -> void:
	if instant:
		tree.hide()
		return
	var tween := create_tween()
	tween.tween_property(tree, "rotation_degrees", 88.0, fall_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(tree, "modulate:a", 0.0, 2.5)


func burn(instant := false) -> void:
	create_tween().tween_property(self, "burning", 1.0, 0.0 if instant else 4.0)
