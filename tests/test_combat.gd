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
	await _test_finisher()
	await _test_air_attack()
	await _test_sprint_attack()
	await _test_roll_attack()
	await _test_execute()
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


func _test_finisher() -> void:
	await _setup(34.0, false)
	_enemy.health.max_health = 400.0
	_enemy.health.reset()
	_enemy.set_physics_process(true)
	var start: float = _enemy.position.x
	var highest: float = _enemy.position.y
	var fell := false
	var presses := 0
	for i in 160:
		if i % 10 == 0 and presses < 12:
			_key(KEY_J, true)
			presses += 1
		elif i % 10 == 3:
			_key(KEY_J, false)
		await physics_frame
		highest = minf(highest, _enemy.position.y)
		if _state(_enemy) == "Fallen":
			fell = true
			break
	_key(KEY_J, false)
	_check("üçüncü vuruş düşmanı yere seriyor", fell)
	for i in 40:
		await physics_frame
		highest = minf(highest, _enemy.position.y)
	_check("serilen düşman havalanıp geriye savruluyor (%.0f px)" % (_enemy.position.x - start),
			highest < ARENA.y - 8.0 and _enemy.position.x > start + 20.0)
	_check("yere düşüp yatıyor", _enemy.is_on_floor() and _enemy.visual.sprite.animation == &"Fallen")
	var hp: float = _enemy.health.current
	var hit := HitInfo.new()
	hit.attack = _player.weapon.light_combo[2]
	hit.damage = 10.0
	_enemy.hurtbox.receive(hit)
	_check("yatan düşman yaralanır ama yeniden savrulmaz", _enemy.health.current == hp - 10.0
			and _state(_enemy) == "Fallen" and _enemy.velocity.y >= 0.0)
	await _until(func() -> bool: return _state(_enemy) != "Fallen", 120)
	_check("sonra doğrulup savaşa dönüyor", _state(_enemy) in ["Chase", "Attack"])
	_enemy.health.max_health = _enemy.stats.max_health


func _test_air_attack() -> void:
	await _setup(30.0, false)
	var hp: float = _enemy.health.current
	var damage: float = _player.weapon.air_attack.damage * _player.stats.air_power
	_check("havadan vuruş ilk yer vuruşundan ağır", damage > _player.weapon.light_combo[0].damage * 1.4)
	_key(KEY_SPACE, true)
	await _frames(22)
	_key(KEY_SPACE, false)
	await _tap(KEY_J)
	_check("havada saldırılıyor", _state(_player) == "AirAttack")
	await _until(func() -> bool: return _enemy.health.current < hp, 40)
	_check("hava vuruşu isabet ediyor", is_equal_approx(_enemy.health.current, hp - damage))
	await _frames(8)
	var stamina: float = _player.stamina.current
	await _tap(KEY_J)
	var repeated := false
	for i in 60:
		await physics_frame
		repeated = repeated or (_state(_player) == "AirAttack" and _player.stamina.current < stamina - 5.0)
		if _player.is_on_floor():
			break
	_check("yere basmadan yinelenmiyor", not repeated)


func _test_sprint_attack() -> void:
	await _setup(150.0, false)
	var hp: float = _enemy.health.current
	_key(KEY_D, true)
	_key(KEY_SHIFT, true)
	await _until(func() -> bool: return _enemy.position.x - _player.position.x < 70.0, 120)
	await _tap(KEY_J)
	_check("koşarken atılarak vuruluyor", _state(_player) == "SprintAttack")
	await _frames(25)
	_key(KEY_SHIFT, false)
	_key(KEY_D, false)
	_check("koşu vuruşu uzaktan yetişiyor",
			is_equal_approx(_enemy.health.current, hp - _player.weapon.sprint_attack.damage))


func _test_roll_attack() -> void:
	await _setup(110.0, false)
	var hp: float = _enemy.health.current
	_key(KEY_D, true)
	await _tap(KEY_SHIFT)
	await _until(func() -> bool: return _state(_player) == "Roll", 20)
	await _frames(14)
	await _tap(KEY_J)
	_key(KEY_D, false)
	await _until(func() -> bool: return _state(_player) == "RollAttack", 30)
	_check("takladan çıkarken vuruluyor", _state(_player) == "RollAttack")
	await _frames(20)
	_check("takla vuruşu isabet ediyor",
			is_equal_approx(_enemy.health.current, hp - _player.weapon.roll_attack.damage))


func _test_execute() -> void:
	await _setup(44.0, false)
	_enemy.health.max_health = 400.0
	_enemy.health.reset()
	_enemy.rip_kut(3.0)
	_enemy.set_physics_process(true)
	_player.tin.drain(60.0)
	var tin: float = _player.tin.current
	var weapon: Resource = _player.weapon
	await _tap(KEY_J)
	_check("kutsuz düşmana bitirici vuruş", _state(_player) == "Execute" and _player.is_invulnerable)
	await _until(func() -> bool: return _enemy.health.current < 400.0, 60)
	_check("bitirici kritik vuruyor ve yere seriyor", _state(_enemy) == "Fallen" and not _enemy.is_ripped
			and is_equal_approx(_enemy.health.current, 400.0 - weapon.execute_attack.damage * weapon.critical_multiplier))
	_check("bitirici Tin kazandırıyor", _player.tin.current > tin + _player.stats.execute_tin * 0.9)
	await _until(func() -> bool: return _state(_player) != "Execute", 90)
	_check("bitiriciden sonra dokunulmazlık bitiyor", not _player.is_invulnerable)
	_enemy.health.max_health = _enemy.stats.max_health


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
	await _frames(170)
	_check("oyuncu başta diriliyor", not _player.is_dead()
			and _player.health.current == _player.health.max_health
			and _player.position.distance_to(_level.get_node("SpawnPoint").position) < 4.0)


## Oyuncuyu arenaya, düşmanı `gap` px sağına koyar. enemy_active false ise düşman kıpırdamaz.
func _setup(gap: float, enemy_active: bool) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_K, KEY_L, KEY_SHIFT, KEY_SPACE]:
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
