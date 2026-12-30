extends SceneTree
## Ara sahneyi geçme (OT-163): basılı tutunca sahne kendi son hâline varır, izlenmiş sahne yeni oyunda da çıkmaz.

const GOZCU := "res://scenes/levels/giris/gozcu_sirti.tscn"
var _failures := 0
var _game: Node
var _save: Node
var _ui: Node


func _initialize() -> void:
	_run()


func _check(label: String, ok: bool, extra: Variant = "") -> void:
	print("  TAMAM  " if ok else "  HATA  ", label, "" if ok else " %s" % [extra])
	if not ok:
		_failures += 1


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_ui = root.get_node("UI")
	_save.save_path = "user://test_gec.json"
	var old := ConfigFile.new() # Eski sürümün listesi ayar dosyasında kalmış olabilir: artık hiçbir sahneyi kapatmaz (OT-198)
	old.load(_ui.settings_path)
	old.set_value("progress", "scenes_seen", PackedStringArray(["varis:kara_orman", "veda:sari_albasti", "giris:sahne:dusus", "veda:erlik_han"]))
	old.save(_ui.settings_path)
	_ui.load_settings()
	await _test_arrival()
	await _test_farewell()
	await _test_kopus()
	await _test_erlik()
	_save.delete_save()
	print("SONUÇ: ", "BAŞARILI" if _failures == 0 else "%d HATA" % _failures)
	quit(_failures)


func _new_game() -> void:
	_save.delete_save()
	_save.load_game()
	_game.leave_giris()


func _test_arrival() -> void:
	print("— varış")
	_new_game()
	_game.start_travel("mezar_orman", 60.0, 2)
	Input.action_press(&"interact") # Geçide basılı girdi
	var level := await _open("res://scenes/levels/orman/kara_orman.tscn")
	await _frames(100)
	_check("basılı girilen tuş geçmiyor", level.player.input_locked and not level.hud.visible)
	_check("sahnede dünya yazıları gizli", not root.get_canvas_cull_mask_bit(1))
	Input.action_release(&"interact")
	await _frames(5)
	await _hold(30)
	await _frames(20)
	_check("kısa basış geçmiyor", level.player.input_locked)
	await _hold(75)
	await _frames(40)
	_free_and_seen(level, "varış")
	_check("koruma da bitti", level.player._hurt_protection_left < 1.0, level.player._hurt_protection_left)
	await _close(level)
	_new_game()
	_game.start_travel("mezar_orman", 60.0, 2)
	level = await _open("res://scenes/levels/orman/kara_orman.tscn")
	await _frames(30)
	_check("yeni oyunda yeniden oynuyor", level.player.input_locked and not level.hud.visible)
	await _close(level)
	_game.start_travel("mezar_orman", 60.0, 2)
	level = await _open("res://scenes/levels/orman/kara_orman.tscn")
	await _frames(30)
	_check("aynı kayıtta bir daha çıkmıyor", not level.player.input_locked and level.hud.visible)
	await _close(level)


func _test_farewell() -> void:
	print("— boss sonrası")
	for again in [false, true]:
		_new_game()
		_game.skip_boss_intros = true
		var level := await _open("res://scenes/levels/oba/yagmalanmis_oba.tscn")
		var arena: Node2D
		for one: Node2D in get_nodes_in_group(&"boss_arenas"):
			if one.boss_id == "sari_albasti":
				arena = one
		level.player.shelter(4.0)
		level.player.respawn(arena.get_node("Trigger").global_position)
		await _frames(140)
		_game.skip_boss_intros = false
		arena.boss.die()
		await _frames(170)
		_check("yeni oyunda da veda oynuyor" if again else "veda oynuyor", level.player.input_locked and arena.farewell.visible)
		await _hold(75)
		await _frames(30)
		_free_and_seen(level, "veda")
		_check("zafer yazısı geliyor", level.hud.title_label.visible)
		await _close(level)


func _test_kopus() -> void:
	print("— kopuş")
	_new_game()
	_game.set_flag("giris:basladi")
	for i in 7:
		_game.set_flag("giris:oda:%d" % i)
	var level := await _open(GOZCU)
	await _frames(60)
	level.play_scene(&"dusus")
	await _frames(420)
	_check("sahne sürüyor", level.is_scene_playing)
	await _hold(75)
	await _frames(60)
	_check("geçilince bitti, dünya yanıyor, ağaç yok", not level.is_scene_playing and level.vadi.burning == 1.0 and not level.vadi.tree.visible)
	_check("kut koptu, ruh oyuncunun elinde, yanında", not level.player.is_kut_bound and level.player.is_spirit_out()
			and level.player.spirit.global_position.distance_to(level.player.spirit.home()) < 80.0)
	_check("Tin barı göründü", level.hud.visible and level.hud.get_node("TinBar").visible)
	_free_and_seen(level, "kopuş")
	await _close(level)
	_new_game()
	_game.set_flag("giris:basladi")
	level = await _open(GOZCU)
	await _frames(60)
	level.play_scene(&"dusus")
	var frames := 0
	while level.is_scene_playing and frames < 2700:
		await physics_frame
		frames += 1
	_check("yeni oyunda kopuş bütünüyle oynuyor (%.1f sn)" % (frames / 60.0), frames > 1500 and frames < 2700 and level.player.is_spirit_out())
	level.play_scene(&"manzara")
	await _frames(400)
	level.is_scene_playing = false
	await _close(level)


