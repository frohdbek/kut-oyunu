extends SceneTree
## Ses testi: dosyalar sağlam mı, oyundaki her ses adının dosyası var mı, müzik ve ortam sesi doğru anda mı değişiyor?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_audio.gd

const MEZAR := "res://scenes/levels/oba/mezar_yolu.tscn"
const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const AUDIO := "res://assets/audio/"
const TILE := 16.0

var _failures := 0
var _heard: Array[StringName] = []
var _audio: Node
var _save: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	seed(3)
	_audio = root.get_node("AudioManager")
	_audio.settings_path = "user://test_settings.cfg"
	_audio.set_volume(&"Music", 1.0)
	_audio.set_volume(&"Sound", 1.0)
	_audio.played.connect(func(id: StringName) -> void: _heard.append(id))
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	root.get_node("GameManager").skip_boss_intros = true # Giriş ayrı sınanıyor (test_boss_giris)

	_test_files()
	_test_names()
	await _open_level()
	await _test_player_sounds()
	await _test_combat_sounds()
	await _test_ambience()
	await _test_boss_music()
	await _test_volume()

	_save.delete_save()
	DirAccess.remove_absolute("user://test_settings.cfg")
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Üretilen WAV dosyaları okunur: ne boş ne kırpılmış olmalı, sonu ani kesilmemeli.
func _test_files() -> void:
	var bad: Array[String] = []
	var count := 0
	for group: String in ["sfx", "ambience", "music"]:
		for file in DirAccess.get_files_at(AUDIO + group):
			if not file.ends_with(".wav"):
				continue
			count += 1
			var stream: AudioStreamWAV = load("%s%s/%s" % [AUDIO, group, file])
			var samples := _read(stream.resource_path)
			var peak := 0
			for value in samples:
				peak = maxi(peak, absi(value))
			if peak < 500 or peak > 32000:
				bad.append("%s tepe %d" % [file, peak])
			var loops := stream.loop_mode == AudioStreamWAV.LOOP_FORWARD
			if loops != (group != "sfx"):
				bad.append(file + " döngü")
			if not loops and absi(samples[-1]) > 100:
				bad.append(file + " sonu kesik")
	_check("%d ses dosyası sağlam %s" % [count, bad], bad.is_empty() and count > 50)


## Verideki ve koddaki her ses adı bir dosyaya çıkmalı; kullanılmayan dosya da kalmamalı.
func _test_names() -> void:
	var used: Dictionary[String, bool] = {}
	for folder: String in ["res://data/attacks/", "res://data/enemies/", "res://data/impacts/", "res://data/spells/", "res://data/items/", "res://data/breakables/"]:
		for file in DirAccess.get_files_at(folder):
			var data := load(folder + file)
			for property: Dictionary in data.get_property_list():
				if (property.name.ends_with("_sound") or property.name == "sound") and not String(data.get(property.name)).is_empty():
					used[String(data.get(property.name))] = true
			if data.get("sounds") is Array:
				for id in data.sounds:
					used[String(id)] = true
	var literal := RegEx.create_from_string("&\"([a-z_]+)\"")
	for path in _scripts("res://scenes/") + _scripts("res://scripts/"):
		for line in FileAccess.get_file_as_string(path).split("\n"):
			if "AudioManager.play" in line or "sound" in line or "	play(" in line or ("STATE_SOUNDS" not in line and path.ends_with("player.gd") and line.begins_with("	&\"")):
				for found in literal.search_all(line):
					used[found.get_string(1)] = true
	var placed := RegEx.create_from_string("_sound = &\"([a-z_]+)\"|sfx/([a-z_]+)\\.wav") # Sahnede verilen ses
	for path in _scenes("res://scenes/"):
		for found in placed.search_all(FileAccess.get_file_as_string(path)):
			used[found.get_string(1) + found.get_string(2)] = true
	var missing: Array[String] = []
	for id in used:
		if _audio._load_variants(id).is_empty():
			missing.append(id)
	_check("%d ses adının hepsinin dosyası var %s" % [used.size(), missing], used.size() > 35 and missing.is_empty())
	var unused: Array[String] = []
	for file in DirAccess.get_files_at(AUDIO + "sfx"):
		var id := file.get_basename().rstrip("_0123456789")
		if file.ends_with(".wav") and not used.has(id):
			unused.append(id)
	_check("kullanılmayan ses dosyası yok %s" % [unused], unused.is_empty())
	_audio.play(&"olmayan_ses")
	_check("dosyası olmayan ses sessizce atlanıyor", _heard.is_empty())


