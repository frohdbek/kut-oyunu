extends "res://tests/test_ay_golu.gd"
## OT-139 testi: Tepegöz'ün Mağarası'nın alt katı. Pınar kabarıp çekilir, su altındaki düğüm çözülmez, dört düğüm kepeneği düşürür;
## sayan el sürüdeki alp'e dokunmaz, ayrı duranı kapar; sayım kayda geçer; sepet yukarı çeker; dev ölünce el inmez.
## Tuşlarla geçiş `tools/yol_olc.gd` ile: `-- magara_pinar`, pınar açıkken `-- magara_acik`.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_peri_pinari.gd

const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_game.skip_boss_intros = true
	await _open()
	await _tide()
	await _drown()
	await _untie_all()
	await _fold()
	await _basket()
	await _close()
	await _open()
	_check("açılan pınar kayıtta", _level.get_node("PinarSuyu").is_free)
	_check("biten sayım kayıtta", _level.get_node("SayimAgili").phase == 7)
	await _close()
	_game.set_flag(MAGARA + ":tepegoz")
	await _open()
	await _frames(30)
	_check("dev ölünce kapılar açık", _level.get_node("AgilKapisi3/CollisionShape2D").disabled)
	_check("dev ölünce sepette el yok", not _level.get_node("DevSepeti/Hand").visible)
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	_level = load(MAGARA).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _tide() -> void:
	var water: Node2D = _level.get_node("PinarSuyu")
	var knot: Node2D = _level.get_node("PinarDugumu3")
	_stand(Vector2(50, 79))
	_check("su çekiliyor", await _until(func() -> bool: return water.is_low))
	var low: float = water.surface_y()
	_check("çekilince düğüm açıkta", low > knot.global_position.y)
	_check("su kabarıyor", await _until(func() -> bool: return water.surface_y() < low - 100.0))
	_check("kabarınca düğüm çözülmez", not knot.can_be_untied())


func _drown() -> void:
	_stand(Vector2(50, 79))
	await _frames(20)
	var health: float = _player.health.current
	_player.global_position = Vector2(40.5 * 16, 92 * 16)
	_check("su yaralıyor", await _until(func() -> bool: return _player.health.current < health, 700))
	_check("su kıyıya atıyor", await _until(func() -> bool: return _player.is_on_floor() and _player.global_position.y < 93 * 16, 400))


func _untie_all() -> void:
	var water: Node2D = _level.get_node("PinarSuyu")
	_stand(Vector2(50, 79))
	for i in 4:
		_check("%d düğümde pınar bağlı" % i, not water.is_free)
		_level.get_node("PinarDugumu%d" % (i + 1)).untie()
		await _frames(40)
	_check("dört düğüm pınarı açıyor", water.is_free)
	await _frames(300)
	_check("su yolun hizasında kalıyor", absf(water.surface_y() - 80 * 16) < 24.0)
	_check("sal kıyıya yükseliyor", absf(_level.get_node("Sal3").global_position.y - 79 * 16) < 16.0)


func _fold() -> void:
	var fold: Node2D = _level.get_node("SayimAgili")
	var sheep: Node2D = fold.sheep[2]
	_stand(Vector2(sheep.global_position.x / 16.0 - 0.5, 110))
	_check("el iniyor", await _until(func() -> bool: return fold.phase == 3, 1200))
	var health: float = _player.health.current
	_player.global_position.x = sheep.global_position.x
	await _frames(100)
	_check("sürüdeki alp yaralanmıyor", _player.health.current == health and fold.phase == 3)
	_player.global_position.x = fold.sheep[0].global_position.x - 40.0
	_check("ayrı duran kapılıyor", await _until(func() -> bool: return _player.health.current < health, 400))
	_check("ağılın başına savruluyor", await _until(func() -> bool: return _player.is_on_floor(), 200) and _player.global_position.x < fold.sheep[0].global_position.x)
	for i in 6000:
		if fold.phase == 7:
			break
		_player.health.current = _player.health.max_health
		_player.global_position.x = move_toward(_player.global_position.x, sheep.global_position.x, 1.6)
		await _frames(1)
	_check("sayım bitiyor", fold.phase == 7)


func _basket() -> void:
	_stand(Vector2(87, 110))
	_check("sepet yatağın katına çıkıyor", await _until(func() -> bool: return _player.global_position.y < 68 * 16 + 4.0, 1200))
