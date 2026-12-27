extends SceneTree
## Bölüm yüklemesinin sağlamlığı: arka plandaki yükleme takılırsa oyun kaydedip yeniden açılır ve geçiş yarım kalmaz,
## kayıt sırasında zorla kapatılan oyunun kaydı bozulmaz.

const YER_UCU := "res://scenes/levels/yer_ucu/yer_ucu.tscn"
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"

var _failed := 0


func _initialize() -> void:
	if "yaz" in OS.get_cmdline_user_args():
		_write_forever()
	else:
		_run()


func _run() -> void:
	await process_frame # Autoload'lar hazır olsun
	var fade: Node = root.get_node("ScreenFade")
	var save: Node = root.get_node("SaveManager")
	var game: Node = root.get_node("GameManager")
	save.save_path = "user://test_yukleme.json"
	game.new_game()
	# İçinden sahne yükleyen her betik açılışta derlenmiş olmalı
	var cold: Array[String] = []
	_find_nested("res://scenes/", cold)
	cold = cold.filter(func(path: String) -> bool: return path not in fade.WARM)
	_check("içinden sahne yükleyen betikler önden derleniyor %s" % [cold], cold.is_empty())
	# Takılma: yükleme ilerlemeden süre biter; oyun kaydeder ve yeniden açılmayı ister
	var calls := [0]
	fade.relaunch = func() -> void: calls[0] += 1
	fade.stall_timeout = 0.0
	game.kut = 321
	game.start_travel("bayterek_yerucu", 41.0, 2, false)
	game.travel_exit = "kus_yerucu"
	fade.preload_scene(YER_UCU)
	await fade.change_scene(YER_UCU)
	_check("takılan yüklemede oyun yeniden açılıyor", calls[0] == 1)
	_check("tuşlar açık kalıyor", not fade.is_busy and not paused)
	game.new_game()
	fade.stall_timeout = 10.0
	fade.relaunch = Callable()
	change_scene_to_file("res://scenes/ui/main_menu.tscn") # Yeniden açılan oyun
	var limit_at := Time.get_ticks_msec() + 25000
	while Time.get_ticks_msec() < limit_at:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == YER_UCU and not fade.is_busy:
			break
	_check("oyun geçidin öbür yanından sürüyor", current_scene != null and current_scene.scene_file_path == YER_UCU and game.kut == 321)
	var alp: Node2D = current_scene.player if current_scene != null and "player" in current_scene else null
	var gate: Node2D = null
	for one: Node2D in get_nodes_in_group(&"level_exits"):
		if one.exit_id == "kus_yerucu":
			gate = one
	_check("alp kapıda, canı geldiği gibi", alp != null and gate != null and alp.global_position.distance_to(gate.global_position + gate.arrival_offset) < 80.0 and is_equal_approx(alp.health.current, 41.0))
	_check("yarım geçiş bir kez kullanılıyor", save.take_travel() == "")
	# Olağan yol
	fade.preload_scene("res://scenes/levels/tamu/tamu.tscn") # Süren başka yükleme varken yola çıkılır (kazık yolu)
	fade.preload_scene(KURGAN)
	await fade.change_scene(KURGAN)
	_check("olağan arka plan yüklemesi çalışıyor", current_scene != null and current_scene.scene_file_path == KURGAN)
	_check("istek listesinde kalıntı yok", not fade.is_preloading(KURGAN))
	# Kayıt yazılırken oyun öldürülür
	var broken := 0
	for i in 8:
		var id := OS.create_process(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "res://tests/test_yukleme.gd", "--", "yaz"])
		var limit := Time.get_ticks_msec() + 20000
		while not FileAccess.file_exists("user://test_oldur.json") and Time.get_ticks_msec() < limit:
			OS.delay_msec(20)
		OS.delay_msec(15 + i * 13)
		OS.kill(id)
		OS.delay_msec(120)
		save.save_path = "user://test_oldur.json"
		if not save.load_game() or game.kut != 777:
			broken += 1
		save.delete_save()
	_check("yazarken öldürülen oyunun kaydı sağlam (8 kez)", broken == 0)
	_check_every_step(save, game)
	# Kaydı silinip geçicisi kalan oyun, silme ve adlandırma arasında ölmüş demektir
	game.kut = 777
	save.save_game()
	DirAccess.rename_absolute(save.save_path, save.save_path + ".tmp")
	_check("geçici dosyada kalan kayıt geri alınıyor", save.load_game() and game.kut == 777 and save.has_save())
	save.delete_save()
	_check("silinen kayıt geri gelmiyor", not save.load_game())
	print("SONUÇ: %s" % ("BAŞARILI" if _failed == 0 else "%d HATA" % _failed))
	quit(mini(_failed, 1))


func _find_nested(folder: String, found: Array[String]) -> void:
	for name in DirAccess.get_directories_at(folder):
		_find_nested(folder + name + "/", found)
	for name in DirAccess.get_files_at(folder):
		if name.ends_with(".gd") and RegEx.create_from_string("preload\\(\"res://[^\"]*\\.tscn\"\\)").search(FileAccess.get_file_as_string(folder + name)) != null:
			found.append(folder + name)


func _write_forever() -> void:
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_oldur.json"
	root.get_node("GameManager").kut = 777
	while true:
		save.save_game()


func _check(what: String, ok: bool) -> void:
	print(("tamam: " if ok else "HATA: ") + what)
	if not ok:
		_failed += 1


## Yazmanın yarıda kalabileceği her adım elle kurulur: hangi dosyalar varsa var, sağlam olan bulunmalı ve sonraki
## kayıt onu ezmemeli.
func _check_every_step(save: Node, game: Node) -> void:
	var path: String = save.save_path
	game.kut = 777
	save.delete_save()
	save.save_game()
	var sound := FileAccess.get_file_as_string(path)
	var half := sound.left(sound.length() / 2)
	for state: Array in [["", "", sound], ["", half, sound], [half, "", sound], ["0", "0", sound], ["", sound, ""], ["0", sound, ""], [half, sound, half], [sound, half, ""]]:
		for writes in [false, true]:
			save.delete_save()
			for i in 3:
				if state[i] != "":
					var file := FileAccess.open(path + ["", ".tmp", ".yedek"][i], FileAccess.WRITE)
					file.store_string("" if state[i] == "0" else state[i])
					file.close()
			game.kut = 777
			if writes:
				save.save_game()
			game.kut = 0
			var ok: bool = save.load_game() and game.kut == 777 and save.has_save()
			if not ok:
				_check("yarım kalan adımdan kayıt geliyor %s" % [state.map(func(one: String) -> int: return one.length())], false)
	_check("yazmanın her yarım adımından kayıt geri geliyor", true)
	if FileAccess.file_exists(path + ".bozuk"):
		DirAccess.remove_absolute(path + ".bozuk")
	# Ayar dosyası da öyle
	var shelf := "user://test_yukleme.cfg"
	for i in 2:
		var file := ConfigFile.new()
		file.set_value("a", "b", i)
		SafeConfig.save(file, shelf)
	FileAccess.open(shelf, FileAccess.WRITE).close()
	var read := ConfigFile.new()
	_check("boşalan ayar dosyası yedekten okunuyor", SafeConfig.read(read, shelf) == OK and read.get_value("a", "b") == 0)
	for tail in ["", ".yedek"]:
		DirAccess.remove_absolute(shelf + tail)
