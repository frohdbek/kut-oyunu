extends "res://tests/test_kok.gd"
## Tek kayıtla baştan sona (OT-169): yeni oyundan üç sona aynı dosyayla gidilir. Geçitler tuşla yürünür, bosslar arenada
## yenilir (canı test düşürür), tanıklar yerinden toplanır. Her bölgede dinlenilir, oyun kapanıp açılmış gibi kayıt diskten
## yeniden okunur ve hiçbir bayrağın, Kut'un, eşyanın kaybolmadığına bakılır. Üç son aynı kayıttan sırayla seçilir.
## Yollar ve dövüşler burada oynanmaz: onlar `tools/yol_olc.gd`, `test_giris`, `test_gun_batimi` ve `test_erlik_savas` işidir.

const L := "res://scenes/levels/"

var _ui: Node
var _expected: Dictionary = {} ## Şimdiye dek kazanılan bayraklar


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_fade = root.get_node("ScreenFade")
	_ui = root.get_node("UI")
	_save.save_path = "user://test_tek_kayit.json"
	_ui.settings_path = "user://test_tek_kayit.cfg"
	_ui.endings_seen = PackedStringArray()
	_save.delete_save()
	_save.load_game()
	await process_frame
	_game.new_game(1)
	_game.skip_boss_intros = true
	_check("yeni oyun gün batımında başlıyor", _game.current_level() == _game.START_LEVEL)
	_game.set_flag(_game.SLEPT)
	_check("uykudan sonra Gözcü Sırtı", _game.current_level() == _game.GOZCU)
	_game.leave_giris()

	await _continue(L + "oba/yagmalanmis_oba.tscn", "")
	await _rest("TreeEntrance")
	await _look("CutBirchLore")
	await _slay("BalbalBeyi")
	await _take("BalbalTasi")
	await _exit("oba_yazi", L + "yazi/kurgan_yazisi.tscn")
	await _take("Davul")
	await _hear("OluKam", "olu_kam:1")
	await _read_flag("yazi:han_yazit")
	await _rest("TreeKurgan")
	await _continue(L + "yazi/kurgan_yazisi.tscn", "davul")
	await _exit("oba_yazi", L + "oba/yagmalanmis_oba.tscn")
	await _beat("SariArena")
	await _exit("oba_mezar", L + "oba/mezar_yolu.tscn")
	await _rest("AgacMezar")
	await _beat("AlbastiArena")
	await _rest("AgacDemirli")
	await _continue(L + "oba/mezar_yolu.tscn", "Albastı")
	await _exit("mezar_orman", L + "orman/kara_orman.tscn")
	await _hear("OluKam", "olu_kam:2")
	await _rest("AgacAvci")
	_level.get_node("YelbegenArena").set_process(true)
	_game.set_flag(L + "orman/kara_orman.tscn:ulu_arcura")
	await _continue(L + "orman/kara_orman.tscn", "orman")
	await _beat("YelbegenArena")
	await _rest("AgacAvci")
	await _exit("orman_magara", L + "magara/tepegoz_magarasi.tscn")
	await _rest("AgacOcak")
	await _beat("TepegozArena")
	await _rest("TreeCave")
	await _continue(L + "magara/tepegoz_magarasi.tscn", "Tepegöz")
	await _exit("magara_yazi", L + "yazi/ak_yazi.tscn")
	await _take("KirikTamga")
	await _rest("TreeRoot")
	await _exit("yazi_bayterek", L + "bayterek/bayterek_dallari.tscn")
	await _rest("TreeSun")
	await _beat("KaraKusArena")
	await _rest("TreeSun")
	await _continue(L + "bayterek/bayterek_dallari.tscn", "Kara Kuş")
	await _exit("kus_yerucu", L + "yer_ucu/yer_ucu.tscn")
	await _hear("OluKam", "")
	for i in 6:
		_level.get_node("OluKam").look.interacted.emit()
		await _frames(10)
	_check("and içildi", _game.has_flag("olu_kam:and"))
	await _rest("TreeYerUcu")
	await _exit("yer_tamu", L + "tamu/tamu.tscn")
	await _read_flag("tamu:balbal_yarisi")
	await _read_flag("tamu:boy_taslari")
	await _rest("OcakOtag")
	await _continue(L + "tamu/tamu.tscn", "Tamu")
	await _beat("ErlikArena")
	_check("birlik kalıcı", _game.has_flag(_game.UNITY))
	await _exit("tamu_kok", KOK)
	await _frames(60)
	await _continue(KOK, "kökün dibi")

	await _choose_stone()
	await _choose_throne()
	await _choose_cut()
	_check("aynı kayıttan üç son da görüldü", _ui.endings_seen.size() == 3)
	_save.load_game()
	_check("üç sondan sonra kayıt kökün dibinde, bayraklar tam", _game.current_level() == KOK and _missing().is_empty())

	_save.delete_save()
	DirAccess.remove_absolute(_ui.settings_path)
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Oyun kapanıp açılmış gibi: kayıt diskten okunur, bölüm Devam Et'in açacağı yerdir.
func _continue(expected: String, note: String) -> void:
	if note != "":
		_remember()
		var kut: int = _game.kut
		var goods: Dictionary = _game.goods.duplicate()
		_save.save_game()
		_game.from_dict({})
		_save.load_game()
		_check("%s: kayıt diskten eksiksiz döndü %s" % [note, _missing()], _missing().is_empty() and _game.kut == kut and _game.goods == goods)
	_check("Devam Et: %s" % expected.get_file(), _game.current_level() == expected)
	await _open(_game.current_level())
	await _frames(20)
	_check("alp ayakta ve sağ", _player.is_on_floor() and not _player.is_dead())


