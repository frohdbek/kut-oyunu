extends SceneTree
## Ölüm ve dördüncü son (OT-183 – OT-187): sayaç, sınır, zorluk değişimi, yaralar, uyarılar; sınırdaki ölüm kopuşa,
## taşın karesine ve döküme gider; bedel ödenmiştir, oyun son ağaçtan sürer.

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const GOZCU := "res://scenes/levels/giris/gozcu_sirti.tscn"
const SON := "res://scenes/ui/son_sahnesi.tscn"
const MENU := "res://scenes/ui/main_menu.tscn"

var _failures := 0
var _game: Node
var _save: Node
var _ui: Node
var _fade: Node
var _hold: Variant
var _told: Dictionary[String, float] = {} ## Kopuşta okunan söz → ekranda kaldığı süre, sn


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
	_fade = root.get_node("ScreenFade")
	_hold = load("res://scripts/story/tutanlar.gd")
	_save.save_path = "user://test_olum.json"
	_ui.settings_path = "user://test_olum.cfg"
	_ui.endings_seen = PackedStringArray()
	_ui.scenes_seen = PackedStringArray()
	_game.skip_boss_intros = true
	_save.delete_save()
	_count()
	await _deaths()
	await _ending()
	print("SONUÇ: BAŞARILI" if _failures == 0 else "SONUÇ: %d HATA" % _failures)
	quit(_failures)


func _count() -> void:
	print("— sayaç")
	_game.new_game(2)
	_check("girişte ölüm sayılmıyor", _hold.count() == &"" and _game.deaths == 0)
	_game.from_dict({"kut": 5, "flags": []})
	_check("eski kayıt sıfırdan başlıyor, yarasız", _game.deaths == 0 and _hold.scar() == 0.0)
	for data: Array in [[0, 60], [1, 50], [2, 40]]:
		_game.from_dict({"difficulty": data[0]})
		var silent := 0
		var fading := 0
		var lights: int = _hold.holding()
		var word := &""
		for i in 100:
			word = _hold.count()
			silent += int(word == &"sustu")
			fading += int(word == &"son")
			if word == &"birakti":
				break
		_check("%s: sınır %d" % [_game.rules().display_name, data[1]], _game.deaths == data[1], _game.deaths)
		_check("  her onda biri susuyor, son beş uyarılı", silent == data[1] / 10 - 1 and fading == 5 and lights == data[1] / 10 and _hold.holding() == 0, [silent, fading, lights])
	_game.from_dict({"difficulty": 0, "deaths": 45})
	_game.set_difficulty(2)
	_check("sınır düşünce son açılmıyor, beş uyarılı ölüm kalıyor", _hold.left() == 5, _hold.left())
	_game.set_difficulty(0)
	_game.set_difficulty(2)
	_check("zorluğu ileri geri çevirmek pay kazandırmıyor", _hold.left() == 5, _hold.left())
	var data: Dictionary = JSON.parse_string(JSON.stringify(_game.to_dict()))
	_game.from_dict({})
	_game.from_dict(data)
	_check("sayaç ve sınır kayda geçiyor", _game.deaths == 45 and _hold.left() == 5)


func _deaths() -> void:
	print("— onuncu ölüm")
	_game.new_game(2)
	_game.leave_giris()
	change_scene_to_file(OBA)
	await _frames(20)
	var player: Node = current_scene.player
	var before := [player.health.max_health, player.hitbox.power, player.stamina.max_stamina]
	var tree: Node = get_first_node_in_group(&"sacred_trees")
	_game.set_checkpoint(OBA, tree.tree_id)
	_game.deaths = 9
	player.die()
	await _frames(100)
	var screen: Node = current_scene.death_screen
	_check("ekranda bir ışık sönüyor, sözü var", screen._lights.holding == 3 and screen._lights.total == 4 and screen._line.text == _hold.SILENT_LINES[0])
	await _until(func() -> bool: return not player.is_dead(), 900)
	await _frames(20)
	_check("alp ağaçta dirildi, yaralı", _hold.scar() > 0.3 and player.visual._paint.get_shader_parameter(&"scar") > 0.3)
	_check("yara zayıflatmıyor", before == [player.health.max_health, player.hitbox.power, player.stamina.max_stamina])
	_check("Asena'nın sözü değişti", _game.asena_word == "" and _spoken(_hold.ASENA_LINES[0]))
	_game.deaths = 38
	player.die()
	await _frames(100)
	_check("son ölümden önce uyarı açık", screen._line.text == _hold.FINAL_LINE and screen._lights.holding == 1)
	await _until(func() -> bool: return not player.is_dead(), 900)


