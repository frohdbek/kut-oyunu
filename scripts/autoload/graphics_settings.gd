extends Node
## Görüntü ayarları. Ses ayarlarıyla aynı dosyada, kendi bölümünde durur.

signal changed

enum Effects { LOW, MEDIUM, HIGH }

const SECTION := "graphics"

var settings_path := "user://settings.cfg"
## Düşük: tam ekran geçişi yok. Orta: huzme, sis, pus. Yüksek: ayrıca ışıma ve renk ayarı.
var effects: int = Effects.HIGH:
	set(value):
		value = clampi(value, Effects.LOW, Effects.HIGH)
		if value == effects:
			return
		effects = value
		changed.emit()


func _ready() -> void:
	load_settings()


func save_settings() -> void:
	var file := ConfigFile.new()
	file.load(settings_path) # Öbür bölümler korunur; dosya yoksa boş başlar.
	file.set_value(SECTION, "effects", effects)
	var error := file.save(settings_path)
	if error != OK:
		push_error("Ayarlar yazılamadı: %s" % error_string(error))


func load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(settings_path) == OK:
		effects = int(file.get_value(SECTION, "effects", effects))
