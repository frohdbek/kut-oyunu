extends SceneTree
## Tepegöz'ün Mağarası testi: ormandan geçiş, yerleşim, sarkıt, dar yarık ve bölümün gerçek tuşlarla geçilmesi.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_magara.gd

const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const TILE := 16.0
const SURFACE := 24.0 * TILE
const UPPER := 42.0 * TILE ## Üst mağaranın son odası
const PASSAGE := 54.0 * TILE ## Sola dönen derin geçit
const BELOW := 62.0 * TILE ## Yarığın alt yolu
## FallingStalactite.State; test betiği sınıf adlarını yükleme sırası yüzünden göremez.
const HANGING := 0
const WARNING := 1
const BROKEN := 3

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

	await _test_exit_door()
	await _test_travel()
	await _test_death_before_rest()
	await _open(MAGARA)
	await _test_placement()
	call_group(&"enemies", &"queue_free")
	await _test_stalactite()
	await _test_crack()
	await _test_locked_gate()
	await _test_full_loop()
	await _test_return()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_exit_door() -> void:
	await _open(ORMAN)
	var arena: Node2D = _level.get_node("YelbegenArena")
	var door: CollisionShape2D = arena.get_node("ExitDoor/CollisionShape2D")
	_check("Yelbegen yaşarken dağın yolu kapalı", not door.disabled)
	for thorns: Node in [_level.get_node("ThornWall")]:
		thorns.open(true)
	_player.respawn(arena.position + Vector2(120, 0))
	await _until(func() -> bool: return arena.is_fighting, 60)
	arena.boss.die()
	await _frames(40)
	_check("Yelbegen yenilince yol açılıyor", door.disabled and arena.is_defeated())


func _test_travel() -> void:
	_player.respawn(_level.get_node("YelbegenArena").position + Vector2(560, 0))
	_player.health.take_damage(30.0)
	_player.flask.set_charges(2)
	var health: float = _player.health.current
	await _frames(10)
	_key(KEY_D, true)
	await _until(func() -> bool: return _fade.is_busy, 600)
	_key(KEY_D, false)
	_check("arenanın ardındaki geçide yürünüyor", _fade.is_busy)
	await _scene_ready()
	_check("geçit Tepegöz'ün Mağarası'na çıkıyor", _level.scene_file_path == MAGARA and not paused)
	_check("can ve kımız taşınıyor", is_equal_approx(_player.health.current, health)
			and _player.flask.charges == 2)
	await _frames(60)
	_check("varışta yerde duruyor", not _fade.is_busy and _player.is_on_floor()
			and absf(_player.position.y - SURFACE) < 1.0)


func _test_death_before_rest() -> void:
	_game.add_kut(40)
	_player.die()
	await _until(func() -> bool: return _fade.is_busy, 900)
	await _scene_ready()
	_check("dinlenmeden ölünce önceki bölgede diriliyor", _level.scene_file_path != MAGARA and not _player.is_dead())
	_check("Kut mağarada kalıyor", _game.dropped_level == MAGARA and _game.dropped_amount >= 40)


func _test_placement() -> void:
	await _frames(30)
	# OD-09: mızrak ancak mağarada bulunur
	var spear: Node = _level.get_node_or_null("PlantedSpear")
	_check("mızrak derin geçitte saplı", spear != null and spear.weapon.id == "mizrak")
	var misplaced: Array[String] = []
	for enemy: CharacterBody2D in get_nodes_in_group(&"enemies"):
		if not enemy.is_on_floor() or enemy.state_machine.current.name != &"Idle":
			misplaced.append(enemy.name)
	_check("18 düşman ve Tepegöz yerinde bekliyor %s" % [misplaced],
			get_node_count_in_group(&"enemies") == 19 and misplaced.is_empty())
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
			if absf(trap.position.x - tree.position.x) < 120.0 and absf(trap.position.y - tree.position.y) < 160.0:
				unsafe.append(trap.name)
	_check("ağaçların yakınında tuzak yok %s" % [unsafe], unsafe.is_empty())
	var hanging: Array[String] = []
	for trap: Node in get_nodes_in_group(&"traps"):
		if trap.name.begins_with("Stalactite"):
			var above := PhysicsRayQueryParameters2D.create(trap.global_position + Vector2(0, 4), trap.global_position + Vector2(0, -4), 1)
			if _player.get_world_2d().direct_space_state.intersect_ray(above).is_empty():
				hanging.append(trap.name)
	_check("sarkıtlar tavana asılı %s" % [hanging], hanging.is_empty())


