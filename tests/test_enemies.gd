extends SceneTree
## Aşama 4 düşman testi: Kara Kurt, Abası Okçu, Kalkanlı Gölge.
## Çalıştırma: godot --headless --path . -s res://tests/test_enemies.gd

const ARENA := Vector2(2450.0, 256.0)
const WINDUP := 1 # Hitbox.Phase.WINDUP
const ACTIVE := 2 # Hitbox.Phase.ACTIVE

var _failures := 0
var _level: Node2D
var _player: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	await process_frame
	_player = _level.get_node("Player")

	await _test_wolf()
	await _test_pack()
	await _test_archer()
	await _test_archer_retreat()
	await _test_shield()

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_wolf() -> void:
	var wolf := await _setup("KaraKurt1", 100.0)
	var windup_frames := 0
	var top := ARENA.y
	for i in 400:
		await physics_frame
		windup_frames += int(wolf.hitbox.phase == WINDUP)
		if wolf.hitbox.phase == ACTIVE:
			top = minf(top, wolf.position.y)
		if _state(wolf) == "Retreat":
			break
	_check("kurt sıçramadan önce hazırlanıyor (%d kare)" % windup_frames, windup_frames >= 20)
	_check("kurt sıçrıyor (%.0f px)" % (ARENA.y - top), ARENA.y - top > 12.0)
	_check("kurt hasar veriyor", _player.health.current < _player.health.max_health)
	_check("kurt saldırıdan sonra uzaklaşıyor", _state(wolf) == "Retreat")


func _test_pack() -> void:
	var near := await _setup("KaraKurt1", 150.0)
	var far: Node2D = _level.get_node("KaraKurt2")
	far.global_position = ARENA + Vector2(250.0, 0.0)
	far.set_physics_process(true)
	await _frames(5)
	_check("sürü birlikte uyanıyor", _state(near) != "Idle" and _state(far) != "Idle")


func _test_archer() -> void:
	var archer := await _setup("AbasiOkcu1", 140.0)
	await _until(func() -> bool: return _arrows() > 0)
	_check("okçu ok atıyor", _arrows() == 1)
	await _until(func() -> bool: return _arrows() == 0)
	_check("ok hasar veriyor", is_equal_approx(_player.health.current,
			_player.health.max_health - archer.stats.combo[0].damage))

	await _setup("AbasiOkcu1", 140.0)
	_key(KEY_L, true)
	await _until(func() -> bool: return _arrows() > 0)
	await _until(func() -> bool: return _arrows() == 0)
	_key(KEY_L, false)
	_check("ok bloklanıyor", _player.health.current == _player.health.max_health
			and _player.stamina.current < _player.stamina.max_stamina)

	await _setup("AbasiOkcu1", 140.0)
	await _until(func() -> bool: return _arrows() > 0)
	var arrow: Node2D = get_first_node_in_group(&"projectiles")
	await _until(func() -> bool: return arrow.position.x - _player.position.x < 45.0)
	await _tap(KEY_SHIFT)
	await _frames(25)
	_check("okun içinden takla atılıyor", _player.health.current == _player.health.max_health
			and is_instance_valid(arrow) and arrow.position.x < _player.position.x)
	_level.restart()
	await _frames(2)
	_check("baştan başlayınca oklar siliniyor", _arrows() == 0)


func _test_archer_retreat() -> void:
	var archer := await _setup("AbasiOkcu1", 40.0)
	await _frames(40)
	_check("yaklaşınca okçu kaçıyor", archer.position.x > ARENA.x + 60.0)
	await _until(func() -> bool: return _state(archer) == "Attack")
	_check("kaçtıktan sonra yeniden ok atıyor", _state(archer) == "Attack" and archer.facing == -1)


func _test_shield() -> void:
	var enemy := await _setup("KalkanliGolge1", 30.0, false)
	var hp: float = enemy.health.current
	await _tap(KEY_J)
	await _frames(40)
	_check("kalkan önden vuruşu durduruyor", enemy.health.current == hp)
	_check("vuruş sekip oyuncuyu itiyor", _player.position.x < ARENA.x)

	enemy = await _setup("KalkanliGolge1", 30.0, false)
	enemy.facing = 1
	await _tap(KEY_J)
	await _frames(40)
	_check("arkadan vuruş işliyor", enemy.health.current < hp)

	enemy = await _setup("KalkanliGolge1", 30.0)
	await _until(func() -> bool: return _state(enemy) == "Chase" or _state(enemy) == "Attack")
	enemy.state_machine.transition_to(&"Chase") # Saldırı beklemesini başlatır.
	_player.global_position = ARENA + Vector2(60.0, 0.0)
	await _frames(15)
	_check("arkasına geçince hemen dönmüyor", enemy.facing == -1)
	await _frames(30)
	_check("bir süre sonra dönüyor", enemy.facing == 1)

	enemy = await _setup("KalkanliGolge1", 30.0)
	await _until(func() -> bool:
		return enemy.hitbox.phase == WINDUP and enemy.hitbox.progress() > 0.9)
	_key(KEY_L, true)
	await _until(func() -> bool: return _state(enemy) == "Stunned", 30)
	_key(KEY_L, false)
	await _frames(12)
	await _tap(KEY_J)
	await _frames(20)
	_check("parry kalkanı açıyor", enemy.health.current < hp)

	# Takla ile geçmeye çalışan geri savrulur, üstünden atlayan geçer (OD2-14).
	enemy = await _setup("KalkanliGolge1", 60.0)
	await _until(func() -> bool: return _state(enemy) == "Chase" or _state(enemy) == "Attack")
	_key(KEY_D, true)
	await _tap(KEY_SHIFT)
	var shoved := false
	for i in 50:
		await physics_frame
		shoved = shoved or _state(enemy) == "Shove"
		if shoved:
			break
	_key(KEY_D, false)
	var at: float = _player.position.x
	await _frames(25)
	_check("takla atanı kalkanıyla geri savuruyor (%.0f px)" % (at - _player.position.x), shoved
			and _player.position.x < at - 15.0 and _player.position.x < enemy.position.x)
	enemy = await _setup("KalkanliGolge1", 45.0)
	enemy.set_physics_process(false)
	_key(KEY_D, true)
	await _frames(4)
	_key(KEY_SPACE, true)
	await _frames(55)
	_key(KEY_SPACE, false)
	_key(KEY_D, false)
	_check("üstünden zıplayınca arkasına geçiliyor", _player.position.x > enemy.position.x + 10.0)
	enemy.set_physics_process(true)


## Oyuncuyu arenaya, adı verilen düşmanı `gap` px sağına koyar; diğer düşmanlar durur.
func _setup(enemy_name: String, gap: float, active := true) -> Node2D:
	for code: Key in [KEY_J, KEY_L, KEY_SHIFT]:
		_key(code, false)
	_level.restart()
	call_group(&"enemies", &"set_physics_process", false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	var enemy: Node2D = _level.get_node(enemy_name)
	enemy.global_position = ARENA + Vector2(gap, 0.0)
	await _frames(3)
	enemy.set_physics_process(active)
	return enemy


func _arrows() -> int:
	return get_node_count_in_group(&"projectiles")


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


## Testler oyuncunun gerçek kaydına dokunmaz.
func _isolate_save() -> void:
	var save_manager := root.get_node("SaveManager")
	save_manager.save_path = "user://test_save.json"
	save_manager.delete_save()
	save_manager.load_game()


func _state(node: Node) -> String:
	return node.state_machine.current.name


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
