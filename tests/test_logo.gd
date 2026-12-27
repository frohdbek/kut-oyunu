extends SceneTree
## Stüdyo logosu testi: kendiliğinden menüye geçer, süresi tutar; tuş, fare ve gamepad geçer; geçen tuş menüde bir şey seçmez.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_logo.gd

const LOGO := "res://scenes/ui/studio_logo.tscn"
const MENU := "res://scenes/ui/main_menu.tscn"

var _failures := 0
var _save: Node
var _fade: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	_save = root.get_node("SaveManager")
	_fade = root.get_node("ScreenFade")
	_save.save_path = "user://test_logo.json"
	_save.delete_save()
	_check("oyunun adı değişmedi (kayıt yolu ona bağlı)", ProjectSettings.get_setting("application/config/name") == "KUT")
	var aspect := [root.content_scale_aspect, root.content_scale_stretch]
	await _open()
	var logo: TextureRect = current_scene.logo
	_check("logo görünmeden başlıyor", logo.modulate.a < 0.05)
	var full := 0
	var frames := 0
	while current_scene != null and current_scene.scene_file_path == LOGO and frames < 600:
		await process_frame
		frames += 1
		if is_instance_valid(logo) and logo.modulate.a > 0.99 and not _fade.is_busy:
			full += 1
	_check("logo iki saniye tam duruyor (%.2f sn)" % (full / 60.0), absf(full / 60.0 - 2.0) < 0.2)
	await _menu("kendiliğinden")
	_check("menüde pencerenin oranı ve ölçeği eski hâlinde", [root.content_scale_aspect, root.content_scale_stretch] == aspect)

	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.physical_keycode = KEY_ENTER
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_A
	for skip: Array in [["Enter", key], ["fare", click], ["gamepad A", pad]]:
		await _open()
		await _frames(40)
		await _press(skip[1])
		_check("%s logoyu hemen geçiyor" % skip[0], current_scene.is_done)
		await _menu(skip[0])
		await _frames(30)
		_check("%s menüde bir şey seçmedi" % skip[0], current_scene.main_buttons.visible and not _fade.is_busy)

	change_scene_to_file(LOGO)
	await scene_changed
	key.pressed = true
	Input.parse_input_event(key.duplicate())
	await _frames(20)
	_check("yüklenirken basılan tuş logoyu geçmiyor", current_scene.scene_file_path == LOGO and not current_scene.is_done)

	_save.load_game()
	_save.save_travel("res://scenes/levels/oba/yagmalanmis_oba.tscn")
	await _open()
	_check("yarım kalan yolculukta logo beklenmiyor", current_scene == null or current_scene.scene_file_path != LOGO or current_scene.is_done)
	for i in 600:
		await process_frame
		if current_scene != null and "player" in current_scene and not _fade.is_busy:
			break
	_check("yarım kalan yolculuk sürüyor", current_scene != null and "player" in current_scene)
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	change_scene_to_file(LOGO)
	await scene_changed
	await _frames(2)


func _menu(how: String) -> void:
	for i in 300:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == MENU and not _fade.is_busy:
			break
	_check("%s: ana menü açılıyor" % how, current_scene != null and current_scene.scene_file_path == MENU)


func _press(event: InputEvent) -> void:
	for pressed: bool in [true, false]:
		event = event.duplicate()
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(2)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