func _remember() -> void:
	for flag: String in _game.flags:
		_expected[flag] = true


func _missing() -> Array:
	return _expected.keys().filter(func(flag: String) -> bool: return not _game.has_flag(flag))


func _place(at: Vector2) -> void:
	_player.shelter(3.0)
	_player.respawn(at)
	await _frames(12)


func _rest(tree: String) -> void:
	var node: Node2D = _level.get_node(tree)
	await _place(node.global_position)
	_level.rest(node)
	await _frames(4)
	_level.rest_menu.close()
	paused = false
	_check("dinlenince kayıt burada: %s" % tree, _game.checkpoint_tree == node.tree_id)


func _look(lore: String) -> void:
	_level.get_node(lore).look.interacted.emit()
	await _frames(4)


func _read_flag(flag: String) -> void:
	for spot: Node in get_nodes_in_group(&"lore_spots"):
		if spot.flag == flag:
			spot.look.interacted.emit()
	await _frames(4)
	_check("okundu: %s" % flag, _game.has_flag(flag))


func _take(pickup: String) -> void:
	var node: Node2D = _level.get_node(pickup)
	var flag: String = node.flag()
	await _place(node.global_position)
	await _until(func() -> bool: return _game.has_flag(flag), 60)
	_check("alındı: %s" % pickup, _game.has_flag(flag))


func _slay(foe: String) -> void:
	_level.get_node(foe).die()
	await _frames(30)


## Ruh kamın yanına uçar, sözlerini dinler.
func _hear(kam: String, flag: String) -> void:
	var node: Node2D = _level.get_node(kam)
	await _place(node.global_position + Vector2(-40, 0))
	await _spirit(node.global_position + _player.spirit.chest)
	await _until(func() -> bool:
		_player.tin.reset()
		return _game.has_flag(flag) if flag != "" and flag.contains("kam") and _game.has_flag(flag) else node._queue.is_empty() and node._has_spoken, 2400)
	await _tap(KEY_Q)
	await _until(func() -> bool: return not _player.is_spirit_out(), 300)


func _beat(id: String) -> void:
	var arena: Node2D = _level.get_node(id)
	await _place(arena.get_node("Trigger").global_position)
	_player.shelter(30.0)
	await _until(func() -> bool: return arena.is_fighting, 400)
	_check("%s: savaş başlıyor" % id, arena.is_fighting)
	if id == "ErlikArena": # Kut birliği üçüncü forma geçerken açılır: formlar atlanmaz
		await _through_forms(arena.boss)
	arena.boss.die()
	await _until(func() -> bool: return arena.is_defeated(), 1500)
	await _frames(200)
	paused = false
	_check("%s: yenildi, kayda geçti" % id, arena.is_defeated() and FileAccess.get_file_as_string(_save.save_path).contains(arena.boss_id))
	for screen: Node in root.find_children("*", "VictoryScreen", true, false):
		screen.queue_free()


