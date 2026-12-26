extends SceneTree
## Yağmalanmış Oba testi: bölüm gerçek tuşlarla baştan sona geçilebiliyor mu, kısayol çalışıyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_oba.gd

const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const TILE := 16.0
const SURFACE := 20.0 * TILE
const TUNNEL := 35.0 * TILE
const TOMB := 50.0 * TILE
const ARENA := 55.0 * TILE

var _failures := 0
var _save: Node
var _level: Node2D
var _player: CharacterBody2D
var _gate: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()

	await _test_placement()
	call_group(&"enemies", &"queue_free")
	await _test_locked_gate()
	await _test_roots()
	await _test_full_loop()
	await _test_tomb()
	await _test_gate_saved()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_placement() -> void:
	var misplaced: Array[String] = []
	for enemy: CharacterBody2D in get_nodes_in_group(&"enemies"):
		if ["Uzut", "Kormos", "Sigitci"].any(func(ghost: String) -> bool: return enemy.name.begins_with(ghost)):
			continue # Üzüt yere basmaz
		var start := enemy.position
		await _frames(1)
		if not enemy.is_on_floor() and enemy.position.distance_to(start) > 3.0:
			misplaced.append(enemy.name)
	await _frames(30)
	for enemy: CharacterBody2D in get_nodes_in_group(&"enemies"):
		if ["Uzut", "Kormos", "Sigitci"].any(func(ghost: String) -> bool: return enemy.name.begins_with(ghost)):
			continue
		if not enemy.is_on_floor() or enemy.state_machine.current.name != &"Idle":
			misplaced.append(enemy.name)
	_check("23 düşman ve boss yerinde bekliyor %s" % [misplaced],
			get_node_count_in_group(&"enemies") == 24 and misplaced.is_empty())
	_check("oyuncu yerde başlıyor", _player.is_on_floor()
			and absf(_player.position.y - SURFACE) < 1.0)

	var woken: Array[String] = []
	for tree: Node2D in get_nodes_in_group(&"sacred_trees"):
		_player.respawn(tree.position)
		await _frames(60)
		for enemy: Node in get_nodes_in_group(&"enemies"):
			if enemy.state_machine.current.name != &"Idle":
				woken.append(enemy.name)
	_check("ağaçlarda dinlenirken düşman uyanmıyor %s" % [woken], woken.is_empty())

	_player.respawn(Vector2(90.0 * TILE, SURFACE))
	var archer: Node2D = _level.get_node("AbasiOkcu1")
	await _until(func() -> bool: return archer.state_machine.current.name == &"Attack", 300)
	_check("kuledeki okçu yerdeki oyuncuya ok atabiliyor", archer.state_machine.current.name == &"Attack")


func _test_locked_gate() -> void:
	_player.respawn(Vector2(12.5 * TILE, TUNNEL))
	await _frames(10)
	await _tap(KEY_E)
	_key(KEY_D, true)
	await _frames(60)
	_key(KEY_D, false)
	_check("kapı soldan açılmıyor", not _gate.is_open and _player.position.x < _gate.position.x)


## OT-135: kuyunun ağzını kökler tutar; üstünden geçilir, davulun üç vuruşu açar. Yolu bilen eski kayıtta açık başlar.
func _test_roots() -> void:
	var game := root.get_node("GameManager")
	var plug: Node2D = _level.get_node("KokTikaci")
	_check("kökler kuyuyu tutuyor", not plug.is_open)
	_player.respawn(Vector2(160.0 * TILE, SURFACE))
	await _frames(10)
	await _travel(KEY_D, func() -> bool: return _player.position.x > 175.0 * TILE)
	_check("köklerin üstünden Kurgan Yazısı'na yürünüyor", absf(_player.position.y - SURFACE) < 1.0)
	_player.respawn(Vector2(161.0 * TILE, SURFACE))
	await _frames(20)
	var drum: Resource = load("res://data/spells/davul.tres")
	for beat in 3:
		_check("%d vuruşta kapalı" % beat, not plug.is_open)
		drum.cast(_player, beat)
		await _frames(30)
	await _frames(70)
	_check("davul kökleri çözüyor", plug.is_open and plug.shape.disabled)
	var flag: String = plug._flag()
	_check("kayda geçiyor", game.has_flag(flag))
	game.clear_flag(flag)
	game.seen.erase("yagmalanmis_oba")
	_check("yeni kayıtta kapalı", not plug._was_below())
	game.mark_seen("yagmalanmis_oba", ([4011, 4012, 4013] as Array[int]))
	_check("tüneli gezmiş eski kayıtta açık", plug._was_below())
	game.seen.erase("yagmalanmis_oba")
	game.mark_seen("yagmalanmis_oba", ([1021, 2020, 2021, 2022] as Array[int]))
	game.mark_seen("yagmalanmis_oba", ([3001, 4000, 4001, 4002] as Array[int]))
	_check("yüzeyi ve giriş kuyusunu gezene kapalı", not plug._was_below())
	game.set_flag(flag)


