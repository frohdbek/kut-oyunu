class_name Level
extends Node2D
## Bölüm tabanı: kamera sınırları, ölüm ve diriliş, kutsal ağaçlar, yere düşen Kut, ortam sesi.

signal kut_taken

const KUT_PILE := preload("res://scenes/objects/kut_pile.tscn")
const ATMOSPHERE := preload("res://scenes/levels/atmosphere/atmosphere.tscn")
const HEYBE := preload("res://scenes/ui/heybe.tscn")
const KUT_LIGHT := preload("res://scenes/player/kut_light.tscn")
const ITEM_DROP := preload("res://scenes/objects/item_drop.tscn")
const MAP_SCREEN := preload("res://scenes/ui/map_screen.tscn")
const HORSE_HINT_DELAY := 3.0 ## Bölge adı silindikten sonra at ipucu çıkar, sn
const AWAKE_REACH := 480.0 ## Bu kadar yakında uyanık düşman varsa kazıktan yola çıkılmaz, px

@export var display_name := "" ## Girişte ekranda beliren bölge adı
@export var fall_margin := 64.0 ## Haritanın altından kaç px düşünce ölünür
@export var fall_scale := 1.0 ## Düşüşün sayılan payı; Bayterek'in gövdesinde hava düşeni tutar

@export var hints_horse := false ## İlk gelişte atı çağırma tuşunu gösteren bozkır

@export_group("Ses")
@export var ambience: AudioStream
@export var music: AudioStream ## Bölgede yüzeyde çalan sakin müzik (bozkır geçitleri); boşsa bölge sessizdir
@export var deep_ambience: AudioStream ## Yeraltındaki ortam sesi; boşsa bölümde yeraltı yoktur
@export var deep_y := 0.0 ## Oyuncu bundan aşağıdaysa yeraltındadır, px
@export var deep_margin := 24.0 ## Sınırda zıplarken ses gidip gelmesin diye pay, px
@export var sky_top := -1 ## Kameranın çıkabileceği en üst karo satırı; -1 ise haritanın en üst karosu. Kenar duvarı olmayan açık bozkır için

@export_group("Işık")
@export var ambient := Color.WHITE ## Işık almayan yerlerin rengi
@export var deep_ambient := Color.WHITE
@export var storm_ambient := Color(0.5, 0.56, 0.74) ## Boss fırtınası koparken
@export var moon_energy := 0.0 ## Ay ışığı; yeraltında söner
@export var moon_color := Color(0.62, 0.72, 1.0)
@export var moon_angle := 35.0 ## Düşeyden sağa, derece
@export var light_fade := 0.8
@export var kut_light := false ## Günsüz bölge: alp'in kutu çevresine ışık saçar (Tamu)

var _bounds: Rect2i
var _moon: DirectionalLight2D
var _light_tween: Tween
var _is_deep := false
var _has_travelled := false ## Bölüme başka bölgeden yürüyerek gelindi
var _kut_pile: KutPile

@onready var tiles: TileMapLayer = $Tiles
@onready var atmosphere: Atmosphere = get_node_or_null(^"Background/Atmosphere")
@onready var player: Player = $Player
@onready var hud: HUD = $HUD
@onready var rest_menu: RestMenu = $RestMenu
@export var gives_kut := true ## Kapalıysa bölümde Kut da yarmak da yoktur, sayacı görünmez (giriş)

@onready var death_screen: DeathScreen = $DeathScreen
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var spawn_point: Marker2D = $SpawnPoint
var heybe: Heybe
var map_screen: MapScreen
var guide := StepGuide.new() ## Eşya isteyen yerde sıradaki adım
var drop_rng := RandomNumberGenerator.new() ## Düşmanların eşya düşürmesi
var _region: Dictionary = {} ## Haritadaki bölge; haritada olmayan bölümde boş
var _chunk := -1 ## Alp'in bulunduğu harita parçası