func _test_stalactite() -> void:
	var stone: Node2D = _level.get_node("Stalactite3")
	_player.respawn(Vector2(stone.position.x + 140, PASSAGE))
	await _frames(10)
	var full: float = _player.health.current
	_key(KEY_A, true)
	await _until(func() -> bool: return stone.state == WARNING, 120)
	_check("yaklaşınca sarkıt çatırdıyor", stone.state == WARNING)
	await _until(func() -> bool: return stone.state == BROKEN, 120)
	_key(KEY_A, false)
	_check("yürüyerek altından geçene düşüyor", stone.state == BROKEN
			and _player.health.current < full and not _player.is_dead())
	call_group(&"traps", &"reset")
	_check("dinlenince yerine geliyor", stone.state == HANGING and stone.rock.visible)
	_player.health.heal(_player.health.max_health)
	_player.respawn(Vector2(stone.position.x + 140, PASSAGE))
	await _frames(10)
	full = _player.health.current
	_key(KEY_A, true)
	await _until(func() -> bool: return stone.state == WARNING, 120)
	_key(KEY_A, false)
	await _until(func() -> bool: return stone.state == BROKEN, 120)
	_check("çatırdayınca duran yaralanmıyor", stone.state == BROKEN
			and _player.health.current == full)
	call_group(&"traps", &"reset")
	_player.respawn(Vector2(stone.position.x + 140, PASSAGE))
	await _frames(10)
	_key(KEY_A, true)
	_key(KEY_SHIFT, true)
	await _until(func() -> bool: return stone.state == BROKEN, 160)
	_key(KEY_SHIFT, false)
	_key(KEY_A, false)
	_check("koşarak altından kurtulunuyor", stone.state == BROKEN
			and _player.health.current == full)
	call_group(&"traps", &"reset")
	# Demir Kuyak'tan önceki sarkıt Kazancı'yı değil yürüyeni vurur (OT-202)
	stone = _level.get_node("Stalactite2")
	var fresh: Node = load(_level.scene_file_path).instantiate()
	var cook_far: float = absf(fresh.get_node("Kazanci4").position.x - stone.position.x)
	fresh.free()
	_player.respawn(Vector2(stone.position.x - 140, 576))
	await _frames(10)
	full = _player.health.current
	_key(KEY_D, true)
	await _until(func() -> bool: return stone.state == BROKEN, 160)
	_key(KEY_D, false)
	_check("kuyaktan önceki sarkıt yürüyeni vuruyor, düşmanı değil", stone.state == BROKEN
			and _player.health.current < full and cook_far > 160.0)
	call_group(&"traps", &"reset")
	_player.health.heal(_player.health.max_health)


func _test_crack() -> void:
	var crack: Node2D = _level.get_node("RockCrack")
	var plug: StaticBody2D = _level.get_node("RockPlug")
	_player.respawn(crack.position + Vector2(48, 0))
	await _frames(10)
	_key(KEY_A, true)
	await _frames(60)
	_key(KEY_A, false)
	_check("beden yarıktan geçemiyor", _player.position.x > crack.position.x)
	_check("tıkaç alt yolu kapatıyor", not plug.is_open)
	var spirit: CharacterBody2D = _player.spirit
	var seal: Node2D = _level.get_node("SealPlug")
	await _tap(KEY_Q)
	var held := {}
	for i in 240:
		if spirit.target == seal:
			break
		var away: Vector2 = seal.global_position - spirit.global_position
		var wanted := {KEY_A: away.x < -8.0, KEY_D: away.x > 8.0, KEY_W: away.y < -8.0, KEY_S: away.y > 8.0}
		for code: Key in wanted:
			if held.get(code, false) != wanted[code]:
				_key(code, wanted[code])
				held[code] = wanted[code]
		await physics_frame
	for code: Key in held:
		_key(code, false)
	await _tap(KEY_J)
	_check("ruh yarıktan geçip düğümü çözüyor", seal.is_untied)
	await _tap(KEY_Q)
	await _frames(120)
	_check("kaya tıkacı yuvarlanıyor", plug.is_open)
	_player.respawn(Vector2(37.5 * TILE, BELOW))
	await _frames(10)
	await _travel(KEY_A, func() -> bool: return _player.position.x < 19.0 * TILE)
	_check("alt yoldan tılsımın odasına varılıyor", _player.position.x < 19.0 * TILE)


