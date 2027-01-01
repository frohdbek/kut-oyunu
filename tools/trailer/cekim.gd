extends SceneTree
## Tanıtım videosunun çekimleri: oyunu gerçek bölümlerde oynatır, HUD gizlidir, müzik sonradan eklenir.
## Çalıştırma: tools/trailer/cek.sh <çekim adı>... Çıktı build/tanitim/ham/<ad>.avi; kesme ve yazı tools/trailer/kurgu.js.

const GIRIS := "res://scenes/levels/giris/gozcu_sirti.tscn"
const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const MEZAR := "res://scenes/levels/oba/mezar_yolu.tscn"
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
const AK_YAZI := "res://scenes/levels/yazi/ak_yazi.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
const TAMU := "res://scenes/levels/tamu/tamu.tscn"

var _game: Node
var _level: Node
var _player: Node
var _cooldown := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	await process_frame
	_game = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://tanitim.json"
	save.delete_save()
	save.load_game()
	seed(11)
	node_added.connect(_hide_bar)
	_game.skip_boss_intros = true
	root.get_node("GraphicsSettings").effects = 2
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Music"), true)
	var shot: String = OS.get_cmdline_user_args()[0]
	await call("_" + shot)
	print("SON %.2f" % _now())
	save.delete_save()
	quit()


## Can barları ve dünyadaki ipucu yazıları videoda görünmez.
func _hide_bar(node: Node) -> void:
	if node.name == &"HealthBar" and node is CanvasItem:
		node.modulate.a = 0.0
	elif node is Label and node.get_canvas_layer_node() == null:
		node.self_modulate.a = 0.0


func _now() -> float:
	return Engine.get_frames_drawn() / 60.0


## Kurguda kullanılacak an.
func _mark(label: String) -> void:
	print("AN %s %.2f" % [label, _now()])


func _open(path: String, at := Vector2.INF) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	current_scene = _level
	_player = _level.player
	await _frames(4)
	_level.hud.visible = false
	if at != Vector2.INF:
		_player.respawn(at)
		await _frames(20)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)


func _hold(action: StringName, pressed: bool) -> void:
	if pressed != Input.is_action_pressed(action):
		if pressed:
			Input.action_press(action)
		else:
			Input.action_release(action)


func _walk(direction: int) -> void:
	_hold(&"move_right", direction > 0)
	_hold(&"move_left", direction < 0)