func _ready() -> void:
	GameManager.resume_level = ""
	var is_first := IlkVaris.is_due(scene_file_path, GameManager.seen.has(MapScreen.WORLD.region_of(scene_file_path).get("id", "")))
	var used := tiles.get_used_rect()
	var tile_size := tiles.tile_set.tile_size
	if sky_top >= 0 and sky_top < used.position.y:
		used = Rect2i(used.position.x, sky_top, used.size.x, used.end.y - sky_top)
	_bounds = Rect2i(used.position * tile_size, used.size * tile_size)
	player.camera.limit_left = _bounds.position.x
	player.camera.limit_top = _bounds.position.y
	player.camera.limit_right = _bounds.end.x
	player.camera.limit_bottom = _bounds.end.y
	player.fall_scale = fall_scale
	hud.kut_label.visible = gives_kut
	_make_edges()
	_make_moon()
	if kut_light:
		player.add_child(KUT_LIGHT.instantiate())
	if atmosphere == null: # Arka planı olmayan bölüm
		atmosphere = ATMOSPHERE.instantiate()
		add_child(atmosphere)
	atmosphere.set_ground(tiles, get_node_or_null(^"BackTiles"))
	GroundRelief.dress(tiles, get_node_or_null(^"BackTiles"))
	if deep_y < 0.0 and has_node(^"BackTiles"):
		GroundRelief.back_posts(get_node(^"BackTiles"))
	atmosphere.set_moon(moon_color)
	hud.bind(player)
	heybe = HEYBE.instantiate()
	add_child(heybe)
	heybe.bind(player)
	guide.setup(self)
	add_child(guide)
	_region = MapScreen.WORLD.region_of(scene_file_path)
	map_screen = MAP_SCREEN.instantiate()
	add_child(map_screen)
	map_screen.bind(player, scene_file_path)
	map_screen.chosen.connect(travel_to)
	pause_menu.map_requested.connect(map_screen.open)
	for post: HitchingPost in get_tree().get_nodes_in_group(&"hitching_posts"):
		post.travel_requested.connect(_on_travel_requested)
	player.died.connect(_on_player_died)
	player.spirit_refused.connect(_on_spirit_refused)
	player.unity_refused.connect(_on_unity_refused)
	player.spell_refused.connect(_on_spell_refused)
	player.spell_silenced.connect(_on_spell_silenced)
	player.spell_locked.connect(_on_spell_locked)
	player.spell_unset.connect(func() -> void: hud.show_subtitle("Büyü yuvan boş.  {inventory}: Heybe'nin Kam sekmesi"))
	player.red_struck.connect(func(lesson: String) -> void: hud.queue_subtitle(lesson))
	player.horse_call_refused.connect(func(reason: String) -> void: hud.show_subtitle(reason))
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		enemy.died.connect(_on_enemy_died)
	for tree: SacredTree in get_tree().get_nodes_in_group(&"sacred_trees"):
		tree.rest_requested.connect(rest)
		tree.asena.spoke.connect(hud.show_subtitle)
	restart()
	_arrive()
	AudioManager.play_music(music)
	_set_deep(_is_below(0.0))
	if is_first:
		var arrival := IlkVaris.new()
		arrival.play(self)
		await arrival.finished
	elif not display_name.is_empty():
		hud.show_title(display_name)
		AudioManager.play(&"title")
	if hints_horse and not GameManager.has_flag(_horse_hint()):
		_hint_horse()


## Haritanın iki yanı görünmez duvardır: kenarı açık bölümde kimse dışarı çıkıp düşmez.
func _make_edges() -> void:
	var body := StaticBody2D.new()
	body.name = "Edges"
	body.collision_mask = 0
	for side: int in [-1, 1]:
		var shape := CollisionShape2D.new()
		var plane := WorldBoundaryShape2D.new()
		plane.normal = Vector2(-side, 0)
		shape.shape = plane
		shape.position.x = float(_bounds.position.x if side < 0 else _bounds.end.x)
		body.add_child(shape)
	add_child(body)


func _physics_process(_delta: float) -> void:
	_mark_seen()
	var fall_limit := _bounds.end.y + fall_margin
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if enemy.global_position.y > fall_limit:
			enemy.die()
	if player.global_position.y > fall_limit:
		player.die()
	if _is_deep != _is_below(-deep_margin if _is_deep else deep_margin):
		_set_deep(not _is_deep)


## Alp'in geçtiği yer haritada açılır.
func _mark_seen() -> void:
	if _region.is_empty():
		return
	var tile := player.global_position / Vector2(tiles.tile_set.tile_size)
	var chunk := WorldMap.chunk_of(tile)
	if chunk != _chunk:
		_chunk = chunk
		GameManager.mark_seen(_region.id, WorldMap.chunks_around(tile))


# Pencereyi kapatmak, ana menüye dönmek gibi davranır: kazanılan Kut kaybolmaz.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveManager.save_game()


