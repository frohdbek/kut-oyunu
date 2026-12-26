class_name ObaVaris
extends Node
## Girişten gelen alp'in Oba'ya varışı: kamera yanmış çadırların üstünden, dumanın içinden yürüyen alp'e iner.
## Basılı tutunca geçilir, bir kez izlenen yeni oyunda da çıkmaz. Yalnızca Gözcü Sırtı'ndan yürüyerek gelince oynar.

const FLAG := "giris:varis" ## Gözcü Sırtı koyar, burada silinir

@export var from_x := 128.0 ## Alp'in girdiği yer, px
@export var pan := Vector2(620, -34) ## Kameranın başladığı yer, alp'in duracağı yere göre
@export var walk_speed := 78.0

@onready var level: Level = owner


func _ready() -> void:
	if not GameManager.has_flag(FLAG):
		return
	await level.ready
	if UI.has_scene(FLAG):
		GameManager.clear_flag(FLAG)
		return
	_play()


func _play() -> void:
	var player := level.player
	var stand := level.spawn_point.global_position
	var bars := SceneBars.new()
	add_child(bars)
	bars.open(true)
	level.hud.set_cinematic(true)
	var trees := get_tree().get_nodes_in_group(&"sacred_trees")
	for tree: SacredTree in trees: # Asena'nın sözü sahneden sonra duyulsun
		tree.asena.monitoring = false
	player.input_locked = true
	player.set_physics_process(false)
	player.global_position = Vector2(from_x, stand.y)
	player.facing = 1
	player.visual.set_facing(1)
	player.camera.position_smoothing_enabled = false
	var rig := RemoteCamera.new()
	rig.setup(player, stand + pan)
	add_child(rig)
	AudioManager.play(&"oba_varis")
	_cool_sky()
	var skip := SceneSkip.attach(self)
	await skip.wait(1.0)
	if not UI.is_calm():
		rig.glide(stand + pan * Vector2(0.45, 0.6), 4.2)
		await skip.wait(4.2)
	bars.say(GirisMetni.VARIS[0])
	rig.glide(stand + Player.CAMERA_REST, 5.4)
	await skip.wait(1.9)
	player.visual.play(&"Run")
	var walk := create_tween()
	walk.tween_property(player, "global_position:x", stand.x, (stand.x - from_x) / walk_speed)
	await skip.wait((stand.x - from_x) / walk_speed)
	walk.kill()
	player.global_position.x = stand.x
	player.visual.play(&"Idle")
	await skip.wait(1.6)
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
	UI.mark_scene(FLAG)
	level.hud.set_cinematic(false)
	level.hud.show_title(level.display_name)
	AudioManager.play(&"title")
	bars.close()


## Göz yangından karanlığa alışır: kızıl, kaydırma boyunca söner; külün son korları yelle geçer.
func _cool_sky() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 1
	var glare := ColorRect.new()
	glare.size = Vector2(480, 270)
	glare.color = Color(0.9, 0.26, 0.1, 0.2)
	glare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	glare.material = CanvasItemMaterial.new()
	glare.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	layer.add_child(glare)
	var embers := CPUParticles2D.new()
	embers.position = Vector2(-10, 200)
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(20, 90)
	embers.amount = 26 if UI.is_calm() else 70
	embers.lifetime = 5.0
	embers.preprocess = 4.0
	embers.direction = Vector2(1, -0.35)
	embers.spread = 14.0
	embers.gravity = Vector2(0, -6)
	embers.initial_velocity_min = 60.0
	embers.initial_velocity_max = 130.0
	embers.color = Color(1.0, 0.55, 0.2)
	layer.add_child(embers)
	add_child(layer)
	var cooling := create_tween()
	cooling.tween_property(glare, "color:a", 0.0, 8.0).set_trans(Tween.TRANS_SINE)
	cooling.tween_callback(func() -> void: embers.emitting = false)
	cooling.tween_interval(5.0)
	cooling.tween_callback(layer.queue_free)


## Sahnenin kamera taşıyıcısı: alp yürürken kamera ondan bağımsız kayar.
class RemoteCamera extends Node:
	var at := Vector2.ZERO
	var _player: Player

	func setup(player: Player, from: Vector2) -> void:
		_player = player
		at = from
		process_physics_priority = 200
		_physics_process(0.0)
		player.camera.reset_smoothing()

	func glide(to: Vector2, seconds: float) -> void:
		var tween := create_tween()
		tween.tween_property(self, "at", to, 0.0 if UI.is_calm() else seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await tween.finished

	func _physics_process(_delta: float) -> void:
		_player.camera.global_position = at