func _ending() -> void:
	print("— dördüncü son")
	var player: Node = current_scene.player
	_game.add_kut(300)
	player.die()
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == GOZCU and not _fade.is_busy, 1500)
	var level: Node = current_scene
	_check("kopuşun gecesi açıldı, kayın ayakta", level.scene_file_path == GOZCU and level.vadi.tree.visible and level.is_scene_playing)
	var saved := FileAccess.get_file_as_string(_save.save_path)
	var paid: Dictionary = JSON.parse_string(saved)
	_check("bedel sahneden önce ödendi: Kut yok, sayaç 10 geri, yara kalıcı", paid.kut == 0 and paid.dropped_amount == 0 and paid.deaths == 30 and paid.scar_floor == 1.0, [paid.kut, paid.deaths])
	_save.save_game()
	_check("sahne kayda dokunmuyor", FileAccess.get_file_as_string(_save.save_path) == saved)
	_check("ilk izleyişte geçilmiyor", level.find_children("*", "SceneSkip", true, false).is_empty())
	physics_frame.connect(_watch.bind(level))
	await _until(func() -> bool: return level.player.is_spirit_out(), 2400)
	_check("kut koptu", level.player.is_spirit_out())
	await _until(func() -> bool: return level.player.spirit.cord < 0.5, 900)
	_check("ip kopuyor", level.player.spirit.cord < 0.5)
	await _until(func() -> bool: return is_instance_valid(level._asena), 900)
	_check("ruh göğe gitti, Asena arkada", level.player.spirit.global_position.y < level.player.global_position.y - 280.0 and level._asena.visible)
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == SON and not _fade.is_busy, 1500)
	var last: Node = current_scene
	for beat: Dictionary in load("res://scenes/levels/giris/giris_metni.gd").SCENES.birakilis:
		if beat.has("line"):
			var time: float = _told.get(beat.line, 0.0)
			_check("%.1f sn okunuyor: %s" % [time, beat.line], time >= maxf(2.3, beat.line.length() / 18.0))
	await _until(func() -> bool: return last.panel.visible, 2400)
	_check("döküm: dördüncü son işaretlendi", "birakilan" in _ui.endings_seen and last.back_button.text == "Son Ağaca Dön")
	await _frames(30)
	_check("döküm ekrana sığıyor", last.panel.get_node("Panel").size.y <= 262.0, last.panel.get_node("Panel").size.y)
	last.back_button.pressed.emit()
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == OBA and not _fade.is_busy, 1500)
	await _frames(30)
	player = current_scene.player
	_check("alp son ağacında, en ağır yarasıyla", current_scene.scene_file_path == OBA and _hold.scar() == 1.0 and not _game.is_released)
	_check("on ölümlük pay, tek ışık", _hold.left() == 10 and _hold.holding() == 1 and _game.kut == 0)
	_check("eşyası ve bayrakları yerinde", _game.has_flag("giris:bitti") and not _game.is_in_giris())
	_check("yeniden kaydediliyor", _writes())
	_game.is_released = true
	change_scene_to_file(MENU)
	await _frames(10)
	_check("yarıda çıkılırsa menü kaydı geri yüklüyor; damga duruyor", not _game.is_released and _game.deaths == 30 and current_scene.get_node("UI/Damgalar").visible)


func _watch(level: Variant) -> void:
	if is_instance_valid(level) and level.is_inside_tree() and level.asena_line.modulate.a > 0.6:
		_told[level.asena_line.text] = _told.get(level.asena_line.text, 0.0) + 1.0 / 60.0


func _writes() -> bool:
	_game.add_kut(7)
	_save.save_game()
	return JSON.parse_string(FileAccess.get_file_as_string(_save.save_path)).kut == 7


func _spoken(line: String) -> bool:
	return get_nodes_in_group(&"sacred_trees").any(func(tree: Node) -> bool: return line in tree.asena.lines)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		await physics_frame
	print("  (süre doldu)")