## Başlangıç → oba → bozkır → sağ iniş → tünel → kapı → sol kuyudan yüzeye.
func _test_full_loop() -> void:
	_player.respawn(_level.get_node("SpawnPoint").position)
	await _frames(10)
	await _travel(KEY_D, func() -> bool: return _player.position.x > 163.0 * TILE)
	_check("yüzey geçiliyor", _player.position.x > 163.0 * TILE and not _player.is_dead())
	await _descend(TUNNEL)
	_check("sağdan tünele iniliyor", absf(_player.position.y - TUNNEL) < 1.0)
	await _travel(KEY_A, func() -> bool: return _player.position.x < 17.0 * TILE)
	_check("tünel çukurlarıyla geçiliyor", _player.position.x < 17.0 * TILE and not _player.is_dead())
	await _frames(20)
	await _tap(KEY_E)
	await _frames(70)
	_check("kapı sağdan açılıyor", _gate.is_open)
	await _walk_to(9.0 * TILE)
	_check("açık kapıdan geçiliyor", _player.position.x < 10.0 * TILE)
	await _climb(23.0 * TILE)
	await _walk_to(13.4 * TILE)
	_key(KEY_D, true)
	await _jump()
	await _frames(40)
	_key(KEY_D, false)
	_check("kuyudan yüzeye çıkılıyor", absf(_player.position.y - SURFACE) < 1.0)


func _test_tomb() -> void:
	_player.respawn(Vector2(25.0 * TILE, TUNNEL))
	await _frames(10)
	await _descend(TOMB)
	await _walk_to(50.0 * TILE)
	_check("boss arenasına iniliyor", absf(_player.position.y - ARENA) < 1.0
			and absf(_player.position.x - 50.0 * TILE) < 8.0)
	await _walk_to(37.5 * TILE)
	await _climb(52.0 * TILE)
	await _travel(KEY_A, func() -> bool: return _player.position.x < 33.0 * TILE)
	await _frames(20)
	await _walk_to(28.9 * TILE)
	await _climb(41.0 * TILE)
	await _walk_to(29.0 * TILE)
	await _climb(38.0 * TILE)
	_key(KEY_A, true)
	await _frames(10)
	await _jump()
	await _frames(40)
	_key(KEY_A, false)
	_check("arenadan geri çıkılıyor (satır %.1f)" % (_player.position.y / TILE),
			absf(_player.position.y - TUNNEL) < 1.0)


func _test_gate_saved() -> void:
	_level.free()
	root.get_node("GameManager").new_game()
	_save.load_game()
	await _open_level()
	_check("açılan kapı kayıttan sonra açık", _gate.is_open)


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(5)
	_player = _level.get_node("Player")
	_gate = _level.get_node("ShortcutGate")


## Verilen yöne yürür; duvara veya boşluğa gelince zıplar.
func _travel(direction_key: Key, done: Callable) -> void:
	var direction := 1.0 if direction_key == KEY_D else -1.0
	_key(direction_key, true)
	for i in 3000:
		if done.call() or _player.is_dead():
			break
		if _player.is_on_floor() and (_player.is_on_wall() or not _has_floor(direction * 10.0)):
			await _jump()
		await physics_frame
	_key(direction_key, false)


## Platformların kenarından bırakarak iner, duvara değince yön değiştirir.
func _descend(target_y: float) -> void:
	var direction_key := KEY_D
	_key(direction_key, true)
	for i in 1500:
		if _player.is_on_floor() and _player.position.y >= target_y - 1.0:
			break
		if _player.is_on_floor() and _player.is_on_wall():
			_key(direction_key, false)
			direction_key = KEY_A if direction_key == KEY_D else KEY_D
			_key(direction_key, true)
			await _frames(5)
		await physics_frame
	_key(direction_key, false)
	await _frames(15)


## Olduğu yerde zıplayarak üst üste platformlara çıkar.
func _climb(target_y: float) -> void:
	for i in 8:
		if _player.position.y <= target_y + 1.0:
			return
		await _jump()
		await _until(func() -> bool: return _player.is_on_floor(), 90)
		await _frames(5)


func _walk_to(x: float) -> void:
	var direction_key := KEY_D if x > _player.position.x else KEY_A
	var direction := signf(x - _player.position.x)
	_key(direction_key, true)
	await _until(func() -> bool: return (x - _player.position.x) * direction <= 4.0, 900)
	_key(direction_key, false)
	await _frames(12)


func _jump() -> void:
	_key(KEY_SPACE, true)
	await _frames(24)
	_key(KEY_SPACE, false)


func _has_floor(offset: float) -> bool:
	var from := _player.position + Vector2(offset, -4.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, 12.0), 1)
	return not _player.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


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
