extends SceneTree
## Aşama 1 hareket testi. Gerçek tuş olayları gönderip sonucu ölçer.
## Çalıştırma: godot --headless --path . -s res://tests/test_movement.gd

var _failures := 0
var _player: Node2D
var _level: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	await process_frame
	call_group(&"enemies", &"queue_free")
	_player = _level.get_node("Player")
	await _frames(20)
	_check("yerde bekliyor", _player.is_on_floor() and _state() == "Idle")

	var start := _player.position
	_key(KEY_D, true)
	await _frames(30)
	_check("sağa yürüyor", _player.position.x > start.x + 30.0 and _state() == "Run")
	_key(KEY_D, false)
	await _frames(20)
	_check("duruyor", is_zero_approx(_player.velocity.x) and _state() == "Idle")

	var full := await _measure_jump(40)
	var short := await _measure_jump(3)
	_check("tam zıplama ~%d px (ölçülen %.1f)" % [_player.stats.jump_height, full],
			absf(full - _player.stats.jump_height) < 5.0)
	_check("kısa basış alçak zıplatıyor (%.1f px)" % short, short > 4.0 and short < full * 0.7)

	await _test_roll()
	await _test_back_roll()
	await _test_sprint()

	_player.position = Vector2(45.5 * 16.0, 250.0)
	await _frames(240)
	_check("çukura düşünce başa dönüyor",
			_player.position.distance_to(_level.get_node("SpawnPoint").position) < 4.0)

	# Tek yönlü platform: alttan geçilir, üstünde durulur.
	_player.respawn(Vector2(32.5 * 16.0, 256.0))
	await _frames(10)
	await _measure_jump(40)
	_check("tek yönlü platforma çıkıyor", absf(_player.position.y - 13.0 * 16.0) < 1.0)

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Bakılanın tersine takla: alp yüzünü çevirmeden geriye gider.
func _test_back_roll() -> void:
	for side: int in [1, -1]:
		_player.respawn(_level.get_node("SpawnPoint").position + Vector2(60, 0))
		_player.facing = side
		await _frames(20)
		var start_x := _player.position.x
		var back := KEY_A if side == 1 else KEY_D
		_key(back, true)
		_key(KEY_SHIFT, true)
		await _frames(4)
		_key(KEY_SHIFT, false)
		await _frames(3)
		_key(back, false)
		await _frames(8)
		_check("geri taklada yüz dönmüyor (%d)" % side, _state() == "Roll" and _player.facing == side)
		await _frames(30)
		_check("geri takla geriye götürüyor (%d px)" % roundi(_player.position.x - start_x), (_player.position.x - start_x) * side < -40.0)
	# Koşarken yön değiştirip hemen atılan değil, çoktan dönmüş alp'in taklası ileri taklasıdır.
	_key(KEY_A, true)
	await _frames(30)
	_key(KEY_SHIFT, true)
	await _frames(4)
	_key(KEY_SHIFT, false)
	await _frames(6)
	_check("çoktan dönmüşse ileri takla", _state() == "Roll" and _player.facing == -1)
	_key(KEY_A, false)
	await _frames(40)


func _test_roll() -> void:
	_player.respawn(_level.get_node("SpawnPoint").position)
	await _frames(20)
	var start_x := _player.position.x
	var roll_frames := 0
	var iframes := 0
	_key(KEY_SHIFT, true)
	for i in 70:
		await physics_frame
		if i == 3:
			_key(KEY_SHIFT, false)
		if i == 12:
			_key(KEY_A, true) # Yön takla sırasında değişmemeli.
		if i == 22:
			_key(KEY_A, false)
		roll_frames += int(_state() == "Roll")
		iframes += int(_player.is_invulnerable)
	var tick := 1.0 / Engine.physics_ticks_per_second
	_check("takla süresi (%.2f sn)" % (roll_frames * tick),
			absf(roll_frames * tick - _player.stats.roll_duration) < 0.04)
	_check("i-frame süresi (%.2f sn)" % (iframes * tick),
			absf(iframes * tick - _player.stats.iframe_duration) < 0.02)
	_check("takla yönü kilitli (%.0f px)" % (_player.position.x - start_x),
			_player.position.x > start_x + 50.0)
	_check("takla sonrası dokunulmazlık bitti", not _player.is_invulnerable)


func _test_sprint() -> void:
	_player.respawn(Vector2(62.0 * 16.0, 13.0 * 16.0))
	await _frames(10)
	_key(KEY_D, true)
	_key(KEY_SHIFT, true)
	await _frames(40)
	_check("basılı tutunca koşuyor", _state() == "Sprint"
			and is_equal_approx(_player.velocity.x, _player.stats.sprint_speed))
	_check("koşma stamina harcıyor", _player.stamina.current < _player.stamina.max_stamina)
	_player.stamina.drain(1000.0)
	await _frames(5)
	_check("stamina bitince yürüyor", _state() != "Sprint" and not _player.try_roll())
	await _frames(40)
	_check("tuş bırakılmadan yeniden koşmuyor", _state() != "Sprint")
	_key(KEY_SHIFT, false)
	_key(KEY_D, false)
	await _frames(150)
	_check("stamina doluyor",
			is_equal_approx(_player.stamina.current, _player.stamina.max_stamina))


func _measure_jump(hold_frames: int) -> float:
	var ground := _player.position.y
	var top := ground
	_key(KEY_SPACE, true)
	for i in 70:
		await physics_frame
		if i == hold_frames:
			_key(KEY_SPACE, false)
		top = minf(top, _player.position.y)
	return ground - top


## Testler oyuncunun gerçek kaydına dokunmaz.
func _isolate_save() -> void:
	var save_manager := root.get_node("SaveManager")
	save_manager.save_path = "user://test_save.json"
	save_manager.delete_save()
	save_manager.load_game()


func _state() -> String:
	return _player.state_machine.current.name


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
