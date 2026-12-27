extends SceneTree
## Eşya rehberi testi (OT-173): hiçbir şey bilmeyen oyuncu gibi oynar. Yalnızca kutuda yazan tuşa basar; kökler
## davulla açılana, ağır zırhlı alp kıl köprüyü geçecek zırhı giyene kadar kutu onu götürebiliyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_rehber.gd   (sona `-- <klasör>`: kareleri kaydeder)

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const TAMU := "res://scenes/levels/tamu/tamu.tscn"
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"

var _failures := 0
var _shot := 0
var _level: Node
var _player: CharacterBody2D
var _game: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_game = root.get_node("GameManager")
	_game.skip_boss_intros = true

	await _open(OBA)
	var plug: Node2D = _level.get_node("KokTikaci")
	_player.respawn(plug.global_position + Vector2(-60, -2))
	await _frames(40)
	_check("davulsuz gelene davulun nerede olduğu söyleniyor: %s" % _text(), _text().contains("Davul doğuda"))
	await _picture()
	await _frames(480)
	_check("söz sonra çekiliyor", _text().is_empty())

	var drum: Resource = load("res://data/spells/davul.tres")
	for other: String in ["alazlama", "aba_toz"]: # Listede davuldan başka büyü de var, davul seçili başlamıyor
		load("res://data/spells/%s.tres" % other).grant(_player)
		_player.put_spell(load("res://data/spells/%s.tres" % other))
	drum.grant(_player)
	_player.tin.current = 10.0
	var steps := await _obey(func() -> bool: return plug.is_open, 40)
	_check("yalnız kutuyu izleyen oyuncu kökleri açıyor (%s)" % " > ".join(steps), plug.is_open)
	await _frames(30)
	_check("kökler açılınca kutu kalkıyor", _text().is_empty())

	await _open(KURGAN)
	var seal: Node2D = _level.get_node("SealCapstone")
	_player.respawn(Vector2(seal.global_position.x - 20.0, 268))
	await _frames(60)
	_check("demir asa istenen yerde adı ve yeri yazıyor: %s" % _text(), _text().contains("Demir Asa"))
	await _picture()
	seal.needs_item.grant(_player)
	await _frames(30)
	_check("asa varken ruhu çıkarmak söyleniyor: %s" % _text(), _text().contains("ruhunu çıkar"))

	await _open(TAMU)
	call_group(&"enemies", &"queue_free")
	var bridge: Node2D = _level.get_node("KilKopru1")
	var heavy: Resource = load("res://data/armors/kuyak.tres")
	_game.set_flag(heavy.save_flag())
	_player.wear(heavy)
	_player.respawn(bridge.global_position + Vector2(-bridge.length * 0.5 - 40.0, -2))
	await _frames(40)
	steps = await _obey(func() -> bool: return bridge.carries(_player) and not _level.heybe.visible, 20)
	_check("ağır zırhlı alp hafif zırhı giyiyor (%s)" % " > ".join(steps), bridge.carries(_player))
	await _frames(20)
	_check("ardından nasıl geçileceği yazıyor: %s" % _text(), _text().contains("yavaş yürü"))

	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Kutudaki tuşa basar; söylenen adımların listesini döndürür.
func _obey(done: Callable, most: int) -> PackedStringArray:
	var steps := PackedStringArray()
	for i in most:
		await _frames(14)
		if done.call():
			break
		var line := _text()
		if line.is_empty():
			continue
		if steps.is_empty() or steps[-1] != line:
			steps.append(line)
			await _picture()
		var key := line.get_slice(":", 0)
		if line.contains("Tin yetmiyor"):
			await _until(func() -> bool: return _text() != line, 2400)
		elif line.contains("basılı tut"):
			Input.action_press(&"spell")
			await _until(done, 200)
			Input.action_release(&"spell")
		elif line.contains("Yuvalar dolu") or key == "Enter":
			_key(KEY_ENTER)
		elif key == "Esc":
			_key(KEY_ESCAPE)
		elif key == "Q / E":
			_key(KEY_E)
		elif key == "W / S":
			_key(KEY_S if _level.heybe.index < _level.heybe.items.size() - 1 else KEY_W)
		elif line.contains("Heybe'yi aç"):
			_key(KEY_I)
		elif key == UI_KEYS.call(&"switch_spell"):
			await _tap(&"switch_spell")
	return steps


var UI_KEYS := func(action: StringName) -> String: return root.get_node("UI").key(action)


func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(3)
	Input.action_release(action)
	await _frames(3)


func _text() -> String:
	return _level.guide._shown


func _picture() -> void:
	if OS.get_cmdline_user_args().is_empty():
		return
	await _frames(14)
	_shot += 1
	root.get_texture().get_image().save_png("%s/%02d.png" % [OS.get_cmdline_user_args()[0], _shot])


func _open(path: String) -> void:
	change_scene_to_file(path)
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == path, 600)
	_level = current_scene
	_player = _level.player
	await _frames(30)
	await _until(func() -> bool: return _level.hud.visible and not _player.input_locked and not _level.hud.title_label.visible, 900)


func _until(done: Callable, most: int) -> void:
	for i in most:
		if done.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(what: String, ok: bool) -> void:
	print("[%s] %s" % ["OK" if ok else "HATA", what])
	_failures += 0 if ok else 1
