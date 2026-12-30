class_name DomuzArenasi
extends BossArena
## Domuzun yeri: açık bozkır, kapısı görünmez (Boz At sırtını dönmez). Zafer yazısı yoktur: domuz yıkılır, müzik susar,
## hava kararır, korlar sönmez.

signal embers_shown

const HEAVE := 6 ## `Kaz` hareketinde burnun toprağı savurduğu kare
const CLODS: Array[Color] = [Color("4a2e26"), Color("6d4733"), Color("8f6345"), Color("b98a62")]


@export var hush := 1.7 ## Yıkıldıktan bu kadar sonra kamera ona döner, sn
@export var watch := 5.2 ## Korlara bakılan süre, sn

@export_group("Belirişi")
@export var approach := 2.6 ## Kameranın domuza kayışı, sn
@export var shade := Color(0.74, 0.7, 0.76) ## Kazarken gölgededir, ne yaptığı seçilir

var _is_staging := false


func _ready() -> void:
	super()
	if is_instance_valid(boss) and not is_defeated() and not GameManager.has_flag(intro_flag()):
		(func() -> void:
			boss.visual.play(&"Kaz")
			boss.facing = -1
			boss.visual.set_facing(-1)
			boss.visual.sprite.modulate = shade
			boss.visual.sprite.frame_changed.connect(_fling_soil)).call_deferred()


## Eşeleyen burun toprağı ileri ve sırtının üstünden geriye savurur.
func _fling_soil() -> void:
	var sprite: AnimatedSprite2D = boss.visual.sprite
	if sprite.animation != &"Kaz" or sprite.frame not in [2, HEAVE]:
		return
	var nose: Vector2 = boss.global_position + Vector2(boss.facing * 44.0, -4)
	var field := GameFeel.debris(self)
	if field == null:
		return
	if sprite.frame == 2: # Burun dalar
		field.shards(nose, boss.facing, CLODS, 4)
		return
	field.shards(nose + Vector2(0, -8), boss.facing, CLODS, 16, 1.7)
	field.shards(nose + Vector2(0, -12), -boss.facing, CLODS, 10, 1.9)
	GameFeel.puff(self, nose, boss.facing, 9, 1.4)
	GameFeel.puff(self, nose, -boss.facing, 5, 1.2)
	AudioManager.play_at(&"domuz_dig", nose)


## Kamera ve domuz sessizce tanışır: karaltı toprağı kazar, durur, doğrulur, döner, iki ağır adım atar.
func prelude(player: Player) -> void:
	_is_staging = true
	player.is_invulnerable = true
	var hog := boss as YabanDomuzu
	var level: GunBatimi = owner
	hog.set_physics_process(false)
	hog.state_machine.set_physics_process(false)
	player.input_locked = true
	AudioManager.stop_music()
	_hud().set_cinematic(true)
	level.slide_bars(1.0)
	hog.visual.play(&"Kaz")
	var calm := UI.is_calm()
	var look := hog.global_position + Vector2(0, -50) - player.global_position
	create_tween().tween_property(player.camera, "position", look, 0.0 if calm else approach).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await _wait(approach + 2.4) # Burnuyla iki kez savurur; ne yaptığı görülsün
	if not is_fighting: return
	hog.visual.play(&"Dur") # Kazma kesilir: duydu
	await _wait(1.5)
	if not is_fighting: return
	hog.visual.play(&"Dogrul")
	create_tween().tween_property(hog.visual.sprite, "modulate", Color.WHITE, 2.2)
	AudioManager.play_at(&"domuz_hirla", hog.global_position)
	await _wait(1.6)
	if not is_fighting: return
	hog.facing = hog.side_of_target()
	hog.visual.set_facing(hog.facing)
	hog.visual.play(&"Hirla")
	await _wait(0.9)
	for i in 2: # İki ağır adım
		if not is_fighting: return
		hog.visual.play(&"Chase_move")
		create_tween().tween_property(hog, "global_position:x", hog.global_position.x + hog.facing * 15.0, 0.42)
		await _wait(0.42)
		hog.visual.play(&"Hirla")
		AudioManager.play_at(&"domuz_uzak", hog.global_position)
		GameFeel.spawn_dust(self, hog.global_position + Vector2(hog.facing * 24.0, 0), 1.4)
		GameFeel.shake(3.5 + i * 2.0)
		await _wait(0.75)
	if not is_fighting: return
	if player.horse != null:
		AudioManager.play_at(&"horse_neigh", player.global_position)
	tunes.start()
	hog.state_machine.set_physics_process(true)
	hog.visual.sprite.modulate = Color.WHITE
	level.slide_bars(0.0, 0.01)
	player.is_invulnerable = false
	_is_staging = false


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func reset() -> void:
	super()
	if is_instance_valid(boss) and not is_defeated():
		boss.visual.sprite.modulate = Color.WHITE


## Kamera uzaklaşsın mı? Giriş biter bitmez, domuz ölüp korları görünene kadar.
func is_open_wide() -> bool:
	return is_fighting and not _is_staging and not is_blocked()


func _on_boss_died(_enemy: Enemy) -> void:
	GameManager.set_flag(_flag())
	_end_fight()
	tunes.play_end()
	SaveManager.save_game.call_deferred()
	await get_tree().create_timer(hush, false).timeout
	if not is_inside_tree():
		return
	embers_shown.emit()
	(boss as YabanDomuzu).embers.show_up(watch * 0.8)
	AudioManager.play_at(&"kor_hiss", boss.global_position)
	if not GameManager.skip_boss_intros and not boss.target.is_dead():
		intro = _new_intro()
		add_child(intro)
		intro.focus = Vector2(0, -34)
		intro.play(boss, boss.target, null, "", "", true, watch)
		var skip := SceneSkip.attach(self)
		skip.skipped.connect(intro.skip)
		await intro.finished
		skip.done()
	_open_exit()


## Giriş ya da son sahne oynuyor.
func is_blocked() -> bool:
	return _is_staging or (is_instance_valid(intro) and intro.is_blocking())


## Alp görünmez kenara dayandı mı?
func is_at_edge(player: Player) -> bool:
	if not is_fighting:
		return false
	var left := global_position.x + bounds.position.x
	return player.is_on_wall() and (player.global_position.x < left + 60.0 or player.global_position.x > left + bounds.size.x - 60.0)