func _test_player_sounds() -> void:
	_check("bölge adı sesle beliriyor", _heard.has(&"title"))
	_heard.clear()
	_key(KEY_D, true)
	await _frames(60)
	_key(KEY_D, false)
	var steps := _heard.count(&"step_earth")
	_check("bir saniyelik yürüyüşte 3–4 adım (%d)" % steps, steps >= 3 and steps <= 4)
	await _frames(20)
	_heard.clear()
	await _frames(40)
	_check("dururken adım sesi yok", _heard.is_empty())
	_key(KEY_SPACE, true)
	await _frames(20)
	_key(KEY_SPACE, false)
	await _frames(40)
	_check("zıplama ve iniş %s" % [_heard], _heard == [&"jump", &"land"])
	_heard.clear()
	await _tap(KEY_SHIFT)
	await _frames(40)
	_check("takla", _heard.has(&"roll"))
	_heard.clear()
	_player.health.take_damage(30.0)
	await _tap(KEY_R)
	await _frames(80)
	_check("kımız", _heard.has(&"drink"))


func _test_combat_sounds() -> void:
	var enemy: CharacterBody2D = _level.get_node("KaraGolge1")
	_heard.clear()
	_player.respawn(enemy.position + Vector2(-60, 0))
	await _until(func() -> bool: return _player.health.current < _player.health.max_health)
	_check("gölge fark ediyor, hazırlanıyor, savuruyor, vuruyor %s" % [_heard],
			_in_order([&"golge_alert", &"golge_windup", &"swing_heavy", &"hurt", &"hit"]) or
			_in_order([&"golge_alert", &"golge_windup", &"swing_heavy", &"hurt", &"hit_heavy"]))
	enemy.reset()
	_player.respawn(enemy.position + Vector2(-30, 0))
	_player.facing = 1
	_heard.clear()
	await _tap(KEY_J)
	await _frames(20)
	_check("kılıç savruluyor ve değiyor %s" % [_heard], _in_order([&"swing_light", &"hit"]))
	_heard.clear()
	enemy.die()
	_check("ölüm ve Kut sesi", _heard.has(&"golge_death") and _heard.has(&"kut"))


func _test_ambience() -> void:
	_check("yüzeyde bozkır sesi", _audio.ambience == _level.ambience and not _echo())
	call_group(&"enemies", &"set_physics_process", false)
	_player.respawn(Vector2(40.0 * TILE, 35.0 * TILE))
	_heard.clear()
	await _frames(5)
	_key(KEY_D, true)
	await _frames(40)
	_key(KEY_D, false)
	_check("kurganda yankılı ortam ve taş adımlar", _audio.ambience == _level.deep_ambience and _echo()
			and _heard.has(&"step_stone") and not _heard.has(&"step_earth"))
	_player.respawn(Vector2(22.0 * TILE, 20.0 * TILE))
	await _frames(5)
	_check("yüzeye dönünce bozkır", _audio.ambience == _level.ambience and not _echo())
	await _frames(100)
	var players := 0
	for node in _audio.get_children():
		players += int(node is AudioStreamPlayer and node.bus == &"Ambience")
	_check("geçiş bitince tek ortam sesi kalıyor (%d)" % players, players == 1)


