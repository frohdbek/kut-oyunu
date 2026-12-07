extends SceneTree
## Kara Orman'ın ruh yolu: kök köprü, çözülen kütük ve süreli düğüm gerçek tuşlarla geçilir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_orman_ruh.gd

const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const TILE := 16.0
const FLOOR := 37.0 * TILE

var _failures := 0
var _game: Node
var _save: Node
var _level: Node2D
var _player: CharacterBody2D
var _spirit: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()

	await _test_entry()
	await _test_bridge()
	await _test_timed_seal()
	await _test_log()
	await _test_run()
	await _test_room()
	await _test_saved()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_entry() -> void:
	_player.respawn(Vector2(114.5 * TILE, FLOOR))
	await _frames(10)
	_key(KEY_A, true)
	await _until(func() -> bool: return _player.position.x < 112.6 * TILE, 60)
	await _hold(KEY_SPACE, 24)
	await _until(func() -> bool: return _player.is_on_floor(), 60)
	_key(KEY_A, false)
	_check("kuyudan kök geçidine atlanıyor (%s)" % (_player.position / TILE), _player.position.x < 110.0 * TILE
			and absf(_player.position.y - FLOOR) < 1.0)
	var bridge: Node2D = _level.get_node("RootBridge1")
	_check("köprü başta kapalı", not bridge.is_open and bridge.get_node("CollisionShape2D").disabled)
	# Koşarak atlamak yetmemeli: yol yalnızca ruhla açılır.
	_player.respawn(Vector2(109.0 * TILE, FLOOR))
	await _frames(5)
	_key(KEY_A, true)
	_key(KEY_SHIFT, true)
	await _until(func() -> bool: return _player.position.x < 104.2 * TILE, 90)
	await _hold(KEY_SPACE, 24)
	await _until(func() -> bool: return _player.position.y > FLOOR + 20.0, 120)
	_key(KEY_A, false)
	_key(KEY_SHIFT, false)
	_check("çukur koşarak atlanamıyor (sütun %.1f)" % (_player.position.x / TILE), _player.position.y > FLOOR + 20.0)


func _test_bridge() -> void:
	_player.respawn(Vector2(104.8 * TILE, FLOOR))
	await _frames(10)
	await _untie(_level.get_node("SealBridge"))
	var bridge: Node2D = _level.get_node("RootBridge1")
	_check("ruh düğümü çözüyor, kökler uzanıyor", bridge.is_open)
	await _frames(80)
	await _walk_to(92.6 * TILE)
	_check("köprüden yürünüyor (%s)" % (_player.position / TILE), _player.position.x < 94.0 * TILE
			and absf(_player.position.y - FLOOR) < 1.0)


func _test_timed_seal() -> void:
	var seal: Node2D = _level.get_node("SealVeil")
	var veil: Node2D = _level.get_node("SpiritVeil1")
	_player.respawn(veil.position + Vector2(14, 0))
	_level.get_node("SwingingLog5").process_mode = Node.PROCESS_MODE_DISABLED
	await _frames(5)
	_check("perdenin dibinden süreli düğüme yetişilmiyor",
			seal.position.distance_to(_spirit.home()) > _spirit.tether + _spirit.reach)
	_player.respawn(Vector2(92.6 * TILE, FLOOR))
	_player.tin.reset()
	await _frames(5)
	await _untie(seal)
	_check("süreli düğüm perdeyi açıyor", veil.is_open and seal.is_untied)
	await _frames(int(seal.hold_time * 60.0) + 5)
	_check("geçilmezse yeniden bağlanıyor", not veil.is_open and seal.can_be_untied()
			and not veil.get_node("CollisionShape2D").disabled and veil.visible)
	# Açıkken ölüp öte yandaki ağaçta dirilmek geçmek sayılmaz.
	seal.untie()
	_player.respawn(_level.get_node("TreeEdge").position)
	await _frames(int(seal.hold_time * 60.0) + 5)
	_check("ölüp dirilmek düğümü kalıcı çözmüyor", not veil.is_open)
	# Tam perdedeyken süre bitse de üstüne kapanmaz.
	_player.respawn(veil.position + Vector2(30, 0))
	seal.untie()
	await _frames(5)
	_player.respawn(veil.position)
	await _frames(int(seal.hold_time * 60.0) + 30)
	_check("perde bedenin üstüne kapanmıyor", veil.is_open)
	_player.respawn(veil.position + Vector2(40, 0))
	await _frames(5)
	_check("beden çekilince kapanıyor", not veil.is_open)
	_level.get_node("SwingingLog5").process_mode = Node.PROCESS_MODE_INHERIT


