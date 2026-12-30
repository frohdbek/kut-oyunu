extends SceneTree
## Vuruş hissi testi: darbe sırası, duruş ve ağır çekim, sarsıntı, izler, uyarı, dağılma, can uyarısı.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_vurus.gd

const ARENA := Vector2(85.0 * 16.0, 256.0)
const WINDUP := 1 # Hitbox.Phase.WINDUP
const STEPS := 37

var _failures := 0
var _checks := 0 ## Betik hatasıyla yarıda kalan adım başarı sayılmasın
var _feel: Node
var _audio: Node
var _player: Node2D
var _enemy: Node2D
var _level: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_isolate_save()
	_feel = root.get_node("GameFeel")
	_audio = root.get_node("AudioManager")
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	await process_frame
	_player = _level.get_node("Player")
	_enemy = _level.get_node("KaraGolge1")
	_level.get_node("KaraGolge2").free()
	_level.get_node("KaraGolge3").free()
	await _frames(20)

	_test_hierarchy()
	await _test_slow_motion()
	await _test_shake()
	await _test_contact()
	await _test_parry()
	await _test_warning()
	await _test_debris()
	await _test_death()
	await _test_look_ahead()
	await _test_vitals()
	await _test_duck()

	_feel.shake_strength = 1.0
	_check("bütün adımlar sonuna kadar çalıştı", _checks == STEPS)
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_hierarchy() -> void:
	var order: Array = _feel.FORCES + [_feel.CRITICAL, _feel.BOSS_KILL]
	var grows := true
	for i in range(1, order.size()):
		var less: Resource = order[i - 1]
		var more: Resource = order[i]
		grows = grows and more.reach > less.reach and more.drops > less.drops \
				and more.light_energy > less.light_energy and more.zoom > less.zoom \
				and more.extra_stop >= less.extra_stop and more.duck_db <= less.duck_db
	_check("darbe büyüdükçe iz, kan, ışık ve yaklaşma büyüyor", grows)
	_check("parry kritikten parlak", _feel.PARRY.light_energy > _feel.CRITICAL.light_energy)
	_check("blok parry'den sönük", _feel.BLOCK.light_energy < _feel.PARRY.light_energy * 0.5)


func _test_slow_motion() -> void:
	_feel.slow_motion(0.5, 0.3)
	var held := 0
	for i in 60:
		await physics_frame
		held += int(_feel.is_frozen())
	_check("ağır çekim bazı kareleri atlıyor (%d)" % held, held > 5 and held < 30)
	_check("ağır çekim bitiyor", not _feel.is_slowed() and not _feel.is_frozen())
	_check("Engine.time_scale değişmiyor", is_equal_approx(Engine.time_scale, 1.0))


func _test_shake() -> void:
	_feel.shake(8.0)
	_feel.punch_zoom(0.05)
	var most := 0.0
	for i in 20:
		await physics_frame
		most = maxf(most, _feel.shake_offset.length())
	_check("sarsıntı kamerayı kaydırıyor, sınırı aşmıyor (%.1f)" % most, most > 1.0 and most <= _feel.max_shake * 1.6)
	await _frames(90)
	_check("sarsıntı sönüyor", _feel.shake_offset.length() < 0.1 and _feel.zoom_punch < 0.002)
	_feel.shake_strength = 0.0
	_feel.shake(8.0)
	_feel.punch_zoom(0.05)
	most = 0.0
	for i in 20:
		await physics_frame
		most = maxf(most, _feel.shake_offset.length() + _feel.zoom_punch)
	_check("shake_strength 0 iken ekran kıpırdamıyor", is_zero_approx(most))
	_feel.shake_strength = 1.0


func _test_contact() -> void:
	await _setup(30.0, false)
	await _tap(KEY_J)
	await _until(func(): return _player.hitbox.has_connected())
	await process_frame
	await process_frame
	var sprite: AnimatedSprite2D = _player.visual.sprite
	_check("isabette silah hedefte duruyor", _feel.is_stopped()
			and String(sprite.animation).ends_with("_active")
			and sprite.frame == sprite.sprite_frames.get_frame_count(sprite.animation) - 1)
	_check("silah izi görünüyor", _player.visual.trail.visible)
	_check("vurulan beyaz silüete dönüyor", _enemy.visual.flash_paint().a > 0.9)
	await _frames(60)
	_check("iz ve parlama sönüyor", not _player.visual.trail.visible and _enemy.visual.flash_paint().a <= 0.0)
	_check("gövde toparlanıyor", is_equal_approx(snappedf(_enemy.visual.sprite.scale.x, 0.01), 1.0)
			and absf(_enemy.visual.sprite.skew) < 0.01)


