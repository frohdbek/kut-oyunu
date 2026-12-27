class_name Terazi
extends Node2D
## Alacak terazisi: Erlik'in tartısı. Kutu içinde olan ağırdır, kefe yerinde durur. Ruh bedenden çıkınca boş beden
## hafifler ve karşı kefe onu yukarı çeker; ruh dönünce kefe ağır ağır iner, alp o arada kenara geçer.
## Kefeye taş asılıysa (`stones`) boş beden bile kalkmaz: önce taşların ipi ruhla koparılır.
## `locked` kefe yere zincirlidir, kol çözene kadar kıpırdamaz.
## Düğümün yeri alp'in kefesinin alttaki yeridir. Kimse binmemişken kefe alp'e yakın uçta bekler.

const STONE := preload("res://scenes/objects/tamu/kefe_tasi.tscn")
const CHAIN := Color(0.27, 0.26, 0.33)
const CHAIN_LIT := Color(0.45, 0.72, 0.95)

@export var terazi_id := "" ## Taşlı terazide zorunlu; kayda geçer
@export var rise := 144.0 ## Kefenin çıktığı yükseklik, px
@export var arm := 96.0 ## Kolun yarısı; karşı kefe bunun iki katı uzakta, px
@export var head := 74.0 ## Kolun, kefenin en yüksek yerinden yüksekliği, px
@export var has_beam := true ## Kapalıysa zincirler iki makaradan geçer (yüksek kuyu)
@export var stones := 0
@export var locked := false ## Zincirle yere bağlı; kol çözer (Lever.bound → open)
@export var anchor := 40.0 ## Zincirin yere bağlandığı uzaklık, px
@export var up_speed := 74.0
@export var down_speed := 32.0
@export var linger := 0.9 ## Ruh dönünce kefenin yukarıda beklemesi, sn
@export_file("*.tres") var load_image := "res://assets/sprites/terazi_yuk_lit.tres" ## Karşı kefenin yükü
@export var hint := "" ## İlk binişte altyazı

var at := 0.0 ## 0 altta, 1 yukarıda

var _left := 0
var _is_chained := false ## Zincirli başladı: sözü yalnızca zincirliyken
var _hold := 0.0
var _glow := 0.0
var _creak := 0.0
var _strain := 0.0
var _was_empty := false
var _was_moving := false

@onready var pan: AnimatableBody2D = $Pan
@onready var sensor: Area2D = $Pan/Sensor
@onready var counter: Node2D = $Counter
@onready var beam: Sprite2D = $Beam


func _ready() -> void:
	add_to_group(&"teraziler")
	var image := load(load_image) as Texture2D
	$Counter/Load.texture = image
	$Counter/Load.position.y = 4.0 - image.get_height() * 0.5
	beam.visible = has_beam
	$Head.visible = has_beam
	beam.scale.x = arm / 112.0
	beam.position = Vector2(arm, -rise - head)
	$Head.position = beam.position
	_left = stones
	_is_chained = locked
	if not terazi_id.is_empty() and GameManager.has_flag(_flag()):
		_left = 0
	for i in _left:
		var stone := STONE.instantiate() as KefeTasi
		stone.position = Vector2(-20.0 + 40.0 * i / maxf(stones - 1, 1.0), 12.0)
		pan.add_child(stone)
		stone.dropped.connect(_on_stone_dropped)
	reset.call_deferred()


func reset() -> void:
	at = _near_end()
	_place()


## Kol çekildi: yerdeki zincir kopar.
func open(instant := false) -> void:
	locked = false
	if instant:
		return
	_strain = 1.0
	AudioManager.play_at(&"zincir_kopar", pan.global_position)
	GameFeel.shake(2.0)


