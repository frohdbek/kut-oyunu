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
@export var yurt_tint := Color(1.35, 1.32, 1.4)
@export var yurt_burnt := Color(0.95, 0.5, 0.5)
@export var smoke := Color(0.5, 0.5, 0.66, 0.42)

@export_group("Yakından")
@export var near: Node2D ## Yanan oba; sırta yaklaşınca ışıkların yerini alır
@export var near_anchor := 5830.0 ## Oba bu x'e bakınca ekranın ortasındadır, px
@export var near_scroll := 0.16
@export var near_horizon := 22.0 ## Ekran ortasından aşağıda oluşu: sırtın otları örtmesin, px
@export var near_from := 4800.0 ## Öndeki tepenin ardından yükselmeye başladığı ve yerine oturduğu x, px
@export var near_to := 5760.0
@export var near_depth := 128.0 ## Başta tepenin bu kadar altındadır, px
@export var near_leave := Vector2(12420, 13040) ## Yolun dönemeci: oba biraz daha büyür, ufukla birlikte doğuya kayıp ekrandan çıkar, px
@export var near_hill: Node2D ## Obanın ardından yükseldiği karaltı tepe
@export var hill_scroll := 0.09
@export var hill_horizon := 58.0 ## Tepenin sırtı ekran ortasından bu kadar aşağıda, px

var lit := 1.0 ## Ocakların ışığı; kutları çekilince söner
var burning := 0.0 ## 0 ocak ışıkları, 1 yangın

var bend := Viraj.new() ## Dönemece kadar ufuk yansımadır, Oba'nın kapısında kendisidir

var _time := 0.0
var _marks := Node2D.new()

@onready var tree: Node2D = $Tree
@onready var oba: Node2D = $Oba
@onready var yurts: Sprite2D = $Oba/Cadirlar
@onready var lights: Array[Sprite2D] = [$Oba/Ocak1, $Oba/Ocak2, $Oba/Ocak3, $Oba/Ocak4, $Oba/Ocak5, $Oba/Ocak6, $Oba/Ocak7]
@onready var _souls := KutGocu.new()


func _ready() -> void:
	process_priority = 200 # Kameradan sonra
	add_child(_marks)
	_marks.draw.connect(_draw_marks)
	add_child(_souls)
	add_child(bend)
	bend.setup(owner.get_node(^"Background"), near_leave.y, near_leave.x, ["Mountains", "Ridge", "Steppe"])


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	_time += delta
	var center := camera.get_screen_center_position()
	tree.global_position = center + Vector2((tree_anchor - center.x) * tree_scroll, horizon)
	oba.global_position = center + Vector2((oba_anchor - center.x) * oba_scroll, horizon)
	var share := smoothstep(near_from, near_to, center.x) if near != null else 0.0
	_souls.global_position = oba.global_position
	oba.modulate.a = 1.0 - smoothstep(0.0, 0.5, share)
	if near != null:
		near.visible = share > 0.0
		var leaving := 1.0 - bend.turn
		var slide := leaving * Viraj.SWEEP
		near.scale = Vector2.ONE * (1.0 + leaving * 0.25)
		near.visible = near.visible and leaving < 1.0
		near.global_position = center + Vector2((near_anchor - center.x) * near_scroll + slide, near_horizon + (1.0 - share) * near_depth)
		near_hill.visible = center.x > near_from - 300.0
		near_hill.modulate.a = smoothstep(near_from - 300.0, near_from, center.x) * (1.0 - smoothstep(0.5, 1.0, leaving))
		near_hill.global_position = center + Vector2((near_anchor - center.x) * hill_scroll + slide * 0.6, hill_horizon)
	_marks.global_position = oba.global_position
	_marks.modulate.a = oba.modulate.a
	_marks.queue_redraw()
	yurts.modulate = yurt_tint.lerp(yurt_burnt, burning)
	for i in lights.size():
		var light := lights[i]
		var flicker := 1.0 if UI.is_calm() else 0.86 + 0.14 * sin(_time * (5.0 + i) + i * 2.3)
		light.modulate = Color(lamp.lerp(fire, burning), lerpf(0.55 * lit, 0.9, burning) * flicker)
		var size := lerpf(0.09, 0.34 + 0.1 * (i % 3), burning)
		light.scale = Vector2(size, size * lerpf(1.0, 1.5, burning))


## Kapıdan görünen ocak ve tündükten çıkan ince duman; yangında duman kalınlaşıp kararır.
func _draw_marks() -> void:
	for i in lights.size():
		var door := lights[i].position
		_marks.draw_rect(Rect2(door - Vector2(1, 1), Vector2(2, 3)), Color(1.0, 0.86, 0.55, lights[i].modulate.a * 1.3))
		var rate := maxf(lit, burning) # Kutu gidenin ocağı tütmez
		if rate < 0.02:
			continue
		for j in 16:
			var rise := fposmod(j / 16.0 + _time * 0.04 + i * 0.37, 1.0)
			var at := door + Vector2(sin(rise * 6.0 + _time * 0.5 + i * 2.0) * 2.0 * rise + rise * rise * 13.0, -13.0 - rise * lerpf(27.0, 54.0, burning))
			var wide := 1.0 + rise * lerpf(1.0, 5.0, burning)
			_marks.draw_rect(Rect2(at.round(), Vector2(wide, 2.0)), Color(smoke.lerp(Color(0.24, 0.13, 0.16, 0.6), burning), smoke.a * (1.0 - rise) * rate))


func fell(instant := false) -> void:
	if instant:
		tree.hide()
		return
	var tween := create_tween()
	tween.tween_property(tree, "rotation_degrees", 88.0, fall_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(tree, "modulate:a", 0.0, 2.5)


## Uyuyanların kutu göğe çekilir, ocaklar ardından söner.
func rise_kuts() -> void:
	_souls.rise()
	create_tween().tween_property(self, "lit", 0.0, 7.0)


func burn(instant := false) -> void:
	create_tween().tween_property(self, "burning", 1.0, 0.0 if instant else 4.0)
