extends "res://tests/test_mezar_yolu.gd"
## OT-139 testi: bosslar arası uzatılan yollar. Kara Orman'ın kök galerisi, mağaranın sürü galerisi ve Tamu'nun adaklar yolu
## tuşlarla yürünür; kapaklar koldan önce kapalıdır, sonra açılır, kayıtta açık kalır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_yollar.gd

const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const TAMU := "res://scenes/levels/tamu/tamu.tscn"


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _enter(ORMAN)
	await _forest()
	await _enter(MAGARA)
	await _cave()
	await _enter(TAMU)
	await _underworld()
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _forest() -> void:
	var lid: Node2D = _level.get_node("KokKapak")
	_stand(Vector2(196, 24))
	await _frames(10)
	await _climb("kapağın üstünden dikene", [[205, 24]])
	_check("doğu kuyusu kapalı", not lid.is_open and not lid.shape.disabled)
	_stand(Vector2(174, 24))
	await _frames(10)
	await _down("kök galerisine", 42)
	await _climb("çürük tahtalardan doğuya", [[184, 42], [188, 42], "GaleriTahta1", "GaleriTahta2", [197, 42], [207, 42]])
	_reach_knot(_level.get_node("SealThorns"), Vector2(207, 42))
	_check("ruhsuz diken açılmıyor", not _level.get_node("ThornWall").is_open)
	_level.get_node("SealThorns").untie()
	_level.get_node("KapakKolu").pull()
	await _frames(90)
	_check("kol kapağı düşürüyor, düğüm dikeni açıyor", lid.is_open and _level.get_node("ThornWall").is_open)
	await _climb("doğu kuyusundan yüzeye", [[200, 39], [203, 36], [200, 33], [203, 30], [200, 27], [206, 24]])
	await _climb("dikenin ötesine", [[214, 24]])
	_stand(Vector2(192.5, 45.6))
	_player.health.reset()
	await _climb("çukurdan çıkış", [[196, 44], [198, 42]])
	await _secret("GaleriDuvar", Vector2(178, 42), [[168, 42], [178, 42]])


func _cave() -> void:
	var lid: Node2D = _level.get_node("YatakKapagi")
	var gate: Node2D = _level.get_node("SuruKapisi")
	_stand(Vector2(106, 54))
	await _frames(10)
	await _climb("kapağın üstünden batıya", [[95, 54]])
	_check("yatağın kuyusu kapalı", not lid.is_open)
	_stand(Vector2(44.5, 54))
	await _frames(10)
	await _down("sürünün galerisine", 68)
	await _climb("galeride doğuya", [[54, 68], [62, 68], [78, 68]])
	_check("sürü kapısı durduruyor", not await _hop([88, 68]))
	_stand(Vector2(80, 68))
	await _climb("kola", [[75, 65], [68, 62]])
	_level.get_node("SuruKolu").pull()
	await _frames(70)
	_check("kol çukurun kapağını düşürüyor", _level.get_node("SuruKapak").is_open)
	_check("kapı kısa yol olarak kapalı", not gate.is_open)
	_stand(Vector2(50, 79))
	await _frames(10)
	await _climb("çukurdan çıkış", [[56.5, 76], [59.5, 73], [56.5, 70], [54, 68]])
	_stand(Vector2(91, 68))
	await _frames(10)
	gate.open()
	await _frames(70)
	await _climb("açılan kapıdan yatağın dibine", [[82, 68], [87.5, 68], [95, 68]])
	_level.get_node("KapakKolu").pull()
	await _frames(90)
	_check("kol yatağın kapağını düşürüyor", lid.is_open)
	await _climb("kısa yoldan ağaca", [[98, 69], [99.5, 66], [98, 63], [99.5, 60], [98, 57], [102, 54]])
	await _secret("SuruDuvar", Vector2(48, 68), [[40, 68], [48, 68]])


func _underworld() -> void:
	var gate: Node2D = _level.get_node("OtagSurgusu")
	_stand(Vector2(70, 84))
	await _frames(10)
	_check("sürgülü kapı durduruyor", not await _hop([80, 84]))
	_stand(Vector2(36, 102))
	await _frames(10)
	var short_cut: Node2D = _level.get_node("AdakKapisi")
	_check("adakların kapısı batıdan açılmıyor", short_cut.opens_from == 1 and not await _hop([43, 102]))
	_stand(Vector2(45, 102))
	await _frames(10)
	short_cut.open()
	await _frames(80)
	await _climb("kapı açılınca kısa yol", [[39.3, 102]])
	_stand(Vector2(45, 102))
	await _frames(10)
	await _climb("kapıdan ocağa", [[50, 102], [77, 102], [102, 102]])
	await _climb("ocaktan sürgüye", [[94.5, 99], [91, 96], [87, 93], [83, 90], [79, 87]])
	gate.open()
	await _frames(80)
	await _climb("sürgü açılınca kısa yol", [[73, 84]])


## Kuyudan sağa sola yürüyerek iner.
func _down(label: String, row: int) -> void:
	var health: float = _player.health.current
	for i in 24:
		var side := &"move_right" if i % 2 == 0 else &"move_left"
		Input.action_press(side)
		await _frames(40)
		Input.action_release(side)
		if _player.global_position.y > row * 16 - 8 and _player.is_on_floor():
			break
	_check("%s yaralanmadan iniliyor %s" % [label, (_player.global_position / 16.0).round()], absf(_player.global_position.y - row * 16) < 8.0 and _player.health.current >= health)


func _secret(wall_name: String, from: Vector2, way: Array) -> void:
	var wall: Node2D = _level.get_node(wall_name)
	_stand(from)
	await _frames(10)
	_check("%s sağlamken durduruyor" % wall_name, not await _hop(way[0]))
	for i in wall.strength:
		var hit := HitInfo.new()
		hit.attack = load("res://data/attacks/kam_davul.tres").duplicate()
		hit.attack.force = 1
		hit.direction = -1
		wall.hurtbox.receive(hit)
	_stand(from)
	await _frames(10)
	await _climb("%s ardı" % wall_name, way)


func _enter(path: String) -> void:
	if _level != null:
		_level.queue_free()
		await _frames(4)
	_level = load(path).instantiate()
	root.add_child(_level)
	current_scene = _level
	await _frames(10)
	_player = _level.player
	for enemy in get_nodes_in_group(&"enemies"):
		if not "arena" in enemy:
			enemy.queue_free()
	for trap in get_nodes_in_group(&"traps"):
		if trap.name.begins_with("SuruSarkit") or trap.name.begins_with("JawTrap"):
			trap.queue_free()
	await _frames(2)
