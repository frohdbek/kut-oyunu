extends SceneTree
## Boss müzik yuvaları (OT-157): her formun kendi parçası çalar, olmayan form öncekine ya da eski müziğe düşer.

const SOURCE := "res://assets/audio/music/kara_kus.wav"
const LEVEL := "res://scenes/levels/oba/mezar_yolu.tscn"
var _failures := 0
var _audio: Node
var _folder := ""


func _initialize() -> void:
	_run()


func _check(label: String, ok: bool, extra: Variant = "") -> void:
	print("  TAMAM  " if ok else "  HATA  ", label, "" if ok else " %s" % [extra])
	if not ok:
		_failures += 1


func _tone(seconds: float, name: String) -> void:
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var data := PackedByteArray()
	data.resize(int(seconds * 22050) * 2)
	wave.data = data
	wave.save_to_wav(_folder.path_join(name))


func _run() -> void:
	await process_frame
	_audio = root.get_node("AudioManager")
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_muzik.json"
	save.delete_save()
	save.load_game()
	game.leave_giris()
	game.skip_boss_intros = true
	_folder = ProjectSettings.globalize_path("user://muzik_deneme")
	DirAccess.make_dir_recursive_absolute(_folder)
	for old in DirAccess.get_files_at(_folder):
		DirAccess.remove_absolute(_folder.path_join(old))
	var music: GDScript = load("res://scenes/bosses/boss_music.gd")
	music.outside = _folder
	print("— boş yuvalar")
	var arena: Node2D = await _fight()
	_check("eski müzik çalıyor", _audio.music == arena.music, _audio.music)
	_check("ikinci formda da eski müzik", (await _shift(arena, 2)) == arena.music)
	await _close()
	print("— dolu yuvalar")
	_tone(3.0, "albasti_1.wav")
	_tone(5.0, "albasti_3.wav")
	_tone(1.0, "albasti_son.wav")
	FileAccess.open(_folder.path_join("donus.json"), FileAccess.WRITE).store_string('{"albasti_3": 2.0}')
	arena = await _fight()
	var first: AudioStream = _audio.music
	_check("birinci form kendi parçası", is_equal_approx(first.get_length(), 3.0), first.get_length())
	_check("parça baştan döner", first.loop_mode == AudioStreamWAV.LOOP_FORWARD and first.loop_begin == 0 and first.loop_end == 3 * 22050, [first.loop_mode, first.loop_end])
	_check("dosyasız ikinci formda birincinin parçası sürüyor", (await _shift(arena, 2)) == first)
	var third: AudioStream = await _shift(arena, 3)
	_check("üçüncü form kendi parçası", is_equal_approx(third.get_length(), 5.0), third.get_length())
	_check("üçüncü parça 2. saniyeden döner", third.loop_begin == 2 * 22050, third.loop_begin)
	arena.boss.die()
	await physics_frame
	_check("zaferde kapanış parçası, döngüsüz", is_equal_approx(_audio.music.get_length(), 1.0) and _audio.music.loop_mode == AudioStreamWAV.LOOP_DISABLED)
	await _close()
	print("— ölüm")
	save.delete_save()
	save.load_game()
	game.leave_giris()
	arena = await _fight()
	await _shift(arena, 3)
	arena.reset()
	_check("savaş yarım kalınca müzik susuyor", _audio.music == null)
	arena.boss.phase = 1
	current_scene.player.respawn(arena.get_node("Trigger").global_position + Vector2(-900, 0))
	await _wait(10)
	current_scene.player.respawn(arena.get_node("Trigger").global_position)
	await _wait(140)
	_check("yeniden başlayınca birinci form", _audio.music != null and is_equal_approx(_audio.music.get_length(), 3.0))
	print("— her boss'un yuvası belgede")
	var guide := FileAccess.get_file_as_string("res://docs/muzik_listesi.md")
	for slot in ["yaban_domuzu_1", "yaban_domuzu_2", "sari_albasti_1", "sari_albasti_2", "albasti_1", "albasti_2", "albasti_3", "ulu_arcura_1",
			"yelbegen_1", "yelbegen_2", "tepegoz_1", "tepegoz_2", "tepegoz_3", "kara_kus_1", "kara_kus_2", "kara_kus_3", "erlik_han_1", "erlik_han_2", "erlik_han_3"]:
		_check(slot, guide.contains("`%s`" % slot))
	print("SONUÇ: ", "BAŞARILI" if _failures == 0 else "%d HATA" % _failures)
	quit(_failures)


func _wait(frames: int) -> void:
	for i in frames:
		await physics_frame


func _fight() -> Node2D:
	var level: Node2D = load(LEVEL).instantiate()
	root.add_child(level)
	current_scene = level
	await _wait(10)
	var arena: Node2D = get_first_node_in_group(&"boss_arenas")
	level.player.shelter(60.0)
	level.player.respawn(arena.get_node("Trigger").global_position)
	await _wait(140)
	_check("savaş başladı", arena.is_fighting)
	return arena


func _shift(arena: Node2D, to: int) -> AudioStream:
	arena.boss.phase = to
	await _wait(3)
	return _audio.music


func _close() -> void:
	current_scene.queue_free()
	await _wait(3)
