extends SceneTree
## Kulaklı testi (OD-10): yürüyeni duymaz, koşanı ve takla atanı duyar, dibine gelince sezer; ruh sessizdir.
## Uzaktaki sese körlemesine atılır, yakındakine yeri döver; sessizce çekileni ıskalar (OT-104).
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

	await _test_attacks()

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_attacks() -> void:
	# Koşan alp'in sesine atılır; alp sessizce kenara çekilmişse boşa gider
	await _setup(140.0)
	_giant.target = _player
	_giant.notice_target()
	await _until(func() -> bool: return _giant.hitbox.phase == 2, 120)
	_check("uzaktaki sese atılıyor", _giant.hitbox.attack.animation == "charge")
	await _setup(140.0)
	_giant.target = _player
	_giant.notice_target()
	_player.global_position.x -= 130.0
	var before: float = _player.health.current
	await _until(func() -> bool: return _giant.hitbox.phase == 2, 120)
	await _until(func() -> bool: return _giant.hitbox.phase != 2, 120)
	_check("sessizce çekilen alp'i ıskalıyor", _player.health.current == before)
	_check("duyduğu yeri biraz geçip duruyor (%.0f)" % (_giant.global_position.x - ARENA.x), _giant.global_position.x < ARENA.x + 20.0 and _giant.global_position.x > ARENA.x - 90.0)

	# Yakındakine yeri döver: yerdekini vurur, zıplayanı vurmaz
	for jumps: bool in [false, true]:
		await _setup(44.0)
		_giant.target = _player
		_giant.notice_target()
		before = _player.health.current
		await _until(func() -> bool: return _giant.hitbox.phase == 1 and _giant.hitbox._elapsed > 0.52, 120)
		_check("yakındaki sese yeri dövüyor", _giant.hitbox.attack.animation == "pound")
		if jumps:
			_key(KEY_SPACE, true)
		await _until(func() -> bool: return _giant.hitbox.phase == 3, 60)
		_key(KEY_SPACE, false)
		_check("dalga %s" % ("zıplayanın altından geçiyor" if jumps else "yerdekini vuruyor"), (_player.health.current < before) != jumps)

	# Ses kesilince vazgeçer, yeniden dinler
	await _setup(140.0)
	_giant.target = _player
	_giant.notice_target()
	_player.global_position.x -= 260.0
	await _until(func() -> bool: return _state() == "Idle", 420)
	_check("ses kesilince yeniden dinlemeye duruyor", _state() == "Idle")

	await _setup(44.0)
	_giant.rip_kut(1.0)
	_check("ruh kutunu koparıyor", _state() == "Stunned" and _giant.is_ripped)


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
