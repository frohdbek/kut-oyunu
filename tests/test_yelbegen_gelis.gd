extends SceneTree
## Yelbegen'in gelişi (OT-207): Ulu Arçura'nın kendi girişi ve can barı, canı azalınca gözler, karanlığa çekiliş, sağdan koşu,
## adın yazılışı. Geçilince aynı yerde biter; ölen oyuncu yalnızca Yelbegen'le karşılaşır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_yelbegen_gelis.gd

const LEVEL := "res://scenes/levels/orman/kara_orman.tscn"

var _failures := 0
var _game: Node
var _level: Node
var _player: Node
var _arena: Node
var _ulu: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_game = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_yelbegen_gelis.json"
	for at: float in [150.0, 560.0]: # Alp solda, sonra devin durağının üstünde
		save.delete_save()
		save.load_game()
		_game.leave_giris()
		await _enter()
		_check("Ulu Arçura'nın adı yazılıyor", _arena.intro.title.text == root.get_node("UI").title_case("Ulu Arçura") and _arena.intro.is_blocking())
		_check("girişte kıpırdamıyor", not _ulu.is_physics_processing())
		await _until(func() -> bool: return _level.hud.boss_name.text == "Ulu Arçura", 400)
		_check("can barı açılıyor, savaş başlıyor", _level.hud.boss_name.text == "Ulu Arçura" and _ulu.is_physics_processing())
		_player.respawn(_arena.global_position + Vector2(at, -2))
		await _frames(5)
		_strike()
		await _frames(10)
		_check("canı azalınca savaş duruyor, alp korunuyor", _arena._is_coming and _player._hurt_protection_left > 5.0)
		await _until(func() -> bool: return is_instance_valid(_arena._deep) and _arena._deep.opened >= 7.0, 500)
		_check("yedi çift göz açılıyor, Yelbegen görünmüyor", _arena._deep.opened >= 7.0 and not _arena.boss.visible)
		await _until(func() -> bool: return _game.has_flag(LEVEL + ":ulu_arcura"), 400)
		_check("Ulu Arçura karanlığa çekiliyor, ödülü beliriyor", _level.get_node("UluArdic").visible and not _ulu.is_in_group(&"enemies"))
		await _until(func() -> bool: return _arena.boss.visible, 700)
		_check("sağdan geliyor", _arena.boss.visible and _arena.boss.global_position.x > _arena.global_position.x + 600.0)
		await _until(func() -> bool: return not _arena._is_coming, 300)
		await _check_arrival()
	await _test_skip()
	print("SONUÇ: ", "BAŞARILI" if _failures == 0 else "%d HATA" % _failures)
	quit(_failures)


func _check_arrival() -> void:
	await _frames(20)
	_check("adı yazılıyor", _arena.intro.title.text == "Yelbegen" and _arena.intro.is_blocking())
	await _until(func() -> bool: return _level.hud.boss_name.text == "Yelbegen", 400)
	var boss: Node = _arena.boss
	_check("savaş başlıyor (%s)" % boss.state_machine.current.name, boss.is_physics_processing() and not boss.is_intangible and boss.state_machine.current.name != &"Idle")
	_check("boyu, rengi ve sırası yerinde", boss.visual.size_scale == 1.0 and boss.visual.modulate == Color.WHITE and boss.z_index == 0)
	_check("geçtiği çamlar yatıyor", get_nodes_in_group(&"falling_trees").any(func(tree: Node) -> bool: return tree.is_fallen))
	await _until(func() -> bool: return _player.is_on_floor(), 120)
	var gap := absf(boss.global_position.x - _player.global_position.x)
	_check("alp'in üstünde durmuyor (%.0f px)" % gap, gap > 60.0 and not _player.input_locked)


func _test_skip() -> void:
	var save: Node = root.get_node("SaveManager")
	save.delete_save()
	save.load_game()
	_game.leave_giris()
	await _enter()
	await _until(func() -> bool: return _ulu.is_physics_processing() and _level.hud.boss_name.text == "Ulu Arçura", 400)
	_strike()
	await _frames(60)
	_key(KEY_E, true)
	await _until(func() -> bool: return not _arena._is_coming, 200)
	_key(KEY_E, false)
	_check("basılı tutunca geçiliyor", not _arena._is_coming and _game.has_flag(LEVEL + ":ulu_arcura"))
	await _check_arrival()
	# Ölüm: yalnızca Yelbegen
	_game.checkpoint_level = LEVEL
	_game.checkpoint_tree = "avci_evi"
	_player.shelter(0.0)
	_player._hurt_protection_left = 0.0
	_player.wound(9999.0)
	_player._succumb()
	await _until(func() -> bool: return not _player.is_dead() and not _arena.is_fighting, 1200)
	await _frames(30)
	_check("ölünce Ulu Arçura dönmüyor, Yelbegen uyuyor, çamlar ayakta", not _arena.has_herald() and _arena.boss.visible
			and _arena.boss.state_machine.current.name == &"Idle" and not get_nodes_in_group(&"falling_trees").any(func(tree: Node) -> bool: return tree.is_fallen))
	_player.respawn(_arena.get_node("Trigger").global_position)
	await _until(func() -> bool: return _level.hud.boss_name.text == "Yelbegen" and _arena.boss.state_machine.current.name != &"Idle", 400)
	_check("doğrudan Yelbegen'in savaşı", _level.hud.boss_name.text == "Yelbegen" and _arena.boss.state_machine.current.name != &"Idle")


func _enter() -> void:
	if is_instance_valid(_level):
		_level.queue_free()
		await _frames(3)
	_game.set_flag("varis:kara_orman")
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	current_scene = _level
	await _frames(20)
	_player = _level.player
	_arena = _level.get_node("YelbegenArena")
	_ulu = _level.get_node("UluArcura")
	_player.respawn(_arena.get_node("Trigger").global_position)
	await _until(func() -> bool: return is_instance_valid(_arena.intro), 200)
	_check("havadan giren alp yere basınca giriş başlıyor", _player.is_on_floor())
	await _frames(5)


func _strike() -> void:
	var hit: RefCounted = load("res://scripts/combat/hit_info.gd").new()
	hit.attack = load("res://data/attacks/sword_light_1.tres")
	hit.damage = 9999.0
	_ulu._receive_hit(hit)


func _until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _check(label: String, passed: bool) -> void:
	print("OK    " if passed else "HATA  ", label)
	if not passed:
		_failures += 1
