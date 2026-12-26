extends SceneTree
## İkinci silah testi: balta bulunuyor mu, değişiyor mu, kaydediliyor mu, kalkanı yarıp dalarak iniyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_balta.gd

const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const HILL := Vector2(1950.0, 288.0)

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D
var _enemy: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()
	await _test_pickup()
	await _test_switch()
	await _test_saved()
	await _test_guard()
	await _test_stagger()
	await _test_plunge()
	await _test_execute()

	_save.delete_save()
	_save.load_game()
	_check("yeni oyunda balta yok", _game.weapon_slots == ["", ""] and not _game.has_flag("weapon:balta"))
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_pickup() -> void:
	await _tap(KEY_F)
	_check("balta bulunmadan silah değişmiyor", _player.weapon.id == "kilic" and not _level.hud.weapon_label.visible)
	_check("Oba'da balta yok (OD-09)", not _level.has_node("PlantedAxe"))
	# OD-09: balta Kara Orman'da, kurtların yatağının ötesinde
	_level.free()
	_level = load(ORMAN).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	set_group(&"enemies", &"process_mode", Node.PROCESS_MODE_DISABLED)
	var axe: Node2D = _level.get_node("PlantedAxe")
	_player.respawn(axe.position + Vector2(-60.0, 0.0))
	_key(KEY_D, true)
	await _until(func() -> bool: return _game.has_flag("weapon:balta"), 120)
	_key(KEY_D, false)
	await _frames(20)
	_check("alınan balta kendiliğinden kuşanılmıyor", _player.weapon.id == "kilic" and _game.weapon_slots == ["kilic", ""])
	_player.equip(load("res://data/weapons/axe.tres"))
	_check("Kara Orman'daki balta Heybe'den kuşanılıyor", _player.weapon.id == "balta" and not _level.has_node("PlantedAxe"))
	_level.free()
	await _open_level()
	await _frames(20)
	_check("çizim ve yazı baltaya dönüyor", _player.visual.sprite.sprite_frames == _player.weapon.frames
			and _player.visual.sprite.animation == &"Idle" and _player.visual.sprite.is_playing()
			and _level.hud.weapon_label.visible and _level.hud.weapon_label.text == "Balta")


func _test_switch() -> void:
	await _tap(KEY_F)
	_check("F kılıca döndürüyor", _player.weapon.id == "kilic" and _level.hud.weapon_label.text == "Kılıç")
	await _tap(KEY_J)
	await _tap(KEY_F)
	_check("saldırı sırasında silah değişmiyor", _state(_player) == "LightAttack" and _player.weapon.id == "kilic")
	await _frames(60)
	await _tap(KEY_F)
	if _player.weapon.id != "balta":
		await _tap(KEY_F)
	_check("F baltaya geçiriyor", _player.weapon.id == "balta")


func _test_saved() -> void:
	_save.save_game()
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	_check("balta boş ikinci yuvaya girdi", _game.weapon_slots == ["kilic", "balta"] and _game.active_slot == 1)
	_check("balta ve kuşanılan silah kayıttan geliyor", _player.weapon.id == "balta"
			and _player.owned_weapons().size() == 2 and _game.has_flag("weapon:balta")
			and _player.visual.sprite.sprite_frames == _player.weapon.frames)


func _test_guard() -> void:
	await _setup(36.0)
	var hp: float = _enemy.health.current
	await _tap(KEY_J)
	await _frames(40)
	_check("ilk hafif vuruş kalkandan sekiyor", _enemy.health.current == hp and _state(_enemy) != "Stunned")

	await _setup(36.0)
	await _tap(KEY_K)
	await _until(func() -> bool: return _state(_enemy) == "Stunned", 60)
	_check("ağır vuruş kalkanı yarıyor, hasar vermiyor", _state(_enemy) == "Stunned" and _enemy.health.current == hp)
	await _until(func() -> bool: return _state(_player) == "Idle", 90)
	_check("oyuncu düşman doğrulmadan toparlanıyor", _state(_enemy) == "Stunned")
	var hit := HitInfo.new()
	hit.attack = _player.weapon.light_combo[0]
	hit.damage = 10.0
	hit.critical_multiplier = 2.0
	hit.direction = 1
	_enemy.hurtbox.receive(hit)
	_check("kalkanı yarılana sıradaki vuruş kritik", _enemy.health.current == hp - 20.0)

	await _setup(36.0)
	_player.equip(_player.weapons[0])
	await _tap(KEY_K)
	await _frames(60)
	_check("kılıcın ağır vuruşu kalkanı yarmıyor", _state(_enemy) != "Stunned" and _enemy.health.current == hp)
	_player.equip(_player.weapons[1])


func _test_stagger() -> void:
	var golge: CharacterBody2D = _level.get_node("KaraGolge4")
	await _setup(36.0, golge)
	var hp: float = golge.health.current
	await _tap(KEY_J)
	await _until(func() -> bool: return golge.health.current < hp, 60)
	_check("tek hafif vuruş Kara Gölge'yi sendeletiyor", _state(golge) == "Hurt")


func _test_plunge() -> void:
	var golge: CharacterBody2D = _level.get_node("KaraGolge4")
	await _setup(30.0, golge)
	var hp: float = golge.health.current
	_key(KEY_SPACE, true)
	await _frames(18)
	_key(KEY_SPACE, false)
	await _tap(KEY_J)
	var fastest := 0.0
	var lifted := false
	for i in 60:
		await physics_frame
		fastest = maxf(fastest, _player.velocity.y)
		lifted = lifted or (golge.health.current < hp and _player.velocity.y < -1.0)
		if _player.is_on_floor():
			break
	_check("balta havadan dalarak iniyor (%.0f)" % fastest, fastest >= _player.weapon.air_attack.plunge_speed)
	_check("dalış vuruyor ve oyuncuyu kaldırmıyor", golge.health.current < hp and not lifted)
	await _frames(3)
	_check("yere değince toparlanmaya geçiyor", _player.hitbox.phase == 3)


func _test_execute() -> void:
	var golge: CharacterBody2D = _level.get_node("KaraGolge4")
	await _setup(40.0, golge)
	golge.health.max_health = 400.0
	golge.health.reset()
	golge.rip_kut(4.0)
	await _tap(KEY_J)
	await _until(func() -> bool: return golge.health.current < 400.0, 60)
	var weapon: Resource = _player.weapon
	_check("baltayla bitirici vuruş", _state(_player) == "Execute" and _state(golge) == "Fallen"
			and is_equal_approx(golge.health.current, 400.0 - weapon.execute_attack.damage * weapon.critical_multiplier))


func _setup(gap: float, target := _enemy) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_K, KEY_F, KEY_SPACE]:
		_key(code, false)
	await _frames(70)
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.reset()
		enemy.set_physics_process(false)
	_player.respawn(HILL)
	_player.facing = 1
	target.position = HILL + Vector2(gap, 0.0)
	target.facing = -1
	await _frames(5)


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_enemy = _level.get_node("KalkanliGolge1")


func _state(character: Node) -> String:
	return character.state_machine.current.name


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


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