func _test_boss_music() -> void:
	_level.free()
	_level = load(MEZAR).instantiate()
	root.add_child(_level)
	await _frames(5)
	_player = _level.get_node("Player")
	var arena: Node2D = _level.get_node("AlbastiArena")
	var boss: CharacterBody2D = arena.boss
	_check("savaş dışında müzik yok", _audio.music == null)
	_heard.clear()
	_player.respawn(arena.trigger.global_position * Vector2(1, 0) + Vector2(0, arena.position.y))
	await _until(func() -> bool: return arena.is_fighting)
	_check("savaşla müzik ve çığlık", _audio.music == arena.music and _heard.has(&"albasti_scream"))
	_check("öfke katmanı kapalı", _audio._layers.get_sync_stream_volume(1) <= -50.0)
	boss.set_physics_process(true)
	boss.health.take_damage(boss.health.max_health * 0.49)
	_player.is_invulnerable = true
	var hit := HitInfo.new()
	hit.attack = _player.weapon.heavy_attack
	hit.damage = 20.0
	hit.direction = 1
	boss._receive_hit(hit)
	for i in 200:
		_player.is_invulnerable = true
		await physics_frame
	_check("faz 2'de katman açılıyor (%.1f dB)" % _audio._layers.get_sync_stream_volume(1),
			boss.phase == 2 and _audio._layers.get_sync_stream_volume(1) > -1.0)
	_heard.clear()
	_player.die()
	await _frames(5)
	_check("ölünce müzik susuyor", _audio.music == null and _heard.has(&"player_death"))
	await _until(func() -> bool: return not _player.is_dead())
	_player.respawn(arena.trigger.global_position * Vector2(1, 0) + Vector2(0, arena.position.y))
	await _until(func() -> bool: return arena.is_fighting)
	_check("yeni denemede katman yine kapalı", _audio.music == arena.music
			and _audio._layers.get_sync_stream_volume(1) <= -50.0)
	_heard.clear()
	boss.die()
	await _frames(5)
	_check("zaferde müzik susuyor, zafer ezgisi çalıyor", _audio.music == null
			and _heard.has(&"albasti_death") and _heard.has(&"victory"))


func _test_volume() -> void:
	_heard.clear()
	await _tap(KEY_ESCAPE)
	await _tap(KEY_S) # Harita geçilir
	await _tap(KEY_S)
	_check("menüde gezinme sesi", _heard.has(&"ui_move"))
	await _tap(KEY_ENTER)
	_check("ayarlar açılış sesiyle açılıyor", _heard.has(&"ui_open") and _level.pause_menu.settings_menu.visible)
	await _tap(KEY_A)
	await _tap(KEY_A)
	await _tap(KEY_S)
	await _tap(KEY_A)
	_check("A ile müzik 0.8, sesler 0.9 (%.2f, %.2f)" % [_audio.get_volume(&"Music"), _audio.get_volume(&"Sound")],
			is_equal_approx(snappedf(_audio.get_volume(&"Music"), 0.01), 0.8)
			and is_equal_approx(snappedf(_audio.get_volume(&"Sound"), 0.01), 0.9))
	_audio.set_volume(&"Music", 0.1)
	_audio.load_settings()
	_check("ayar dosyadan geri geliyor", absf(_audio.get_volume(&"Music") - 0.8) < 0.01)
	await _tap(KEY_E)
	_check("sekme sesi", _heard.has(&"ui_tab"))
	await _tap(KEY_ESCAPE)
	_check("Esc ayarlardan geri sesiyle çıkıyor", _heard.has(&"ui_back") and paused
			and not _level.pause_menu.settings_menu.visible)
	await _tap(KEY_ESCAPE)
	_check("menü kapanıyor", not paused)


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(30)
	_player = _level.player


func _echo() -> bool:
	return AudioServer.is_bus_effect_enabled(AudioServer.get_bus_index(&"World"), 0)


func _in_order(expected: Array[StringName]) -> bool:
	var next := 0
	for id in _heard:
		if next < expected.size() and id == expected[next]:
			next += 1
	return next == expected.size()


func _scenes(folder: String) -> Array[String]:
	return _scripts(folder, ".tscn")


func _scripts(folder: String, kind := ".gd") -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(kind):
			paths.append(folder + file)
	for child in DirAccess.get_directories_at(folder):
		paths.append_array(_scripts(folder + child + "/", kind))
	return paths


func _read(path: String) -> PackedInt32Array:
	var bytes := FileAccess.get_file_as_bytes(path)
	var at := 12
	while bytes.slice(at, at + 4).get_string_from_ascii() != "data":
		at += 8 + bytes.decode_u32(at + 4)
	var samples := PackedInt32Array()
	samples.resize(bytes.decode_u32(at + 4) / 2)
	for i in samples.size():
		samples[i] = bytes.decode_s16(at + 8 + i * 2)
	return samples


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(3)
	_key(code, false)
	await _frames(3)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
