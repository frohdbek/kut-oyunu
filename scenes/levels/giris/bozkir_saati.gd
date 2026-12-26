class_name BozkirSaati
extends Node2D
## Gün batımının saati: alp batıya ilerledikçe güneş alçalır, gök altından kızıla, sonra yıldızlı geceye döner.
## Uzak sırtların rengi göğe uyar. Doğuda kalan sağlam oba küçülür, akşam olunca ocakları yanar.

@export var sun_from := 74.0 ## Güneşin ekrandaki yüksekliği, saat 0'da, px
@export var sun_to := 232.0 ## Saat 0.72'de: sırtların ardında
@export var sun_x := 112.0
@export var far_tints: Gradient
@export var near_tints: Gradient
@export var oba_tints: Gradient
@export var kayin_tints: Gradient ## Ulu kayın, gece Gözcü Sırtı'nda devrilecek olan ağaçtır
@export var oba_from := Vector2(-6, 41) ## Obanın ekran ortasına göre yeri; başta ve sonda
@export var oba_to := Vector2(150, 50)
@export var oba_slide := 230.0 ## Oba yakınken uzak dağlardan ağır kayar; bu kadar karoda kayması azalır
@export_range(0.0, 1.0) var slide_share := 0.72 ## Yolun başındaki kaymanın payı; kalanı bütün yola yayılır
@export var oba_rise := 40.0 ## Son yokuşta alp geriye bakınca oba sırtın üstünden görünür, px
@export var oba_shrink := 0.55
@export var hill_color := Color8(67, 54, 63) ## Obanın çizimindeki tepenin rengi
@export var hill_from := 0.6 ## Oba bu uzaklıktan sonra bir tepenin üstünde durur; tepe sırtın ardına kadar iner
@export var lamp := Color(1.0, 0.72, 0.36)

var hour := 0.0 ## 0 ikindi sonu, 0.6 güneş ufka değer, 1 gece
var length := 1749.0 ## Bölümün eni, karo
var backdrop: Node ## Boşsa bölümün kendi arka planı; Gözcü Sırtı'nın ilk gecesi kendininkini verir
var asleep := 0.0 ## Oba uykuya daldıkça ocaklar söner, 0–1
var distance := 0.0 ## Alp'in obadan uzaklığı, 0–1

var _time := 0.0

@onready var _back: Node = backdrop if backdrop != null else owner.get_node(^"Background")
@onready var red: Sprite2D = _back.get_node(^"SkyLayer/Red")
@onready var night: Sprite2D = _back.get_node(^"SkyLayer/Night")
@onready var sun: Sprite2D = _back.get_node(^"SkyLayer/Sun")
@onready var far: CanvasItem = _back.get_node(^"Far")
@onready var near: CanvasItem = _back.get_node(^"Near")
@onready var oba: Node2D = $Oba
@onready var kayin: CanvasItem = $Oba/Kayin
@onready var lamps: Node2D = $Oba/Lamps

var _hill := Polygon2D.new()


func _ready() -> void:
	process_priority = 200 # Kameradan sonra
	var edge := PackedVector2Array()
	for i in 41:
		var x := lerpf(-460.0, 460.0, i / 40.0)
		edge.append(Vector2(x, 6.0 + x * x * 0.00062))
	edge.append_array([Vector2(460, 300), Vector2(-460, 300)])
	_hill.polygon = edge
	oba.add_child(_hill)
	oba.move_child(_hill, 0)


func _process(delta: float) -> void:
	_time += delta
	red.modulate.a = smoothstep(0.22, 0.58, hour)
	night.modulate.a = smoothstep(0.68, 0.97, hour)
	sun.position = Vector2(sun_x, lerpf(sun_from, sun_to, hour / 0.72))
	sun.modulate = Color(1, lerpf(1.0, 0.72, smoothstep(0.2, 0.6, hour)), lerpf(1.0, 0.6, smoothstep(0.2, 0.6, hour)), 1.0 - smoothstep(0.72, 0.8, hour))
	sun.scale = Vector2.ONE * lerpf(1.0, 1.35, smoothstep(0.1, 0.6, hour)) # Ufka yaklaşınca büyür
	far.modulate = far_tints.sample(hour)
	near.modulate = near_tints.sample(hour)
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var slide := slide_share * (1.0 - exp(-distance * length / oba_slide)) + (1.0 - slide_share) * distance
	var at := Vector2(lerpf(oba_from.x, oba_to.x, slide), lerpf(oba_from.y, oba_to.y, distance) - oba_rise * smoothstep(0.7, 0.86, distance))
	oba.global_position = camera.get_screen_center_position() + at
	oba.scale = Vector2.ONE * lerpf(1.0, oba_shrink, distance)
	($Oba/Sprite as CanvasItem).self_modulate = oba_tints.sample(hour)
	_hill.visible = distance > hill_from
	_hill.color = hill_color * oba_tints.sample(hour)
	kayin.modulate = kayin_tints.sample(hour)
	var lit := smoothstep(0.62, 0.86, hour)
	var out := asleep * (lamps.get_child_count() - 1)
	for i in lamps.get_child_count():
		var light: Sprite2D = lamps.get_child(i)
		light.modulate = Color(lamp, lit * (1.0 - clampf(out - (i * 3 + 1) % 7, 0.0, 1.0)) * (0.8 if UI.is_calm() else 0.68 + 0.14 * sin(_time * (4.0 + i) + i * 2.1)))
