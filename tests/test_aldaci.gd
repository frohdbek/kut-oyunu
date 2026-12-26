extends SceneTree
## Aldaçı testi (OD-11c): yanındaki alp büyü yapamaz, nedeni altyazıda söylenir; uzaktayken ya da kutu koparılınca
## büyü yine yapılır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_aldaci.gd

const ARENA := Vector2(2450.0, 256.0)
const DAVUL := "res://data/spells/davul.tres"

var _failures := 0
var _level: Node2D
var _player: Node2D
var _envoy: Node2D
var _silenced := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	_envoy = load("res://scenes/enemies/aldaci/aldaci.tscn").instantiate()
	_envoy.position = ARENA + Vector2(400, 0)
	_level.add_child(_envoy)
	await process_frame
	_player = _level.get_node("Player")
	_player.spell_silenced.connect(func(_by: Node) -> void: _silenced += 1)
	load(DAVUL).grant(_player)
	_player.put_spell(load(DAVUL))

	await _setup(100.0)
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _frames(3)
	_check("Aldaçı'nın yanında büyü susuyor", _player.state_machine.current.name != &"Cast" and _silenced == 1)
	_check("altyazı nedenini söylüyor", _level.hud.subtitle_label.text.contains("Aldaçı"))

	await _setup(400.0)
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _frames(3)
	_check("halkanın dışında büyü yapılıyor", _player.state_machine.current.name == &"Cast")
	await _until(func() -> bool: return _player.state_machine.current.name != &"Cast", 120)

	await _setup(100.0)
	_envoy.rip_kut(4.0)
	await _frames(3)
	_player.spell_waits.clear()
	await _tap(KEY_C)
	await _frames(3)
	_check("kutu koparılınca halka sönüyor, büyü yapılıyor", _player.state_machine.current.name == &"Cast")

	await _test_fight()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## OT-102: vurmaz, uzaktan yollar; dibine girene örtüsünü açar, araya mesafe koyar.
func _test_fight() -> void:
	await _setup(120.0)
	_player.health.max_health = 9999.0
	_player.health.reset()
	_envoy.set_physics_process(true)
	_envoy.target = _player
	_envoy.state_machine.transition_to(&"Chase")
	var face: Node2D = null
	var wait := 0
	for i in 400:
		await physics_frame
		wait += int(_envoy.hitbox.phase == 1)
		var faces := get_nodes_in_group(&"projectiles").filter(func(node: Node) -> bool: return node.scene_file_path.ends_with("kara_ulak.tscn"))
		if not faces.is_empty():
			face = faces[0]
			break
	_check("uzaktan ölü yüzü yolluyor, önce uzun gösteriyor (%d kare)" % wait, face != null and wait >= 45)
	var before: float = _player.health.current
	await _until(func() -> bool: return _player.health.current < before, 200)
	_check("yüz alp'i bulup yaralıyor ve ağırlaştırıyor (%.0f)" % (before - _player.health.current), _player.health.current < before and _player.is_slowed())

	await _setup(120.0)
	_envoy.set_physics_process(true)
	_envoy.target = _player
	_envoy.shoot(_envoy.stats.combo[0])
	face = get_nodes_in_group(&"projectiles")[0]
	face.turn_back(1)
	before = _envoy.health.current
	await _until(func() -> bool: return _envoy.health.current < before, 200)
	_check("Yel Soluğu geri çevirince kendine dönüyor", _envoy.health.current < before)

	await _setup(44.0)
	var blinds := []
	_player.blinded.connect(func(time: float) -> void: blinds.append(time))
	_envoy.set_physics_process(true)
	_envoy.target = _player
	before = _player.health.current
	await _until(func() -> bool: return _player.health.current < before, 200)
	_check("dibine girene örtüsünü açıyor (%.0f), göz kararıyor" % (before - _player.health.current), _envoy.hitbox.attack.animation == "shroud" and blinds.size() == 1)
	await _until(func() -> bool: return _envoy.state_machine.current.name == &"Chase", 200)
	_player.respawn(_envoy.global_position + Vector2(-70, 0))
	var from: float = _envoy.global_position.x
	await _frames(50)
	_check("sokulana sırtını dönmeden geri süzülüyor (%.0f px)" % (_envoy.global_position.x - from), _envoy.global_position.x - from > 12.0 and _envoy.facing == -1)


func _setup(gap: float) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_L, KEY_SHIFT, KEY_C]:
		_key(code, false)
	_level.restart()
	call_group(&"projectiles", &"queue_free")
	call_group(&"enemies", &"set_physics_process", false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	_player.tin.reset()
	_envoy.reset()
	_envoy.global_position = ARENA + Vector2(gap, 0.0)
	_envoy.facing = -1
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
