class_name BossArena
extends Node2D
## Boss savaşının akışı: oyuncu girince kapı kapanır, can barı açılır.
## Oyuncu ölürse her şey başa döner; boss ölürse sonuç kayda geçer.

@export var boss_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var flag_level := "" ## Arena başka bölüme taşındıysa eski bölümün yolu: eski kayıtlar geçerli kalır
@export var victory_text := ""
@export var title_wait := 0.0 ## Zafer yazısı boss'un ölümünden bu kadar sonra çıkar; kapanışı olan savaşta yazı onu örtmesin, sn
@export var bounds := Rect2(0, -224, 560, 224) ## Dövüş alanı, yerel koordinat; alt kenar zemindir
@export var door_fade_time := 0.4
@export_range(0.0, 1.0) var darkness_strength := 1.0 ## set_darkness() en çok bu kadar karartır
@export var music: AudioStream
@export var rage_music: AudioStream ## Müziğe eşlik eden katman; boss set_rage() ile açar
@export var kindle_every := 0.18 ## Savaş başlayınca arenadaki ateşler (`arena_fires`) kapıdan öteye sırayla tutuşur, sn
@export var camera_lift := 0.0 ## Savaşta kamera bu kadar yukarı bakar (havada dövüşen boss)
@export var ground_line := 0.0 ## Uzun bosslarda zeminin ekrandaki en yüksek yeri, üstten px: kamera ondan aşağı inmez, baş kesilmez. 0 kapalı
@export var needs_footing := true ## Savaş ve giriş ancak alp arenanın zeminine basınca başlar
@export var holds_reward := false ## Yerdeki ödül boss ölünce değil, veda bitince belirir (Pickup)
@export var victory_scene: PackedScene ## Doluysa zafer yazısından sonra açılan ekran (Erlik Han)
@export var victory_wait := 4.5 ## Zafer yazısı ile ekranın arası, sn
@export_group("Giriş")
@export var intro_runes: Texture2D ## Boss'un adı Göktürk harfleriyle (tools/ui/build_runes.gd)
@export var intro_epithet := "" ## Adın altındaki kısa söz
@export var intro_height := 0.0 ## Uzun boss: giriş ve form sahnelerinde şeritler incelir, bu boy şeridin altına sığar, px
@export var intro_time := 3.2 ## İlk görüşte süre, sn; sonra kısa ad bandı

@export var shift_focus := Vector2(0, -60) ## Form değişiminde kameranın baktığı yer, boss'un ayağına göre

signal parted ## Boss'un vedası bitti ya da oynamadı

const SCREEN := Vector2(480, 270)
const INTRO_SCENE := "res://scenes/ui/boss_intro.tscn"

var is_fighting := false
var silent_prelude := false ## İlk girişte müzik `prelude` bitene dek susar
var intro: BossIntro
var tunes: BossMusic ## Formların müzik yuvaları

var is_parting := false ## Boss öldü, vedası daha bitmedi

var _is_victory_shown := false
var _limit_rest := 0 ## Savaştan önceki kamera sınırı
var _limit := 0.0

@onready var boss: Boss = $Boss
@onready var trigger: Area2D = $Trigger
@onready var door_shape: CollisionShape2D = $Door/CollisionShape2D
@onready var door_visual: CanvasItem = $Door/Visual
## Varsa boss yenilene kadar kapalı durur ve sonraki bölgenin yolunu açar.
@onready var exit_door: StaticBody2D = get_node_or_null(^"ExitDoor")
## Varsa savaşta tabandaki boşluğu kapatır (Kara Kuş'un yuvasına çıkılan delik).
@onready var lid_shape: CollisionShape2D = get_node_or_null(^"Lid/CollisionShape2D")
@onready var darkness: ArenaDarkness = get_node_or_null(^"Darkness")
## Varsa zaferden sonraki sessizlik; zafer yazısı onun ardından çıkar.
@onready var farewell: BossFarewell = get_node_or_null(^"Farewell")


func _ready() -> void:
	boss.arena = self
	tunes = BossMusic.new()
	add_child(tunes)
	tunes.setup(self)
	boss.died.connect(_on_boss_died)
	trigger.body_entered.connect(_on_trigger_entered)
	door_visual.modulate.a = 0.0
	door_shape.disabled = true
	if lid_shape != null:
		lid_shape.disabled = true
	if is_defeated():
		_open_exit()
		if boss.stays_beaten():
			boss.rest_beaten()
		else:
			boss.queue_free()
		_kindle.call_deferred(true, true)


func is_defeated() -> bool:
	return GameManager.has_flag(_flag())


## Kamera kayarak zemin çizgisine oturur; savaş bitince bölümün sınırına döner.
func _process(delta: float) -> void:
	if ground_line <= 0.0 or (not is_fighting and _limit_rest == 0):
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var camera := player.camera
	if _limit_rest == 0:
		_limit_rest = camera.limit_bottom
		_limit = minf(camera.get_screen_center_position().y + SCREEN.y * 0.5, _limit_rest)
	var goal := global_position.y + SCREEN.y - ground_line if is_fighting else float(_limit_rest)
	_limit = goal if UI.is_calm() else move_toward(_limit, goal, 150.0 * delta)
	camera.limit_bottom = roundi(_limit)
	if not is_fighting and _limit == goal:
		_limit_rest = 0


