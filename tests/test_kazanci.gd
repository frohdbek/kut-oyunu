extends SceneTree
## Kazancı testi: kepçe, kaynar çorba, bekleme ve kutu koparılınca devrilen kazan.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kazanci.gd

const ARENA := Vector2(2450.0, 256.0)
const ACTIVE := 2 # Hitbox.Phase.ACTIVE

var _failures := 0
var _level: Node2D
var _player: Node2D
var _cook: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	_cook = load("res://scenes/enemies/kazanci/kazanci.tscn").instantiate()
	_cook.position = ARENA + Vector2(400, 0)
	_level.add_child(_cook)
	await process_frame
	_player = _level.get_node("Player")

	await _test_melee()
	await _test_pull()
	await _test_pour()
	await _test_pour_ignores_block()
	await _test_pour_cooldown()
	await _test_rip()

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_melee() -> void:
	await _setup(28.0)
	var attack := ""
	for i in 300:
		await physics_frame
		if _cook.hitbox.phase == ACTIVE:
			attack = _cook.hitbox.attack.animation
			break
	_check("yakındakine kepçe sallıyor (%s)" % attack, attack.begins_with("ladle"))
	await _frames(60)
	_check("kepçe yaralıyor", _player.health.current < _player.health.max_health)
	_check("yakında çorba dökmüyor", _spills() == 0)


## Kepçe alp'i aşçıya çeker, ardından çorba savrulur; kazansız kalan tos vurur (OT-105).
func _test_pull() -> void:
	await _setup(44.0)
	var hp: float = _player.health.current
	var from: float = _player.global_position.x
	await _until(func() -> bool: return _player.health.current < hp, 200)
	await _frames(14)
	_check("kepçe alp'i kendine çekiyor (%.0f)" % (_player.global_position.x - from), _player.global_position.x > from + 4.0)
	var seen := await _moves(200)
	_check("ardından çorba savuruyor %s" % [seen], "ladle_splash" in seen)
	await _setup(30.0)
	_cook.rip_kut(0.05)
	_player.is_invulnerable = true
	seen = await _moves(500)
	_player.is_invulnerable = false
	_check("kazansız aşçı tos vuruyor %s" % [seen], "butt" in seen and "ladle_splash" not in seen)


func _moves(frames: int) -> Array[String]:
	var seen: Array[String] = []
	for i in frames:
		await physics_frame
		if _cook.hitbox.phase == ACTIVE and _cook.hitbox.attack.animation not in seen:
			seen.append(_cook.hitbox.attack.animation)
	return seen


func _test_pour() -> void:
	await _setup(72.0)
	await _until(func() -> bool: return _spills() > 0, 300)
	_check("uzaktakinin önüne çorba döküyor", _spills() == 1)
	var spill: Node2D = get_first_node_in_group(&"projectiles")
	_check("çorba yere iniyor (%.0f)" % spill.global_position.y, absf(spill.global_position.y - ARENA.y) < 3.0)
	_check("çorba oyuncunun önünde, aşçıyla arasında",
			spill.global_position.x < _cook.global_position.x and spill.global_position.x > ARENA.x - 20.0)
	_player.global_position = spill.global_position
	var hp: float = _player.health.current
	await _frames(20)
	_check("çorbaya basan haşlanıyor", _player.health.current < hp)
	hp = _player.health.current
	await _frames(20)
	_check("aynı anda iki kez yakmıyor", _player.health.current == hp)
	await _frames(40)
	_check("içinde kalan yeniden yanıyor", _player.health.current < hp)
	await _until(func() -> bool: return _spills() == 0, 300)
	_check("çorba bir süre sonra soğuyup kayboluyor", _spills() == 0)


func _test_pour_ignores_block() -> void:
	await _setup(72.0)
	await _until(func() -> bool: return _spills() > 0, 300)
	var spill: Node2D = get_first_node_in_group(&"projectiles")
	_key(KEY_L, true)
	await _frames(4)
	var hp: float = _player.health.current
	_player.global_position = spill.global_position + Vector2(-6, 0)
	await _frames(60)
	_key(KEY_L, false)
	_check("kalkan çorbayı durdurmuyor", _player.health.current < hp)


func _test_pour_cooldown() -> void:
	await _setup(72.0)
	await _until(func() -> bool: return _spills() > 0, 300)
	await _until(func() -> bool: return _state(_cook) != "Attack", 200)
	_player.global_position = _cook.global_position + Vector2(-72, 0)
	var poured_again := false
	var count := 0
	for i in 150:
		await physics_frame
		count = maxi(count, _spills())
		if _cook.hitbox.attack != null and _cook.hitbox.attack.animation == "pour" and _cook.hitbox.phase == ACTIVE:
			poured_again = true
	_check("art arda çorba dökmüyor", not poured_again)


func _test_rip() -> void:
	await _setup(90.0)
	await _frames(5)
	_cook.rip_kut(1.2)
	await _frames(2)
	_check("kutu koparılınca kazan devriliyor", _spills() == 1 and not _cook.has_pot)
	var spill: Node2D = get_first_node_in_group(&"projectiles")
	_check("çorba kendi ayağının dibine dökülüyor", absf(spill.global_position.x - _cook.global_position.x) < 20.0)
	await _until(func() -> bool: return _spills() == 0, 300)
	_player.global_position = _cook.global_position + Vector2(-72, 0)
	var poured := false
	for i in 400:
		await physics_frame
		poured = poured or _spills() > 0
	_check("kazansız aşçı bir daha dökemiyor", not poured)


## Oyuncuyu arenaya, aşçıyı `gap` px sağına koyar; diğer düşmanlar durur.
func _setup(gap: float) -> void:
	for code: Key in [KEY_J, KEY_L, KEY_SHIFT]:
		_key(code, false)
	for spill in get_nodes_in_group(&"projectiles"):
		spill.free()
	_level.restart()
	call_group(&"enemies", &"set_physics_process", false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	_cook.reset()
	_cook.global_position = ARENA + Vector2(gap, 0.0)
	await _frames(3)
	_cook.set_physics_process(true)


func _spills() -> int:
	return get_node_count_in_group(&"projectiles")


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
