extends SceneTree
## Görüntü belleği dökümü: bölgeler arasında oyunun kendi geçişiyle gezer, her durakta belleği, en büyük
## resimleri ve o bölgede işi olmayan büyük çizimleri yazar.
## Çalıştırma: godot --path . --resolution 1920x1080 --windowed -s res://tools/bellek.gd -- [ayrıntı] [ad]...
## `ayrıntı` her durakta ilk 15'i listeler. Kayıt ayrı bir APPDATA altında olmalı.

const STOPS := {
	menu = "res://scenes/ui/main_menu.tscn",
	gun_batimi = "res://scenes/levels/giris/gun_batimi.tscn",
	giris = "res://scenes/levels/giris/gozcu_sirti.tscn",
	oba = "res://scenes/levels/oba/yagmalanmis_oba.tscn",
	mezar = "res://scenes/levels/oba/mezar_yolu.tscn",
	kurgan = "res://scenes/levels/yazi/kurgan_yazisi.tscn",
	orman = "res://scenes/levels/orman/kara_orman.tscn",
	magara = "res://scenes/levels/magara/tepegoz_magarasi.tscn",
	ak_yazi = "res://scenes/levels/yazi/ak_yazi.tscn",
	bayterek = "res://scenes/levels/bayterek/bayterek_dallari.tscn",
	yer_ucu = "res://scenes/levels/yer_ucu/yer_ucu.tscn",
	tamu = "res://scenes/levels/tamu/tamu.tscn",
	kok = "res://scenes/levels/kok/kokun_dibi.tscn",
	menu_son = "res://scenes/ui/main_menu.tscn",
}


var _files := PackedStringArray() ## Bütün resimler ve müzikler


func _initialize() -> void:
	_files = _list("res://assets/")
	_run()


func _run() -> void:
	await process_frame
	await process_frame
	var save: Node = root.get_node("SaveManager")
	var game: Node = root.get_node("GameManager")
	save.save_path = "user://bellek.json"
	save.delete_save()
	save.load_game()
	game.skip_boss_intros = true
	AudioServer.set_bus_mute(0, true)
	var wanted := Array(OS.get_cmdline_user_args())
	var is_detailed := "ayrıntı" in wanted
	wanted.erase("ayrıntı")
	game.new_game()
	for flag: String in ["weapon:balta", "weapon:yay", game.ARMOR + "kuyak"]:
		game.set_flag(flag)
	for id: String in STOPS:
		if not wanted.is_empty() and id not in wanted:
			continue
		var began := Time.get_ticks_msec()
		await root.get_node("ScreenFade").change_scene(STOPS[id])
		var took := Time.get_ticks_msec() - began
		if not id.begins_with("menu") and id not in ["gun_batimi", "giris"]:
			game.leave_giris()
		await create_timer(1.0).timeout
		_report(id, took, is_detailed)
	save.delete_save()
	quit()


func _report(id: String, took: int, is_detailed: bool) -> void:
	var groups := {alp = 0.0, sprite = 0.0, rest = 0.0}
	var rows: Array = []
	var music := PackedStringArray()
	for path in _files:
		if not ResourceLoader.has_cached(path):
			continue
		if path.ends_with(".wav"):
			music.append(path.get_file().get_basename())
			continue
		var image: Texture2D = load(path)
		var bytes := image.get_width() * image.get_height() * 4 / 1048576.0
		rows.append([bytes, path.get_file(), "%dx%d" % [image.get_width(), image.get_height()]])
		groups["alp" if path.get_file().begins_with("alp_") else "sprite" if "/sprites/" in path else "rest"] += bytes
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var video := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576
	print("%-10s görüntü %5d MB (alp %.0f, sprite %.0f, öbür resim %.0f), ana bellek %4d MB, müzik %d, geçiş %d ms" % [id, video,
			groups.alp, groups.sprite, groups.rest, OS.get_static_memory_usage() / 1048576, music.size(), took])
	if is_detailed:
		for row in rows.slice(0, 15):
			print("    %6.1f MB  %s  %s" % row)
		print("    müzikler: ", ", ".join(music))


func _list(folder: String) -> PackedStringArray:
	var found := PackedStringArray()
	for entry in ResourceLoader.list_directory(folder):
		if entry.ends_with("/"):
			found.append_array(_list(folder + entry))
		elif entry.get_extension() == "png" or folder.ends_with("/music/") and entry.get_extension() == "wav":
			found.append(folder + entry)
	return found