## Bölüm, oyuncu dirilince veya dinlenince çağırır. Boss kendini Enemy.reset() ile toparlar.
func reset() -> void:
	if is_instance_valid(intro):
		intro.skip()
	_part()
	if is_fighting:
		_end_fight()


func set_darkness(active: bool) -> void:
	if darkness != null:
		darkness.fade_to(darkness_strength if active else 0.0)


func set_rage(active: bool) -> void:
	AudioManager.set_music_intensity(active)
	_hud().set_boss_rage(active)


## Savaşın ortasındaki ara sahne (form değişimi): şeritler iner, kamera boss'a kayar, alp kilitlenir ve
## yaralanmaz. Havadaki mermiler söner. Bosslar kendi hareketini sürdürür; oyuncu geçemez.
func play_shift(duration: float) -> void:
	for flying: Node in get_tree().get_nodes_in_group(&"projectiles"):
		flying.queue_free()
	var player: Player = boss.target
	if player == null or player.is_dead():
		return
	player.shelter(duration + 0.4)
	if GameManager.skip_boss_intros:
		return
	if is_instance_valid(intro):
		intro.skip()
	intro = _new_intro()
	add_child(intro)
	intro.focus = shift_focus
	intro.boss_height = intro_height
	intro.play(boss, player, null, "", "", true, duration)


## Sahne o an yüklenir: betiğin başında yüklenince betikler birbirini beklerken boş kalabiliyor.
func _new_intro() -> BossIntro:
	return (load(INTRO_SCENE) as PackedScene).instantiate()


## Adın yazıldığı girişten önce oynayan kısa sahne; boss isterse kendi arenasında kurar.
func prelude(_player: Player) -> void:
	pass


## Dünya koordinatındaki x değerini duvarlardan `margin` px içeride tutar.
func clamp_x(x: float, margin: float) -> float:
	var left := global_position.x + bounds.position.x
	return clampf(x, left + margin, left + bounds.size.x - margin)


func center_x() -> float:
	return global_position.x + bounds.get_center().x


func _on_trigger_entered(body: Node2D) -> void:
	if not body is Player or body.is_dead() or is_fighting or is_defeated():
		return
	if not is_instance_valid(boss):
		return
	# Tabanın altından tırmanan ya da havadan geçen beden savaşı başlatmaz: önce arenaya basmalı.
	while body.global_position.y > global_position.y + 2.0 or (needs_footing and not body.is_on_floor()):
		await get_tree().physics_frame
		if not is_inside_tree() or not is_instance_valid(body) or not (trigger.overlaps_body(body) or _is_above_floor(body)):
			return
	if is_fighting or body.is_dead() or is_defeated() or not is_instance_valid(boss):
		return
	is_fighting = true
	_hud().hide_title() # Bölgenin adı boss'un adıyla üst üste binmesin
	_lift_camera(true)
	_set_door_closed(true)
	_kindle(true)
	AudioManager.play_at(&"arena_door", $Door.global_position)
	_begin(body)


## Kapı kapandıktan sonrası: müzik, giriş, can barı. Kendi açılışı olan arena önüne ekler (Yelbegen).
func _begin(body: Player) -> void:
	var seen := GameManager.has_flag(intro_flag())
	var is_silent := silent_prelude and not seen and not GameManager.skip_boss_intros
	if not is_silent:
		tunes.start()
	if not GameManager.skip_boss_intros:
		GameManager.set_flag(intro_flag())
		if not seen:
			await prelude(body)
			if not is_inside_tree() or not is_fighting:
				return
			if is_silent:
				tunes.start()
		var before := intro
		intro = _new_intro()
		if is_instance_valid(before) and before.is_blocking(): # Gelişi süren sahnenin şeritleri kalkmadan bağlanır
			intro.take_over(before)
		add_child(intro)
		intro.boss_height = intro_height
		intro.play(boss, body, intro_runes, boss.stats.display_name, intro_epithet, not seen, intro_time)
		if not seen:
			boss.set_physics_process(false)
			await intro.finished
			if not is_instance_valid(boss):
				return
			boss.set_physics_process(true)
			if not is_fighting:
				return
	_hud().show_boss(boss.stats.display_name, boss.health)
	boss.wake()


func _on_boss_died(_enemy: Enemy) -> void:
	is_parting = holds_reward and farewell != null and not GameManager.skip_boss_intros
	GameManager.set_flag(_flag())
	_end_fight()
	tunes.play_end()
	_open_exit()
	if farewell != null and not GameManager.skip_boss_intros:
		_say_farewell()
	elif title_wait > 0.0 and not GameManager.skip_boss_intros:
		get_tree().create_timer(title_wait, false).timeout.connect(_announce)
	else:
		_announce()
	# Bölüm aynı sinyalde Kut ödülünü ekler; kayıt ondan sonra yazılsın.
	SaveManager.save_game.call_deferred()
	_is_victory_shown = false
	if victory_scene != null and not GameManager.skip_boss_intros:
		get_tree().create_timer(victory_wait, false).timeout.connect(show_victory)


