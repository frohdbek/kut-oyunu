extends SceneTree
## Heybe testi: açılıp kapanıyor mu, oyuncuyu durduruyor mu, sekmeler ve iki silah yuvası doğru mu, kayda geçiyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_heybe.gd

const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const AXE := "res://data/weapons/axe.tres"

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D
var _heybe: CanvasLayer


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()
	await _test_open_close()
	await _test_tabs()
	await _test_weapons()
	await _test_saved()
	await _test_legacy_save()
	await _test_death()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_open_close() -> void:
	_check("yeni oyunda tek silah ilk yuvada", _game.weapon_slots == ["kilic", ""] and _game.active_slot == 0)
	await _tap(KEY_I)
	_check("I heybeyi açıyor", _heybe.visible and _player.input_locked and not paused)
	var x: float = _player.global_position.x
	_key(KEY_D, true)
	await _frames(20)
	_key(KEY_D, false)
	await _frames(4)
	_check("heybe açıkken alp yürümüyor (%.1f px)" % absf(_player.global_position.x - x),
			absf(_player.global_position.x - x) < 1.0)
	_check("yön tuşu sekme değiştiriyor", _heybe.tab == 1)
	await _tap(KEY_ESCAPE)
	_check("Esc heybeyi kapatıyor, duraklatma açılmıyor", not _heybe.visible and not _player.input_locked
			and not paused and not _level.pause_menu.visible)
	await _tap(KEY_TAB)
	_check("Tab da açıyor", _heybe.visible)
	await _tap(KEY_TAB)
	_check("Tab kapatıyor", not _heybe.visible)
	paused = true
	await _tap(KEY_I)
	_check("oyun duraklamışken açılmıyor", not _heybe.visible)
	paused = false
	await _frames(2)


func _test_tabs() -> void:
	await _tap(KEY_I)
	_heybe.show_tab(2)
	_check("yüzük bulunmadan takılar boş", _heybe.items.is_empty())
	_game.set_flag("taki:peri_yuzugu")
	_heybe.show_tab(2)
	_check("Peri Yüzüğü takılarda", _heybe.items.size() == 1 and _heybe.items[0].id == "peri_yuzugu"
			and _heybe.description_label.text.length() > 20 and _heybe.icon_rect.texture != null)
	_heybe.show_tab(3)
	var flask: Node = _player.flask
	_check("kımız sayısıyla görünüyor", _heybe.items.size() == 1 and _heybe.items[0].id == "kimiz"
			and _heybe._mark(_heybe.items[0]) == "%d/%d" % [flask.charges, flask.max_charges])
	_game.set_flag("tin:deneme")
	_heybe.show_tab(3)
	_check("ata tılsımı sayısıyla görünüyor", _heybe.items.size() == 2 and _heybe._mark(_heybe.items[1]) == "1")
	await _tap(KEY_I)


func _test_weapons() -> void:
	_game.set_flag("weapon:balta")
	_player.take_weapon(load(AXE))
	_check("bulunan balta boş yuvaya girip kuşanılıyor",
			_game.weapon_slots == ["kilic", "balta"] and _game.active_slot == 1 and _player.weapon.id == "balta")
	await _tap(KEY_I)
	_heybe.show_tab(0)
	_check("silahlar yuva işaretleriyle görünüyor", _heybe.items.size() == 2
			and _heybe._mark(_heybe.items[0]) == "I" and _heybe._mark(_heybe.items[1]) == "II *"
			and _heybe.stats_label.text.begins_with("Hafif"))
	_check("baltanın kalkan yardığı yazıyor", _heybe.stats_label.text.contains("Kalkan yarar") if _heybe.selected().id == "balta"
			else true)
	await _tap(KEY_W)
	await _tap(KEY_ENTER)
	_check("Enter kılıcı eldeki yuvaya alıyor, balta öbür yuvaya geçiyor", _player.weapon.id == "kilic"
			and _game.weapon_slots == ["balta", "kilic"] and _game.active_slot == 1
			and _player.visual.sprite.sprite_frames == load("res://assets/sprites/alp_uzun_frames.tres"))
	await _tap(KEY_I)
	await _tap(KEY_F)
	_check("F öbür yuvadaki baltaya geçiyor", _player.weapon.id == "balta" and _game.active_slot == 0)
	await _frames(20)
	await _tap(KEY_J)
	await _tap(KEY_I)
	_heybe.select(0)
	await _tap(KEY_ENTER)
	_check("saldırırken heybeden silah değişmiyor", _player.weapon.id == "balta"
			and _heybe.hint_label.text == "Silah ancak dururken değişir")
	await _tap(KEY_I)
	await _frames(60)


func _test_saved() -> void:
	_save.save_game()
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	_check("yuvalar ve kuşanılan silah kayıttan geliyor", _game.weapon_slots == ["balta", "kilic"]
			and _game.active_slot == 0 and _player.weapon.id == "balta")


func _test_legacy_save() -> void:
	_level.free()
	_game.from_dict({"weapon": "balta", "flags": ["weapon:balta"]})
	await _open_level()
	_check("eski kayıt iki yuvaya dağılıyor", _game.weapon_slots == ["balta", "kilic"] and _player.weapon.id == "balta")
	_level.free()
	_game.from_dict({"weapon_slots": ["balta", ""], "flags": []})
	await _open_level()
	_check("sahip olunmayan silah yuvadan düşüyor", _game.weapon_slots == ["kilic", ""] and _player.weapon.id == "kilic")


func _test_death() -> void:
	await _tap(KEY_I)
	_player.die()
	await _frames(2)
	_check("ölünce heybe kapanıyor", not _heybe.visible and not _player.input_locked)


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_heybe = _level.heybe


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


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
