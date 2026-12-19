extends SceneTree
## Hava ve görüntü ayarı testi: örtüler, yeraltı geçişi, kenar ışığı, efekt düzeyi ve ayar dosyası.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_atmosphere.gd

const LEVELS: Array[String] = [
	"res://scenes/levels/oba/yagmalanmis_oba.tscn",
	"res://scenes/levels/orman/kara_orman.tscn",
	"res://scenes/levels/test_level.tscn",
]
const SETTINGS := "user://test_graphics.cfg"

var _failures := 0
var _settings: Node
var _audio: Node
var _level: Node2D
var _air: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var save := root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_settings = root.get_node("GraphicsSettings")
	_audio = root.get_node("AudioManager")
	_settings.settings_path = SETTINGS
	_audio.settings_path = SETTINGS
	DirAccess.remove_absolute(SETTINGS)
	_settings.effects = 2
	await process_frame
	for path in LEVELS:
		await _open(path)
		_check("%s: havası var, HUD'un altında" % _level.name, _air != null
				and _air.final.get_canvas_layer_node() == null and _level.hud.layer > 0)
	await _open(LEVELS[0])
	_test_layers()
	_test_air_map()
	await _test_view()
	await _test_depth()
	_test_quality()
	_test_file()
	await _test_menu_row()
	DirAccess.remove_absolute(SETTINGS)
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open(path: String) -> void:
	if _level != null:
		_level.free()
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(5)
	_air = _level.atmosphere


## Boss karanlığı (z 8) ve parlayan gözler (z 9) sisin üstünde kalmalı.
func _test_layers() -> void:
	var tomb: Node2D = load("res://scenes/levels/oba/mezar_yolu.tscn").instantiate()
	var darkness: CanvasItem = tomb.get_node("AlbastiArena/Darkness")
	_check("boss karanlığı sisi ve huzmeyi örtüyor", _air.get_node("Front").z_index < darkness.z_index)
	tomb.free()
	_check("pus arka planda kalıyor", _air.get_node("Distance").z_index < _level.get_node("Bank").z_index)
	_check("örtüler ışık almıyor", _air.veils.slice(0, 3).all(func(veil: ColorRect) -> bool: return veil.light_mask == 0))


func _test_air_map() -> void:
	var surface := _air_at(Vector2(1168, 312))
	_check("yüzeyde gök açık, sis zeminde %s" % surface, surface.g > 0.9 and surface.r > 0.7)
	_check("yükseklerde sis yok", _air_at(Vector2(1168, 200)).r < 0.05)
	var tunnel := _air_at(Vector2(2400, 552))
	_check("tünelde gök kapalı, sis zeminde %s" % tunnel, tunnel.g < 0.05 and tunnel.r > 0.7)


func _test_view() -> void:
	_level.player.respawn(Vector2(1700, 320))
	await _frames(40)
	var view: Rect2 = root.get_canvas_transform().affine_inverse() * root.get_visible_rect()
	_check("örtüler kamerayı izliyor", _air.veils.all(func(veil: ColorRect) -> bool:
		return Rect2(veil.global_position, veil.size).encloses(view)))


func _test_depth() -> void:
	await _frames(60)
	_check("yüzeyde kenar ışığı aydan", _air.depth < 0.01 and _air.rim_color.is_equal_approx(_level.moon_color)
			and _air.rim_strength > 0.25 and _air.wind_strength > 0.5)
	_level.player.respawn(Vector2(150 * 16, 35 * 16))
	await _frames(20)
	_check("geçiş yavaş yavaş", _air.depth > 0.05 and _air.depth < 0.95)
	await _frames(50)
	_check("yeraltında ay, huzme ve rüzgâr söner", _air.depth > 0.99 and _air.rim_strength < 0.2 and _air.wind_strength < 0.2
			and is_zero_approx(_air.get_node("Behind").material.get_shader_parameter("shaft_behind")))


func _test_quality() -> void:
	var shown := func() -> Array: return _air.veils.map(func(veil: ColorRect) -> bool: return veil.visible)
	_settings.effects = 0
	_check("Düşük: tam ekran geçişi yok", not shown.call().has(true) and not _air.screen_copy.visible)
	_settings.effects = 1
	_check("Orta: ekran kopyası yok", shown.call() == [true, true, true, false] and not _air.screen_copy.visible)
	_settings.effects = 7
	_check("Yüksek: hepsi açık, değer sınırlı", not shown.call().has(false) and _air.screen_copy.visible and _settings.effects == 2)


func _test_file() -> void:
	_settings.effects = 1
	_settings.save_settings()
	var volume: float = _audio.get_volume(&"Music")
	_audio.set_volume(&"Music", 0.3)
	_audio.save_settings()
	_settings.effects = 2
	_settings.load_settings()
	_check("ses ayarı görüntü ayarını silmiyor", _settings.effects == 1)
	_settings.save_settings()
	_audio.set_volume(&"Music", 1.0)
	_audio.load_settings()
	_check("görüntü ayarı ses ayarını silmiyor", is_equal_approx(_audio.get_volume(&"Music"), 0.3))
	_audio.set_volume(&"Music", volume)


func _test_menu_row() -> void:
	_settings.effects = 2
	var menu: CanvasLayer = _level.pause_menu
	menu.open()
	await _tap(KEY_S) # Harita geçilir
	await _tap(KEY_S)
	await _tap(KEY_ENTER)
	await _tap(KEY_E)
	var row: Button = menu.settings_menu.effects_button
	_check("ayarların Görüntü sekmesi efekt satırıyla açılıyor", row.has_focus() and row.text.contains("Yüksek"))
	await _tap(KEY_A)
	_check("A düşürüyor", _settings.effects == 1 and row.text.contains("Orta") and row.has_focus())
	await _pad(JOY_BUTTON_DPAD_LEFT)
	await _pad(JOY_BUTTON_DPAD_LEFT)
	_check("gamepad sol en aza indiriyor, orada duruyor", _settings.effects == 0 and row.text.contains("Düşük"))
	await _pad(JOY_BUTTON_DPAD_RIGHT)
	await _pad(JOY_BUTTON_A)
	_check("gamepad sağ ve A yükseltiyor", _settings.effects == 2)
	await _tap(KEY_ENTER)
	_check("Enter başa dönüyor", _settings.effects == 0)
	_settings.effects = 2
	_settings.load_settings()
	_check("seçim dosyaya yazılıyor", _settings.effects == 0)
	menu.close()


func _air_at(at: Vector2) -> Color:
	var material: ShaderMaterial = _air.get_node("Behind").material
	var map: Image = material.get_shader_parameter("air_map").get_image()
	return map.get_pixelv(Vector2i((at - material.get_shader_parameter("air_origin")) / 16.0))


func _tap(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.keycode = code
		event.pressed = pressed
		Input.parse_input_event(event)
		await _frames(3)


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
