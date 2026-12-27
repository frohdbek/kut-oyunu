class_name Abra
extends AnimatableBody2D
## Pay-Tengis'in Abra'sı: Erlik'in denizinde yaşar, hem onun simgesi hem insanın koruyucusudur (Ögel M1, s. 440-441).
## Önüne bir suret bırakılınca (`Offering` → open) sudan kalkar; sırtına bineni karşıya taşır.
## `dives` aralığında dibe dalar: önce burnundan soluyup yavaşlar, alp eski köprünün tahtalarına geçer, Abra ötede çıkar.
## `hands`: boğulanların elleri sırtına uzanır, kabarcık çıkan yandan öbür yana geçilir. `gaze`: durur, tavanda asılı kalan
## suretlere (`AsiliSuret`) bakar; hepsi suya düşmeden yürümez.
## Kimse binmemişken alp'in bulunduğu yere gelir. Düğümün yeri batı ucunda sırtının ortasıdır.

const DEEP := 78.0 ## Dalınca inişi, px
const HALF := 64.0 ## Sırtın yarı boyu, px
const FOAM := Color(0.72, 0.36, 0.28)
const BONE := Color(0.66, 0.68, 0.66)
const DARK := Color(0.09, 0.08, 0.12)

@export var travel := 1204.0
@export var dives: PackedVector2Array ## Dalış aralıkları, batı ucundan px
@export var hands: PackedFloat32Array
@export var gaze := -1.0
@export var gaze_hint := "" ## Durunca altyazı
@export var cruise := 46.0
@export var seek := 150.0 ## Boşken alp'e gelişi, px/sn
@export var board_time := 0.7
@export var warn_reach := 92.0 ## Dalıştan bu kadar önce solumaya başlar, px
@export var hand_warn := 0.9 ## Zorluk çarpar
@export var hand_time := 0.7

var is_awake := false
var at := 0.0 ## Batı ucundan yol, px
var way := 1.0

var _home := Vector2.ZERO
var _sink := DEEP
var _hold := 0.0
var _time := 0.0
var _dip := 0.0
var _was_ridden := false
var _snort := 0.0
var _turning := false
var _hand_age := -1.0
var _hand_side := 1.0 ## Sırtın hangi yarısı
var _hand_round := 0
var _past := {} ## Bu geçişte olmuş anlar
var _gaze_left := 0.0

@onready var sensor: Area2D = $Sensor
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var hazard: Hazard = $Hazard
@onready var front: Node2D = $Front
@onready var light: Node2D = $EyeLight


func _ready() -> void:
	add_to_group(&"water_rafts")
	_home = global_position
	front.draw.connect(_draw_front)
	sprite.play(&"Idle")
	shape.disabled = true
	_place()


## Suret bırakıldı.
func open(instant := false) -> void:
	is_awake = true
	at = _wanted()
	if instant:
		_sink = 0.0
		return
	GameFeel.spawn_particles(get_parent(), global_position + Vector2(-76, 12 - DEEP), 0, FOAM, 14) # Suret suya düşer
	AudioManager.play_at(&"abra_kalkar", global_position)
	GameFeel.shake(4.0)


## Dirilince alp'in yakasında bekler.
func reset() -> void:
	_past.clear()
	_hand_age = -1.0
	_gaze_left = 0.0
	if is_awake:
		at = _wanted()


func is_ridden() -> bool:
	for body in sensor.get_overlapping_bodies():
		if body is Player and body.is_on_floor() and not body.is_dead():
			return true
	return false