func _test_locked_gate() -> void:
	var gate: Node2D = _level.get_node("ShortcutGate")
	_player.respawn(gate.position + Vector2(-20, 0))
	await _frames(10)
	await _tap(KEY_E)
	await _frames(30)
	_check("kapı kuyu tarafından açılmıyor", not gate.is_open)


## Ağıl → yamaç → mağara ağzı → üst mağara → kuyu → derin geçit → kapı → kısayol kuyusundan ağıla.
## Sarkıtlar ayrı denendi; burada yalnızca yolun geçilebildiğine bakılır.
func _test_full_loop() -> void:
	for trap: Node in get_nodes_in_group(&"traps"):
		if trap.name.begins_with("Stalactite"):
			trap.queue_free()
	_player.respawn(_level.get_node("SpawnPoint").position)
	await _frames(10)
	await _travel(KEY_D, func() -> bool: return _player.position.x > 112.0 * TILE)
	_check("yamaçtan mağara ağzına varılıyor (sütun %.1f)" % (_player.position.x / TILE),
			_player.position.x > 112.0 * TILE and not _player.is_dead())
	await _travel(KEY_D, func() -> bool: return _player.position.x > 181.0 * TILE)
	_check("üst mağara geçiliyor (satır %.1f)" % (_player.position.y / TILE),
			_player.position.x > 181.0 * TILE and absf(_player.position.y - UPPER) < 1.0)
	await _descend(PASSAGE)
	_check("kuyudan derin geçide iniliyor (satır %.1f)" % (_player.position.y / TILE), absf(_player.position.y - PASSAGE) < 1.0)
	await _travel(KEY_A, func() -> bool: return _player.position.x < 43.0 * TILE)
	_check("derin geçit geçiliyor (sütun %.1f, satır %.1f)" % [_player.position.x / TILE, _player.position.y / TILE],
			_player.position.x < 43.0 * TILE and absf(_player.position.y - PASSAGE) < 1.0 and not _player.is_dead())
	await _tap(KEY_E)
	await _frames(70)
	_check("kapı içeriden açılıyor", _level.get_node("ShortcutGate").is_open)
	await _walk_to(37.9 * TILE)
	await _until(func() -> bool: return _player.is_on_floor(), 120)
	for i in 20:
		if _player.position.y <= SURFACE + 1.0:
			break
		if _player.position.y <= SURFACE + 2.0 * TILE + 1.0: # Son basamaktan yana, ağılın zeminine
			_key(KEY_D, true)
		await _jump()
		await _until(func() -> bool: return _player.is_on_floor(), 90)
		await _frames(4)
	_key(KEY_D, false)
	_check("kısayol kuyusundan ağıla çıkılıyor (satır %.1f)" % (_player.position.y / TILE),
			absf(_player.position.y - SURFACE) < 1.0)


func _test_return() -> void:
	_level.rest(_level.get_node("TreeCave"))
	_level.rest_menu.close()
	_check("mağaradaki ağaç kayda geçiyor", _game.current_level() == MAGARA)
	_player.respawn(_level.get_node("SpawnPoint").position)
	await _frames(5)
	_key(KEY_A, true)
	await _until(func() -> bool: return _fade.is_busy, 200)
	_key(KEY_A, false)
	await _scene_ready()
	var arena: Node2D = _level.get_node("YelbegenArena")
	_check("mağaradan ormana, arenanın ardına dönülüyor", _level.scene_file_path == ORMAN
			and absf(_player.position.y - SURFACE) < 8.0 and _player.position.x > arena.position.x + 560.0)
	_key(KEY_A, true)
	await _until(func() -> bool: return _player.position.x < arena.position.x + 300.0, 400)
	_key(KEY_A, false)
	_check("yenilen Yelbegen'in arenasından geçiliyor", _player.position.x < arena.position.x + 300.0
			and not arena.is_fighting)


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
	for i in 4000:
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
	if not passed:
		_failures += 1
	print("%s  %s" % ["OK  " if passed else "HATA", label])
