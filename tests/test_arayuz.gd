extends SceneTree
## Arayüz testi: çizimler ve tema uyuşuyor mu, paneller efekt düzeyine göre açılıyor mu, ipuçları cihaza göre değişiyor mu,
## açılış sahnesi bir kez mi gösteriliyor, ayarlar saklanıyor mu, eski ayar dosyası ve eski kayıt bozulmadan açılıyor mu,
## Heybe sekmeleri Q / E ve LB / RB ile geziliyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_arayuz.gd

const BUILD_UI := "res://tools/ui/build_ui.gd"
const THEME := "res://assets/ui_theme.tres"
const FRAMES := "res://assets/ui/frames/"
const INTRO := "res://scenes/ui/intro.tscn"
const MENU := "res://scenes/ui/main_menu.tscn"
const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"

var _failures := 0
var _ui: Node
var _graphics: Node
var _audio: Node
var _save: Node
var _game: Node
var _fade: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	_ui = root.get_node("UI")
	_graphics = root.get_node("GraphicsSettings")
	_audio = root.get_node("AudioManager")
	_save = root.get_node("SaveManager")
	_game = root.get_node("GameManager")
	_fade = root.get_node("ScreenFade")
	_save.save_path = "user://test_save.json"
	for node: Node in [_ui, _graphics, _audio]:
		node.settings_path = "user://test_settings.cfg"
	SafeConfig.erase("user://test_settings.cfg")
	_test_frames()
	await _test_pop_in()
	await _test_hints()
	_test_settings_file()
	await _test_intro()
	await _test_legacy_save()
	await _test_heybe_tabs()
	_save.delete_save()
	SafeConfig.erase("user://test_settings.cfg")
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Her dokuz dilimli çizim var ve temadaki kenar payı çizimdekiyle aynı.
func _test_frames() -> void:
	var margins: Dictionary = load(BUILD_UI).get_script_constant_map()["MARGINS"]
	var missing: Array[String] = []
	for id: String in margins:
		if not ResourceLoader.exists(FRAMES + id + ".png"):
			missing.append(id)
	_check("bütün çerçeve çizimleri üretilmiş %s" % [missing], missing.is_empty())
	var theme: Theme = load(THEME)
	var wrong: Array[String] = []
	for pair: Array in [["panel", &"panel", &"PanelContainer"], ["inset", &"panel", &"InsetPanel"],
			["strip", &"panel", &"StripPanel"], ["button", &"normal", &"Button"], ["button_focus", &"focus", &"Button"],
			["button_disabled", &"disabled", &"Button"], ["tab", &"normal", &"TabButton"],
			["tab_focus", &"pressed", &"TabButton"], ["slider", &"slider", &"HSlider"]]:
		var box := theme.get_stylebox(pair[1], pair[2]) as StyleBoxTexture
		var expected: Array = margins[pair[0]]
		var actual := [roundi(box.texture_margin_left), roundi(box.texture_margin_top),
				roundi(box.texture_margin_right), roundi(box.texture_margin_bottom)] if box != null else []
		if box == null or actual != expected or box.texture.resource_path != FRAMES + pair[0] + ".png":
			wrong.append(pair[0])
	_check("temadaki kenar payları çizimlerle uyuşuyor %s" % [wrong], wrong.is_empty())
	_check("tema proje geneline bağlı", ProjectSettings.get_setting("gui/theme/custom") == THEME)
	var logo: Texture2D = load(FRAMES + "logo.png")
	_check("logo 480×270 ekrana sığıyor", logo.get_width() <= 240 and logo.get_height() <= 90)


func _test_pop_in() -> void:
	var box := Control.new()
	root.add_child(box)
	_graphics.effects = 2
	_ui.pop_in(box)
	_check("yüksek efektte panel saydam ve aşağıda başlıyor", box.modulate.a < 0.1 and box.position.y > 0.0)
	await _frames(30)
	_check("kısa sürede yerine oturuyor", is_equal_approx(box.modulate.a, 1.0) and is_zero_approx(box.position.y))
	_graphics.effects = 0
	_ui.pop_in(box)
	_check("düşük efektte anında açılıyor", is_equal_approx(box.modulate.a, 1.0) and is_zero_approx(box.position.y))
	_graphics.effects = 2
	box.queue_free()


func _test_hints() -> void:
	await _tap(KEY_A)
	_check("klavyede ipucu tuş adıyla", _ui.hint([["accept", "seç"]]) == "Enter  seç")
	await _pad(JOY_BUTTON_A)
	_check("gamepad kullanılınca ipucu düğme adıyla", _ui.device == 1 and _ui.hint([["back", "geri"]]) == "B  geri")
	await _tap(KEY_A)
	_check("klavyeye dönülünce ipucu da dönüyor", _ui.device == 0)


