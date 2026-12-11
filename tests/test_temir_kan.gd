extends SceneTree
## Temir Kan testi (OD-11f): demir pulları kılıcı tutar; ruh her koparışta bir pul düşürür, kılıç daha çok işler;
## üç saldırıda bir yere iner ve iki yanına kızgın demir saçar. Bir kez yenilir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_temir_kan.gd

const ARENA := Vector2(2450.0, 256.0)

var _failures := 0
var _level: Node2D
var _player: Node2D
var _son: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	_son = load("res://scenes/enemies/temir_kan/temir_kan.tscn").instantiate()
	_son.position = ARENA + Vector2(400, 0)
	_level.add_child(_son)
	await process_frame
	_player = _level.get_node("Player")

	await _setup()
	var full := _hit_loss()
	_check("pullar kılıcı tutuyor (%.0f)" % full, full > 0.0 and full < 40.0)
	_son.health.reset()
	_son.rip_kut(0.1)
	_son.rip_kut(0.1)
	_son.rip_kut(0.1)
	_son.rip_kut(0.1)
	_check("ruh her koparışta bir pul düşürüyor", _son.plates_left == 0)
	await _frames(20)
	_son.state_machine.transition_to(&"Chase")
	var bare := _hit_loss()
	_check("pul kalmayınca kılıç tam işliyor (%.0f → %.0f)" % [full, bare], bare > full * 2.5)

	# Üç saldırıda bir yere iner
	await _setup()
	_player.health.max_health = 99999.0
	_player.health.reset()
	_player.is_invulnerable = true
	_son.set_physics_process(true)
	_son.target = _player
	var irons := 0
	for i in 60 * 20:
		await physics_frame
		irons = get_nodes_in_group(&"projectiles").filter(func(node: Node) -> bool: return node.scene_file_path.ends_with("hot_iron.tscn")).size()
		if irons > 0:
			break
	_check("yere inince iki yanına kızgın demir saçıyor (%d)" % irons, irons == 2)

	_son.die()
	_check("yenilince kayda geçiyor", root.get_node("GameManager").has_flag(_son.defeat_flag()))
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _hit_loss() -> float:
	var before: float = _son.health.current
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_light_1.tres")
	hit.damage = 60.0
	hit.direction = 1
	_son.hurtbox.receive(hit)
	return before - _son.health.current


func _setup() -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_L, KEY_SHIFT, KEY_Q]:
		_key(code, false)
	_level.restart()
	call_group(&"enemies", &"set_physics_process", false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	_son.reset()
	_son.global_position = ARENA + Vector2(40.0, 0.0)
	_son.facing = -1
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
