extends SceneTree
## Menü testi: ana menü, duraklatma, ölüm ekranı ve aralarındaki geçişler gerçek tuşlarla denenir.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_menus.gd

const MENU := "res://scenes/ui/main_menu.tscn"
const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const INTRO := "res://scenes/ui/intro.tscn"

var _failures := 0
var _game: Node
var _save: Node
var _fade: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_fade = root.get_node("ScreenFade")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()

	_check("oyun stüdyo logosuyla açılıyor", ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/ui/studio_logo.tscn")
	_fade.change_scene(MENU)
	await _scene_ready()
	await _test_first_launch()
	await _test_keys()
	await _test_pause()
	await _test_rest_menu()
	await _test_death_screen()
	await _test_return_to_menu()
	await _test_continue()
	await _test_window_close()
	await _test_new_game_confirm()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_first_launch() -> void:
	_check("kayıt yokken Devam Et gizli, Yeni Oyun seçili", not current_scene.continue_button.visible
			and current_scene.new_game_button.has_focus())
	await _tap(KEY_S)
	_check("S ile Ayarlar'a iniliyor", current_scene.settings_button.has_focus())
	await _tap(KEY_S)
	_check("S ile Çıkış'a iniliyor", current_scene.quit_button.has_focus())
	await _tap(KEY_W)
	await _tap(KEY_ENTER)
	var settings: CanvasLayer = current_scene.settings_menu
	_check("Ayarlar açılıyor, ilk ayar seçili", settings.visible and not current_scene.main_buttons.visible
			and current_scene.get_viewport().gui_get_focus_owner() is HSlider)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	_check("RB ile Kontroller sekmesine geçiliyor", settings.page == 2 and settings.pages[2].visible
			and not settings.pages[0].visible)
	await _tap(KEY_Q)
	_check("Q ile geri, Görüntü sekmesi", settings.page == 1 and settings.effects_button.has_focus())
	await _pad(JOY_BUTTON_B)
	_check("B ayarları kapatıyor, Ayarlar seçili", not settings.visible and current_scene.main_buttons.visible
			and current_scene.settings_button.has_focus())
	await _tap(KEY_W)
	await _tap(KEY_ENTER)
	_check("Yeni Oyun zorluğu soruyor, Orta seçili", current_scene.difficulty_buttons[1].has_focus())
	await _tap(KEY_ESCAPE)
	_check("Esc ana menüye dönüyor", current_scene.main_buttons.visible and not current_scene.difficulty_panel.visible)
	await _tap(KEY_ENTER)
	await _tap(KEY_ENTER)
	await _scene_ready()
	_check("Orta geçerli", _game.difficulty == 1)
	_check("ilk Yeni Oyun açılış sahnesini oynatıyor", current_scene.scene_file_path == INTRO)
	await _frames(400)
	_check("açılış kareleri ilerliyor", current_scene.shot_index >= 1 and not current_scene.is_done)
	await _tap(KEY_ESCAPE)
	await _scene_ready()
	_check("tek tuşla atlanıyor, ilk bölge açılıyor", current_scene.scene_file_path == root.get_node("GameManager").START_LEVEL and not paused)
	root.get_node("GameManager").leave_giris()
	change_scene_to_file(OBA)
	await _scene_ready()


func _test_pause() -> void:
	var player: CharacterBody2D = current_scene.player
	var menu: CanvasLayer = current_scene.pause_menu
	await _frames(30)
	await _tap(KEY_ESCAPE)
	_check("Esc duraklatıyor", paused and menu.visible and menu.resume_button.has_focus())
	var x := player.position.x
	_key(KEY_D, true)
	await _frames(20)
	_key(KEY_D, false)
	_check("duraklatınca oyuncu kıpırdamıyor", player.position.x == x)
	await _tap(KEY_ESCAPE)
	_check("Esc devam ettiriyor", not paused and not menu.visible)
	await _tap(KEY_ESCAPE)
	await _tap(KEY_SPACE)
	await _frames(5)
	_check("Devam Et tuşu oyuncuyu zıplatmıyor", not paused and player.is_on_floor())
	await _pad(JOY_BUTTON_START)
	_check("gamepad Start duraklatıyor", paused and menu.visible)
	await _pad(JOY_BUTTON_B)
	await _frames(5)
	_check("gamepad B kapatıyor, takla attırmıyor", not paused
			and player.state_machine.current.name == &"Idle")


func _test_rest_menu() -> void:
	current_scene.rest(current_scene.get_node("TreeEntrance"))
	await _pad(JOY_BUTTON_START)
	_check("ağaç menüsündeyken duraklatma açılmıyor", current_scene.rest_menu.visible
			and not current_scene.pause_menu.visible)
	await _tap(KEY_ESCAPE)
	_check("Esc yalnızca ağaç menüsünü kapatıyor", not paused and not current_scene.rest_menu.visible
			and not current_scene.pause_menu.visible)
	await _pad(JOY_BUTTON_START)
	await _pad(JOY_BUTTON_A)
	await _frames(5)
	_check("gamepad A düğmeye basıyor, zıplatmıyor", not paused and current_scene.player.is_on_floor())
	current_scene.rest(current_scene.get_node("TreeEntrance"))
	await _pad(JOY_BUTTON_B)
	await _frames(5)
	_check("gamepad B ağaç menüsünü kapatıyor, takla attırmıyor", not paused
			and current_scene.player.state_machine.current.name == &"Idle")


func _test_death_screen() -> void:
	var screen: CanvasLayer = current_scene.death_screen
	var player: CharacterBody2D = current_scene.player
	_check("ölüm ekranı baştan gizli", not screen.visible)
	player.die()
	await _frames(60)
	_check("ölünce KUTUN SAVRULDU", screen.visible and screen.message.text == "Kutun Savruldu"
			and screen.message.modulate.a > 0.9 and player.is_dead())
	await _tap(KEY_ESCAPE)
	await _frames(240)
	_check("ölüm ekranı duraklatılabiliyor", paused and player.is_dead())
	await _tap(KEY_ESCAPE)
	var darkness := 0.0
	for i in 240:
		if not player.is_dead():
			break
		darkness = screen.dim.modulate.a
		await physics_frame
	_check("diriliş karanlıkta oluyor (%.2f)" % darkness, not player.is_dead() and darkness > 0.9)
	player.die()
	await _frames(60)
	_check("peş peşe ölümde ekran kalıyor", screen.visible and screen.message.modulate.a > 0.9)
	await _frames(160)
	_check("dirilince ekran açılıyor", not screen.visible and not player.is_dead())


func _test_return_to_menu() -> void:
	_game.add_kut(75)
	current_scene.player.respawn(Vector2(1500.0, 320.0))
	await _tap(KEY_ESCAPE)
	for i in 4: # Harita, Ayarlar ve Zorluk geçilir.
		await _tap(KEY_S)
	await _tap(KEY_ENTER)
	await _tap(KEY_ESCAPE)
	_check("kararırken menü kapanmıyor", paused and _fade.is_busy)
	await _scene_ready()
	_check("ana menüye dönülüyor", current_scene.scene_file_path == MENU and not paused)
	_check("kayıt varken Devam Et seçili", current_scene.continue_button.visible
			and current_scene.continue_button.has_focus())


func _test_continue() -> void:
	_game.new_game()
	await _tap(KEY_ENTER)
	await _scene_ready()
	var tree: Node2D = current_scene.get_node("TreeEntrance")
	_check("Devam Et son ağaçta, Kut ile başlatıyor", _game.kut == 75
			and current_scene.player.position.distance_to(tree.position) < 4.0)


func _test_window_close() -> void:
	_game.add_kut(5)
	current_scene.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	_game.new_game()
	_save.load_game()
	_check("pencere kapanınca Kut kaydediliyor", _game.kut == 80)


## Açılış her yeni oyunda oynar (OT-198); tek basış geçer.
func _skip_intro() -> void:
	_check("yeni oyun açılışla başlıyor", current_scene.scene_file_path.ends_with("intro.tscn"))
	await _tap(KEY_ENTER)
	await _scene_ready()


func _test_new_game_confirm() -> void:
	_fade.change_scene(MENU)
	await _scene_ready()
	await _tap(KEY_S)
	await _tap(KEY_ENTER)
	_check("Yeni Oyun önce soruyor, Vazgeç seçili", current_scene.confirm_panel.visible
			and current_scene.cancel_button.has_focus() and _save.has_save())
	await _tap(KEY_ESCAPE)
	_check("Esc vazgeçiyor, kayıt duruyor", not current_scene.confirm_panel.visible
			and current_scene.main_buttons.visible and _save.has_save())
	await _tap(KEY_S)
	await _tap(KEY_ENTER)
	await _tap(KEY_S)
	await _tap(KEY_ENTER)
	_check("ardından zorluk soruluyor, Orta seçili", current_scene.difficulty_panel.visible and current_scene.difficulty_buttons[1].has_focus())
	await _tap(KEY_W)
	await _tap(KEY_ENTER)
	await _scene_ready()
	await _skip_intro()
	_check("seçilen zorluk geçerli", _game.difficulty == 0)
	_check("onaylayınca sıfırdan başlıyor", current_scene.scene_file_path == _game.START_LEVEL and _game.kut == 0
			and _game.checkpoint_tree.is_empty() and not _save.has_save())
	# Girişi bitirmiş oyuncuya atlaması sorulur
	root.get_node("UI").giris_seen = true
	_fade.change_scene(MENU)
	await _scene_ready()
	current_scene.new_game_button.pressed.emit()
	await _frames(5)
	_check("giriş görüldüyse atlama soruluyor", current_scene.confirm_panel.visible and current_scene.confirm_button.text == "Girişi Atla")
	current_scene.confirm_button.pressed.emit()
	await _frames(5)
	current_scene.difficulty_buttons[2].pressed.emit()
	await _scene_ready()
	await _skip_intro()
	_check("atlayan Oba'da başlıyor", current_scene.scene_file_path == OBA and _game.has_flag("at:boz_at"))


func _scene_ready() -> void:
	await _frames(2)
	var deadline := Time.get_ticks_msec() + 60000 # Yükleme gerçek saniyeyle sürer, kareyle değil
	while _fade.is_busy and Time.get_ticks_msec() < deadline:
		await physics_frame
	await _frames(3)


## Tuş atama: klavye ve gamepad ayrı, çakışan tuş yer değiştirir, dosyaya yazılır, yazılar değişir.
func _test_keys() -> void:
	var keys: Node = root.get_node("Keys")
	var ui: Node = root.get_node("UI")
	keys.settings_path = "user://test_keys.cfg"
	keys.reset()
	var menu: CanvasLayer = load("res://scenes/ui/settings_menu.tscn").instantiate()
	root.add_child(menu)
	menu.open()
	menu.show_page(2)
	await _frames(4)
	var jump: Button
	for button: Button in menu._key_buttons():
		if button.get_meta(&"action") == "jump" and button.get_meta(&"device") == 0:
			jump = button
	_check("Kontroller'de her eylemin iki tuşu var", menu._key_buttons().size() == keys.ACTIONS.size() * 2 and jump.text == "Space")
	jump.grab_focus()
	await _tap(KEY_ENTER)
	_check("Enter yeni tuşu bekletiyor", menu.is_waiting())
	await _tap(KEY_J)
	_check("yeni tuş atanıyor", not menu.is_waiting() and keys.label("jump") == "J" and jump.text == "J")
	_check("çakışan eylem eski tuşu alıyor", keys.label("light_attack") == "Space")
	_check("gamepad ataması ayrı kalıyor", keys.label("jump", 1) == "A" and keys.label("light_attack", 1) == "X")
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_RIGHT_STICK
	keys.bind("unity", 1, pad)
	_check("gamepad tuşu atanıyor", keys.label("unity", 1) == "Sağ çubuğa bas" and keys.label("map", 1) == "Sol çubuğa bas")
	_check("yazıdaki tuş adı değişiyor", ui.fill("{light_attack}: Vur").ends_with(": Vur") and keys.fill("{light_attack}: Vur") == "Space: Vur")
	keys.load_settings()
	_check("atamalar dosyadan okunuyor", keys.label("jump") == "J" and keys.label("unity", 1) == "Sağ çubuğa bas")
	await _tap(KEY_ENTER)
	await _tap(KEY_ESCAPE)
	_check("Esc vazgeçiyor, menü açık kalıyor", not menu.is_waiting() and menu.visible and keys.label("jump") == "J")
	menu.reset_button.pressed.emit()
	_check("varsayılana dönüyor", keys.label("jump") == "Space" and keys.label("map", 1) == "Sağ çubuğa bas")
	menu.free()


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


func _pad(button: JoyButton) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(3)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
