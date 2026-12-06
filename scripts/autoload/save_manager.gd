extends Node
## GameManager durumunu JSON olarak user:// klasörüne yazar, açılışta geri yükler.

const VERSION := 1

var save_path := "user://save.json"


func _ready() -> void:
	load_game()


func save_game() -> void:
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


## Kayıt yoksa veya okunamıyorsa yeni oyun başlatır ve false döner.
func load_game() -> bool:
	if has_save():
		var json := JSON.new()
		if json.parse(FileAccess.get_file_as_string(save_path)) == OK and json.data is Dictionary:
			GameManager.from_dict(json.data)
			return true
		push_warning("Kayıt okunamadı, .bozuk uzantısıyla saklanıyor.")
		DirAccess.rename_absolute(save_path, save_path + ".bozuk")
	GameManager.new_game()
	return false


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(save_path)