func rider() -> Player:
	for body in sensor.get_overlapping_bodies():
		if body is Player and body.is_on_floor() and body.global_position.y < pan.global_position.y + 12.0: # Altında duran sayılmaz
			return body
	return null


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or absf(player.global_position.x - global_position.x) > 700.0:
		return
	var on := rider()
	var is_light := on != null and on.is_spirit_out()
	if on != null and _is_chained and not locked:
		pass
	elif on != null and not hint.is_empty() and not GameManager.has_flag("ipucu:terazi:" + terazi_id):
		GameManager.set_flag("ipucu:terazi:" + terazi_id)
		(owner as Level).hud.show_subtitle(hint)
	_glow = move_toward(_glow, 1.0 if is_light else 0.0, delta * 3.0)
	var goal := at
	var speed := 0.0
	if is_light:
		_hold = linger
		if _left > 0 or locked:
			_struggle(delta)
		else:
			goal = 1.0
			speed = up_speed
	elif on != null:
		_hold -= delta
		if _hold <= 0.0:
			goal = 0.0
			speed = down_speed
	else:
		_hold = 0.4
		goal = _near_end()
		speed = 150.0
	if is_light and not _was_empty:
		AudioManager.play_at(&"terazi_kalkar", pan.global_position)
	_was_empty = is_light
	var room := absf(goal - at) * rise
	at = move_toward(at, goal, speed * clampf(room / 26.0, 0.25, 1.0) / rise * delta)
	var is_moving := room > 0.5 and speed > 0.0
	if _was_moving and not is_moving and on != null: # Oturur
		AudioManager.play_at(&"block_1", pan.global_position)
		GameFeel.shake(1.0)
	_was_moving = is_moving
	_creak -= delta
	if is_moving and _creak <= 0.0:
		_creak = 0.9
		AudioManager.play_at(&"terazi_gicir", pan.global_position)
	_strain = move_toward(_strain, 0.0, delta * 4.0)
	_place()
	if on != null and on.global_position.y > pan.global_position.y: # Zemine basan bedeni de tabak kaldırır
		on.global_position.y = pan.global_position.y - 0.1


## Taşlar tutuyor: kefe titrer, bir karış kalkar, geri iner.
func _struggle(delta: float) -> void:
	_creak -= delta
	if _creak > 0.0:
		return
	_creak = 1.5
	_strain = 1.0
	AudioManager.play_at(&"terazi_gicir", pan.global_position)
	for node in pan.get_children():
		if node is KefeTasi:
			node.shake()


func _on_stone_dropped() -> void:
	_left -= 1
	_strain = 1.0
	GameFeel.shake(1.6)
	if _left == 0 and not terazi_id.is_empty():
		GameManager.set_flag(_flag())


func _flag() -> String:
	return "terazi:" + terazi_id


func _place() -> void:
	pan.position = Vector2(0, -rise * at - sin(_strain * PI) * 5.0)
	counter.position = Vector2(arm * 2.0, -rise * (1.0 - at) + sin(_strain * PI) * 5.0)
	beam.rotation = _tilt()
	queue_redraw()


func _tilt() -> float:
	return (at - 0.5) * 0.42


func _near_end() -> float:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null or locked:
		return 0.0
	return 1.0 if player.global_position.y < global_position.y - rise * 0.5 - 8.0 else 0.0


func _draw() -> void:
	var middle := Vector2(arm, -rise - head)
	for side in 2:
		var tray := pan.position if side == 0 else counter.position
		var top := Vector2(tray.x, middle.y)
		if has_beam:
			top = middle + Vector2((-arm if side == 0 else arm), 0).rotated(_tilt())
		else:
			_wheel(top)
		var ring := tray + Vector2(0, -58)
		_chain(top, ring)
		for edge: float in [-31.0, 31.0]:
			_chain(ring, tray + Vector2(edge, 0))
	if locked:
		for edge: float in [-24.0, 24.0]:
			_chain(pan.position + Vector2(edge, 6), Vector2(edge * 0.6, anchor))
			draw_rect(Rect2(edge * 0.6 - 5, anchor - 3, 10, 5), CHAIN.darkened(0.4))
	if has_beam:
		_chain(middle + Vector2(0, -36), middle + Vector2(0, -140))
	else:
		draw_line(Vector2(0, middle.y - 9), Vector2(arm * 2.0, middle.y - 9), CHAIN, 2.0)


func _wheel(center: Vector2) -> void:
	draw_circle(center, 9.0, Color(0.09, 0.08, 0.12))
	draw_arc(center, 8.0, 0.0, TAU, 20, Color(0.5, 0.37, 0.2), 2.0)
	for i in 4:
		draw_line(center, center + Vector2.from_angle(at * rise / 9.0 + i * TAU / 4.0) * 7.0, Color(0.36, 0.27, 0.17), 1.0)


func _chain(from: Vector2, to: Vector2) -> void:
	var count := maxi(int(from.distance_to(to) / 5.0), 1)
	var tone := CHAIN.lerp(CHAIN_LIT, _glow * 0.7)
	for i in count:
		var spot := from.lerp(to, i / float(count)).round()
		var wide := 1.0 if i % 2 else 3.0
		draw_rect(Rect2(spot.x - wide * 0.5, spot.y, wide, 4.0), tone if i % 2 else tone.darkened(0.3))