func _through_forms(erlik: Node) -> void:
	_player.health.max_health = 99999.0
	_player.health.reset()
	for form in [2, 3]:
		await _until(func() -> bool: return not erlik.is_intangible, 600)
		if form == 3:
			erlik.rip_kut(1.0)
			await _frames(4)
		_hit(erlik, 9999.0)
		await _until(func() -> bool: return erlik.phase == form and not erlik.is_shifting() and not _player.is_flung, 900)
		_check("Erlik'in %d. formu" % form, erlik.phase == form)


func _hit(target: Node, damage: float, critical := 1.0) -> void:
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = damage
	hit.critical_multiplier = critical
	hit.direction = 1
	target.hurtbox.receive(hit)


## Geçide içeriden yürür: gerçek bölüm geçişi.
func _exit(exit_id: String, expected: String) -> void:
	_remember()
	var kut: int = _game.kut
	var gate: Node2D = null
	for one: Node2D in get_nodes_in_group(&"level_exits"):
		if one.exit_id == exit_id:
			gate = one
	await _place(gate.global_position + gate.arrival_offset)
	var key := KEY_D if gate.arrival_offset.x < 0.0 else KEY_A
	_key(key, true)
	await _until(func() -> bool: return _fade.is_busy, 400)
	await _scene_ready()
	_key(key, false)
	_check("%s → %s" % [exit_id, expected.get_file()], _level.scene_file_path == expected and _missing().is_empty() and _game.kut == kut)
	if _level.has_signal(&"chosen"):
		_level.chosen.connect(func(id: StringName) -> void: _chosen.append(id))


func _choose_stone() -> void:
	var before := FileAccess.get_file_as_string(_save.save_path)
	_chosen.clear()
	await _stand(_level.stone.position.x - 14)
	_key(KEY_E, true)
	await _until(func() -> bool: return not _chosen.is_empty(), 200)
	_key(KEY_E, false)
	_check("Alp sonu seçildi", _chosen == [&"alp"])
	await _finish(&"alp", before)


func _choose_throne() -> void:
	var before := FileAccess.get_file_as_string(_save.save_path)
	await _stand(_level.throne.position.x)
	await _tap(KEY_G)
	await _frames(10)
	_key(KEY_E, true)
	await _until(func() -> bool: return not _chosen.is_empty(), 250)
	_key(KEY_E, false)
	_check("Han sonu seçildi", _chosen == [&"han"])
	await _finish(&"han", before)


func _choose_cut() -> void:
	var before := FileAccess.get_file_as_string(_save.save_path)
	await _stand(_level.han.position.x - 40)
	await _spirit(_level.han.position + Vector2(-20, -45))
	await _tap(KEY_J)
	await _frames(5)
	_check("altı tanık tam: ruh zinciri çözdü", _level.han.is_free)
	await _until(func() -> bool: return _said() == _level.question_line, 600)
	await _frames(240)
	await _until(func() -> bool: return not _player.is_spirit_out(), 600)
	await _spirit(_player.global_position + Vector2(20, -50))
	_key(KEY_K, true)
	await _until(func() -> bool: return not _chosen.is_empty(), 300)
	_key(KEY_K, false)
	_check("Kam sonu seçildi", _chosen == [&"kam"])
	await _finish(&"kam", before)


## Kapanış sahnesi sonuna kadar izlenir, dökümden kökün dibine dönülür.
func _finish(id: StringName, before: String) -> void:
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == SON, 1800)
	_check("%s: kapanış sahnesi" % id, current_scene != null and current_scene.scene_file_path == SON and current_scene.ending == id)
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == SON and current_scene.panel.visible, 4000)
	_check("%s: döküm geldi, son işaretlendi, kayıt değişmedi" % id, current_scene.panel.visible and String(id) in _ui.endings_seen
			and FileAccess.get_file_as_string(_save.save_path) == before)
	await _frames(40)
	current_scene.get_node("%BackButton").pressed.emit()
	await _until(func() -> bool: return _fade.is_busy, 300)
	await _scene_ready()
	_chosen.clear()
	_check("%s: kökün dibine dönüldü" % id, _level.scene_file_path == KOK)
	_level.chosen.connect(func(which: StringName) -> void: _chosen.append(which))
	await _frames(20)
