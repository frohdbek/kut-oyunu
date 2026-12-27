extends SceneTree
## Kökün dibi (MD-40): tahtın ardındaki yarık, otomatik kayıt, altı düğümlü zincir ve yanlışlıkla başlamayan üç seçim.
## Tuşlar gerçek girdiyle basılır.

const TAMU := "res://scenes/levels/tamu/tamu.tscn"
const KOK := "res://scenes/levels/kok/kokun_dibi.tscn"
const SON := "res://scenes/ui/son_sahnesi.tscn"
const FLAGS: Array[String] = ["oba:kesik_kayin", "yazi:han_yazit", "esya:kirik_tamga", "esya:balbal_tasi", "tamu:balbal_yarisi", "tamu:boy_taslari", "olu_kam:and"]

var _failures := 0
var _game: Node
var _save: Node
var _fade: Node
var _level: Node
var _player: Node2D
var _chosen: Array[StringName] = []


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_fade = root.get_node("ScreenFade")
	_save.save_path = "user://test_kok.json"
	root.get_node("UI").settings_path = "user://test_kok.cfg"
	_save.delete_save()
	_save.load_game()
	await process_frame
	_game.leave_giris()
	_game.set_checkpoint(TAMU, "tamu_otag")

	await _test_crack()
	await _test_autosave()
	await _test_no_accident()
	await _test_chain()
	await _test_cut()
	await _test_throne()
	await _test_stone()
	await _test_leave()

	_save.delete_save()
	DirAccess.remove_absolute("user://test_kok.cfg")
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Yarık Erlik yenilene kadar kapalı; yenilince han yeniden konuşur ve tahtın ardına yürünür.
func _test_crack() -> void:
	await _open(TAMU)
	var arena: Node = _level.get_node("ErlikArena")
	_check("Erlik yenilmeden yarık kapalı", not arena.get_node("ExitDoor/CollisionShape2D").disabled)
	_game.set_flag(_game.ERLIK)
	_game.set_flag(_game.UNITY)
	await _open(TAMU)
	arena = _level.get_node("ErlikArena")
	await _frames(5)
	_check("Erlik yenilince yarık açık", arena.get_node("ExitDoor/CollisionShape2D").disabled)
	var chain: Node2D = arena.get_node("HanChain")
	_player.respawn(chain.global_position + Vector2(-260, 0))
	await _frames(20)
	_key(KEY_D, true)
	await _until(func() -> bool: return _said() == chain.line, 300)
	_check("zaferden sonra hanın yanından geçen onu yeniden duyuyor", _said() == chain.line)
	_check("otağda zincir çözülmüyor, kökün dibinde çözülür", not chain.can_be_untied())
	await _until(func() -> bool: return _fade.is_busy, 900)
	_check("tahtın ardındaki yarığa yürünüyor", _fade.is_busy)
	await _scene_ready()
	_key(KEY_D, false)
	_check("kökün dibine iniliyor", _level.scene_file_path == KOK)
	await _frames(60)
	_check("yerde duruyor, geri ışınlanmıyor", _player.is_on_floor() and not _fade.is_busy)
	_check("düşman yok", get_nodes_in_group(&"enemies").is_empty())


func _test_autosave() -> void:
	_check("inince kayıt alındı", _save.has_save() and "kokun_dibi" in FileAccess.get_file_as_string(_save.save_path))
	_save.load_game()
	_check("Devam Et kökün dibinden sürüyor", _game.current_level() == KOK)
	_check("son ağaç silinmedi", _game.checkpoint_tree == "tamu_otag")
	_check("Asena sırrını söylüyor", "Atalarını buradan ben çıkarmıştım" in _level.asena.lines[0])


