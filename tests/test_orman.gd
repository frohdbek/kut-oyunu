extends SceneTree
## Kara Orman testi: geçit, tuzaklar, Arçura pususu ve bölümün gerçek tuşlarla geçilmesi.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_orman.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MEZAR := "res://scenes/levels/oba/mezar_yolu.tscn"
const TILE := 16.0
const SURFACE := 24.0 * TILE
const HILL := 20.0 * TILE
const TUNNEL := 43.0 * TILE
const ARENA := 55.0 * TILE

var _failures := 0
var _game: Node
var _save: Node
var _fade: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_fade = root.get_node("ScreenFade")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await process_frame # Kayıt yöneticisi açılırken oyunu kendisi de yükler
	root.get_node("GameManager").leave_giris() # Giriş bölümü geride
	_game.skip_boss_intros = true # İlk varış sahnesi: tests/test_ilk_varis.gd

	await _test_exit_door()
	await _test_travel()
	await _test_death_before_rest()
	await _open(ORMAN)
	await _test_placement()
	await _test_ambush()
	call_group(&"enemies", &"queue_free")
	await _test_jaw_trap()
	await _test_log()
	await _test_spikes()
	await _test_locked_gate()
	await _test_full_loop()
	await _test_return()

	await _open(ORMAN)
	await _test_archer_tower()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_exit_door() -> void:
	await _open(OBA)
	var arena: Node2D = _level.get_node("SariArena")
	var door: CollisionShape2D = arena.get_node("ExitDoor/CollisionShape2D")
	_check("Sarı Albastı yaşarken orman yolu kapalı", not door.disabled)
	_player.respawn(Vector2(60.0 * TILE, ARENA))
	await _until(func() -> bool: return arena.is_fighting, 60)
	arena.boss.die()
	await _frames(40)
	_check("Sarı Albastı yenilince yol açılıyor", door.disabled and arena.is_defeated())


func _test_travel() -> void:
	var exit: Area2D = _level.get_node("ExitToMezar")
	_check("geçit arenayla aynı hizada", absf(exit.position.y - ARENA) < 1.0)
	# GN-04: arenadan düz koridorla Mezar Yolu'na, oradan Kara Orman'a
	_player.respawn(Vector2(85.0 * TILE, ARENA))
	await _frames(5)
	_key(KEY_D, true)
	await _until(func() -> bool: return _player.position.x > 101.0 * TILE, 900)
	_key(KEY_D, false)
	_check("mezar koridoru zıplamadan yürünüyor (karo %d, y %.0f)" % [int(_player.position.x / TILE), _player.position.y],
			_player.position.x > 101.0 * TILE and absf(_player.position.y - ARENA) < 4.0)
	_player.health.take_damage(40.0)
	_player.flask.set_charges(1)
	var health: float = _player.health.current
	var preloaded := [false]
	_key(KEY_D, true)
	await _until(func() -> bool:
		preloaded[0] = preloaded[0] or _fade.is_preloading(MEZAR)
		return _fade.is_busy, 600)
	_check("geçide yürünüyor", _fade.is_busy)
	_check("Mezar Yolu geçide varmadan yükleniyor", preloaded[0])
	_check("geçişte ekran kararmıyor, hız taşınıyor", not _fade._black.visible and _game.travel_speed > 0.0)
	await _scene_ready()
	_key(KEY_D, false)
	_check("geçit Mezar Yolu'na çıkıyor", _level.scene_file_path == MEZAR and not paused and _player.facing == 1)
	call_group(&"enemies", &"queue_free")
	_player.respawn(_level.get_node("ExitToForest").position + Vector2(-60, 0))
	await _frames(5)
	_player.health.take_damage(40.0)
	_player.flask.set_charges(1)
	health = _player.health.current
	_key(KEY_D, true)
	await _until(func() -> bool: return _fade.is_busy, 300)
	await _scene_ready()
	_key(KEY_D, false)
	_check("Mezar Yolu Kara Orman'a çıkıyor", _level.scene_file_path == ORMAN and not paused)
	_check("alp aynı yöne bakıyor", _player.facing == 1)
	_check("can ve kımız taşınıyor", is_equal_approx(_player.health.current, health)
			and _player.flask.charges == 1)
	await _frames(60)
	_check("varışta yerde duruyor, geri ışınlanmıyor", not _fade.is_busy and _player.is_on_floor()
			and absf(_player.position.y - SURFACE) < 1.0)


