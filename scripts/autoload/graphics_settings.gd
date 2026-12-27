extends Node
## Görüntü ayarları. Ses ayarlarıyla aynı dosyada, kendi bölümünde durur.

signal changed

enum Effects { LOW, MEDIUM, HIGH }

const SECTION := "graphics"

var settings_path := "user://settings.cfg"
## Düşük: tam ekran geçişi yok, arayüz kıpırdamaz. Orta: huzme, sis, pus. Yüksek: ayrıca ışıma ve renk ayarı.
var effects: int = Effects.HIGH:
	set(value):
		value = clampi(value, Effects.LOW, Effects.HIGH)
		if value == effects:
			return
		effects = value
		changed.emit()
## Ekran sarsıntısı, 0–1. GameFeel.shake_strength'e aktarılır.
var shake := 1.0:
	set(value):
		value = clampf(value, 0.0, 1.0)
		shake = value
		GameFeel.shake_strength = value
		changed.emit()
var fullscreen := false:
	set(value):
		fullscreen = value
		_apply_window()
		changed.emit()


func _ready() -> void:
	load_settings()


func save_settings() -> void:
	var file := ConfigFile.new()
	SafeConfig.read(file, settings_path) # Öbür bölümler korunur; dosya yoksa boş başlar.
	file.set_value(SECTION, "effects", effects)
	file.set_value(SECTION, "shake", shake)
	file.set_value(SECTION, "fullscreen", fullscreen)
	var error := SafeConfig.save(file, settings_path)
	if error != OK:
		push_error("Ayarlar yazılamadı: %s" % error_string(error))


func load_settings() -> void:
	var file := ConfigFile.new()
	if SafeConfig.read(file, settings_path) == OK:
		effects = int(file.get_value(SECTION, "effects", effects))
		shake = float(file.get_value(SECTION, "shake", shake))
		fullscreen = bool(file.get_value(SECTION, "fullscreen", fullscreen))


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