## Hiçbir son yanlışlıkla başlamaz.
func _test_no_accident() -> void:
	await _open(KOK)
	await _stand(_level.stone.position.x - 14)
	await _tap(KEY_E)
	await _frames(30)
	_check("tek basış bir şey başlatmıyor", _level.progress <= 0.0 and _chosen.is_empty())
	_key(KEY_E, true)
	await _frames(165)
	_check("2,75 saniyede daha seçilmedi (%.2f)" % _level.progress, _level.progress > 0.8 and _chosen.is_empty())
	_key(KEY_E, false)
	await _frames(90)
	_check("bırakınca geri alınıyor", _level.progress <= 0.0 and _chosen.is_empty() and _level.stone.position == _level._stone_rest)
	for i in 6: # Vurmak da başlatmaz
		await _tap(KEY_J)
		await _tap(KEY_K)
		await _frames(20)
	await _frames(60)
	_check("taşa vurmak bir şey başlatmıyor", _level.progress <= 0.0 and _chosen.is_empty())
	_key(KEY_E, true) # Başka yerde basılan tuşla taşa yürümek
	_player.respawn(Vector2(_level.stone.position.x - 90, 320))
	await _frames(2)
	_key(KEY_E, false)
	await _frames(2)
	_key(KEY_E, true)
	_key(KEY_D, true)
	await _until(func() -> bool: return _player.position.x > _level.stone.position.x - 14, 120)
	_key(KEY_D, false)
	await _frames(240)
	_check("başka yerde basılan tuş sayılmıyor", _chosen.is_empty())
	_key(KEY_E, false)
	# Tahtın önünde birlik olmadan
	await _stand(_level.throne.position.x)
	_key(KEY_E, true)
	await _frames(240)
	_key(KEY_E, false)
	_check("birlik kapalıyken taht almıyor", _chosen.is_empty() and "Taht boş" in _said())


## Kızıl düğüm eksiği söyler; altısı da tamsa zincir çözülür.
func _test_chain() -> void:
	await _open(KOK)
	await _stand(_level.han.position.x - 40)
	await _spirit(_level.han.position + Vector2(20, -40))
	for i in 6:
		_check("%d. düğüm eksikken uzanılıyor" % (i + 1), _level.han.get_node("Dugum%d" % (i + 1)).can_be_untied())
		_level.han.touch(i)
		_check("han kaçıyor: " + _said(), _said() == load("res://scripts/story/taniklar.gd").LIST[i].han)
	_key(KEY_K, true)
	await _frames(240)
	_key(KEY_K, false)
	_check("eksik varken ip kopmuyor, Asena söylüyor", _chosen.is_empty() and _said() == _level.bond_line and not _level.is_chosen)
	for flag in FLAGS.slice(0, 6):
		_game.set_flag(flag)
	_check("bulunan düğüm çözük, and eksik", not _level.han.get_node("Dugum1").can_be_untied() and _level.han.get_node("Dugum6").can_be_untied())
	_level.han.touch(5)
	_check("beş tanık yetmiyor, and soruluyor", not _level.han.is_free and "Davulun sahibine" in _said())
	_game.set_flag(FLAGS[6])
	_check("hepsi tamken zincire uzanılıyor", _level.han.get_node("Dugum1").can_be_untied())


## Zincir ruhun kendi tuşuyla çözülür, sonra ip basılı tutularak kesilir.
func _test_cut() -> void:
	_save.save_game()
	await _open(KOK)
	var before := FileAccess.get_file_as_string(_save.save_path)
	await _stand(_level.han.position.x - 40)
	await _spirit(_level.han.position + Vector2(-20, -45))
	_key(KEY_K, true)
	await _frames(200)
	_key(KEY_K, false)
	_check("han konuşmadan ip kopmuyor", _chosen.is_empty() and _said() == _level.silent_line)
	await _until(func() -> bool: return not _player.is_spirit_out(), 300) # Tin bitti, ruh döndü
	await _spirit(_level.han.position + Vector2(-20, -45))
	await _tap(KEY_J)
	await _frames(5)
	_check("ruh zinciri çözdü", _level.han.is_free)
	_check("han ilk kez söylüyor", _said() == "Ben verdim.")
	await _until(func() -> bool: return _said() == _level.question_line, 600)
	_check("Erlik soruyor", _said() == _level.question_line)
	_check("boyun damgası taşta", _level.get_node("Damga").visible)
	await _frames(240)
	_check("ipucu gelince ruh çıkabiliyor", _player.tin.can_leave())
	_check("ipucu tuşu söylüyor: " + _said(), "basılı tut" in _said() and "{" not in _said())
	await _until(func() -> bool: return not _player.is_spirit_out(), 300)
	await _spirit(_player.global_position + Vector2(20, -50))
	await _tap(KEY_K)
	await _frames(60)
	_check("tek savuruş ipi kesmiyor", _chosen.is_empty())
	_key(KEY_K, true)
	await _frames(120)
	_key(KEY_K, false)
	await _frames(90)
	_check("iki saniyede bırakınca vazgeçiliyor", _chosen.is_empty() and _level.progress <= 0.0)
	_player.tin.drain(_player.tin.current - 12.0)
	_key(KEY_K, true)
	await _until(func() -> bool: return not _chosen.is_empty(), 200)
	_key(KEY_K, false)
	_check("Kam sonu seçildi", _chosen == [&"kam"])
	_check("alp adını söylüyor", _level.words != null and _level.words.line.text == "Kayın Alp. Ben." and not _level.hud.visible)
	_check("son sahnesinde arayüz gizli", not _level.hud.visible)
	await _until(func() -> bool: return _fade.is_busy, 900)
	_check("beden diz çökmüş kaldı", _player.visual.sprite.animation == &"Spirit")
	await _ended(&"kam", before)


