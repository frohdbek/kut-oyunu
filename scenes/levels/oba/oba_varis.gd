class_name ObaVaris
extends Node
## Girişten gelen alp'in Oba'ya varışı (OT-209). İlk kare Gözcü Sırtı'nın son karesiyle aynıdır: alp tuğun dibinde durur, iki
## bölüm birbirine erir. Kamera önden gidip yanmış çadırları gösterir, alp'e döner. Kül seyrelir, kızıl yavaşça geceye döner.
## Basılı tutunca geçilir. Yalnızca Gözcü Sırtı'ndan yürüyerek gelince oynar.

const FLAG := "giris:varis" ## Gözcü Sırtı koyar, burada silinir
const SHIFT := 12864.0 ## Gözcü Sırtı'nın sonu bu kadar doğudadır (edits/giris_ot209.txt), px
const GATE_X := 464.0 ## İlk karede kameranın baktığı yer, px
const ENTER_X := -166.0 ## Alp'in o kareye göre yeri, px

@export var pan := Vector2(620, -34) ## Kameranın başladığı yer, alp'in duracağı yere göre
@export var walk_speed := 78.0
@export var cool_time := 11.0 ## Kızılın geceye dönmesi, sn
@export var ash: FloorLook ## Gözcü Sırtı'nın sonundaki ışık
@export var night: FloorLook ## Oba'nın kendi ışığı

@onready var level: Level = owner


func _ready() -> void:
	if not GameManager.has_flag(FLAG):
		return
	await level.ready
	_play()


func _play() -> void:
	var player := level.player
	var ground := level.spawn_point.global_position.y
	var stand := level.spawn_point.global_position
	var gate := Vector2(GATE_X, ground)
	var bars := SceneBars.new()
	add_child(bars)
	bars.open(true)
	level.hud.set_cinematic(true)
	var trees := get_tree().get_nodes_in_group(&"sacred_trees")
	for tree: SacredTree in trees: # Asena'nın sözü sahneden sonra duyulsun
		tree.asena.monitoring = false
	player.input_locked = true
	player.set_physics_process(false)
	player.global_position = gate + Vector2(ENTER_X, 0)
	player.facing = 1
	player.visual.set_facing(1)
	player.visual.play(&"Idle")
	player.camera.position_smoothing_enabled = false
	var rig := RemoteCamera.new()
	rig.setup(player, gate + Player.CAMERA_REST)
	add_child(rig)
	_match_horizon()
	_cool_sky()
	var skip := SceneSkip.attach(self)
	await skip.wait(2.2) # İki bölüm birbirine erirken kimse kıpırdamaz
	bars.say(GirisMetni.VARIS[0])
	if not UI.is_calm(): # Göz önden gider: obanın içi
		rig.glide(stand + pan, 4.6)
		await skip.wait(5.4)
	rig.glide(stand + Player.CAMERA_REST, 3.8)
	await skip.wait(2.4)
	player.visual.play(&"Run")
	var walk := create_tween()
	var time := absf(stand.x - player.global_position.x) / walk_speed
	walk.tween_property(player, "global_position:x", stand.x, time)
	await skip.wait(time)
	walk.kill()
	player.global_position.x = stand.x
	player.visual.play(&"Idle")
	await skip.wait(0.8)
	bars.say(GirisMetni.VARIS[1])
	await skip.wait(3.4)
	rig.queue_free()
	player.camera.position = player.camera_rest
	player.camera.reset_smoothing()
	player.camera.position_smoothing_enabled = true
	player.set_physics_process(true)
	player.input_locked = false
	for tree: SacredTree in trees:
		tree.asena.monitoring = true
	GameManager.clear_flag(FLAG)
	SaveManager.save_game()
	skip.done()
	level.hud.set_cinematic(false)
	level.hud.show_title(level.display_name)
	AudioManager.play(&"title")
	bars.close()


## Ufuk da aynı yerde kalır: yinelenen sırtlar, Gözcü Sırtı'nın son karesindeki yerlerine kaydırılır.
func _match_horizon() -> void:
	for layer: Node in level.get_node(^"Background").get_children():
		if layer is Parallax2D:
			layer.scroll_offset.x = -fposmod(layer.scroll_scale.x * SHIFT, layer.repeat_size.x)


## Göz yangından geceye alışır: ışık külün renginden Oba'nın gecesine döner, kül seyrelip diner.
func _cool_sky() -> void:
	level.set_floor_light(ash, 0.01)
	var sky: CanvasItem = level.get_node(^"Background/SkyLayer/Sky")
	sky.modulate = Color(1.05, 0.84, 0.86)
	var fall := KulYagmuru.new()
	fall.amount = 1.0
	level.add_child(fall)
	await get_tree().create_timer(1.8, false).timeout
	level.set_floor_light(night, cool_time)
	var cooling := create_tween()
	cooling.tween_property(sky, "modulate", Color.WHITE, cool_time)
	cooling.parallel().tween_property(fall, "amount", 0.0, cool_time * 2.2)
	cooling.tween_callback(fall.queue_free)


## Sahnenin kamera taşıyıcısı: alp yürürken kamera ondan bağımsız kayar.
class RemoteCamera extends Node:
	var at := Vector2.ZERO
	var _player: Player
	var _drags := [true, true] ## Alp'i izleyen kameranın payı; sahnede tam bakılan yerde durur

	func setup(player: Player, from: Vector2) -> void:
		_player = player
		at = from
		process_physics_priority = 200
		_physics_process(0.0)
		player.camera.is_steady = true
		_drags = [player.camera.drag_horizontal_enabled, player.camera.drag_vertical_enabled]
		player.camera.drag_horizontal_enabled = false
		player.camera.drag_vertical_enabled = false
		player.camera.reset_smoothing()

	func _exit_tree() -> void:
		if is_instance_valid(_player):
			_player.camera.is_steady = false
			_player.camera.drag_horizontal_enabled = _drags[0]
			_player.camera.drag_vertical_enabled = _drags[1]

	func glide(to: Vector2, seconds: float) -> void:
		var tween := create_tween()
		tween.tween_property(self, "at", to, 0.0 if UI.is_calm() else seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tween.finished

	func _physics_process(_delta: float) -> void:
		_player.camera.global_position = at