func _test_erlik() -> void:
	print("— Erlik'in yenilgisi")
	_new_game()
	_game.skip_boss_intros = true
	var level := await _open("res://scenes/levels/tamu/tamu.tscn")
	var arena: Node2D = get_first_node_in_group(&"boss_arenas")
	level.player.shelter(4.0)
	level.player.respawn(arena.get_node("Trigger").global_position)
	await _frames(140)
	_game.skip_boss_intros = false
	arena.boss.die()
	await _frames(80)
	_check("sahne oynuyor", level.player.input_locked)
	await _hold(75)
	await _frames(45)
	_check("yarık açık, han konuşur", arena.rift.amount > 0.0 and arena.boss.talk.look.enabled)
	_free_and_seen(level, "Erlik")
	await _frames(110)
	_check("menü açılmıyor, oyun sürüyor", not paused and arena.get_children().all(func(n: Node) -> bool: return not n is CanvasLayer))
	await _close(level)
	# Bütünüyle izlenince: önce söz, sonra ateşler, sonra yarık; ardından kontrol, yürüyünce kökün dibi
	_new_game()
	_game.skip_boss_intros = true
	level = await _open("res://scenes/levels/tamu/tamu.tscn")
	arena = get_first_node_in_group(&"boss_arenas")
	level.player.shelter(4.0)
	level.player.respawn(arena.get_node("Trigger").global_position)
	await _frames(140)
	_game.skip_boss_intros = false
	arena.boss.die()
	var fires: Array[Node] = arena.get_node("Fires").get_children()
	var said := false
	var ordered := true
	var frames := 0
	await _frames(5)
	while level.player.input_locked and frames < 1500:
		frames += 1
		await physics_frame
		var text: String = arena.intro.epithet.text if is_instance_valid(arena.intro) else ""
		said = said or "Alacağımı yenemedin" in text
		var burning := fires.any(func(fire: Node) -> bool: return fire.is_lit)
		ordered = ordered and (said or burning) and not (arena.rift.amount > 0.0 and burning)
	_check("söz, sönen ateşler, yarık sırayla; kontrol %.1f sn sonra döndü" % (frames / 60.0), said and ordered and frames > 600 and frames < 1080)
	_check("yarık açık, menü yok, kayıtta", arena.rift.amount == 1.0 and not paused and root.get_node("SaveManager").has_save())
	level.player.respawn(arena.global_position + Vector2(860, 0))
	var fade: Node = root.get_node("ScreenFade")
	Input.action_press(&"move_right")
	for i in 400:
		if fade.is_busy:
			break
		await physics_frame
	Input.action_release(&"move_right")
	_check("yarıktan geçiliyor", fade.is_busy)
	for i in 600:
		await process_frame
		if not fade.is_busy and current_scene != null and current_scene.scene_file_path.ends_with("kokun_dibi.tscn"):
			break
	_check("kökün dibine iniliyor", current_scene != null and current_scene.scene_file_path.ends_with("kokun_dibi.tscn"))
	paused = false
	if current_scene != null:
		await _close(current_scene)


func _free_and_seen(level: Node2D, name: String) -> void:
	_check(name + ": alp serbest, arayüz ve dünya yazıları geri geldi", not level.player.input_locked and level.hud.visible and root.get_canvas_cull_mask_bit(1))
	var skips := level.find_children("*", "SceneSkip", true, false).filter(func(one: Node) -> bool: return not one.is_queued_for_deletion() and not one._is_closing)
	_check(name + ": karanlık kalmadı", skips.is_empty())


func _hold(frames: int) -> void:
	Input.action_press(&"interact")
	await _frames(frames)
	Input.action_release(&"interact")


func _open(path: String) -> Node2D:
	var level: Node2D = load(path).instantiate()
	root.add_child(level)
	current_scene = level
	await _frames(5)
	return level


func _close(level: Node) -> void:
	level.queue_free()
	await process_frame
	await process_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
