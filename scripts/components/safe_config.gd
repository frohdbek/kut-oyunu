class_name SafeConfig
## Ayar dosyasını yarıda kesilmeye karşı güvenle yazar ve okur: yenisi .tmp'ye yazılıp denetlenir, eskisi .yedek olur.


static func save(file: ConfigFile, path: String) -> Error:
	file.set_value("dosya", "surum", 1) # Boş dosya yarım kalmış sayılır
	var error := file.save(path + ".tmp")
	if error != OK:
		return error
	if not _is_sound(path + ".tmp"):
		return ERR_FILE_CORRUPT
	if _is_sound(path):
		error = DirAccess.rename_absolute(path, path + ".yedek")
		if error != OK:
			return error
	return DirAccess.rename_absolute(path + ".tmp", path)


static func read(file: ConfigFile, path: String) -> Error:
	for one: String in [path, path + ".tmp", path + ".yedek"]:
		if _is_sound(one):
			return file.load(one)
	return ERR_FILE_NOT_FOUND


static func _is_sound(path: String) -> bool:
	var file := ConfigFile.new()
	return FileAccess.file_exists(path) and file.load(path) == OK and not file.get_sections().is_empty()


static func erase(path: String) -> void:
	for one: String in [path, path + ".tmp", path + ".yedek"]:
		if FileAccess.file_exists(one):
			DirAccess.remove_absolute(one)