func _test_death_before_rest() -> void:
	_game.add_kut(50)
	_player.die()
	await _until(func() -> bool: return _fade.is_busy, 900)
	await _scene_ready()
	_check("dinlenmeden ölünce Oba'da diriliyor", _level.scene_file_path == OBA
			and not _player.is_dead() and _player.health.current == _player.health.max_health)
	_check("Kut ormanda kalıyor", _game.dropped_level == ORMAN and _game.dropped_amount >= 50)


func _test_placement() -> void:
	await _frames(30)
	var misplaced: Array[String] = []
	for enemy: CharacterBody2D in get_nodes_in_group(&"enemies"):
		if not enemy.is_on_floor() and enemy.name not in [&"Kormos1", &"Boss"] or enemy.state_machine.current.name != &"Idle":
			misplaced.append(enemy.name)
	_check("23 düşman yerinde bekliyor %s" % [misplaced],
			get_node_count_in_group(&"enemies") == 23 and misplaced.is_empty())
	var woken: Array[String] = []
	for tree: Node2D in get_nodes_in_group(&"sacred_trees"):
		_player.respawn(tree.position)
		await _frames(60)
		for enemy: Node in get_nodes_in_group(&"enemies"):
			if enemy.state_machine.current.name != &"Idle":
				woken.append(enemy.name)
	_check("ağaçlarda dinlenirken düşman uyanmıyor %s" % [woken], woken.is_empty())
	var unsafe: Array[String] = []
	for trap: Node2D in get_nodes_in_group(&"traps"):
		for tree: Node2D in get_nodes_in_group(&"sacred_trees"):
			if trap.position.distance_to(tree.position) < 80.0:
				unsafe.append(trap.name)
	_check("ağaçların dibinde tuzak yok %s" % [unsafe], unsafe.is_empty())
	var in_reach: Array[String] = []
	var logs: Array[Node2D] = []
	for trap: Node in _level.get_children():
		if trap.name.begins_with("SwingingLog"):
			logs.append(trap)
	for log_trap: Node2D in logs:
		for enemy: Node2D in get_nodes_in_group(&"enemies"):
			# Kütük yalnızca asıldığı yerin altına erişir.
			var away: Vector2 = enemy.position - log_trap.position
			if absf(away.x) < 100.0 and away.y > 0.0 and away.y < 160.0:
				in_reach.append(enemy.name)
	_check("bekleyen düşmanlar kütüklerin erişiminde değil %s" % [in_reach], in_reach.is_empty())
	# OD-06: aynı kattaki iki kütüğün salınımları çakışmaz
	var crowded: Array[String] = []
	for a: Node2D in logs:
		for b: Node2D in logs:
			if a != b and absf(a.position.y - b.position.y) < 80.0 and absf(a.position.x - b.position.x) < 12.0 * TILE:
				crowded.append(a.name)
	_check("kütükler yan yana değil %s" % [crowded], crowded.is_empty())
	# OD-05: kapanlar kurtların ayağının dibinde değil (kendiliğinden kurt yakalamasın)
	var snared: Array[String] = []
	for trap: Node in _level.get_children():
		if not trap.name.begins_with("JawTrap"):
			continue
		for enemy: Node2D in get_nodes_in_group(&"enemies"):
			if enemy.name.begins_with("KaraKurt") and enemy.position.distance_to(trap.position) < 80.0:
				snared.append(trap.name)
	_check("kurtların yanında kapan yok %s" % [snared], snared.is_empty())


func _test_ambush() -> void:
	var arcura: CharacterBody2D = _level.get_node("Arcura1")
	var state := func() -> StringName: return arcura.state_machine.current.name
	_player.respawn(arcura.position + Vector2(-90, 0))
	await _frames(60)
	_check("Arçura uzaktan kütük gibi bekliyor", state.call() == &"Idle")
	_player.respawn(arcura.position + Vector2(-32, 0))
	await _until(func() -> bool: return state.call() == &"Rise", 60)
	_check("yaklaşınca doğruluyor", state.call() == &"Rise")
	var health: float = _player.health.current
	await _until(func() -> bool: return state.call() != &"Rise", 90)
	_check("doğrulurken vurmuyor", _player.health.current == health)
	await _until(func() -> bool: return _player.health.current < health, 300)
	_check("sonra saldırıyor", _player.health.current < health)
	_level.restart()
	await _frames(30)
	_check("dirilince yeniden pusuya yatıyor", state.call() == &"Idle")


