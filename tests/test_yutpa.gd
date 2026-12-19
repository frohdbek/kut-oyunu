extends SceneTree
## Yutpa testi (OD-11e): yutma hamlesi değince alp'i yutar; yutulan beden görünmez, saldıramaz, erir;
## ruh dışarı çıkıp Yutpa'nın kutunu koparınca beden tükürülür ve canavar sersemler.
## Ruh çıkmazsa bir süre sonra kendiliğinden tükürür. Bir kez yenilir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_yutpa.gd

const ARENA := Vector2(2450.0, 256.0)

var _failures := 0
var _level: Node2D
var _player: Node2D
var _beast: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	_beast = load("res://scenes/enemies/yutpa/yutpa.tscn").instantiate()
	_beast.position = ARENA + Vector2(400, 0)
	_level.add_child(_beast)
	await process_frame
	_player = _level.get_node("Player")

	# Yutar
	await _setup()
	await _until(func() -> bool: return _beast.is_holding(), 600)
	_check("yutma hamlesi alp'i yutuyor", _beast.is_holding() and _player.swallowed_by == _beast)
	_check("yutulan beden görünmüyor", not _player.visual.visible)
	await _until(func() -> bool: return _player.state_machine.current.name in [&"Idle", &"Run"], 120)
	var health: float = _player.health.current
	await _tap(KEY_J)
	await _frames(3)
	_check("karnında saldırılmıyor", _player.state_machine.current.name != &"LightAttack")
	_key(KEY_D, true)
	var x: float = _player.global_position.x
	await _frames(20)
	_key(KEY_D, false)
	_check("karnında yürünmüyor", absf(_player.global_position.x - x) < 2.0)
	_check("beden eriyor (%.0f → %.0f)" % [health, _player.health.current], _player.health.current < health)
	# Ruh çıkar, kutunu koparır
	await _tap(KEY_Q)
	await _frames(20)
	_check("ruh karından çıkıyor", _player.state_machine.current.name == &"Spirit")
	await _tap(KEY_J)
	await _frames(4)
	_check("ruh kutunu koparınca beden tükürülüyor", not _beast.is_holding() and _player.swallowed_by == null and _player.visual.visible)
	_check("Yutpa sersemliyor", _beast.state_machine.current.name == &"Stunned")

	# Ruh çıkmazsa kendiliğinden tükürür
	await _setup()
	await _until(func() -> bool: return _beast.is_holding(), 600)
	await _until(func() -> bool: return not _beast.is_holding(), 60 * 7)
	_check("bir süre sonra kendiliğinden tükürüyor", not _beast.is_holding() and _player.visual.visible and not _player.is_dead())

	# Son canı karnında biter: ölür, ölümsüz kalmaz
	await _setup()
	await _until(func() -> bool: return _beast.is_holding(), 600)
	_player.health.current = 1.0
	await _until(func() -> bool: return _player.is_dead(), 120)
	_check("karnında canı biten alp ölüyor, beden görünüyor", _player.is_dead() and _player.swallowed_by == null and _player.visual.visible)
	await _setup()
	await _frames(90)
	_beast.set_physics_process(false)
	var blow := HitInfo.new()
	blow.attack = load("res://data/attacks/yutpa_bite.tres")
	blow.damage = 10.0
	blow.direction = -1
	var whole: float = _player.health.current
	_player._receive_hit(blow)
	_check("dirilince yine yaralanıyor", not _player.is_dead() and _player.health.current < whole)

	# Bir kez yenilir
	_beast.die()
	_check("yenilince kayda geçiyor", root.get_node("GameManager").has_flag(_beast.defeat_flag()))

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _setup() -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_L, KEY_SHIFT, KEY_Q]:
		_key(code, false)
	_level.restart()
	call_group(&"enemies", &"set_physics_process", false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	_player.tin.reset()
	_player.health.max_health = 9999.0
	_player.health.reset()
	_beast.reset()
	_beast.global_position = ARENA + Vector2(60.0, 0.0)
	_beast.facing = -1
	_beast.set_physics_process(true)
	_beast.target = _player
	await _frames(3)


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)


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
