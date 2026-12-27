extends Node
## GameManager durumunu JSON olarak user:// klasörüne yazar, açılışta geri yükler.

const VERSION := 1

var save_path := "user://save.json"


func _ready() -> void:
	load_game()


## Her adımda diskte en az bir sağlam kayıt durur: yenisi .tmp'ye yazılıp okunarak denetlenir, eskisi .yedek olur,
## yenisi onun yerine geçer. Windows'ta dosya değiştirmek eskisini silip yenisini adlandırmaktır, yarıda kesilebilir.
func save_game() -> void:
	if GameManager.is_released: # Dördüncü son: kayıt son ağaçta durur
		return
	_repair() # Önceki değiştirme yarım kaldıysa tek sağlam kopya .tmp olabilir, üstüne yazılmaz
	var temp_path := save_path + ".tmp"
	var has_old := not _read(save_path).is_empty()
	if not has_old and not _read(temp_path).is_empty() and _read(save_path + ".yedek").is_empty():
		push_error("Kayıt yazılamadı: dosya kilitli")
		return
	var data := GameManager.to_dict()
	data["version"] = VERSION
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Kayıt yazılamadı: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if _read(temp_path).is_empty(): # Disk dolu ya da yazım yarım: eski kayıt yerinde kalır
		push_error("Kayıt yazılamadı: dosya eksik")
		return
	if has_old and not _move(save_path, save_path + ".yedek"):
		return
	_move(temp_path, save_path)


## Dosyayı yeni adına taşır. Virüs tarayıcısı gibi bir program dosyayı kısa süre tutabilir, birkaç kez denenir.
func _move(from: String, to: String) -> bool:
	var error := OK
	for i in 6:
		error = DirAccess.rename_absolute(from, to)
		if error == OK:
			return true
		OS.delay_msec(4 << i)
	push_error("Kayıt taşınamadı: %s" % error_string(error))
	return false


## Dosyadaki kayıt; yoksa, yarımsa ya da okunamıyorsa boş.
func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	return json.data


## Asıl kayıt yoksa ya da bozuksa sağlam kopyadan geri kurulur: önce bitmiş .tmp (en yenisi), sonra .yedek.
func _repair() -> void:
	if not _read(save_path).is_empty():
		return
	for spare: String in [save_path + ".tmp", save_path + ".yedek"]:
		if not _read(spare).has("version"):
			continue
		if FileAccess.file_exists(save_path):
			_move(save_path, save_path + ".bozuk")
		_move(spare, save_path)
		return


## Kayıt yoksa veya okunamıyorsa yeni oyun başlatır ve false döner.
func load_game() -> bool:
	GameManager.is_released = false
	_repair()
	for path: String in [save_path, save_path + ".tmp", save_path + ".yedek"]: # Onarım kilide takıldıysa kopyadan okunur
		var data := _read(path)
		if not data.is_empty():
			GameManager.from_dict(data)
			return true
	if FileAccess.file_exists(save_path):
		push_warning("Kayıt okunamadı, .bozuk uzantısıyla saklanıyor.")
		_move(save_path, save_path + ".bozuk")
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


## Oyun, takılan bir yüklemenin ardından kendini yeniden mi açtı?
func has_travel() -> bool:
	return FileAccess.file_exists(save_path + ".gecis")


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
	for path: String in [save_path, save_path + ".tmp", save_path + ".yedek"]: # Silinen oyun geri gelmesin
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