func _test_jaw_trap() -> void:
	var trap: Node2D = _level.get_node("JawTrap1")
	_player.respawn(trap.position + Vector2(-40, 0))
	await _frames(10)
	var full: float = _player.health.current
	_key(KEY_L, true)
	_key(KEY_D, true)
	await _until(func() -> bool: return not trap.is_armed, 200)
	_key(KEY_D, false)
	_key(KEY_L, false)
	_check("kapan bloğa rağmen yaralıyor", not trap.is_armed
			and is_equal_approx(full - _player.health.current, trap.hazard.attack.damage))
	get_nodes_in_group(&"traps").map(func(node: Node) -> void: node.reset())
	_check("kapan yeniden kuruluyor", trap.is_armed)
	_player.respawn(trap.position + Vector2(-26, 0))
	await _frames(10)
	_key(KEY_D, true)
	await _tap(KEY_SHIFT)
	await _until(func() -> bool: return not trap.is_armed, 60)
	_key(KEY_D, false)
	await _frames(20)
	_check("takla kapanı zararsız kapatıyor", not trap.is_armed and _player.health.current == full)


func _test_log() -> void:
	var log_trap: Node2D = _level.get_node("SwingingLog1")
	_player.respawn(Vector2(log_trap.position.x, HILL))
	var full: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < full, 240)
	_check("sallanan kütük altında durana vuruyor", _player.health.current < full)


func _test_spikes() -> void:
	var plank: StaticBody2D = _level.get_node("RottenPlank1")
	_player.respawn(plank.position)
	var full: float = _player.health.current
	await _until(func() -> bool: return plank.is_fallen, 120)
	_check("çürük tahta basınca düşüyor", plank.is_fallen)
	await _until(func() -> bool: return _player.health.current < full, 120)
	_check("altındaki kazıklar yaralıyor", _player.health.current < full)
	# Çukur ölüm tuzağı değil: içinden zıplayıp çıkılabilmeli.
	await _travel(KEY_D, func() -> bool: return _player.position.x > 67.5 * TILE)
	_check("kazık çukurundan çıkılıyor", _player.position.x > 67.5 * TILE and not _player.is_dead())
	await _until(func() -> bool: return not plank.is_fallen, 400)
	_check("tahta yerine geliyor", not plank.is_fallen)


func _test_locked_gate() -> void:
	var gate: Node2D = _level.get_node("ShortcutGate")
	_player.respawn(gate.position + Vector2(-24, 0))
	await _frames(10)
	await _tap(KEY_E)
	_key(KEY_D, true)
	await _frames(60)
	_key(KEY_D, false)
	_check("kapı soldan açılmıyor", not gate.is_open and _player.position.x < gate.position.x)


## Geçit → orman → kuyu → kök tüneli → yüzey → kapı → geri. Kapan ve kütükler ayrı denendi;
## burada yalnızca yolun geçilebildiğine bakılır. Çürük tahtalar ve kazıklar yerinde.
func _test_full_loop() -> void:
	for trap: Node in _level.get_children():
		if trap.name.begins_with("JawTrap") or (trap.name.begins_with("SwingingLog") and trap.name != "SwingingLog5"):
			trap.queue_free()
	_player.respawn(_level.get_node("SpawnPoint").position)
	await _frames(10)
	await _travel(KEY_D, func() -> bool: return _player.position.x > 110.5 * TILE)
	_check("yüzey geçiliyor (%s)" % (_player.position / TILE), _player.position.x > 110.0 * TILE and not _player.is_dead())
	await _descend(TUNNEL)
	_check("kuyudan köklere iniliyor (%s)" % (_player.position / TILE), absf(_player.position.y - TUNNEL) < 1.0)
	await _travel(KEY_D, func() -> bool: return _player.position.x > 160.5 * TILE)
	_check("kök tüneli geçiliyor (sütun %.1f)" % (_player.position.x / TILE),
			_player.position.x > 160.0 * TILE and not _player.is_dead())
	await _walk_to(160.7 * TILE)
	await _climb(26.0 * TILE)
	await _travel(KEY_A, func() -> bool: return _player.position.x < 154.0 * TILE)
	await _frames(40)
	_check("ikinci kuyudan yüzeye çıkılıyor (satır %.1f)" % (_player.position.y / TILE),
			absf(_player.position.y - SURFACE) < 1.0)
	await _walk_to(142.4 * TILE)
	await _tap(KEY_E)
	await _frames(70)
	_check("kapı sağdan açılıyor", _level.get_node("ShortcutGate").is_open)
	await _travel(KEY_A, func() -> bool: return _player.position.x < 108.0 * TILE)
	_check("kısayoldan ormanın başına dönülüyor (sütun %.1f)" % (_player.position.x / TILE),
			_player.position.x < 108.0 * TILE)
	var thorns: Node2D = _level.get_node("ThornWall")
	_player.respawn(thorns.position + Vector2(-60, 0))
	await _frames(5)
	_key(KEY_D, true)
	await _jump()
	await _frames(60)
	_key(KEY_D, false)
	_check("dikenler Yelbegen'in yolunu kapatıyor", _player.position.x < thorns.position.x)


