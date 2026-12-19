extends SceneTree
## Ruh testi: bedenden ayrılma, Tin, kut koparma, ruh perdesi ve ata odası gerçek tuşlarla denenir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_ruh.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const TILE := 16.0
const ROOM := 26.0 * TILE

var _failures := 0
var _game: Node
var _save: Node
var _level: Node2D
var _player: CharacterBody2D
var _spirit: CharacterBody2D
var _guard: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()

	await _test_leave_and_return()
	await _test_limits()
	await _test_empty_body()
	await _test_room()
	await _test_rip()
	await _test_relic()
	await _test_saved()
	await _test_boss()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_leave_and_return() -> void:
	var start := _player.position
	_key(KEY_W, true)
	await _tap(KEY_Q)
	await _hold(KEY_D, 40)
	_key(KEY_W, false)
	_check("Q ile ruh çıkıyor, beden kalıyor", _state() == &"Spirit" and _spirit.visible
			and _player.position.distance_to(start) < 1.0)
	_check("ruh uçuyor", _spirit.global_position.x > start.x + 60.0 and _spirit.global_position.y < start.y - 70.0)
	_check("kamera ruhu izliyor", _player.camera.position.x > 60.0)
	_check("dünya ruh rengine bürünüyor", _player.sight.color.b > _player.sight.color.r + 0.2)
	_check("Tin azalıyor", _player.tin.current < _player.tin.max_tin - 10.0)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _state() == &"Idle", 60)
	await _frames(30)
	_check("Q ile bedene dönülüyor", _state() == &"Idle" and not _spirit.visible
			and _player.camera.position == _player.camera_rest and _player.sight.color.is_equal_approx(_level.ambient))
	var tin: float = _player.tin.current
	await _frames(60)
	_check("bedende Tin doluyor", _player.tin.current > tin)


func _test_limits() -> void:
	_player.restore()
	await _tap(KEY_Q)
	await _hold(KEY_D, 120)
	var distance: float = _spirit.global_position.distance_to(_spirit.home())
	_check("ruh ipin boyundan uzağa gidemiyor (%.0f)" % distance, distance > 180.0 and distance < _spirit.tether + 4.0)
	await _hold(KEY_S, 20)
	_check("ruh yere gömülmüyor", _spirit.global_position.y < _player.position.y)
	await _until(func() -> bool: return _state() != &"Spirit", 300)
	_check("Tin bitince ruh kendiliğinden dönüyor", _state() != &"Spirit" and _player.tin.current < 10.0)
	await _tap(KEY_Q)
	_check("Tin yetmeyince ayrılınamıyor", _state() != &"Spirit")


func _test_empty_body() -> void:
	var enemy: CharacterBody2D = _level.get_node("KaraGolge2")
	_player.respawn(enemy.position + Vector2(-60, 0))
	await _frames(5)
	await _tap(KEY_Q)
	var full: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < full, 300)
	var damage: float = enemy.stats.combo[0].damage * _player.stats.body_hit_multiplier
	_check("ruhsuz beden daha çok yaralanıyor", is_equal_approx(full - _player.health.current, damage))
	_check("beden vurulunca ruh geri çekiliyor", _state() == &"Hurt" and not _spirit.visible)
	_player.respawn(_level.get_node("SpawnPoint").position)
	await _tap(KEY_Q)
	_player.die()
	await _frames(5)
	_check("ruh dışarıdayken ölünce de dönüyor", not _spirit.visible and _player.is_dead())
	await _until(func() -> bool: return not _player.is_dead(), 900)
	await _frames(60)
	_check("dirilince dünya eski renginde", _player.sight.color.is_equal_approx(_level.ambient) and _player.tin.current == _player.tin.max_tin)