## Oyuncuyu son ağaçta diriltir, düşmanları yeniden doğurur.
func restart() -> void:
	_has_travelled = false
	var tree := _checkpoint_tree()
	player.respawn(tree.global_position if tree else spawn_point.global_position)
	_reset_enemies()
	_update_active_tree()
	_place_kut_pile()
	if tree != null and not GameManager.asena_word.is_empty():
		tree.asena.say_next(GameManager.asena_word)
		GameManager.asena_word = ""


## Atın çağrılabildiği bozkıra ilk gelişte tuşu gösterir: yaya alp yeri görüp yürümeye başlayınca, bir kez (OT-136).
func _hint_horse() -> void:
	var timer := Timer.new()
	timer.wait_time = HORSE_HINT_DELAY
	add_child(timer)
	timer.timeout.connect(func() -> void:
		if player.horse != null: # Atı kendi bulmuş ya da atlı gelmiş: inene kadar bekler
			return
		if player.input_locked or player.is_dead() or not player.can_call_horse():
			return
		GameManager.set_flag(_horse_hint())
		hud.show_subtitle("Boz At ıslığını duyar.  {call_horse}: atı çağır")
		AudioManager.play_at(&"horse_neigh", player.global_position + Vector2(-260, 0))
		timer.queue_free())
	timer.start()


func _horse_hint() -> String:
	return "ipucu:at:" + scene_file_path


## Başka bölgeden gelen oyuncuyu geçide koyar; canı ve kımızı geldiği gibi kalır.
func _arrive() -> void:
	var arrival := Vector2.INF
	var heading := 0
	for exit: LevelExit in get_tree().get_nodes_in_group(&"level_exits"):
		if not GameManager.travel_exit.is_empty() and exit.exit_id == GameManager.travel_exit:
			arrival = exit.global_position + exit.arrival_offset
			heading = int(signf(exit.arrival_offset.x))
	for post: HitchingPost in get_tree().get_nodes_in_group(&"hitching_posts"):
		if not GameManager.travel_post.is_empty() and post.post_id == GameManager.travel_post:
			arrival = post.global_position + post.arrival_offset
	if arrival != Vector2.INF:
		_has_travelled = true
		player.respawn(arrival)
		player.health.take_damage(player.health.max_health - GameManager.travel_health)
		player.flask.set_charges(GameManager.travel_flasks)
		if GameManager.travel_mounted:
			_mount_on_arrival()
		if heading != 0: # Geçitten yürüyerek gelen alp durmadan, aynı yöne devam eder
			player.facing = heading
			player.velocity.x = heading * GameManager.travel_speed
	GameManager.travel_exit = ""
	GameManager.travel_speed = 0.0
	GameManager.travel_post = ""
	GameManager.travel_mounted = false


## Bozkır çıkışına atlı giren alp öbür bölgede de atlı başlar.
func _mount_on_arrival() -> void:
	for horse: Horse in get_tree().get_nodes_in_group(&"horses"):
		if horse.is_free() and horse.zone != null and horse.zone.contains(player.global_position):
			horse.global_position = player.global_position
			player.mount_horse(horse, true)
			return


## Kazıktan yol menüsü: yakında uyanık düşman varsa açılmaz.
func _on_travel_requested(post: HitchingPost) -> void:
	if _enemy_awake_near(post.global_position):
		hud.show_subtitle("Peşinde düşman varken yola çıkılmaz.")
		AudioManager.play(&"ui_move")
		return
	map_screen.open_road(post)


func _enemy_awake_near(at: Vector2) -> bool:
	for enemy: Enemy in get_tree().get_nodes_in_group(&"enemies"):
		if enemy.is_dead() or not enemy.visible or enemy.state_machine.current.name == &"Idle":
			continue
		if enemy.global_position.distance_to(at) < AWAKE_REACH:
			return true
	return false


## Seçilen kazığa gider: kayıt alınır, ekran kararır, alp kazıkta atının yanında belirir.
func travel_to(post_id: String) -> void:
	var level := HitchingPost.post_level(post_id)
	if level.is_empty() or ScreenFade.is_busy:
		return
	GameManager.start_post_travel(post_id, player.health.current, player.flask.charges)
	SaveManager.save_game()
	get_tree().paused = true
	ScreenFade.change_scene(level)