func _test_throne() -> void:
	await _open(KOK)
	var before := FileAccess.get_file_as_string(_save.save_path)
	await _stand(_level.throne.position.x)
	await _tap(KEY_G)
	await _frames(10)
	_check("birlik açıldı", _player.is_united)
	_key(KEY_E, true)
	await _frames(120)
	_check("bozkurt geri çekiliyor", _level.asena.position.x < _level._asena_x - 10.0)
	await _until(func() -> bool: return not _chosen.is_empty(), 120)
	_key(KEY_E, false)
	_check("Han sonu seçildi", _chosen == [&"han"])
	await _until(func() -> bool: return _fade.is_busy, 900)
	await _ended(&"han", before)


## Alp sonu tanık istemez.
func _test_stone() -> void:
	for flag in FLAGS:
		_game.clear_flag(flag)
	await _open(KOK)
	var before := FileAccess.get_file_as_string(_save.save_path)
	await _stand(_level.stone.position.x - 14)
	_key(KEY_E, true)
	await _until(func() -> bool: return not _chosen.is_empty(), 200)
	_key(KEY_E, false)
	_check("Alp sonu tanıksız seçildi", _chosen == [&"alp"])
	await _until(func() -> bool: return _fade.is_busy, 900)
	_check("taş düğümün üstünde", absf(_level.stone.position.x - _level.knot.position.x) < 1.0)
	await _ended(&"alp", before)


## Son gelince kayıt seçimden önceki anda kalır, Devam Et kökün dibine döner.
func _ended(id: StringName, before: String) -> void:
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == SON, 900)
	_check("%s: kapanış sahnesi açıldı" % id, current_scene.scene_file_path == SON and current_scene.ending == id)
	_check("%s: kayıt değişmedi" % id, FileAccess.get_file_as_string(_save.save_path) == before)
	_save.load_game()
	_check("%s: dönüp öbürü denenebilir" % id, _game.current_level() == KOK and not paused)
	await _until(func() -> bool: return not _fade.is_busy, 600)
	current_scene.free()


## Tamu'ya geri dönülür; o zaman oyun yine son ağaçtan sürer.
func _test_leave() -> void:
	await _open(KOK)
	_player.respawn(Vector2(90, 320))
	_key(KEY_A, true)
	await _until(func() -> bool: return _fade.is_busy, 300)
	await _scene_ready()
	_key(KEY_A, false)
	_check("geri çıkılıyor", _level.scene_file_path == TAMU and _player.global_position.x > 2752.0)
	_check("artık son ağaçtan sürüyor", _game.current_level() == TAMU)


func _open(path: String) -> void:
	if is_instance_valid(current_scene):
		current_scene.free()
	if is_instance_valid(_level):
		_level.free()
	_chosen.clear()
	_level = load(path).instantiate()
	root.add_child(_level)
	current_scene = _level
	_player = _level.player
	if _level.has_signal(&"chosen"):
		_level.chosen.connect(func(id: StringName) -> void: _chosen.append(id))
	await _frames(10)


func _stand(x: float) -> void:
	_player.respawn(Vector2(x, 320))
	await _frames(25)


func _spirit(at: Vector2) -> void:
	_player.tin.reset()
	await _tap(KEY_Q)
	await _frames(30)
	_player.spirit.global_position = at
	await _frames(4)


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


func _scene_ready() -> void:
	var deadline := Time.get_ticks_msec() + 60000
	while _fade.is_busy and Time.get_ticks_msec() < deadline:
		await physics_frame
	await _frames(5)
	_level = current_scene
	_player = _level.player


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame
	var deadline := Time.get_ticks_msec() + 20000 # Süren geçiş yüklemeyi gerçek zamanda bekler
	while _fade.is_busy and not condition.call() and Time.get_ticks_msec() < deadline:
		await physics_frame


func _said() -> String:
	return _level.hud.subtitle_label.text if _level.hud.subtitle_label.visible else ""


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