func _test_parry() -> void:
	await _setup(30.0, true)
	await _until(func(): return _enemy.hitbox.phase == WINDUP and _enemy.hitbox.progress() > 0.9)
	_key(KEY_L, true)
	await _until(func(): return _state(_enemy) == "Stunned")
	var stopped := 0
	var slowed := false
	for i in 60:
		stopped += int(_feel.is_stopped())
		slowed = slowed or _feel.is_slowed()
		await physics_frame
	_key(KEY_L, false)
	_check("parry en az %d kare duruyor, ardından ağır çekim" % _feel.parry_hit_stop_frames,
			stopped >= _feel.parry_hit_stop_frames and slowed and not _feel.is_frozen())


func _test_warning() -> void:
	await _setup(40.0, true)
	await _until(func(): return _enemy.visual.glint.visible)
	_check("parıltı vuruştan önce çakıyor", _enemy.hitbox.phase == WINDUP and not _enemy.visual.glint.is_danger)
	_check("parry edilen saldırının çevresi kızarmıyor", _enemy.visual.edge_paint().a < 0.05)
	_enemy.reset()
	_enemy.set_physics_process(false)
	var attack: Resource = load("res://data/attacks/kara_golge_1.tres").duplicate()
	attack.can_be_parried = false
	_enemy.hitbox.start(attack, -1)
	_enemy.hitbox.advance(attack.windup * 0.95)
	_enemy.visual.show_attack(_enemy.hitbox)
	_check("savuşturulmayan ama kalkanla tutulan kızarmıyor", not _enemy.visual.glint.is_danger and _enemy.visual.edge_paint().a < 0.05)
	_enemy.hitbox.cancel()
	_enemy.visual.show_attack(_enemy.hitbox)
	attack.can_be_blocked = false
	_enemy.hitbox.start(attack, -1)
	_enemy.hitbox.advance(attack.windup * 0.95)
	_enemy.visual.show_attack(_enemy.hitbox)
	_check("kalkan tutmayan kızıl uyarı veriyor", _enemy.visual.glint.is_danger
			and _enemy.visual.edge_paint().a > 0.5 and _enemy.visual.edge_paint().r > 0.9)
	_enemy.hitbox.cancel()
	_enemy.visual.show_attack(_enemy.hitbox)
	var silent: Array[String] = []
	for file in DirAccess.get_files_at("res://data/attacks/"):
		var data: Resource = load("res://data/attacks/" + file)
		# Toprak dalgasını topuzun, dişin kendi uyarısı haber verir.
		var is_exempt := file.begins_with("sword") or file.begins_with("axe") or file.begins_with("spear") or file.begins_with("comak") or file.begins_with("gurz") or file.begins_with("yay_") or file in ["yelbegen_wave.tres", "domuz_wave.tres"] or file.begins_with("kam_") or file.begins_with("spirit_")
		if not is_exempt and data.windup > 0.0 and data.can_be_blocked and data.glint_offset == Vector2.ZERO:
			silent.append(file)
	_check("her düşman saldırısının parıltısı var %s" % [silent], silent.is_empty())


func _test_debris() -> void:
	await _setup(60.0, false)
	var field: Node2D = _feel.debris(_level)
	field.clear()
	for i in 30:
		field.spray(ARENA + Vector2(0, -20), 1, Color.RED, 20, 1.0)
	_check("uçuşanların sayısı sınırlı", field.bits.size() == field.max_bits)
	await _frames(40)
	_check("damlalar yerde iz bırakıyor (%d)" % field.stains.size(), field.stains.size() > 10)
	for i in 8:
		field.spray(ARENA + Vector2(0, -20), 1, Color.RED, 100, 1.0)
		await _frames(50)
	_check("izlerin sayısı sınırlı", field.stains.size() <= field.max_stains)
	await _frames(110)
	_check("uçuşanlar bitiyor", field.bits.is_empty())
	field.clear()