## Kara suyun püskürttüğü alp buraya inebilir (BlackWater).
func landing_point() -> Vector2:
	return global_position + Vector2(way * 14.0, 0) if is_awake and _sink < 8.0 and not _is_leaving() else Vector2.INF


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	front.queue_redraw()
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if not is_awake or player == null or absf(player.global_position.y - _home.y) > 320.0:
		return
	var ridden := _sink < 12.0 and is_ridden()
	if ridden and not _was_ridden:
		_hold = board_time
		AudioManager.play_at(&"abra_solur", global_position)
		if at < 60.0:
			way = 1.0
		elif at > travel - 60.0:
			way = -1.0
		if at < 60.0 or at > travel - 60.0:
			_past.clear()
	_was_ridden = ridden
	_dip = lerpf(_dip, 3.0 if ridden else 0.0, 1.0 - exp(-6.0 * delta))
	_hold -= delta
	var zone := _zone(at)
	if zone != Vector2.ZERO: # Dipten geçer
		at = move_toward(at, zone.y + 0.5 if way > 0.0 else zone.x - 0.5, seek * delta)
	elif _gaze_left > 0.0:
		_gaze_left -= delta
		if _gaze_left <= 0.0 and _is_owed():
			_gaze_left = 0.1
		elif _gaze_left <= 0.0:
			AudioManager.play_at(&"abra_solur", global_position)
			sprite.play(&"Idle")
	elif ridden:
		if _hold <= 0.0:
			_carry(delta, player)
	else:
		_come(delta)
	_reach_up(delta, player, ridden)
	var goal := DEEP if _zone(at) != Vector2.ZERO or _turning else 0.0
	if goal > 0.0 and _sink < 2.0:
		AudioManager.play_at(&"abra_dalar", global_position)
		GameFeel.spawn_particles(get_parent(), global_position + Vector2(way * 60.0, 6), 0, FOAM, 18)
	if goal == 0.0 and _sink > DEEP - 2.0:
		AudioManager.play_at(&"abra_kalkar", global_position)
	_sink = move_toward(_sink, goal, (150.0 if goal > 0.0 else 110.0) * delta)
	if _turning and _sink >= DEEP - 0.5:
		way = -way
		_turning = false
	shape.disabled = _sink > 12.0
	sprite.flip_h = way < 0.0
	sprite.offset.x = -150.0 if way > 0.0 else -170.0
	light.position.x = way * 106.0
	light.visible = _sink < 40.0
	_place()


func _place() -> void:
	global_position = _home + Vector2(at, sin(_time * 1.3) * 1.2 + _sink + _dip)


## Sırtında alp varken gider.
func _carry(delta: float, player: Player) -> void:
	var before := at
	var speed := cruise
	if _is_leaving():
		speed *= 0.55
		_snort -= delta
		if _snort <= 0.0:
			_snort = 0.8
			AudioManager.play_at(&"abra_solur", global_position)
			GameFeel.spawn_particles(get_parent(), global_position + Vector2(way * 138.0, 2), 0, Color(0.8, 0.75, 0.7), 9)
	at = clampf(at + way * speed * delta, 0.0, travel)
	for moment in hands:
		if (before - moment) * (at - moment) <= 0.0 and not _past.has(moment):
			_past[moment] = true
			_hand_round = 2
			_call_hands(player)
	if gaze >= 0.0 and (before - gaze) * (at - gaze) <= 0.0 and not _past.has(&"gaze"):
		_past[&"gaze"] = true
		_gaze_left = 2.6
		sprite.play(&"Look")
		if _is_owed() and owner is Level:
			(owner as Level).hud.show_subtitle(gaze_hint)
		AudioManager.play_at(&"abra_bakar", global_position)


## Hakkı hâlâ tavanda mı asılı?
func _is_owed() -> bool:
	return get_tree().get_nodes_in_group(&"abra_payi").any(func(node: Node) -> bool: return not node.is_queued_for_deletion())


## Dalışa az kaldı mı?
func _is_leaving() -> bool:
	for zone in dives:
		var gap := (zone.x - at) if way > 0.0 else (at - zone.y)
		if gap >= 0.0 and gap < warn_reach:
			return true
	return false


## Alp'in durduğu yere, boşken.
func _come(delta: float) -> void:
	_hand_age = -1.0
	var goal := _wanted()
	if absf(goal - at) > 4.0:
		if signf(goal - at) != way:
			_turning = true
		elif _sink < 20.0:
			at = move_toward(at, goal, seek * delta)
	elif is_equal_approx(goal, 0.0) and way < 0.0 or is_equal_approx(goal, travel) and way > 0.0:
		_turning = true


func _wanted() -> float:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	if player == null:
		return 0.0
	var spot := clampf(player.global_position.x - _home.x, 0.0, travel)
	for zone in dives:
		if spot >= zone.x and spot <= zone.y: # Tahtaların üstünde: gittiği yanda bekler
			return zone.y + 0.5 if way > 0.0 else zone.x - 0.5
	return 0.0 if spot < 60.0 else (travel if spot > travel - 60.0 else spot)


