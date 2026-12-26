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
	await _close()
	await _test_road()
	print("— her boss'un yuvası belgede")
	var guide := FileAccess.get_file_as_string("res://docs/muzik_listesi.md")
	for slot in ["yaban_domuzu_1", "yaban_domuzu_2", "sari_albasti_1", "sari_albasti_2", "albasti_1", "albasti_2", "albasti_3", "ulu_arcura_1",
			"yelbegen_1", "yelbegen_2", "tepegoz_1", "tepegoz_2", "tepegoz_3", "kara_kus_1", "kara_kus_2", "kara_kus_3", "erlik_han_1", "erlik_han_2", "erlik_han_3",
			"tugrul_1", "tugrul_2", "tugrul_son", "temir_kan_1", "temir_kan_2", "temir_kan_son", "yutpa_1", "yutpa_2", "yutpa_son"]:
		_check(slot, guide.contains("`%s`" % slot))
	print("SONUÇ: ", "BAŞARILI" if _failures == 0 else "%d HATA" % _failures)
	quit(_failures)


## Arenası olmayan mini bosslar: görünce başlar, yarı canda değişir, kaçınca susar, ölünce kapanış çalar.
func _test_road() -> void:
	for row: Array in [["tugrul", "bayterek/bayterek_dallari"], ["temir_kan", "tamu/tamu"], ["yutpa", "tamu/tamu"]]:
		print("— yolda: ", row[0])
		for full in [false, true]:
			root.get_node("SaveManager").delete_save()
			root.get_node("SaveManager").load_game()
			root.get_node("GameManager").leave_giris()
			if full:
				_tone(3.0, row[0] + "_1.wav")
				_tone(5.0, row[0] + "_2.wav")
				_tone(1.0, row[0] + "_son.wav")
			var level: Node2D = load("res://scenes/levels/%s.tscn" % row[1]).instantiate()
			root.add_child(level)
			current_scene = level
			await _wait(10)
			var foe: Node2D
			for one: Node2D in get_nodes_in_group(&"enemies"):
				if one.get("music_slot") == row[0]:
					foe = one
				else:
					one.queue_free()
			level.player.shelter(60.0)
			var before: AudioStream = _audio.music
			level.player.respawn(foe.global_position + Vector2(-90, -4))
			var frames := 0
			while foe.state_machine.current.name == &"Idle" and frames < 300:
				await physics_frame
				frames += 1
			await _wait(4)
			if not full:
				_check("dosya yokken bölgenin sesi sürüyor", _audio.music == before, _audio.music)
				foe.die()
				await _wait(3)
				_check("yenilince de değişmiyor", _audio.music == before)
				await _close()
				continue
			_check("görünce kendi parçası", _length() == 3.0, [_length(), foe.state_machine.current.name])
			foe.health.current = foe.health.max_health * 0.4
			await _wait(4)
			_check("yarı canda ikinci parça", _length() == 5.0, _length())
			foe.reset()
			foe.set_physics_process(false)
			await _wait(260)
			_check("dövüş bırakılınca susuyor", _audio.music == null, _length())
			foe.set_physics_process(true)
			frames = 0
			while foe.state_machine.current.name == &"Idle" and frames < 300:
				await physics_frame
				frames += 1
			await _wait(4)
			_check("dönünce baştan", _length() == 3.0, _length())
			foe.die()
			await _wait(3)
			_check("yenilince kapanış, döngüsüz", _length() == 1.0 and _audio.music.loop_mode == AudioStreamWAV.LOOP_DISABLED, _length())
			_audio.stop_music()
			await _close()


func _length() -> float:
	return snappedf(_audio.music.get_length(), 0.1) if _audio.music != null else 0.0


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