func _test_death() -> void:
	await _setup(30.0, true)
	var field: Node2D = _feel.debris(_level)
	_enemy.health.take_damage(_enemy.health.current - 1.0)
	await _tap(KEY_J)
	await _until(func(): return _enemy.is_dead())
	var most := 0.0
	var saw_kut := false
	for i in 150:
		most = maxf(most, _enemy.visual.dissolve)
		for bit: RefCounted in field.bits:
			saw_kut = saw_kut or bit.kind == 4 # HitDebris.Kind.KUT
		await physics_frame
	_check("ölen düşman dağılıyor ve gizleniyor", most > 0.9 and not _enemy.visible)
	_check("Kut oyuncuya akıyor", saw_kut)
	_enemy.reset()
	await process_frame
	_check("yeniden doğan düşman bütün", is_zero_approx(_enemy.visual.dissolve) and _enemy.visible)


func _test_look_ahead() -> void:
	await _setup(900.0, false)
	_key(KEY_D, true)
	await _frames(70)
	var ahead: float = _player.camera.offset.x
	_check("kamera koşulan yöne bakıyor (%.1f)" % ahead, ahead > 5.0 and ahead <= _player.camera.look_ahead + 1.0)
	_key(KEY_D, false)
	_enemy.global_position = _player.global_position + Vector2(-120, 0)
	_enemy.state_machine.transition_to(&"Chase")
	await _frames(150)
	_check("arkada düşman varken öne bakmıyor (%.1f)" % _player.camera.offset.x, absf(_player.camera.offset.x) < 2.0)


func _test_vitals() -> void:
	await _setup(400.0, false)
	var overlay: CanvasLayer = _player.get_node("VitalOverlay")
	_player.health.reset()
	await _frames(90)
	_check("can doluyken ekran temiz", not overlay.veil.visible)
	_player.health.take_damage(_player.health.max_health * 0.2)
	await _frames(2)
	_check("yaralanınca ekran kenarı kızarıyor", overlay.veil.visible)
	await _frames(90)
	_check("kızarıklık sönüyor", not overlay.veil.visible)
	var beats := [0]
	var count := func(id: StringName) -> void: beats[0] += int(id == &"heartbeat")
	_audio.played.connect(count)
	_player.health.take_damage(_player.health.max_health * 0.65)
	await _frames(180)
	_check("can azalınca kalp atıyor (%d)" % beats[0], overlay.veil.visible and beats[0] >= 2 and beats[0] <= 5)
	_player.health.reset()
	await _frames(90)
	_check("iyileşince uyarı kalkıyor", not overlay.veil.visible)
	_audio.played.disconnect(count)


func _test_duck() -> void:
	var volume: float = _audio.get_volume(&"Music")
	_audio.duck(-9.0, 0.2)
	await _frames(8)
	_check("ağır darbede müzik kısılıyor", _audio._duckers[0].volume_db < -5.0)
	_check("ayardaki gürlük değişmiyor", is_equal_approx(_audio.get_volume(&"Music"), volume))
	await _frames(90)
	_check("müzik geri açılıyor", is_zero_approx(_audio._duckers[0].volume_db))


func _setup(gap: float, enemy_active: bool) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_K, KEY_L, KEY_SHIFT, KEY_SPACE]:
		_key(code, false)
	_enemy.reset()
	_enemy.set_physics_process(false)
	await _frames(30)
	_player.respawn(ARENA)
	_player.facing = 1
	_enemy.global_position = ARENA + Vector2(gap, 0.0)
	await _frames(3)
	_enemy.set_physics_process(enemy_active)


func _until(condition: Callable, limit := 400) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame
	_check("beklenen an geldi", false)


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


## Testler oyuncunun gerçek kaydına dokunmaz.
func _isolate_save() -> void:
	var save_manager := root.get_node("SaveManager")
	save_manager.save_path = "user://test_save.json"
	save_manager.delete_save()
	save_manager.load_game()


func _state(node: Node) -> String:
	return node.state_machine.current.name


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
	_checks += 1
	_failures += int(not passed)
