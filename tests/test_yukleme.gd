extends SceneTree
## Bölüm yüklemesinin sağlamlığı: arka plandaki yükleme zamanında yetişmezse geçiş yine tamamlanır,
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
	var fade: Node = root.get_node("ScreenFade")
	var save: Node = root.get_node("SaveManager")
	var game: Node = root.get_node("GameManager")
	save.save_path = "user://test_yukleme.json"
	game.new_game()
	# Zaman aşımı: yükleme daha sürerken süre biter
	fade.load_timeout = 0.0
	fade.preload_scene(YER_UCU)
	await fade.change_scene(YER_UCU)
	_check("yetişmeyen yüklemede bölüm yine açılıyor", current_scene != null and current_scene.scene_file_path == YER_UCU)
	_check("geçiş bitince tuşlar açık", not fade.is_busy and not paused)
	# Olağan yol
	fade.load_timeout = 25.0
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
	# Kaydı silinip geçicisi kalan oyun, silme ve adlandırma arasında ölmüş demektir
	game.kut = 777
	save.save_game()
	DirAccess.rename_absolute(save.save_path, save.save_path + ".tmp")
	_check("geçici dosyada kalan kayıt geri alınıyor", save.load_game() and game.kut == 777 and save.has_save())
	save.delete_save()
	_check("silinen kayıt geri gelmiyor", not save.load_game())
	print("SONUÇ: %s" % ("BAŞARILI" if _failed == 0 else "%d HATA" % _failed))
	quit(mini(_failed, 1))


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