## Arenaya zıplayarak giren alp tetikten çıkmış olabilir: tabanın üstündeyse inişi beklenir.
func _is_above_floor(body: Node2D) -> bool:
	return needs_footing and Rect2(global_position + bounds.position, bounds.size).grow(2.0).has_point(body.global_position)


func _part() -> void:
	if is_parting:
		is_parting = false
		parted.emit()


## `flag_name` ile yenilen boss'un arenası.
func is_beaten_by(flag_name: String) -> bool:
	return _flag() == flag_name


## Sessizlik: iz belirir, iki söz okunur; basılı tutunca geçilir. Alp o sırada yaralanmaz; ölmüşse sahne oynamaz.
func _say_farewell() -> void:
	var place := Vector2(clamp_x(boss.global_position.x, SCREEN.x * 0.5), global_position.y)
	await get_tree().create_timer(farewell.wait, false).timeout
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or player.is_dead() or not is_inside_tree():
		_part()
		return
	player.shelter(farewell.total() + 0.6)
	var before := intro
	intro = _new_intro()
	if is_instance_valid(before): # Son vuruşun sahnesi sürüyorsa (Tepegöz'ün başı) kesintisiz bağlanır
		intro.take_over(before)
	add_child(intro)
	farewell.open(place)
	intro.focus = farewell.focus
	intro.holds = true
	var skip := SceneSkip.attach(self)
	var scene := intro
	skip.skipped.connect(func() -> void:
		farewell.hide()
		player.end_shelter()
		if is_instance_valid(scene):
			scene.skip())
	intro.play(farewell, player, null, "", farewell.lines[0], true, farewell.total())
	for i in range(1, farewell.lines.size()):
		await skip.wait(farewell.line_seconds(i - 1))
		if is_instance_valid(intro) and intro.is_blocking():
			intro.caption(farewell.lines[i])
	if is_instance_valid(intro) and intro.is_blocking():
		await intro.finished
	if is_inside_tree():
		skip.done()
		_announce()
		_part()


func _announce() -> void:
	_hud().show_title(victory_text)
	AudioManager.play(&"victory")


func show_victory() -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if _is_victory_shown:
		return
	if is_inside_tree() and not ScreenFade.is_busy and player != null and not player.is_dead():
		_is_victory_shown = true
		add_child(victory_scene.instantiate())


func _end_fight() -> void:
	is_fighting = false
	_lift_camera(false)
	if not is_defeated():
		_kindle(false)
	tunes.stop()
	_set_door_closed(false)
	_hud().hide_boss()


## Arenanın ateşleri: kapıya yakın olandan başlayarak sırayla tutuşur ya da hepsi birden söner.
func _kindle(lit: bool, instant := false) -> void:
	var fires: Array[Node2D] = []
	for fire: Node2D in get_tree().get_nodes_in_group(&"arena_fires"):
		if is_ancestor_of(fire):
			fires.append(fire)
	var door: Vector2 = $Door.global_position
	fires.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		return absf(a.global_position.x - door.x) < absf(b.global_position.x - door.x))
	for i in fires.size():
		var fire := fires[i]
		if not lit or instant or UI.is_calm() or kindle_every <= 0.0:
			fire.set_lit(lit, instant or not lit)
			continue
		get_tree().create_timer(kindle_every * i).timeout.connect(func() -> void:
			if is_instance_valid(fire) and is_fighting:
				fire.set_lit(true))


func _lift_camera(up: bool) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if camera_lift == 0.0 or player == null:
		return
	player.camera_rest = Player.CAMERA_REST - Vector2(0, camera_lift if up else 0.0)
	if not player.is_spirit_out():
		create_tween().tween_property(player.camera, "position", player.camera_rest, 0.0 if UI.is_calm() else 0.6)


func _open_exit() -> void:
	if exit_door == null:
		return
	(exit_door.get_node(^"CollisionShape2D") as CollisionShape2D).set_deferred("disabled", true)
	create_tween().tween_property(exit_door, "modulate:a", 0.0, door_fade_time)


func _set_door_closed(closed: bool) -> void:
	door_shape.set_deferred("disabled", not closed)
	if lid_shape != null:
		lid_shape.set_deferred("disabled", not closed)
	create_tween().tween_property(door_visual, "modulate:a", 1.0 if closed else 0.0, door_fade_time)


func _hud() -> HUD:
	return (owner as Level).hud


## Girişin görüldüğü kayıt adı; bir kez görülünce kısa banda döner.
func intro_flag() -> String:
	return "giris:%s" % _flag()


func _flag() -> String:
	return "%s:%s" % [owner.scene_file_path if flag_level.is_empty() else flag_level, boss_id]