func _test_log() -> void:
	var log_trap: Node2D = _level.get_node("SwingingLog5")
	_player.respawn(Vector2(92.6 * TILE, FLOOR))
	_player.tin.reset()
	await _frames(5)
	await _untie(_level.get_node("SealLog5"))
	await _frames(60)
	var height: float = FLOOR - log_trap.body.global_position.y
	_check("düğümü çözülen kütük yere düşüyor (%.0f px)" % height, log_trap.is_released and height < 12.0 and height > 4.0)
	_player.respawn(Vector2(log_trap.body.global_position.x, FLOOR))
	var health: float = _player.health.current
	await _frames(200)
	_check("yerdeki kütük zararsız", _player.health.current == health)
	# Düşen kütük altındakini ezer.
	var other: Node2D = _level.get_node("SwingingLog4")
	_level.get_node("JawTrap7").queue_free()
	_player.respawn(Vector2(other.body.global_position.x, 43.0 * TILE))
	_player.health.reset()
	health = _player.health.current
	await physics_frame
	await physics_frame
	_level.get_node("SealLog4").untie()
	await _frames(30)
	_check("düşen kütük altındakine vuruyor", _player.health.current < health)


func _test_run() -> void:
	var veil: Node2D = _level.get_node("SpiritVeil1")
	_player.respawn(Vector2(91.6 * TILE, FLOOR))
	_player.tin.reset()
	await _frames(30)
	_check("perdenin ardındakiler uyanmıyor", _level.get_node("AbasiOkcu3").state_machine.current.name == &"Idle"
			and _level.get_node("KalkanliGolge3").state_machine.current.name == &"Idle")
	await _untie(_level.get_node("SealVeil"))
	# Oyuncuya pay: hemen değil, yarım saniye sonra ve koşmadan yürür.
	await _frames(30)
	await _walk_to(78.4 * TILE)
	_check("yürüyerek perdeye yetişiliyor (sütun %.1f)" % (_player.position.x / TILE), _player.position.x < 79.0 * TILE)
	await _frames(240)
	_check("geçilen perde bir daha kapanmıyor", veil.is_open and _level.get_node("SealVeil").is_untied)


func _test_room() -> void:
	_level.get_node("AbasiOkcu3").die()
	_level.get_node("KalkanliGolge3").die()
	var before: float = _player.tin.max_tin
	_player.respawn(Vector2(66.0 * TILE, FLOOR))
	await _frames(5)
	await _walk_to(61.4 * TILE)
	_check("ikinci ata tılsımı Tin'i artırıyor", _player.tin.max_tin == before + _player.stats.tin_per_relic)
	await _walk_to(108.0 * TILE)
	_check("tılsım odasından geri dönülüyor (sütun %.1f)" % (_player.position.x / TILE), _player.position.x > 107.0 * TILE)


func _test_saved() -> void:
	var tin: float = _player.tin.max_tin
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	await _frames(60)
	var log_trap: Node2D = _level.get_node("SwingingLog5")
	_check("köprü, perde ve tılsım kayıtta kalıyor", _level.get_node("RootBridge1").is_open and _level.get_node("SpiritVeil1").is_open
			and not _level.get_node("RootBridge1/CollisionShape2D").disabled
			and not _level.has_node("TinRelic1") and _player.tin.max_tin == tin)
	_check("düşen kütük yerde kalıyor", log_trap.is_released and FLOOR - log_trap.body.global_position.y < 12.0)
	_check("çözülmeyen kütük sallanıyor", not _level.get_node("SwingingLog3").is_released)


## Ruhu çıkarır, düğüme uçurur, çözer ve bedene döndürür.
func _untie(seal: Node2D) -> void:
	await _tap(KEY_Q)
	var held := {}
	for i in 200:
		var away: Vector2 = seal.global_position - _spirit.global_position
		var wanted := {KEY_A: away.x < -8.0, KEY_D: away.x > 8.0, KEY_W: away.y < -8.0, KEY_S: away.y > 8.0}
		if _spirit.target == seal:
			break
		for code: Key in wanted:
			if held.get(code, false) != wanted[code]:
				_key(code, wanted[code])
				held[code] = wanted[code]
		await physics_frame
	for code: Key in held:
		_key(code, false)
	await _tap(KEY_J)
	_check("ruh düğüme yetişiyor: %s" % seal.name, seal.is_untied)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _state() == &"Idle", 60)


func _walk_to(x: float) -> void:
	var direction := signf(x - _player.position.x)
	var code := KEY_D if direction > 0.0 else KEY_A
	_key(code, true)
	await _until(func() -> bool: return (x - _player.position.x) * direction <= 0.0 or _player.is_dead(), 900)
	_key(code, false)
	await _frames(12)


func _open_level() -> void:
	_level = load(ORMAN).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_spirit = _player.spirit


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