func _zone(spot: float) -> Vector2:
	for zone in dives:
		if spot >= zone.x and spot <= zone.y:
			return zone
	return Vector2.ZERO


func _call_hands(player: Player) -> void:
	_hand_age = 0.0
	_hand_side = 1.0 if player.global_position.x >= global_position.x else -1.0
	AudioManager.play_at(&"eller_kabarir", global_position)


func _reach_up(delta: float, _player: Player, ridden: bool) -> void:
	if _hand_age < 0.0:
		return
	_hand_age += delta
	var warn := GameManager.warn_time(hand_warn)
	hazard.position.x = _hand_side * HALF * 0.5
	if _hand_age >= warn and _hand_age < warn + hand_time:
		hazard.strike(int(-_hand_side))
	elif _hand_age > warn + hand_time + 0.35:
		_hand_age = -1.0
		_hand_round -= 1
		if _hand_round > 0 and ridden:
			_call_hands(get_tree().get_first_node_in_group(&"player"))


func _draw_front() -> void:
	if not is_awake: # Suyun yüzünde iki kor göz
		var blink := 0.0 if fposmod(_time, 4.3) < 0.16 else 1.0
		for i in 2:
			var eye := Vector2(88.0 + i * 16.0, 14.0 - DEEP + sin(_time * 1.1) * 1.2)
			front.draw_circle(eye, 7.0, Color(1.0, 0.5, 0.15, 0.12 * blink))
			front.draw_rect(Rect2(eye.x - 2, eye.y - 1, 5, 3 * blink), Color(1.0, 0.62, 0.22))
			front.draw_rect(Rect2(eye.x, eye.y - 1, 1, 3 * blink), DARK)
			front.draw_rect(Rect2(eye.x - 9, eye.y + 3, 19, 1), Color(FOAM, 0.5))
		return
	if _sink < 34.0: # Yarılan su
		var line := 17.0 - _sink - _dip
		for i in 26:
			var x := -128.0 + i * 11.0
			var lap := sin(_time * 3.0 + i * 1.3)
			front.draw_rect(Rect2(x * way, line + lap * 1.2, 5.0 + lap * 3.0, 1), Color(FOAM, 0.45 + 0.25 * lap))
	if _hand_age < 0.0:
		return
	var warn := GameManager.warn_time(hand_warn)
	for i in 5:
		var x := _hand_side * (9.0 + i * 12.5)
		if _hand_age < warn: # Kabarcık ve parmak uçları
			var grow := _hand_age / warn
			front.draw_arc(Vector2(x, 7), 3.0 + 3.0 * fposmod(grow * 3.0 + i * 0.37, 1.0), PI, TAU, 8, Color(0.95, 0.4, 0.3, 0.9), 1.0)
			front.draw_rect(Rect2(x - 1, 6.0 - grow * 5.0, 2, 4), Color(BONE, grow))
		else:
			var out := clampf((_hand_age - warn) / 0.1, 0.0, 1.0) * clampf((warn + hand_time + 0.3 - _hand_age) / 0.25, 0.0, 1.0)
			_hand(Vector2(x, 10), (24.0 + i % 3 * 6.0) * out, clampf((_hand_age - warn) / 0.3, 0.0, 1.0), sin(_time * 7.0 + i) * 2.0)


func _hand(root: Vector2, tall: float, grip: float, sway: float) -> void:
	if tall < 3.0:
		return
	var wrist := root + Vector2(sway, -tall)
	for look: Array in [[4.0, DARK], [2.0, BONE]]:
		front.draw_line(root, wrist, look[1], look[0])
		for i in 4:
			var spread := lerpf(-0.9, 0.9, i / 3.0)
			var joint := wrist + Vector2(sin(spread), -cos(spread)) * 5.0
			front.draw_line(wrist, joint, look[1], look[0] * 0.8)
			front.draw_line(joint, joint + Vector2(sin(spread - signf(spread) * 1.4 * grip), -cos(spread * (1.0 + grip))) * 4.0, look[1], look[0] * 0.7)
