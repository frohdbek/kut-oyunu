class_name BozkirKamerasi
extends Node
## Gün batımının kamerası: zemini ekranın alt dörtte birinde tutar, gök açılır. Zıplayan alp'i izlemez,
## alçalan zemini izler; hendeğin dibi ekranda kalır. Domuzla dövüşürken kamera uzaklaşır, zemin can barının üstünde kalır.

@export var ground_line := 203.0 ## Zeminin ekrandaki yeri, üstten px
@export var fight_line := 194.0
@export var follow := 3.2 ## Yeni zemine oturma hızı
@export var widen := 0.55 ## Domuzda uzaklaşmanın hızı, 1/sn
@export var settle := 0.4 ## Boss sahnesinin kendi dönüşü bu kadar sürer, sn

const HALF := 135.0

var _ground := 0.0
var _at := 0.0
var _wait := 0.0

@onready var level: GunBatimi = owner


func _ready() -> void:
	process_physics_priority = 100 # Alp yürüdükten sonra


## Yeniden başlarken ve açılıştan önce: kamera hemen yerine oturur.
func snap() -> void:
	var player := level.player
	_ground = player.global_position.y
	_at = _ground - ground_line + HALF
	_wait = 0.0
	player.camera_rest = Vector2(0, HALF - ground_line)
	player.camera.drag_vertical_enabled = false
	player.camera.position = player.camera_rest
	player.camera.reset_smoothing()


func _physics_process(delta: float) -> void:
	var player := level.player
	var is_wide := level.arena.is_open_wide()
	var camera := player.camera
	camera.wide = move_toward(camera.wide, float(is_wide), widen * delta) if not UI.is_calm() else float(is_wide)
	var line := (lerpf(ground_line, fight_line, camera.wide) - HALF) / camera.zoom.y + HALF # Ekrandaki yer, dünyadaki uzaklık
	player.camera_rest.y = HALF - line
	player.camera.drag_vertical_enabled = false
	if level.is_framing() or level.arena.is_blocked():
		_wait = settle
	_wait = maxf(_wait - delta, 0.0)
	if player.is_on_floor() or player.global_position.y > _ground:
		_ground = player.global_position.y
	if _wait > 0.0: # Kamera bir sahnenin elinde
		_at = player.camera.global_position.y
		return
	_at = lerpf(_at, _ground - line + HALF, 1.0 - exp(-follow * delta))
	player.camera.global_position.y = _at
