extends SceneTree
## Örs Kurbağası testi (OD-11): sıçrayıp vurur; ölünce kızgın demire döner, basanı yakar.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_ors_kurbagasi.gd

const ARENA := Vector2(2450.0, 256.0)

var _failures := 0
var _level: Node2D
var _player: Node2D
var _frog: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	_frog = load("res://scenes/enemies/ors_kurbagasi/ors_kurbagasi.tscn").instantiate()
	_frog.position = ARENA + Vector2(400, 0)
	_level.add_child(_frog)
	await process_frame
	_player = _level.get_node("Player")

	await _setup(70.0)
	var full: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < full, 240)
	_check("sıçrayıp üstüne iniyor", _player.health.current < full)

	await _setup(120.0)
	_frog.set_physics_process(false)
	var at: Vector2 = _frog.global_position
	_frog.die()
	await _frames(5)
	var irons := get_nodes_in_group(&"projectiles")
	_check("ölünce yerinde kızgın demir kalıyor", irons.size() == 1
			and absf(irons[0].global_position.x - at.x) < 4.0)
	_player.health.reset()
	full = _player.health.current
	_player.respawn(at)
	await _until(func() -> bool: return _player.health.current < full, 60)
	_check("demire basan yanıyor", _player.health.current < full)
	await _frames(240)
	_check("demir soğuyup kayboluyor", get_nodes_in_group(&"projectiles").is_empty())

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _setup(gap: float) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_L, KEY_SHIFT]:
		_key(code, false)
	for spill in get_nodes_in_group(&"projectiles"):
		spill.free()
	_level.restart()
	call_group(&"enemies", &"set_physics_process", false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	_player.health.reset()
	_frog.reset()
	_frog.global_position = ARENA + Vector2(gap, 0.0)
	_frog.facing = -1
	await _frames(3)
	_frog.set_physics_process(true)


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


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
