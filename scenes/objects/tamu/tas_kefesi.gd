class_name TasKefesi
extends Node2D
## Alacak terazisinin tersi: burada kefeyi alp değil, obanın damgalı taşları doldurur. Tavanda asılı taşların (`AsiliSuret`)
## ipini ruh çözer; taş kefeye düştükçe kefe iner, kolun öbür ucundaki demir kapı kalkar. Kayda geçer (`tas_kefesi:<id>`).
## Düğümün yeri zemindedir, kefenin altında; kapı `arm` * 2 sağdadır.

const HANGING := preload("res://scenes/objects/tamu/asili_tas.tscn")
const BAR := Color(0.1, 0.09, 0.13)
const BAR_LIT := Color(0.27, 0.24, 0.3)
const TALL := 66.0 ## Kapının boyu, px

@export var scale_id := ""
@export var arm := 76.0
@export var pivot := 66.0 ## Kolun yerden yüksekliği, px
@export var swing := 36.0 ## Kefenin ortadan inişi ve çıkışı, px
@export var hang := 172.0 ## Taşların yerden yüksekliği, px
@export var chain := 60.0
@export var stones := 3

var landed := 0
var at := 0.0 ## 0 kefe yukarıda, kapı kapalı; 1 kefe dolu

var _speed := 0.0
var _creak := 0.0

@onready var tray: Node2D = $Tray
@onready var beam: Sprite2D = $Beam
@onready var gate: AnimatableBody2D = $Gate
@onready var pile: Node2D = $Tray/Pile


func _ready() -> void:
	beam.scale.x = arm / 112.0
	beam.position = Vector2(arm, -pivot)
	$Head.position = beam.position
	if GameManager.has_flag(_flag()):
		landed = stones
		at = 1.0
	for i in stones:
		var image := Sprite2D.new()
		image.texture = load("res://assets/sprites/kefe_tasi_lit.tres")
		image.region_enabled = true
		image.region_rect = Rect2(0, 16, 32, 28)
		image.position = Vector2(-16 + i * 16, -14 - (7 if i == 1 else 0))
		image.visible = i < landed
		pile.add_child(image)
		if landed == 0:
			var stone := HANGING.instantiate() as AsiliSuret
			stone.position = Vector2(-26 + i * 26, -hang - (22 if i == 1 else 0))
			stone.chain = chain
			stone.drop = 40.0
			add_child(stone)
			stone.landed.connect(_on_landed.bind(i))
			stone.floor_of = func() -> float: return tray.global_position.y - 30.0
	_place()


func _flag() -> String:
	return "tas_kefesi:" + scale_id


func _on_landed(i: int) -> void:
	landed += 1
	pile.get_child(i).show()
	AudioManager.play_at(&"block_1", tray.global_position)
	AudioManager.play_at(&"terazi_gicir", tray.global_position)
	GameFeel.spawn_particles(self, tray.global_position + Vector2(0, -8), 0, Color(0.6, 0.55, 0.5), 10)
	GameFeel.shake(2.2)
	_speed = 0.9
	if landed == stones:
		GameManager.set_flag(_flag())
		AudioManager.play_at(&"gate", gate.global_position)


## Yarım kalan tartı dinlenince baştan kurulur.
func reset() -> void:
	if landed > 0 and landed < stones:
		landed = 0
		at = 0.0
		for child in get_children():
			if child is AsiliSuret:
				child.queue_free()
		for image in pile.get_children():
			pile.remove_child(image)
			image.queue_free()
		_ready()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	var goal := landed / float(stones)
	_speed += ((goal - at) * 26.0 - _speed * 4.2) * delta # Taş düşünce sallanıp oturur
	at = clampf(at + _speed * delta, 0.0, 1.0)
	_place()


func _place() -> void:
	var lift := (at - 0.5) * 2.0 * swing
	tray.position = Vector2(0, -pivot + lift)
	beam.rotation = -asin(clampf(lift / arm, -1.0, 1.0))
	gate.position = Vector2(arm * 2.0, -at * swing * 2.0)
	queue_redraw()


func _draw() -> void:
	var middle := Vector2(arm, -pivot)
	draw_rect(Rect2(middle.x - 5, middle.y, 10, pivot), BAR) # Ayak
	draw_rect(Rect2(middle.x - 4, middle.y, 2, pivot), BAR_LIT.darkened(0.3))
	draw_rect(Rect2(middle.x - 14, -6, 28, 6), BAR)
	var gate_top := gate.position + Vector2(0, -TALL)
	var tip := middle + Vector2(arm, 0).rotated(beam.rotation)
	draw_line(tip, gate_top + Vector2(0, 4), BAR_LIT, 2.0)
	draw_line(tip + Vector2(3, 0), gate_top + Vector2(3, 4), BAR, 2.0)
	for i in 5: # Parmaklık
		var x := gate_top.x - 14.0 + i * 7.0
		draw_rect(Rect2(x - 2, gate_top.y, 4, TALL), BAR)
		draw_rect(Rect2(x - 1, gate_top.y, 1, TALL - 4), BAR_LIT)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 2, gate_top.y + TALL - 6), Vector2(x + 2, gate_top.y + TALL - 6), Vector2(x, gate_top.y + TALL)]), BAR_LIT)
	for y: float in [4.0, 30.0, 52.0]:
		draw_rect(Rect2(gate_top.x - 18, gate_top.y + y, 36, 4), BAR)
		draw_rect(Rect2(gate_top.x - 18, gate_top.y + y, 36, 1), BAR_LIT)