func _test_return() -> void:
	_level.rest(_level.get_node("TreeDeep"))
	_level.rest_menu.close()
	_check("ormandaki ağaç kayda geçiyor", _game.current_level() == ORMAN)
	_player.respawn(_level.get_node("SpawnPoint").position)
	await _frames(5)
	_key(KEY_A, true)
	await _until(func() -> bool: return _fade.is_busy, 200)
	_key(KEY_A, false)
	await _scene_ready()
	_check("ormandan Mezar Yolu'na dönülüyor", _level.scene_file_path == MEZAR and _player.position.x > 105.0 * TILE)
	call_group(&"enemies", &"queue_free")
	_player.respawn(_level.get_node("ExitToOba").position + Vector2(60, 0))
	await _frames(5)
	_key(KEY_A, true)
	await _until(func() -> bool: return _fade.is_busy, 200)
	_key(KEY_A, false)
	await _scene_ready()
	_check("Mezar Yolu'ndan Oba'ya dönülüyor", _level.scene_file_path == OBA
			and absf(_player.position.y - ARENA) < 8.0 and _player.position.x > 95.0 * TILE)
	# Koridordan arenaya yürünür
	await _frames(5)
	_key(KEY_A, true)
	await _until(func() -> bool: return _player.position.x < 65.0 * TILE, 900)
	_key(KEY_A, false)
	_check("yenilen Sarı Albastı'nın arenasından geçiliyor", _player.position.x < 65.0 * TILE
			and not _level.get_node("SariArena").is_fighting)


func _open(path: String) -> void:
	_fade.change_scene(path)
	await _scene_ready()


func _scene_ready() -> void:
	var deadline := Time.get_ticks_msec() + 60000 # Yükleme gerçek saniyeyle sürer, kareyle değil
	while _fade.is_busy and Time.get_ticks_msec() < deadline:
		await physics_frame
	await _frames(5)
	_level = current_scene
	_player = _level.player


## Verilen yöne yürür; duvara veya boşluğa gelince zıplar.
func _travel(direction_key: Key, done: Callable) -> void:
	var direction := 1.0 if direction_key == KEY_D else -1.0
	_key(direction_key, true)
	for i in 3000:
		if done.call() or _player.is_dead():
			break
		if _player.is_on_floor() and (_player.is_on_wall() or not _has_floor(direction * 10.0)):
			await _jump()
		await physics_frame
	_key(direction_key, false)


## Platformların kenarından bırakarak iner, duvara değince yön değiştirir.
func _descend(target_y: float) -> void:
	var direction_key := KEY_D
	_key(direction_key, true)
	for i in 1500:
		if _player.is_on_floor() and _player.position.y >= target_y - 1.0:
			break
		if _player.is_on_floor() and _player.is_on_wall():
			_key(direction_key, false)
			direction_key = KEY_A if direction_key == KEY_D else KEY_D
			_key(direction_key, true)
			await _frames(5)
		await physics_frame
	_key(direction_key, false)
	await _frames(15)


## Olduğu yerde zıplayarak üst üste platformlara çıkar.
## OD2-06: ilk okçunun kulesine yerden tek zıplayışta çıkılıyor.
func _test_archer_tower() -> void:
	var top := 17.0 * TILE
	_player.respawn(Vector2(91.0 * TILE + 8.0, HILL))
	await _frames(20)
	await _climb(top)
	_check("okçunun basamağına zıplanıyor (y %.0f, basamak %.0f)" % [_player.position.y, top], _player.is_on_floor() and absf(_player.position.y - top) < 2.0)


func _climb(target_y: float) -> void:
	for i in 8:
		if _player.position.y <= target_y + 1.0:
			return
		await _jump()
		await _until(func() -> bool: return _player.is_on_floor(), 90)
		await _frames(5)


func _walk_to(x: float) -> void:
	var direction_key := KEY_D if x > _player.position.x else KEY_A
	var direction := signf(x - _player.position.x)
	_key(direction_key, true)
	await _until(func() -> bool: return (x - _player.position.x) * direction <= 4.0, 900)
	_key(direction_key, false)
	await _frames(12)


func _jump() -> void:
	_key(KEY_SPACE, true)
	await _frames(24)
	_key(KEY_SPACE, false)


func _has_floor(offset: float) -> bool:
	var from := _player.position + Vector2(offset, -4.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, 12.0), 1)
	return not _player.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(3)
	_key(code, false)
	await _frames(3)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
