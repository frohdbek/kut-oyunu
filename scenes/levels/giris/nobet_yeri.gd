class_name NobetYeri
extends Node2D
## Gözcünün nöbet yeri: kule, çadır, çentikli direk, bezli ardıç, yay askısı ve batısındaki geçilmez orman.
## Gün batımının sonunda da Gözcü Sırtı'nın başında da aynı yerde durur, düğümün yeri bölümün (0, 0) noktasıdır.
## Uzaktan bakınca ufukta küçük durur; alp yaklaştıkça büyür, yolun kıyısına iner ve ateşe varınca kendi yerine oturur.

const FIRE := Vector2(120, 320)
const KINDLE_TIME := 2.2 ## Uzaktan görülen ateşin tutuşması, sn

@export var near := 140.0 ## Ateş ekranın ortasına bu kadar yakınken her şey kendi yerindedir, px
@export var span := 30.0 ## Uzaklaştıkça ateşin ekranda daha ne kadar kayacağı, px
@export var depth := 1100.0 ## Küçülmenin hızı: bu kadar ötede yarı boyda, px
@export var horizon := 41.0 ## Ufkun ekran ortasından aşağıda oluşu, px
@export var crest := 47.0 ## Yolun ardındaki sırtın üstü, ekran ortasından aşağıda, px
@export var far_tint := Color(0.5, 0.42, 0.56)
@export var smoke := Color(0.62, 0.58, 0.68, 0.3)
@export var turn_at := -176.0 ## Ormana bu kadar sokulan alp döner, px
@export var turn_to := -96.0

var strength := 1.0 ## Uzaktaki ateşin parlaklığı; gün batımında `appear` ile tutuşur

var _time := 0.0
var _is_turning := false
var _turns := 0
var _kit: Array[Node2D] = [] ## Ateşle birlikte uzaklaşan, bölümün kendi nesneleri
var _homes: Array[Vector2] = []

@onready var back: Node2D = $Geri
@onready var spark: Sprite2D = $Geri/Uzak
@onready var level: Level = owner


func _ready() -> void:
	process_priority = 201 # Kameradan sonra
	for id: NodePath in [^"GozcuAtesi", ^"GozcuTugu", ^"AtKazigi", ^"KopukIp"]:
		var part := level.get_node_or_null(id) as Node2D
		if part != null:
			_kit.append(part)
			_homes.append(part.position)
	for spot in find_children("*", "LoreSpot"):
		(spot as LoreSpot).lines = PackedStringArray(GirisMetni.NOBET_YERI[spot.name])
		(spot as LoreSpot).owner = level # Sözü bölümün altyazısı söyler


func appear() -> void:
	create_tween().tween_property(self, "strength", 1.0, KINDLE_TIME).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var center := camera.get_screen_center_position()
	var gap := center.x - FIRE.x
	var size := 1.0
	var at := FIRE
	if gap > near:
		size = 1.0 / (1.0 + (gap - near) / depth)
		at.x = center.x - near - span * (1.0 - exp(-(gap - near) / span))
		at.y = center.y + lerpf(horizon, crest, minf(size / 0.6, 1.0)) # Uzakta ufkun sırtında, yaklaşınca yolun kıyısında
		at.y = lerpf(at.y, FIRE.y, smoothstep(0.6, 1.0, size))
	var place := Transform2D(0.0, Vector2.ONE * size, 0.0, at - FIRE * size)
	var is_far := size < 0.6
	var tint := far_tint.lerp(Color.WHITE, smoothstep(0.15, 0.95, size))
	back.transform = place
	back.z_index = -17 if is_far else -4
	back.modulate = Color(tint, smoothstep(0.0, 0.25, strength))
	for i in _kit.size():
		var part := _kit[i]
		if is_instance_valid(part):
			part.global_transform = place * Transform2D(0.0, _homes[i])
			part.z_index = -17 if is_far else -2
			part.modulate = Color.WHITE if i == 0 else tint
			part.modulate.a = smoothstep(0.0, 0.25, strength)
	_dim_fire(size)
	queue_redraw()


## Uzaktaki ateş ne çevresini aydınlatır ne duyulur; yalnızca parlar.
func _dim_fire(size: float) -> void:
	var share := smoothstep(0.7, 1.0, size)
	var fire := _kit[0]
	for light in fire.find_children("*", "PointLight2D", true, false):
		light.visible = share > 0.0
		(light as PointLight2D).energy *= share
	(fire.get_node(^"Crackle") as AudioStreamPlayer2D).volume_db = linear_to_db(maxf(share, 0.001))
	fire.modulate.a = strength
	var beat := 1.0 if UI.is_calm() else 0.86 + 0.1 * sin(_time * 9.0) + 0.04 * sin(_time * 21.0)
	spark.modulate.a = (1.0 - share) * beat * strength
	spark.scale = Vector2.ONE * (0.42 + 0.35 * size) / size


func _draw() -> void:
	if back.scale.x > 0.75 or strength < 0.05:
		return
	var size := back.scale.x
	var base := back.transform * (FIRE + Vector2(0, -18))
	for i in 18: # Dumanı
		var rise := fposmod(i / 18.0 + _time * 0.045, 1.0)
		var spot := base + Vector2(sin(rise * 5.0 + _time * 0.3) * 3.0 + rise * 16.0, -rise * (34.0 + 90.0 * size))
		draw_rect(Rect2(spot.round(), Vector2(1.0 + rise * 2.0, 2.0)), Color(smoke, smoke.a * (1.0 - rise) * strength))


# --- Orman ---------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	var player := level.player
	if _is_turning or player.global_position.x > turn_at or player.input_locked or player.is_dead() or not player.is_on_floor():
		return
	_turn_back(player)


## Orman alp'i almaz: içeride bir dal kırılır, alp durur, döner. Attaysa at önce davranır.
func _turn_back(player: Player) -> void:
	_is_turning = true
	player.input_locked = true
	AudioManager.play_at(&"dal_kirilma", Vector2(turn_at - 130.0, FIRE.y - 20.0))
	if player.horse != null:
		AudioManager.play_at(&"horse_snort", player.global_position)
	await get_tree().create_timer(0.75, false).timeout
	level.hud.show_subtitle(GirisMetni.ORMAN[mini(_turns, GirisMetni.ORMAN.size() - 1)])
	_turns += 1
	await get_tree().create_timer(0.9, false).timeout
	player.guided = 1.0
	while is_inside_tree() and player.global_position.x < turn_to and not player.is_dead():
		await get_tree().physics_frame
	player.guided = 0.0
	player.input_locked = false
	_is_turning = false
