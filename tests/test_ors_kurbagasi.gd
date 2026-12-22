extends SceneTree
## Örs Kurbağası testi (OD-11, OD2-19): sıçrayıp vurur; zehirler; ölünce ardında bir şey bırakmaz. Kımız ve Arbağ zehre karşı.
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

	_check("vuruşu zehirliyor", _player.poison.is_active())
	_check("HUD zehri gösteriyor", _level.hud.status_row.active().has("poison"))
	_frog.set_physics_process(false)
	var after_hit: float = _player.health.current
	await _frames(400)
	var lost: float = after_hit - _player.health.current
	_check("zehir canı yavaş yavaş götürüyor (%.0f)" % lost, lost > 18.0 and lost < 34.0)
	_check("zehir süresi dolunca geçiyor", not _player.poison.is_active() and not _level.hud.status_row.active().has("poison"))

	_player.poison.infect(30.0, 6.0)
	_player.flask.charges = 2
	_player.health.take_damage(5.0)
	_key(KEY_R, true)
	await _frames(3)
	_key(KEY_R, false)
	await _frames(90)
	_check("kımız zehri temizliyor", not _player.poison.is_active())

	var leap: Resource = load("res://data/attacks/ors_leap.tres")
	var arbag: Resource = load("res://data/talismans/arbag.tres")
	root.get_node("GameManager").set_flag(arbag.save_flag())
	_player.put_on(arbag)
	_player.health.reset()
	var hit := HitInfo.new()
	hit.attack = leap
	hit.damage = 1.0
	hit.direction = 1
	await _frames(60)
	_player.hurtbox.receive(hit)
	_check("Arbağ takılıyken zehir hafif ve kısa (%.1f)" % (_player.poison.rate * _player.poison.left),
			_player.poison.rate * _player.poison.left < leap.poison * 0.3 and _player.poison.left < leap.poison_time)
	_player.take_off(arbag)
	_player.restore()

	_player.health.take_damage(_player.health.current - 3.0)
	_player.poison.infect(30.0, 6.0)
	await _frames(120)
	_check("zehir son canı da götürebilir", _player.is_dead() and _player.state_machine.current.name == &"Dead")

	await _setup(120.0)
	_frog.set_physics_process(false)
	_frog.die()
	await _frames(10)
	_check("ölünce ardında bir şey bırakmıyor", get_nodes_in_group(&"projectiles").is_empty())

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
