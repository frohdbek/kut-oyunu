extends "res://tests/test_bayterek_genis.gd"
## OT-139 testi: Kara Orman'ın ay gölü ve avcının evi. Isırılan ay yansıyı söndürür, dal yaklaşana belirir, su kıyıya atar,
## görünmez düğümü ruh çözer ve köprü uzar, Yelbegen ölünce ay bütün kalır, ölen avcının ağacında uyanır.
## Gölün tuşlarla geçilişi `tools/yol_olc.gd` ile: `-- orman_gol`.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_ay_golu.gd

const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"

var _game: Node


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_game.skip_boss_intros = true
	await _open()
	await _moon()
	await _bough()
	await _water()
	await _knot()
	await _hut()
	await _close()
	await _open()
	_check("çözülen köprü kayıtta", _level.get_node("GolKopru1").is_open)
	await _close()
	_game.set_flag(ORMAN + ":yelbegen")
	await _open()
	await _whole()
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	_level = load(ORMAN).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _until(test: Callable, limit := 900) -> bool:
	for i in limit:
		if test.call():
			return true
		await _frames(1)
	return false


func _moon() -> void:
	var lake: Node2D = _level.get_node("AyGolu1")
	_stand(Vector2(221, 24))
	_check("ay ısırılınca yansı sönüyor", await _until(func() -> bool: return lake.light < 0.02))
	_check("ay geri geliyor", await _until(func() -> bool: return lake.light > 0.98))
	_check("göller aynı aya bakıyor", absf(lake.light - _level.get_node("AyGolu2").light) < 0.01)


func _bough() -> void:
	var bough: Node2D = _level.get_node("GolDali1_2")
	_check("ilk dal hep görünür", _level.get_node("GolDali1_1").sprite.modulate.a > 0.9)
	_check("uzaktaki dal görünmüyor", bough.sprite.modulate.a < 0.05)
	_player.global_position = bough.global_position - Vector2(0, 4)
	await _frames(40)
	_check("dal alp'i taşıyor", _player.is_on_floor() and absf(_player.global_position.y - bough.global_position.y) < 3.0)
	_check("basılan dal görünüyor", bough.sprite.modulate.a > 0.9)


func _water() -> void:
	var health: float = _player.health.current
	_player.global_position = Vector2(232.4 * 16, 23 * 16)
	_check("suya düşen yaralanıyor", await _until(func() -> bool: return _player.health.current < health, 240))
	_check("su öldürmüyor, kıyıya atıyor", await _until(func() -> bool: return _player.is_on_floor() and not _player.is_flung, 300)
			and _player.health.current > health * 0.5)


func _knot() -> void:
	var knot: Node2D = _level.get_node("GolDugumu1")
	var bridge: Node2D = _level.get_node("GolKopru1")
	_stand(Vector2(279, 24))
	await _frames(20)
	_check("düğüm bedene görünmüyor", knot.visual.modulate.a < 0.05)
	_check("düğüm ruhun erişiminde", knot.global_position.distance_to(_player.global_position) < 210.0)
	Input.action_press(&"spirit")
	await _frames(3)
	Input.action_release(&"spirit")
	await _until(func() -> bool: return _player.is_spirit_out(), 120)
	_player.spirit.global_position = knot.global_position + Vector2(-14, 4)
	await _frames(20)
	_check("ruh yaklaşınca düğüm beliriyor", knot.visual.modulate.a > 0.6)
	Input.action_press(&"light_attack")
	await _frames(3)
	Input.action_release(&"light_attack")
	_check("düğüm çözülüyor, köprü uzuyor", await _until(func() -> bool: return knot.is_untied and bridge.is_open, 180))
	Input.action_press(&"spirit")
	await _frames(3)
	Input.action_release(&"spirit")
	await _until(func() -> bool: return not _player.is_spirit_out(), 240)
	await _frames(90)
	Input.action_press(&"move_right")
	var is_over := await _until(func() -> bool: return _player.global_position.x > 290.5 * 16, 400)
	Input.action_release(&"move_right")
	_check("köprüden yürüyerek geçiliyor", is_over and _player.global_position.y < 24.5 * 16)


func _hut() -> void:
	var tree: Node2D = _level.get_node("AgacAvci")
	for enemy: Node2D in get_nodes_in_group(&"enemies"):
		if enemy.global_position.x > 219 * 16 and enemy.global_position.x < tree.global_position.x:
			_check("gölde ve evde düşman yok: " + enemy.name, false)
	_check("ağaç Yelbegen'in kapısında", absf(_level.get_node("YelbegenArena").global_position.x - tree.global_position.x) < 200.0)


func _whole() -> void:
	var lake: Node2D = _level.get_node("AyGolu1")
	_stand(Vector2(221, 24))
	var darkest := 1.0
	for i in 760:
		await _frames(1)
		darkest = minf(darkest, lake.light)
	_check("Yelbegen ölünce ay ısırılmıyor", darkest > 0.99)
	_check("dallar açıkta", _level.get_node("GolDali1_3").sprite.modulate.a > 0.9)
