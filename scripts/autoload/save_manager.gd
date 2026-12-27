extends Node
## GameManager durumunu JSON olarak user:// klasörüne yazar, açılışta geri yükler.

const VERSION := 1

var save_path := "user://save.json"


func _ready() -> void:
	load_game()


func save_game() -> void:
	if GameManager.is_released: # Dördüncü son: kayıt son ağaçta durur
		return
	# Önce geçici dosyaya yazılır ki yarıda kesilen kayıt eskisini bozmasın.
	var temp_path := save_path + ".tmp"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Kayıt yazılamadı: %s" % error_string(FileAccess.get_open_error()))
		return
	var data := GameManager.to_dict()
	data["version"] = VERSION
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	var error := DirAccess.rename_absolute(temp_path, save_path)
	if error != OK:
		push_error("Kayıt yazılamadı: %s" % error_string(error))


## Windows'ta dosyayı değiştirmek eskisini silip yenisini adlandırmaktır. Oyun tam o arada ölürse kayıt
## yalnızca geçici dosyadadır; bitmiş yazıldığı için oradan geri alınır.
func _rescue() -> void:
	var temp_path := save_path + ".tmp"
	if has_save() or not FileAccess.file_exists(temp_path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(temp_path)) == OK and json.data is Dictionary and json.data.has("version"):
		DirAccess.rename_absolute(temp_path, save_path)


## Kayıt yoksa veya okunamıyorsa yeni oyun başlatır ve false döner.
func load_game() -> bool:
	GameManager.is_released = false
	_rescue()
	if has_save():
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(save_path)) == OK and json.data is Dictionary:
			GameManager.from_dict(json.data)
			return true
		push_warning("Kayıt okunamadı, .bozuk uzantısıyla saklanıyor.")
		DirAccess.rename_absolute(save_path, save_path + ".bozuk")
	GameManager.new_game()
	return false


## Takılan yüklemede oyun yeniden açılırken yarım kalan geçiş: hedef bölüm ve alp'in oraya nasıl gireceği.
func save_travel(level: String) -> void:
	if GameManager.is_released:
		return
	save_game()
	var file := FileAccess.open(save_path + ".gecis", FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({level = level, travel = GameManager.travel_to_dict()}))


## Yarım kalan geçiş varsa kaydı yükler, geçişi kurar ve hedef bölümü verir; yoksa boş döner. Bir kez kullanılır.
func take_travel() -> String:
	var path := save_path + ".gecis"
	if not FileAccess.file_exists(path):
		return ""
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	DirAccess.remove_absolute(path)
	if not data is Dictionary or not ResourceLoader.exists(str(data.get("level", ""))) or not load_game():
		return ""
	GameManager.travel_from_dict(data.get("travel", {}))
	return data.level


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(save_path)
	if FileAccess.file_exists(save_path + ".tmp"): # Silinen oyun geri gelmesin
		DirAccess.remove_absolute(save_path + ".tmp")
