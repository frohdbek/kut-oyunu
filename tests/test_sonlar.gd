extends SceneTree
## Üç sonun kapanışı (MD-35): her biri baştan sona akar, kayda dokunmaz, görülen son işaretlenir ve atlanır,
## döküm kökün dibine ya da ana menüye döner.

const SON := "res://scenes/ui/son_sahnesi.tscn"
const KOK := "res://scenes/levels/kok/kokun_dibi.tscn"
const MENU := "res://scenes/ui/main_menu.tscn"

var _failures := 0
var _game: Node
var _save: Node
var _ui: Node
var _fade: Node
var _scene: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_ui = root.get_node("UI")
	_fade = root.get_node("ScreenFade")
	_save.save_path = "user://test_sonlar.json"
	_ui.settings_path = "user://test_sonlar.cfg"
	_ui.endings_seen = PackedStringArray()
	_ui.intro_seen = true
	_save.delete_save()
	_save.load_game()
	await process_frame
	_game.leave_giris()
	_game.set_flag(_game.ERLIK)
	_game.resume_level = KOK
	_save.save_game()

	change_scene_to_file(MENU)
	await _frames(10)
	_check("hiç son görülmediyse menüde damga yok", not current_scene.get_node("UI/Damgalar").visible)
	await _play(&"alp", ["Borç gömülmez. Bekler."])
	await _to("BackButton", KOK)
	_check("dökümden kökün dibine dönülüyor", current_scene.scene_file_path == KOK)
	await _play(&"kam", ["Ben ödedim. Kalan sizindir."])
	await _play(&"han", ["Bana verileni aldım."])
	_check("üç son da görüldü", _ui.endings_seen.size() == 3 and "3 / 4" in _scene.get_node("%Seen").text)
	await _to("MenuButton", MENU)
	_check("ana menüye dönülüyor, üç damga duruyor", current_scene.scene_file_path == MENU and current_scene.get_node("UI/Damgalar").visible)
	_check("Devam Et kökün dibinden sürer", _save.has_save() and _game.current_level() == KOK)

	# Görülen son atlanır
	await _open(&"kam")
	_check("görülmüş sonda atlama ipucu var", _scene.hint_label.visible and "{" not in _scene.hint_label.text)
	await _frames(60)
	_enter()
	await _frames(130)
	_check("görülmüş son atlandı", _scene.is_over and _scene.panel.visible)
	await _frames(1500)
	_check("atlanan sahne arkadan sürüp dökümü bozmuyor", _scene.panel.visible and _scene.get_node("%Seen").text.ends_with("3 / 4") and _scene.get_node("%Tally").text.count("Yenilenler") == 1)

	_save.delete_save()
	DirAccess.remove_absolute("user://test_sonlar.cfg")
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Sonu baştan sona izler: söylenen sözler, atlanamaması ve dökümü.
func _play(id: StringName, expected: Array) -> void:
	var before := FileAccess.get_file_as_string(_save.save_path)
	await _open(id)
	_check("%s: ilk kez atlanamaz" % id, not _scene.was_seen and not _scene.hint_label.visible)
	_enter()
	await _frames(10)
	_check("%s: tuş sahneyi kesmiyor" % id, not _scene.is_over)
	var said: Array[String] = []
	var child_with_line := false
	var child_seen := false
	var alp_seen := false
	var missing := 0
	for i in 3600:
		await physics_frame
		var text: String = _scene.line_label.text
		var is_shown: bool = _scene.line_panel.modulate.a > 0.05
		if is_shown and text != "" and text not in said:
			said.append(text)
		for image in _scene.stage.find_children("*", "Sprite2D", true, false):
			missing += int(image.texture == null)
		for figure in _scene.stage.find_children("*", "AnimatedSprite2D", true, false):
			var path: String = figure.sprite_frames.resource_path
			child_seen = child_seen or "cocuk" in path
			child_with_line = child_with_line or ("cocuk" in path and is_shown)
			missing += int(figure.sprite_frames == null)
			alp_seen = alp_seen or path.ends_with("/alp_uzun_frames.tres")
		if _scene.panel.visible:
			break
	_check("%s: söz %s" % [id, said], said == expected)
	_check("%s: hiçbir çizim eksik değil" % id, missing == 0)
	_check("%s: döküm açıldı" % id, _scene.panel.visible)
	_check("%s: son işaretlendi" % id, String(id) in _ui.endings_seen)
	_check("%s: kayıt değişmedi" % id, before != "" and FileAccess.get_file_as_string(_save.save_path) == before)
	var box: Control = _scene.panel.get_node("Panel")
	await _frames(30)
	_check("%s: döküm ekrana sığıyor (%d)" % [id, box.size.y], box.size.y <= 262.0)
	if id == &"kam":
		_check("kam: çocuk sözsüz karede, alp görünmüyor", child_seen and not child_with_line and not alp_seen)
	elif id == &"han":
		_check("han: tahtta alp var", alp_seen)


func _open(id: StringName) -> void:
	load("res://scenes/ui/son_sahnesi.gd").set("ending", id)
	change_scene_to_file(SON)
	await _frames(3)
	_scene = current_scene


func _to(button: String, path: String) -> void:
	_scene.get_node("%" + button).pressed.emit()
	var deadline := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < deadline and (current_scene == null or current_scene.scene_file_path != path or _fade.is_busy):
		await process_frame
	await _frames(5)


func _enter() -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_ENTER
		event.keycode = KEY_ENTER
		event.pressed = pressed
		Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