func _pan(to: Vector2, time: float) -> void:
	create_tween().tween_property(_player.camera, "position", to, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _heal() -> void:
	_player.health.current = _player.health.max_health
	_player.stamina.current = _player.stamina.max_stamina


# --- Hikâye -------------------------------------------------------------------

func _agac() -> void:
	_game.new_game()
	await _open(GIRIS, Vector2(64 * 16, 22 * 16))
	_level.asena_line.hide()
	_level.tip_box.hide()
	for bar: Node in _level.bars:
		bar.hide()
	for post: String in ["KazikHafif", "KazikAgir", "KazikHava"]:
		_level.get_node(post).hide()
	_level.is_scene_playing = true
	_player.input_locked = true
	_player.respawn(Vector2(76 * 16, 22 * 16)) # Taş örtünün dışı: gök açık
	_player.facing = 1
	_player.camera.position = _player.camera_rest + Vector2(96, -30)
	_player.camera.reset_smoothing()
	await _frames(30)
	var center: Vector2 = _player.camera.get_screen_center_position()
	_level.vadi.tree_anchor = center.x + 50.0 / _level.vadi.tree_scroll
	_mark("basla")
	await _frames(150)
	_level.fell_tree()
	_mark("devril")
	await _frames(144)
	_level.scare_birds()
	root.get_node("GameFeel").shake(6.0)
	await _frames(40)
	_level.turn_night()
	await _frames(200)


func _oba() -> void:
	await _gez(OBA, Vector2(900, 288), 300)


## Bölgeyi tanıtan sakin plan: düşman ve tuzak yok, alp yürür, kamera önünü gösterir.
func _gez(path: String, at: Vector2, frames: int, look := Vector2(40, -10)) -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(path, at)
	_keep_only([])
	for trap: Node in get_nodes_in_group(&"traps"):
		if trap.has_method(&"carries"):
			trap.open(true) # Kıl köprü kopmasın
		else:
			trap.queue_free()
	_player.facing = 1
	_player.camera.position = _player.camera_rest + look
	_player.camera.reset_smoothing()
	await _frames(70)
	_mark("basla")
	_walk(1)
	await _frames(frames)
	_walk(0)


func _orman() -> void:
	await _gez(ORMAN, Vector2(2680, 384), 300)


func _dag() -> void:
	await _gez(MAGARA, Vector2(200, 384), 300)


func _magara() -> void:
	await _gez(MAGARA, Vector2(2180, 624), 300)


func _tamu() -> void:
	await _gez(TAMU, Vector2(1330, 480), 330, Vector2(50, -4))


func _kaz() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(BAYTEREK, Vector2(544, 1440))
	_keep_only([])
	_player.respawn(Vector2(560, 1454)) # Gök kazı OT-148'de kalktı; çekim artık dal basamaklarını gösterir
	_player.facing = 1
	_player.camera.position = _player.camera_rest + Vector2(30, 0)
	_player.camera.reset_smoothing()
	_mark("basla")
	await _frames(480)


func _dusus() -> void:
	_game.new_game()
	_game.set_flag("giris:sahne:kesilen_agac")
	_game.set_flag("giris:sahne:dusus")
	for i in range(1, 8):
		_game.set_flag("giris:oda:%d" % i)
	await _open(GIRIS, Vector2(3520, 352)) # Yalnız ağacın altı, ufukta yanan oba
	_level.asena_line.hide()
	_level.tip_box.hide()
	_level.is_scene_playing = true
	_level.get_node("YalnizAgac").asena.set_deferred("monitoring", false)
	_level.get_node("YalnizAgac").asena.hide()
	_level.vadi.fell(true)
	_level.vadi.burn(true)
	_level._set_mood(2, 0.0)
	_player.input_locked = true
	_player.facing = 1
	_player.camera.position = _player.camera_rest + Vector2(44, -14)
	_player.camera.reset_smoothing()
	await _frames(90)
	_level.vadi.oba_anchor = _player.camera.get_screen_center_position().x + 100.0 / _level.vadi.oba_scroll
	_mark("basla")
	await _frames(70)
	_level.tear_kut()
	root.get_node("AudioManager").play(&"kut_rip")
	root.get_node("GameFeel").shake(5.0)
	_mark("kopus")
	await _frames(200)
	_level.show_asena()
	_mark("asena")
	await _frames(260)


# --- Bozkır -------------------------------------------------------------------

func _dortnal(path: String, x: float) -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(path, Vector2(x * 16, 20 * 16))
	var horse: Node = _level.get_node("BozAt")
	horse.show()
	horse.global_position = _player.global_position
	if _level.has_node("SiyahTilki"):
		_level.get_node("SiyahTilki").hide()
	_player.camera.position = _player.camera_rest + Vector2(50, -8)
	await _frames(3)
	_player.mount_horse(horse, true)
	await _frames(5)
	_walk(1)
	await _frames(60)
	_mark("basla")
	for i in 600:
		if _player.is_on_wall() and _player.is_on_floor():
			_tap(&"jump")
		await physics_frame
	_walk(0)


func _at_gece() -> void:
	await _dortnal(KURGAN, 60)


func _at_sabah() -> void:
	await _dortnal(AK_YAZI, 175)


# --- Dövüş --------------------------------------------------------------------

## Yakındaki düşmanla dövüşür: vuruş gelirken savuşturur ya da takla atar, açıklıkta vurur.
func _fight(foe: Node, frames: int, reach := 44.0, parries := false) -> void:
	for i in frames:
		if not is_instance_valid(foe) or foe.is_dead():
			_walk(0)
			await physics_frame
			continue
		_heal()
		_cooldown -= 1
		var gap: float = foe.global_position.x - _player.global_position.x
		var side := 1 if gap > 0.0 else -1
		var state: StringName = _player.state_machine.current.name
		var threatened: bool = foe.hitbox.phase == 1 and foe.hitbox.windup_left() < (0.08 if parries else 0.16) and absf(gap) < 130.0
		if threatened and _cooldown <= 0 and state in [&"Idle", &"Run", &"Block"]:
			_cooldown = 20
			if parries:
				_walk(0)
				Input.action_press(&"block")
				await _frames(16)
				Input.action_release(&"block")
			else:
				_walk(side)
				await _tap(&"roll")
			continue
		if absf(gap) > reach:
			_walk(side)
		elif _player.facing != side:
			_walk(side)
		else:
			_walk(0)
			if _cooldown <= 0 and (not parries or foe.state_machine.current.name == &"Stunned"):
				_cooldown = 7
				await _tap(&"light_attack")
		await physics_frame
	_walk(0)


func _keep_only(names: Array) -> void:
	for enemy in get_nodes_in_group(&"enemies"):
		if String(enemy.name) not in names:
			enemy.queue_free()


func _parry() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(OBA, Vector2(1900, 288))
	_keep_only(["KalkanliGolge1"])
	_mark("basla")
	await _fight(_level.get_node("KalkanliGolge1"), 480, 40.0, true)


## Ruh çıkar, gölgenin kutunu koparır, beden döner ve bitirir.
func _ruh() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(OBA, Vector2(1262, 320))
	_keep_only(["KaraGolge3"])
	var foe: Node = _level.get_node("KaraGolge3")
	_player.facing = 1
	await _frames(20)
	_mark("basla")
	await _tap(&"spirit")
	await _frames(24)
	for i in 160:
		if not _player.is_spirit_out():
			break
		var at: Vector2 = foe.hurtbox.global_position - _player.spirit.global_position
		_hold(&"move_right", at.x > 8.0)
		_hold(&"move_left", at.x < -8.0)
		_hold(&"move_up", at.y < -8.0)
		_hold(&"move_down", at.y > 8.0)
		if _player.spirit.target == foe and at.length() < 40.0:
			_mark("kopar")
			await _tap(&"light_attack")
			break
		await physics_frame
	for action: StringName in [&"move_right", &"move_left", &"move_up", &"move_down"]:
		_hold(action, false)
	await _frames(26)
	await _tap(&"spirit")
	_mark("don")
	await _frames(10)
	await _fight(foe, 200, 34.0)


## Büyü açık yerde yapılır; düşmanlar alp'in çevresine konur.
func _buyu(spell: String, path: String, at: Vector2, offsets: Array, wait: int) -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(path, at)
	_keep_only([])
	for id: String in ["davul", spell]:
		load("res://data/spells/%s.tres" % id).grant(_player)
	_game.set_flag("kam:davul") # Davul bulunmadan büyü yapılmaz
	_player.put_spell(load("res://data/spells/%s.tres" % spell))
	_game.active_spell = _game.spell_slots.find(spell)
	_player.tin.gain(500.0)
	_player.spell_waits.clear()
	_player.facing = 1
	await _frames(100)
	for offset: float in offsets:
		var shade: Node2D = load("res://scenes/enemies/kara_golge/kara_golge.tscn").instantiate()
		shade.position = _player.global_position + Vector2(offset, 0)
		_level.add_child(shade)
	await _frames(wait)
	_mark("basla")
	await _tap(&"spell")
	for i in 300:
		_heal()
		await physics_frame


func _alaz() -> void:
	await _buyu("alazlama", OBA, Vector2(1540, 320), [-86.0, 84.0, 112.0], 4)


func _kurt() -> void:
	await _buyu("bori_cagrisi", AK_YAZI, Vector2(3500, 320), [130.0, 170.0, 215.0], 20)


func _yel() -> void:
	await _buyu("yel_solugu", KURGAN, Vector2(2620, 320), [80.0, 105.0, 130.0], 6)


# --- Bosslar ------------------------------------------------------------------

func _boss(path: String, arena_name: String, frames: int, prepare := Callable(), start_x := 110.0, reach := 60.0) -> void:
	_game.new_game()
	_game.leave_giris()
	_game.set_flag(ORMAN + ":ulu_arcura") # Yelbegen, bekçisi yenilince gelir
	await _open(path)
	for enemy in get_nodes_in_group(&"enemies"):
		if enemy.name != &"Boss":
			enemy.queue_free()
	var arena: Node = _level.get_node(arena_name)
	_player.respawn(arena.global_position + Vector2(start_x, 0))
	for i in 200:
		if arena.is_fighting:
			break
		await physics_frame
	_mark("basla")
	if prepare.is_valid():
		await prepare.call(arena.boss)
	_mark("dovus")
	await _fight(arena.boss, frames, reach)


## Boss yalnızca verilen hamleleri yapar: çekilecek an rastgele beklenmez.
func _only(boss: Node, fields: Array, moves: Dictionary[StringName, float]) -> void:
	for field: String in fields:
		boss.stats.set(field, moves)


## Büyük boss kadraja sığsın.
func _look(offset: Vector2) -> void:
	_player.camera_rest += offset
	_player.camera.position = _player.camera_rest


func _albasti() -> void:
	await _boss(MEZAR, "AlbastiArena", 600, func(boss: Node) -> void:
		_only(boss, ["close_moves", "far_moves"], {&"Slam": 1.0, &"Teleport": 0.6}))


## Karanlık, gölge klonlar, saç kazıkları
func _albasti2() -> void:
	await _boss(MEZAR, "AlbastiArena", 800, func(boss: Node) -> void:
		_only(boss, ["phase_two_close_moves", "phase_two_far_moves"], {&"Lash": 1.0})
		await _frames(60)
		boss.health.take_damage(boss.health.max_health * 0.4))


func _yelbegen() -> void:
	await _boss(ORMAN, "YelbegenArena", 660, func(boss: Node) -> void:
		_look(Vector2(0, -14))
		_only(boss, ["close_moves", "far_moves"], {&"Pound": 1.0}), 110.0, 92.0)


## Alp devden uzak durur, ışığın üstünden takla atar.
func _evade(foe: Node, frames: int, gap: float) -> void:
	for i in frames:
		_heal()
		_cooldown -= 1
		var away := 1 if _player.global_position.x > foe.global_position.x else -1
		var distance := absf(foe.global_position.x - _player.global_position.x)
		if distance < gap:
			_walk(away)
		elif distance > gap + 40.0 or _player.facing == away:
			_walk(-away)
		else:
			_walk(0)
		if _cooldown <= 0 and foe.state_machine.current.name == &"MoonBreath":
			_cooldown = 48
			await _tap(&"roll")
		await physics_frame
	_walk(0)


## Topuz, uzaktan
func _yelbegen3() -> void:
	await _boss(ORMAN, "YelbegenArena", 1, func(boss: Node) -> void:
		_look(Vector2(-50, -14))
		await _frames(120)
		boss.health.take_damage(boss.health.max_health * 0.52)
		await _evade(boss, 1100, 125.0), 110.0, 100.0)


## Ay soluğu: vuruş ikinci formu başlatır, sonra alp uzak durur
func _yelbegen4() -> void:
	await _boss(ORMAN, "YelbegenArena", 1, func(boss: Node) -> void:
		_look(Vector2(0, -14))
		await _frames(120)
		boss.health.take_damage(boss.health.max_health * 0.52)
		for i in 400:
			if boss.state_machine.current.name == &"PhaseShift":
				break
			await _fight(boss, 1, 100.0)
		_mark("form")
		await _evade(boss, 1080, 125.0), 110.0, 100.0)


## Üç baş kopar, dev büyür
func _yelbegen2() -> void:
	await _boss(ORMAN, "YelbegenArena", 1000, func(boss: Node) -> void:
		_look(Vector2(0, -14))
		await _frames(120)
		boss.health.take_damage(boss.health.max_health * 0.52), 110.0, 100.0)


func _tepegoz() -> void:
	await _boss(MAGARA, "TepegozArena", 700, func(boss: Node) -> void:
		_look(Vector2(0, -34))
		_only(boss, ["close_moves", "far_moves"], {&"slam": 1.0, &"swipe": 1.0}), 110.0, 100.0)


func _tepegoz2() -> void:
	await _boss(MAGARA, "TepegozArena", 700, func(boss: Node) -> void:
		_look(Vector2(0, -92))
		_only(boss, ["close_moves", "far_moves"], {&"leap": 1.0}), 110.0, 100.0)


func _karakus() -> void:
	await _boss(BAYTEREK, "KaraKusArena", 540, Callable(), 760.0)


## Fırtına: şimşek, tüy yağmuru
func _karakus2() -> void:
	await _boss(BAYTEREK, "KaraKusArena", 640, func(boss: Node) -> void:
		boss.storm_moves = [&"rain", &"dives"] as Array[StringName]
		await _frames(90)
		boss.health.take_damage(boss.health.max_health * 0.35), 760.0)


## Tutulma
func _karakus3() -> void:
	await _boss(BAYTEREK, "KaraKusArena", 900, func(boss: Node) -> void:
		boss.eclipse_moves = [&"moon", &"blaze"] as Array[StringName]
		await _frames(60)
		boss.health.take_damage(boss.health.max_health * 0.35)
		await _frames(300)
		boss.health.take_damage(boss.health.max_health * 0.4)
		_mark("tutulma"), 760.0)


func _erlik() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(TAMU)
	_game.skip_boss_intros = false
	var arena: Node = _level.get_node("ErlikArena")
	_player.respawn(arena.global_position + Vector2(70, 0))
	_mark("basla")
	_walk(1)
	await _frames(30)
	_walk(0)
	await _frames(400)


## Otağın mangalları kapıdan tahta doğru sırayla yanar; Erlik henüz görünmez.
func _otag() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(TAMU)
	for enemy in get_nodes_in_group(&"enemies"):
		if enemy.name != &"Boss":
			enemy.queue_free()
	var arena: Node = _level.get_node("ErlikArena")
	arena.kindle_every = 0.5
	arena.boss.hide()
	arena.boss.process_mode = Node.PROCESS_MODE_DISABLED
	_player.respawn(arena.global_position + Vector2(-40, 0))
	_player.facing = 1
	_player.camera.position = _player.camera_rest + Vector2(70, -10)
	_player.camera.reset_smoothing()
	await _frames(60)
	_mark("basla")
	_walk(1)
	await _frames(330)
	_walk(0)


func _logo() -> void:
	change_scene_to_file("res://scenes/ui/main_menu.tscn")
	await _frames(10)
	current_scene.main_buttons.hide()
	current_scene.hint_label.hide()
	_mark("basla")
	await _frames(360)
