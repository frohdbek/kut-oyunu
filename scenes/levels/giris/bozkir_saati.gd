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
## Oba dağın eteğinde durur; alp uzaklaştıkça ikisi birden küçülüp sağa, doğuya kayar. Yerler ekran ortasına göredir.
@export var oba_from := Vector2(34, 6)
@export var oba_to := Vector2(158, 27)
@export var oba_shrink := 0.3
@export var oba_slide := 420.0 ## Yakınken hızlı küçülür: bu kadar karoda küçülmesi yavaşlar
@export_range(0.0, 1.0) var slide_share := 0.7 ## Yolun başındaki kaymanın payı; kalanı bütün yola yayılır
@export var massif_from := Vector2(96, 46) ## Dağın eteği; oba kadar kaymaz, daha uzaktadır
@export var massif_to := Vector2(150, 44)
@export var massif_shrink := 0.74
@export var haze := Color(1.0, 0.9, 0.76) ## Uzaklık pusu; oba uzaklaştıkça ona karışır
@export var smoke := Color(0.52, 0.45, 0.47, 0.5)
@export var day_smoke := Color(0.4, 0.27, 0.3, 0.62) ## Aydınlık gökte duman koyu görünür
@export var night_yurts := Color(0.5, 0.55, 0.86)
@export var lamp := Color(1.0, 0.72, 0.36)

var hour := 0.0 ## 0 ikindi sonu, 0.6 güneş ufka değer, 1 gece
var length := 1749.0 ## Bölümün eni, karo
var backdrop: Node ## Boşsa bölümün kendi arka planı; Gözcü Sırtı'nın ilk gecesi kendininkini verir
var asleep := 0.0 ## Oba uykuya daldıkça ocaklar söner, 0–1
var distance := 0.0 ## Alp'in obadan uzaklığı, 0–1

var bend := Viraj.new() ## Nöbet yerine varmadan yol döner; ufuk yansısına döner, oba yeniden doğuda belirir

var _time := 0.0

@onready var _back: Node = backdrop if backdrop != null else owner.get_node(^"Background")
@onready var red: Sprite2D = _back.get_node(^"SkyLayer/Red")
@onready var night: Sprite2D = _back.get_node(^"SkyLayer/Night")
@onready var sun: Sprite2D = _back.get_node(^"SkyLayer/Sun")
@onready var far: CanvasItem = _back.get_node(^"Far")
@onready var near: CanvasItem = _back.get_node(^"Near")
@onready var massif: Sprite2D = $Dag
@onready var skirt: Sprite2D = $Oba/Etek
@onready var middle: CanvasItem = _back.get_node(^"Middle")
@onready var oba: Node2D = $Oba
@onready var kayin: CanvasItem = $Oba/Kayin
@onready var lamps: Node2D = $Oba/Lamps

const SMOKES: Array[Vector2] = [Vector2(-118, 30), Vector2(-66, 12), Vector2(12, 10), Vector2(68, 13), Vector2(-34, -6), Vector2(46, -7), Vector2(110, 22)] ## Işığı yanan çadırların tündükleri

var _mirror: Sprite2D ## Dağın dönemeçten sonraki yansıması
var _marks := Node2D.new() ## Duman ve kapı ışıkları çadırların önünde çizilir


func _ready() -> void:
	process_priority = 200 # Kameradan sonra
	add_child(bend)
	bend.setup(_back, NobetYeri.BEND.x, NobetYeri.BEND.y, ["Far", "Near", "Middle"])
	add_child(_marks)
	_marks.draw.connect(_draw_marks)
	_mirror = massif.duplicate()
	_mirror.flip_h = true
	massif.add_sibling(_mirror)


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
	var middle_of_view := camera.get_screen_center_position()
	var swing := Vector2((float(bend.turn > 0.74) - bend.turn) * Viraj.SWEEP, 0.0) # Batıdan çıkan oba, dönemecin sonunda yeniden doğudan gelir
	oba.global_position = middle_of_view + oba_from.lerp(oba_to, slide) + swing
	oba.scale = Vector2.ONE * lerpf(1.0, oba_shrink, slide)
	massif.global_position = middle_of_view + massif_from.lerp(massif_to, slide) - Vector2(bend.turn * Viraj.SWEEP, 0.0)
	_mirror.visible = bend.turn > 0.0 # Dağ geniştir: eskisi soldan çıkarken yansıması sağdan girer
	_mirror.global_position = massif.global_position + Vector2(Viraj.SWEEP, 0.0)
	_mirror.scale = massif.scale
	massif.scale = Vector2.ONE * lerpf(1.0, massif_shrink, slide)
	var tint := oba_tints.sample(hour)
	var fog := haze * far.modulate
	skirt.modulate = tint.darkened(0.3 * (1.0 - slide)).lerp(fog, slide * 0.26).lerp(night_yurts, 0.55 * smoothstep(0.8, 1.0, hour)) # Ak keçe ay ışığında seçilir
	massif.modulate = tint.lerp(fog, 0.12 + slide * 0.14)
	_mirror.modulate = massif.modulate
	middle.modulate = near_tints.sample(hour)
	var geese := _back.get_node_or_null(^"Geese") as CanvasItem
	if geese != null: # Kuşlar karanlıkta konar
		geese.modulate.a = 1.0 - smoothstep(0.72, 0.9, hour)
	_marks.queue_redraw()
	kayin.modulate = kayin_tints.sample(hour)
	var lit := smoothstep(0.62, 0.86, hour)
	var out := asleep * (lamps.get_child_count() - 1)
	for i in lamps.get_child_count():
		var light: Sprite2D = lamps.get_child(i)
		light.modulate = Color(lamp, lit * (1.0 - clampf(out - (i * 3 + 1) % 7, 0.0, 1.0)) * (0.8 if UI.is_calm() else 0.68 + 0.14 * sin(_time * (4.0 + i) + i * 2.1)))


## Her çadırın tündüğünden ince duman yükselir, rüzgârla doğuya yatar; akşam kapısından ocağının ışığı görünür.
func _draw_marks() -> void:
	for light: Sprite2D in lamps.get_children():
		var size := maxf(oba.scale.x, 0.4)
		var door := to_local(light.global_position)
		_marks.draw_rect(Rect2((door + Vector2(-1.5, -1.5) * size), Vector2(3.0, 5.0) * size), Color(1.0, 0.86, 0.52, light.modulate.a * 1.2))
	var tint := day_smoke.lerp(smoke * oba_tints.sample(hour).lerp(Color.WHITE, 0.4), smoothstep(0.35, 0.8, hour))
	for i in SMOKES.size():
		var root := to_local(oba.to_global(SMOKES[i]))
		for j in 22:
			var rise := fposmod(j / 22.0 + _time * 0.035 + i * 0.31, 1.0)
			var at := root + Vector2(rise * rise * 26.0 + sin(rise * 7.0 + _time * 0.5 + i * 2.0) * 2.4 * rise, -rise * 58.0) * oba.scale.x
			_marks.draw_rect(Rect2(at, Vector2(1.0 + rise * 2.0, 2.0) * maxf(oba.scale.x, 0.5)), Color(tint, tint.a * (1.0 - rise) * smoothstep(0.0, 0.1, rise)))
