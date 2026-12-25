extends SceneTree
## Aşçıbaşı testi (OD-15): iki kazanla uzaktakinin önüne üç gölcüklük sel yayar; tek kazanla tek gölcük döker;
## yakındakine göbeğiyle toslar ve boyunduruktaki kazanları savurur; kazansız kalınca üç kez doğrar, sonuncusu yere serer (OT-106).
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_asci_basi.gd

const ARENA := Vector2(2450.0, 256.0)
const ACTIVE := 2 # Hitbox.Phase.ACTIVE

var _failures := 0
var _level: Node2D
var _player: Node2D
var _chief: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	_chief = load("res://scenes/enemies/asci_basi/asci_basi.tscn").instantiate()
	_chief.position = ARENA + Vector2(400, 0)
	_level.add_child(_chief)
	await process_frame
	_player = _level.get_node("Player")
	_player.health.max_health = 9999.0
	_player.health.reset()

	await _setup(80.0)
	await _until(func() -> bool: return _spills() > 0, 400)
	await _frames(2)
	_check("iki kazanla sel: üç gölcük (%d)" % _spills(), _spills() == 3)
	var far := -INF
	for spill: Node2D in get_nodes_in_group(&"projectiles"):
		far = maxf(far, absf(spill.global_position.x - _chief.global_position.x))
	_check("sel uzağa yayılıyor (%.0f)" % far, far >= 100.0)

	await _setup(80.0)
	_chief.rip_kut(0.05)
	await _frames(30)
	for spill in get_nodes_in_group(&"projectiles"):
		spill.free()
	_chief._pour_left = 0.0
	_chief.global_position = ARENA + Vector2(80.0, 0.0)
	_chief.state_machine.transition_to(&"Chase")
	for i in 400:
		await physics_frame
		if _spills() > 0:
			break
	await _frames(2)
	_check("tek kazanla tek gölcük", _spills() == 1)

	await _setup(28.0)
	_player.is_invulnerable = true
	var moves: Array[String] = []
	for i in 260:
		await physics_frame
		if _chief.hitbox.phase == ACTIVE and _chief.hitbox.attack.animation not in moves:
			moves.append(_chief.hitbox.attack.animation)
	_player.is_invulnerable = false
	_check("yakında göbek ve savrulan kazanlar %s" % [moves], moves == ["belly", "whirl"])

	await _setup(28.0)
	_chief.pots = 0
	_chief.has_pot = false
	_chief.state_machine.transition_to(&"Chase")
	_player.health.reset()
	_player.is_invulnerable = true
	var seen: Array[String] = []
	for i in 600:
		await physics_frame
		if _chief.hitbox.phase == ACTIVE and _chief.hitbox.attack.resource_path not in seen:
			seen.append(_chief.hitbox.attack.resource_path)
		if seen.size() >= 3:
			break
	_check("kazansız üç kez doğruyor (%d)" % seen.size(), seen.size() >= 3 and seen[2].ends_with("asci_basi_chop_3.tres"))
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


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
	_chief.reset()
	_chief.global_position = ARENA + Vector2(gap, 0.0)
	await _frames(3)
	_chief.set_physics_process(true)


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
