extends SceneTree
## Aşama 3 testi: Kut, ölüm, kutsal ağaç, kayıt.
## Çalıştırma: godot --headless --path . -s res://tests/test_souls_loop.gd

const LEVEL := "res://scenes/levels/test_level.tscn"

var _failures := 0
var _game: Node
var _save: Node
var _level: Node2D
var _player: Node2D
var _enemy: Node2D
var _menu_opened := false


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_isolate_save()
	await _open_level()

	await _test_kut_and_tree()
	await _test_drop_and_recover()
	await _test_flask()
	await _test_level_up()
	await _test_reload()
	_test_broken_save()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_kut_and_tree() -> void:
	var reward: int = _enemy.stats.kut_reward
	_enemy.die()
	await _frames(60)
	_check("düşman Kut veriyor", _game.kut == reward)

	_player.health.take_damage(50.0)
	await _tap(KEY_E)
	_check("ağaçtan uzakta dinlenilmiyor", _game.checkpoint_tree == "")
	await _rest_at("TreeWest")
	_check("menü açılıp oyunu durduruyor, Esc kapatıyor", _menu_opened
			and not _level.rest_menu.visible and not paused)
	_check("dinlenince can doluyor", _player.health.current == _player.health.max_health)
	_check("dinlenince düşman doğuyor", not _enemy.is_dead() and _enemy.visible)
	_check("dinlenince kayıt yazılıyor", FileAccess.file_exists(_save.save_path))


func _test_drop_and_recover() -> void:
	var kut: int = _game.kut
	var tree: Vector2 = _level.get_node("TreeWest").position
	_player.respawn(Vector2(600.0, 256.0))
	await _frames(10)
	_player.die()
	await _frames(5)
	_check("ölünce Kut düşüyor", _game.kut == 0 and _game.dropped_amount == kut)
	await _frames(170)
	_check("son ağaçta diriliyor", _player.position.distance_to(tree) < 4.0)
	_check("Kut ölüm yerinde bekliyor", _game.kut == 0 and _game.dropped_amount == kut)
	_player.respawn(Vector2(600.0, 256.0))
	await _frames(10)
	_check("Kut geri alınıyor", _game.kut == kut and _game.dropped_amount == 0)

	# Çukurda ölüm: Kut son basılan zemine düşer.
	_player.respawn(Vector2(680.0, 256.0))
	_key(KEY_D, true)
	await _until(func() -> bool: return _player.position.y > 270.0)
	_key(KEY_D, false)
	await _until(func() -> bool: return _player.is_dead())
	_check("çukur öldürüyor, Kut zeminde kalıyor", _player.is_dead()
			and absf(_game.dropped_position.y - 256.0) < 1.0)
	await _frames(170)
	_player.die()
	await _frames(170)
	_check("ikinci ölümde Kut kayboluyor", _game.kut == 0 and _game.dropped_amount == 0)


func _test_flask() -> void:
	var flask: Node = _player.flask
	_player.respawn(Vector2(600.0, 256.0))
	await _frames(10)
	await _tap(KEY_R)
	_check("can doluyken kımız içilmiyor", flask.charges == flask.max_charges
			and _player.state_machine.current.name == &"Idle")
	_player.health.take_damage(60.0)
	var hp: float = _player.health.current
	await _tap(KEY_R)
	await _frames(15)
	_check("şifa hemen gelmiyor", _player.health.current == hp
			and _player.state_machine.current.name == &"Heal")
	await _frames(70)
	_check("kımız iyileştiriyor", is_equal_approx(_player.health.current, hp + flask.heal_amount)
			and flask.charges == flask.max_charges - 1)
	await _rest_at("TreeWest")
	_check("ağaçta kımız doluyor", flask.charges == flask.max_charges)


func _test_level_up() -> void:
	var cost: int = _game.level_up_cost()
	var max_health: float = _player.health.max_health
	_game.add_kut(cost + 5 - _game.kut)
	_player.global_position = _level.get_node("TreeWest").global_position
	await _frames(10)
	await _tap(KEY_E)
	await _tap(KEY_SPACE) # İlk satır: Can
	_check("Can yükseliyor", _game.kut == 5 and _game.levels[&"vitality"] == 1
			and _player.health.max_health == max_health + _game.PROGRESSION.health_per_level
			and _player.health.current == _player.health.max_health)
	_check("bedel artıyor", _game.level_up_cost() > cost)
	await _tap(KEY_SPACE)
	_check("Kut yetmeyince yükselmiyor", _game.levels[&"vitality"] == 1 and _game.kut == 5)

	_game.add_kut(1000)
	_level.rest_menu.open(_player)
	await _tap(KEY_S)
	await _tap(KEY_SPACE)
	_check("S ile Güç seçilip yükseliyor", _game.levels[&"strength"] == 1 and _player.hitbox.power > 1.0)
	await _tap(KEY_S)
	await _tap(KEY_SPACE)
	_check("Dayanıklılık yükseliyor", _game.levels[&"endurance"] == 1
			and _player.stamina.max_stamina > 100.0)
	await _tap(KEY_S)
	await _tap(KEY_SPACE)
	await _frames(5)
	_check("Kalk menüyü kapatıyor, oyuncu zıplamıyor", not paused and _player.is_on_floor())


func _test_reload() -> void:
	_game.add_kut(75 - _game.kut)
	await _rest_at("TreeEast")
	_level.free()
	_game.new_game()
	_check("kayıt yükleniyor", _save.load_game() and _game.kut == 75
			and _game.levels[&"strength"] == 1)
	await _open_level()
	_check("yüklenen seviye uygulanıyor", _player.health.max_health > 100.0)
	_check("oyun son ağaçta açılıyor",
			_player.position.distance_to(_level.get_node("TreeEast").position) < 4.0)


func _test_broken_save() -> void:
	var file := FileAccess.open(_save.save_path, FileAccess.WRITE)
	file.store_string("{bozuk")
	file.close()
	var kept: bool = FileAccess.file_exists(_save.save_path + ".yedek")
	_check("bozuk kayıt yedekten dönüyor", kept and _save.load_game())
	for tail in ["", ".yedek"]:
		file = FileAccess.open(_save.save_path + tail, FileAccess.WRITE)
		file.store_string("{bozuk")
		file.close()
	_check("yedeği de bozuk kayıt yeni oyun açıyor", not _save.load_game() and _game.kut == 0)
	DirAccess.remove_absolute(_save.save_path + ".yedek")
	DirAccess.remove_absolute(_save.save_path + ".bozuk")


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.get_node("Player")
	_enemy = _level.get_node("KaraGolge1")


func _rest_at(tree_name: String) -> void:
	_player.global_position = _level.get_node(tree_name).global_position
	await _frames(10)
	await _tap(KEY_E)
	_menu_opened = _level.rest_menu.visible and paused
	await _tap(KEY_ESCAPE)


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


## Testler oyuncunun gerçek kaydına dokunmaz.
func _isolate_save() -> void:
	var save_manager := root.get_node("SaveManager")
	save_manager.save_path = "user://test_save.json"
	save_manager.delete_save()
	save_manager.load_game()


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
