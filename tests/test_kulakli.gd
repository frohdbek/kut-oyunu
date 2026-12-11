extends SceneTree
## Kulaklı testi (OD-10): yürüyeni duymaz, koşanı ve takla atanı duyar, dibine gelince sezer; ruh sessizdir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kulakli.gd

const ARENA := Vector2(2450.0, 256.0)

var _failures := 0
var _level: Node2D
var _player: Node2D
var _giant: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	_giant = load("res://scenes/enemies/kulakli/kulakli.tscn").instantiate()
	_giant.position = ARENA + Vector2(400, 0)
	_level.add_child(_giant)
	await process_frame
	_player = _level.get_node("Player")

	await _setup(150.0)
	_key(KEY_D, true)
	await _until(func() -> bool: return _player.global_position.x > ARENA.x + 60.0, 200)
	_key(KEY_D, false)
	_check("yürüyen alp'i duymuyor", _state() == "Idle")
	_check("halka yok", _rings() == 0)

	await _setup(220.0)
	_key(KEY_SHIFT, true)
	_key(KEY_D, true)
	await _until(func() -> bool: return _state() != "Idle", 60)
	_key(KEY_D, false)
	_key(KEY_SHIFT, false)
	_check("koşan alp'i uzaktan duyuyor", _state() != "Idle" and absf(_giant.global_position.x - _player.global_position.x) > 100.0)
	_check("sesin geldiği yerde halka beliriyor", _rings() > 0)

	await _setup(22.0)
	await _frames(10)
	_check("dibine gelen sessiz alp'i seziyor", _state() != "Idle")

	await _setup(150.0)
	_key(KEY_Q, true)
	await _frames(2)
	_key(KEY_Q, false)
	await _frames(20)
	_key(KEY_D, true)
	await _frames(40)
	_key(KEY_D, false)
	_check("ruh sessiz", _state() == "Idle")
	_key(KEY_Q, true)
	await _frames(2)
	_key(KEY_Q, false)
	await _frames(20)

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _state() -> String:
	return _giant.state_machine.current.name


func _rings() -> int:
	var count := 0
	for child in _level.get_children():
		if child.name.begins_with("NoiseRing"):
			count += 1
	return count


func _setup(gap: float) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_L, KEY_SHIFT]:
		_key(code, false)
	_level.restart()
	call_group(&"enemies", &"set_physics_process", false)
	await _frames(30)
	for child in _level.get_children():
		if child.name.begins_with("NoiseRing"):
			child.free()
	_player.respawn(ARENA)
	_player.facing = 1
	_giant.reset()
	_giant.global_position = ARENA + Vector2(gap, 0.0)
	_giant.facing = -1
	await _frames(3)
	_giant.set_physics_process(true)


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