func _test_room() -> void:
	# Odaya gerçek yoldan girilir: kuyuya in, sahanlıktan sağa yürü.
	_player.respawn(Vector2(9.0 * TILE, 23.0 * TILE))
	await _frames(5)
	await _hold(KEY_A, 16)
	await _until(func() -> bool: return _player.is_on_floor() and _player.position.y > 24.0 * TILE, 60)
	_check("kuyuda sahanlığa iniliyor (%s)" % (_player.position / TILE), absf(_player.position.y - ROOM) < 1.0)
	await _hold(KEY_D, 180)
	var veil: Node2D = _level.get_node("SpiritVeil1")
	_check("beden perdede duruyor (%s)" % (_player.position / TILE), absf(_player.position.y - ROOM) < 1.0
			and _player.position.x < veil.position.x and _player.position.x > 17.0 * TILE)
	_check("perdenin ardındaki düşman uyanmıyor", _guard.state_machine.current.name == &"Idle")
	var echo: Node2D = _level.get_node("SpiritEcho1")
	_check("yankı bedenle görünmüyor", echo.modulate.a == 0.0)
	await _tap(KEY_Q)
	await _hold(KEY_D, 24)
	_check("ruh perdeden geçiyor", _spirit.global_position.x > veil.position.x + 10.0)
	_check("yankı görünüp konuşuyor", echo.modulate.a > 0.3 and _level.hud.subtitle_label.text == echo.line)
	var seal: Node2D = _level.get_node("SpiritSeal1")
	_key(KEY_D, true)
	await _until(func() -> bool: return _spirit.target == seal, 60)
	_key(KEY_D, false)
	await _tap(KEY_J)
	_check("ruh düğümü çözüyor, perde açılıyor", seal.is_untied and veil.is_open)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _state() == &"Idle", 60)


func _test_rip() -> void:
	var blocked: float = _guard.health.current
	_player.respawn(_guard.position + Vector2(-70, 0))
	await _frames(5)
	await _tap(KEY_Q)
	_key(KEY_D, true)
	await _until(func() -> bool: return _spirit.target == _guard, 90)
	_key(KEY_D, false)
	var tin: float = _player.tin.current
	await _tap(KEY_J)
	_check("kalkanlının kutu koparılıyor", _guard.state_machine.current.name == &"Stunned"
			and _player.tin.current < tin - _player.stats.rip_cost + 1.0)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _state() == &"Idle", 60)
	_key(KEY_D, true)
	await _until(func() -> bool: return _guard.position.x - _player.position.x < 30.0, 90)
	_key(KEY_D, false)
	_check("bedene dönüp yetişilebiliyor", _guard.state_machine.current.name == &"Stunned")
	tin = _player.tin.current
	await _tap(KEY_J)
	await _until(func() -> bool: return _guard.health.current < blocked, 60)
	var normal: float = _player.weapon.light_combo[0].damage
	_check("kutsuz düşman önden kritik yiyor (%.0f)" % (blocked - _guard.health.current), blocked - _guard.health.current > normal * 1.2)
	_check("vurmak Tin kazandırıyor", _player.tin.current > tin + _player.stats.tin_per_hit * 0.9)


func _test_relic() -> void:
	_guard.die()
	var before: float = _player.tin.max_tin
	_player.respawn(Vector2(30.0 * TILE, ROOM))
	await _hold(KEY_D, 40)
	_check("ata tılsımı Tin'i artırıyor", _player.tin.max_tin == before + _player.stats.tin_per_relic
			and _player.tin.current == _player.tin.max_tin)
	_player.respawn(Vector2(16.0 * TILE, ROOM))
	await _frames(5)
	_key(KEY_A, true)
	await _until(func() -> bool: return _player.position.x < 13.4 * TILE, 120)
	_key(KEY_A, false)
	await _frames(10)
	await _tap_long(KEY_SPACE)
	await _until(func() -> bool: return _player.is_on_floor(), 90)
	_check("odadan kuyuya, oradan yukarı çıkılıyor (satır %.1f)" % (_player.position.y / TILE),
			absf(_player.position.y - 23.0 * TILE) < 1.0)


func _test_saved() -> void:
	var tin: float = _player.tin.max_tin
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	_check("açılan perde ve alınan tılsım kayıtta kalıyor", _level.get_node("SpiritVeil1").is_open
			and _level.get_node("SpiritSeal1").is_untied and not _level.has_node("TinRelic1") and _player.tin.max_tin == tin)


func _test_boss() -> void:
	var boss: Node = _level.get_node("SariArena").boss
	_check("Sarı Albastı'nın kız kılığında kutu koparılamıyor", not boss.can_be_ripped())


func _open_level() -> void:
	_level = load(OBA).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_spirit = _player.spirit
	_guard = _level.get_node("KalkanliGolge4")


func _state() -> StringName:
	return _player.state_machine.current.name


func _hold(code: Key, count: int) -> void:
	_key(code, true)
	await _frames(count)
	_key(code, false)


func _tap_long(code: Key) -> void:
	await _hold(code, 24)


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(3)
	_key(code, false)
	await _frames(3)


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