func rest(tree: SacredTree) -> void:
	_has_travelled = false
	GameManager.set_checkpoint(scene_file_path, tree.tree_id)
	player.restore()
	_reset_enemies()
	get_tree().call_group(&"item_drops", &"queue_free")
	_update_active_tree()
	SaveManager.save_game()
	AudioManager.play(&"rest")
	if gives_kut: # Güçlenmek Oba'da öğrenilir
		rest_menu.open(player)


func _is_below(margin: float) -> bool:
	return deep_ambience != null and player.global_position.y > deep_y + margin


func _set_deep(deep: bool) -> void:
	_is_deep = deep
	_light_tween = _restart_tween(_light_tween)
	_light_tween.tween_property(_moon, "energy", 0.0 if deep else moon_energy, light_fade)
	player.set_ambient(deep_ambient if deep else ambient, light_fade)
	atmosphere.set_deep(deep, light_fade)
	get_tree().call_group(&"foregrounds", &"show_depth", deep)
	get_tree().call_group(&"landmarks", &"show_depth", deep)
	AudioManager.play_ambience(deep_ambience if deep else ambience)
	if music != null:
		AudioManager.play_music(null if deep else music)
	AudioManager.set_echo(deep)
	player.step_sound = &"step_stone" if deep else &"step_earth"


## Boss'un kopardığı fırtına: ışık ve hava bölümün derin takımına döner (Bayterek'te `bayterek_firtina`).
func set_storm(stormy: bool, duration: float) -> void:
	_light_tween = _restart_tween(_light_tween)
	_light_tween.tween_property(_moon, "energy", moon_energy * 0.35 if stormy else moon_energy, duration)
	player.set_ambient(storm_ambient if stormy else ambient, duration)
	atmosphere.set_deep(stormy, duration)


## Katlı bölümde (Bayterek) alp'in bulunduğu katın ışığı; kat değişince `FloorSky` çağırır.
func set_floor_light(look: FloorLook, duration: float) -> void:
	ambient = look.ambient
	moon_energy = look.moon_energy
	moon_color = look.moon_color
	_light_tween = _restart_tween(_light_tween).set_parallel()
	_light_tween.tween_property(_moon, "energy", moon_energy, duration)
	_light_tween.tween_property(_moon, "color", moon_color, duration)
	_light_tween.tween_property(_moon, "rotation_degrees", look.moon_angle, duration)
	player.set_ambient(ambient, duration)
	atmosphere.set_surface(look.air, moon_color, duration)


func _make_moon() -> void:
	_moon = DirectionalLight2D.new()
	_moon.color = moon_color
	_moon.energy = 0.0
	_moon.height = 0.45
	_moon.rotation_degrees = moon_angle
	_moon.range_z_min = FlickerLight.LIT_FROM
	_moon.range_z_max = FlickerLight.LIT_TO
	add_child(_moon)


func _restart_tween(running: Tween) -> Tween:
	if running != null:
		running.kill()
	return create_tween()


func _reset_enemies() -> void:
	get_tree().call_group(&"enemies", &"reset")
	get_tree().call_group(&"projectiles", &"queue_free")
	get_tree().call_group(&"boss_arenas", &"reset")
	get_tree().call_group(&"traps", &"reset")
	get_tree().call_group(&"breakables", &"reset")
	get_tree().call_group(&"horses", &"reset")


func _checkpoint_tree() -> SacredTree:
	if GameManager.checkpoint_level != scene_file_path:
		return null
	for tree: SacredTree in get_tree().get_nodes_in_group(&"sacred_trees"):
		if tree.tree_id == GameManager.checkpoint_tree:
			return tree
	return null


func _update_active_tree() -> void:
	var active := _checkpoint_tree()
	for tree: SacredTree in get_tree().get_nodes_in_group(&"sacred_trees"):
		tree.set_active(tree == active)


func _place_kut_pile() -> void:
	if is_instance_valid(_kut_pile):
		_kut_pile.queue_free()
	_kut_pile = null
	if GameManager.dropped_amount <= 0 or GameManager.dropped_level != scene_file_path:
		return
	_kut_pile = KUT_PILE.instantiate()
	_kut_pile.position = GameManager.dropped_position
	if _is_lost(GameManager.dropped_position): # Bölüm genişledi; eski kayıttaki yer kayanın içinde ya da havada kaldı
		var tree := _checkpoint_tree()
		_kut_pile.position = (tree.global_position if tree else spawn_point.global_position) + Vector2(40, 0)
	_kut_pile.collected.connect(_on_kut_collected)
	add_child(_kut_pile)


