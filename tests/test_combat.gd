extends SceneTree
## Aşama 2 dövüş testi. Gerçek tuş olaylarıyla oyuncu ve Kara Gölge'yi karşılaştırır.
## Çalıştırma: godot --headless --path . -s res://tests/test_combat.gd

const ARENA := Vector2(85.0 * 16.0, 256.0)
const WINDUP := 1 # Hitbox.Phase.WINDUP

var _failures := 0
var _player: Node2D
var _enemy: Node2D
var _level: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	await process_frame
	_player = _level.get_node("Player")
	_enemy = _level.get_node("KaraGolge1")
	_level.get_node("KaraGolge2").free()
	_level.get_node("KaraGolge3").free()

	await _test_light_combo()
	await _test_heavy()
	await _test_stamina_gate()
	await _test_enemy_attack()
	await _test_roll_through()
	await _test_block()
	await _test_parry()
	await _test_enemy_death()
	await _test_player_death()

	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_light_combo() -> void:
	await _setup(30.0, false)
	var hp: float = _enemy.health.current
	var combo: Array = _player.weapon.light_combo
	await _tap(KEY_J)
	await _frames(4)
	await _tap(KEY_A) # Saldırı sırasında yön değişmemeli.
	_check("saldırı iptal edilemiyor", _state(_player) == "LightAttack" and _player.facing == 1)
	await _frames(50)
	_check("hafif vuruş bir kez hasar veriyor",
			is_equal_approx(_enemy.health.current, hp - combo[0].damage))

	await _setup(30.0, false)
	await _tap(KEY_J)
	_check("saldırı stamina harcıyor", _player.stamina.current < _player.stamina.max_stamina)
	await _frames(12)
	await _tap(KEY_J)
	var froze := false
	for i in 60:
		await physics_frame
		froze = froze or root.get_node("GameFeel").is_frozen()
	_check("iki vuruşluk kombo",
			is_equal_approx(_enemy.health.current, hp - combo[0].damage - combo[1].damage))
	_check("hit-stop başlıyor ve bitiyor", froze and not root.get_node("GameFeel").is_frozen())


func _test_heavy() -> void:
	var heavy: Resource = _player.weapon.heavy_attack
	await _setup(30.0, false)
	var hp: float = _enemy.health.current
	await _tap(KEY_K)
	await _frames(70)
	_check("ağır vuruş", is_equal_approx(_enemy.health.current, hp - heavy.damage))
	await _setup(30.0, false)
	_key(KEY_K, true)
	await _frames(110)
	_key(KEY_K, false)
	_check("tam şarjlı ağır vuruş", is_equal_approx(_enemy.health.current,
			hp - heavy.damage * _player.weapon.charge_multiplier))


func _test_stamina_gate() -> void:
	await _setup(30.0, false)
	_player.stamina.drain(1000.0)
	await _tap(KEY_J)
	_check("stamina yokken saldırı yok", _state(_player) != "LightAttack")


func _test_enemy_attack() -> void:
	await _setup(90.0, true)
	var windup_frames := 0
	for i in 400:
		await physics_frame
		if _player.health.current < _player.health.max_health:
			break
		windup_frames += int(_enemy.hitbox.phase == WINDUP)
	_check("Kara Gölge yaklaşıp vuruyor", _player.health.current < _player.health.max_health)
	_check("vuruştan önce hazırlık var (%d kare)" % windup_frames, windup_frames >= 25)
	_check("oyuncu yaralanıyor", _state(_player) == "Hurt")


func _test_roll_through() -> void:
	await _setup(30.0, true)
	var hp: float = _player.health.current
	await _until(func() -> bool:
		return _enemy.hitbox.phase == WINDUP and _enemy.hitbox.progress() > 0.8)
	_key(KEY_D, true)
	await _tap(KEY_SHIFT)
	await _frames(18)
	_key(KEY_D, false)
	_check("zamanında takla hasarı önlüyor",
			_player.health.current == hp and _state(_player) == "Roll")


func _test_block() -> void:
	await _setup(30.0, true)
	var hp: float = _player.health.current
	_key(KEY_L, true)
	await _until(func() -> bool: return _player.stamina.current < _player.stamina.max_stamina)
	_check("blok hasarı önleyip stamina harcıyor", _player.health.current == hp
			and _state(_player) == "Block" and _player.stamina.current < _player.stamina.max_stamina)
	_player.stamina.drain(_player.stamina.current - 1.0)
	await _until(func() -> bool: return _state(_player) == "Hurt")
	_check("stamina bitince blok kırılıyor", _state(_player) == "Hurt" and _player.health.current == hp)

	await _setup(-30.0, true)
	_key(KEY_L, true)
	await _until(func() -> bool: return _player.health.current < hp)
	_check("blok arkadan korumuyor", _player.health.current < hp)


func _test_parry() -> void:
	await _setup(30.0, true)
	var hp: float = _player.health.current
	var enemy_hp: float = _enemy.health.current
	await _until(func() -> bool:
		return _enemy.hitbox.phase == WINDUP and _enemy.hitbox.progress() > 0.9)
	_key(KEY_L, true)
	await _until(func() -> bool: return _state(_enemy) == "Stunned", 30)
	_key(KEY_L, false)
	_check("parry düşmanı sersemletiyor", _state(_enemy) == "Stunned"
			and _player.health.current == hp
			and _player.stamina.current == _player.stamina.max_stamina)
	await _frames(12)
	await _tap(KEY_J)
	await _frames(20)
	_check("parry sonrası kritik vuruş", is_equal_approx(_enemy.health.current, enemy_hp
			- _player.weapon.light_combo[0].damage * _player.weapon.critical_multiplier))


func _test_enemy_death() -> void:
	await _setup(30.0, false)
	_enemy.health.take_damage(_enemy.health.current - 1.0)
	_enemy.set_physics_process(true)
	await _tap(KEY_J)
	await _frames(80)
	_check("düşman ölüyor ve kayboluyor", _enemy.is_dead() and not _enemy.visible)
	_enemy.reset()
	_check("düşman yeniden doğuyor", _enemy.visible and not _enemy.is_dead())


func _test_player_death() -> void:
	await _setup(30.0, true)
	_player.health.take_damage(_player.health.max_health - 1.0)
	await _until(func() -> bool: return _player.is_dead())
	await _frames(5)
	_check("oyuncu ölüyor", _state(_player) == "Dead")
	await _frames(120)
	_check("oyuncu başta diriliyor", not _player.is_dead()
			and _player.health.current == _player.health.max_health
			and _player.position.distance_to(_level.get_node("SpawnPoint").position) < 4.0)


## Oyuncuyu arenaya, düşmanı `gap` px sağına koyar. enemy_active false ise düşman kıpırdamaz.
func _setup(gap: float, enemy_active: bool) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_K, KEY_L, KEY_SHIFT]:
		_key(code, false)
	_enemy.reset()
	_enemy.set_physics_process(false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	_enemy.global_position = ARENA + Vector2(gap, 0.0)
	await _frames(3)
	_enemy.set_physics_process(enemy_active)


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