func _test_settings_file() -> void:
	# Eski ayar dosyası: yalnızca müzik, sesler ve efekt düzeyi.
	var old := ConfigFile.new()
	old.set_value("audio", "Music", 0.6)
	old.set_value("audio", "Sound", 0.7)
	old.set_value("graphics", "effects", 1)
	old.save("user://test_settings.cfg")
	_graphics.load_settings()
	_audio.load_settings()
	_ui.load_settings()
	_check("eski ayar dosyası açılıyor, yeni ayarlar varsayılanda", _graphics.effects == 1
			and is_equal_approx(_graphics.shake, 1.0) and not _graphics.fullscreen
			and absf(_audio.get_volume(&"Music") - 0.6) < 0.01)
	_graphics.shake = 0.3
	_graphics.save_settings()
	_audio.set_volume(&"Ambience", 0.4)
	_audio.save_settings()
	_graphics.shake = 1.0
	_audio.set_volume(&"Ambience", 1.0)
	_graphics.load_settings()
	_audio.load_settings()
	_check("sarsıntı ve ortam gürlüğü saklanıyor", is_equal_approx(_graphics.shake, 0.3)
			and absf(_audio.get_volume(&"Ambience") - 0.4) < 0.01)
	_check("sarsıntı ayarı oyun hissine geçiyor", is_equal_approx(root.get_node("GameFeel").shake_strength, 0.3))
	_graphics.shake = 1.0
	_graphics.save_settings()
	_audio.set_volume(&"Ambience", 1.0)
	_audio.set_volume(&"Music", 1.0)
	_audio.save_settings()


func _test_intro() -> void:
	_save.delete_save()
	_game.new_game()
	_fade.change_scene(INTRO)
	await _scene_ready()
	var intro: Node = current_scene
	_check("açılış ilk kareyle başlıyor, dallarda kut yok", intro.shot_index == 0 and not intro.is_done and intro._kut(0).z < 0.1)
	await _frames(int(intro._length * 60.0) - 40)
	_check("kutların hepsi doğdu", range(intro.TIPS.size()).all(func(i: int) -> bool: return intro._kut(i).z > 0.95))
	await _frames(60)
	await _frames(int((intro._length - intro._elapsed) * 60.0) - 50)
	_check("kamera köke indi, dallardaki kutlar düştü, kök çürüyor", intro.shot_index == 1 and intro.view > intro.GROUND and range(intro.TIPS.size()).all(func(i: int) -> bool: return intro._kut(i).y > intro.GROUND)
			and intro.roots.material.get_shader_parameter(&"rot") > 0.8)
	_graphics.effects = 0
	await _frames(3)
	_check("kareler kendiliğinden ilerliyor", intro.shot_index == 1)
	_check("düşük efektte kamera kaymıyor", intro.view == intro.SHOTS[1].to and intro.line_panel.modulate.a == 1.0)
	_graphics.effects = 2
	await _pad(JOY_BUTTON_A)
	await _scene_ready()
	_check("gamepad A atlıyor, ilk bölge açılıyor", current_scene.scene_file_path == _game.START_LEVEL)


## Arayüz değişikliğinden önceki biçimdeki kayıt Devam Et ile açılıyor.
func _test_legacy_save() -> void:
	var file := FileAccess.open(_save.save_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({
		"version": 1, "kut": 42, "checkpoint_level": LEVEL, "checkpoint_tree": "TreeEntrance",
		"levels": {}, "flags": ["gate:oba_shortcut"],
	}))
	file.close()
	_fade.change_scene(MENU)
	await _scene_ready()
	_check("eski kayıtla Devam Et görünüyor ve seçili", current_scene.continue_button.visible
			and current_scene.continue_button.has_focus())
	await _tap(KEY_ENTER)
	await _scene_ready()
	_check("eski kayıt açılıyor, Kut yerinde", current_scene.scene_file_path == LEVEL and _game.kut == 42
			and _game.has_flag("gate:oba_shortcut"))


func _test_heybe_tabs() -> void:
	var heybe: CanvasLayer = current_scene.heybe
	await _tap(KEY_I)
	_check("heybe açılıyor, ilk sekme basılı", heybe.visible and heybe.tab == 0
			and (heybe.tab_row.get_child(0) as Button).button_pressed)
	await _tap(KEY_E)
	_check("E sonraki sekme", heybe.tab == 1 and (heybe.tab_row.get_child(1) as Button).button_pressed
			and not (heybe.tab_row.get_child(0) as Button).button_pressed)
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	_check("RB sonraki sekme, ipucu gamepad'e göre", heybe.tab == 2 and heybe.hint_label.text.contains("LB / RB"))
	await _pad(JOY_BUTTON_LEFT_SHOULDER)
	await _tap(KEY_Q)
	_check("LB ve Q geri", heybe.tab == 0)
	_check("kuşanılan kılıç rozetli, durumu yazılı", heybe.rows.get_child(0).get_child_count() > 0
			and heybe.status_label.text.begins_with("Elde"))
	await _tap(KEY_ESCAPE)
	_check("Esc kapatıyor", not heybe.visible)


func _scene_ready() -> void:
	await _frames(2)
	var deadline := Time.get_ticks_msec() + 60000 # Yükleme gerçek saniyeyle sürer, kareyle değil
	while _fade.is_busy and Time.get_ticks_msec() < deadline:
		await physics_frame
	await _frames(3)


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