## Kayanın içinde mi, ya da altında ne zemin ne köprü, taş, tahta var mı?
func _is_lost(at: Vector2) -> bool:
	if _kind_at(at + Vector2(0, -4)) in [&"earth", &"stone"]:
		return true
	if _kind_at(at + Vector2(0, 8)) != &"" or _kind_at(at + Vector2(-10, 8)) != &"" or _kind_at(at + Vector2(10, 8)) != &"":
		return false
	return not get_tree().get_nodes_in_group(&"traps").any(func(trap: Node2D) -> bool: return trap.global_position.distance_to(at) < 150.0)


func _kind_at(at: Vector2) -> StringName:
	var data := tiles.get_cell_tile_data(tiles.local_to_map(at))
	if data == null:
		return &""
	var kind: Variant = data.get_custom_data("kind") if tiles.tile_set.has_custom_data_layer_by_name("kind") else null
	return &"other" if kind == null else kind


func _on_enemy_died(enemy: Enemy) -> void:
	if gives_kut:
		GameManager.add_kut(enemy.stats.kut_reward)
		AudioManager.play(&"kut")
	_drop_items(enemy)
	player.tin.gain(player.talisman_total(&"kill_tin"))


func _on_kut_collected() -> void:
	GameManager.recover_kut()
	kut_taken.emit()
	AudioManager.play(&"kut_recover")
	SaveManager.save_game()


func _on_player_died() -> void:
	var word := Tutanlar.count()
	if word == Tutanlar.RELEASED:
		_release()
		return
	GameManager.drop_kut(scene_file_path, player.last_ground_position)
	SaveManager.save_game()
	AudioManager.stop_music()
	AudioManager.play(&"player_death")
	await death_screen.play(word)
	# Bu bölgede henüz dinlenilmediyse son ağaç başka bölgededir.
	if _has_travelled and GameManager.current_level() != scene_file_path:
		ScreenFade.change_scene(GameManager.current_level())
		return
	restart()
	AudioManager.play_music(music)
	death_screen.finish()


## Tutan kalmadı (OT-186): bedel ödenip kaydedilir, sonra kopuş girişteki yerinde bir daha yaşanır.
func _release() -> void:
	pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	AudioManager.stop_music()
	AudioManager.play(&"player_death")
	await death_screen.play(Tutanlar.RELEASED)
	Tutanlar.pay()
	SaveManager.save_game()
	GameManager.is_released = true
	ScreenFade.change_scene(GameManager.GOZCU)


## Ölen düşman taşıdığı eşyayı olasılığına göre düşürür. Sahip olunan ya da zaten yerde duran eşya düşmez.
func _drop_items(enemy: Enemy) -> void:
	for item: ItemData in enemy.stats.drops:
		if not item.can_drop() or _is_lying(item) or drop_rng.randf() >= enemy.stats.drops[item]:
			continue
		var drop: ItemDrop = ITEM_DROP.instantiate()
		drop.item = item
		add_child(drop)
		drop.global_position = enemy.global_position + Vector2(0.0, -16.0)


func _is_lying(item: ItemData) -> bool:
	return get_tree().get_nodes_in_group(&"item_drops").any(
			func(drop: ItemDrop) -> bool: return drop.item == item and not drop.is_queued_for_deletion())


func _on_unity_refused(reason: String) -> void:
	hud.show_subtitle(reason)
	AudioManager.play(&"ui_move")


func _on_spell_refused(spell: SpellData) -> void:
	hud.show_subtitle(tr("%s için Tin yetmiyor.") % tr(spell.display_name))
	AudioManager.play(&"ui_move")


func _on_spell_locked() -> void:
	hud.show_subtitle("Davulun yok: davulsuz kam büyü yapamaz.")
	AudioManager.play(&"ui_move")


func _on_spell_silenced(by: Node) -> void:
	hud.show_subtitle(tr("%s yakında: davul kirlendi, büyü susuyor.") % tr(by.stats.display_name))
	AudioManager.play(&"ui_move")


func _on_spirit_refused(talisman: TalismanData) -> void:
	hud.show_subtitle(tr("%s kutunu bedene kapatıyor.") % tr(talisman.display_name))
	AudioManager.play(&"ui_move")
