extends SceneTree
## Zırh testi: kaftanla başlanıyor mu, mağaradaki kuyak alınıp giyiliyor mu, hasarı azaltıyor mu,
## taklayı ağırlaştırıyor mu, çizimi değiştiriyor mu, heybeden değişiyor mu, kaydediliyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_zirh.gd

const LEVEL := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const KUYAK_AT := Vector2(2544.0, 624.0)

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()
	await _test_start()
	_test_looks()
	var light_damage := await _hit_damage()
	var light_roll := await _roll()
	await _test_pickup()
	await _test_heavy(light_damage, light_roll)
	await _test_heybe()
	await _test_saved()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_start() -> void:
	_check("yeni oyun kürk yakalı kaftanla başlıyor", _player.armor.id == "kaftan" and _game.armor_id == ""
			and _player.owned_armors().size() == 1)
	_check("kaftanda alp'in kendi çizimi", _player.visual.sprite.sprite_frames == load("res://assets/sprites/alp_uzun_frames.tres"))
	var pickup: Node2D = _level.get_node("FallenKuyak")
	var space := _level.get_world_2d().direct_space_state
	var ray := PhysicsRayQueryParameters2D.create(pickup.global_position + Vector2(0, -8), pickup.global_position + Vector2(0, 8), 1)
	_check("mağaradaki kuyak yerde duruyor", not space.intersect_ray(ray).is_empty())


## Her silah her zırhla kendi çizimini taşır; hareketleri ve kare sayıları kaftandakiyle aynıdır (vuruş anı kaymaz).
func _test_looks() -> void:
	var weapons: Array = _player.weapons.duplicate()
	weapons.append(load("res://data/weapons/kizgin_sis.tres"))
	var seen := {}
	var faults := PackedStringArray()
	for weapon in weapons:
		for armor in _player.armors:
			var frames: SpriteFrames = armor.frames_for(weapon)
			var label := "%s+%s" % [weapon.id, armor.id]
			if seen.has(frames):
				faults.append(label + " başkasının çizimi")
			seen[frames] = true
			for animation in weapon.frames.get_animation_names():
				if animation == &"Kopus": # Yalnızca kaftanla oynanan sahne
					continue
				if not frames.has_animation(animation) or frames.get_frame_count(animation) != weapon.frames.get_frame_count(animation):
					faults.append("%s %s" % [label, animation])
	_check("%d silah × %d zırh: hepsinin kendi çizimi tam %s" % [weapons.size(), _player.armors.size(), faults], faults.is_empty() and seen.size() == 35)


func _test_pickup() -> void:
	_player.respawn(KUYAK_AT + Vector2(-80.0, 0.0))
	await _frames(10)
	_key(KEY_D, true)
	await _until(func() -> bool: return _game.has_flag("armor:kuyak"), 120)
	_key(KEY_D, false)
	await _frames(10)
	_check("kuyak kendiliğinden giyilmiyor", _player.armor.id == "kaftan")
	_player.wear(load("res://data/armors/kuyak.tres"))
	_check("kuyak heybeden giyiliyor", _player.armor.id == "kuyak" and _game.has_flag("armor:kuyak")
			and not _level.has_node("FallenKuyak"))
	await _sheet_ready()
	_check("çizim kuyaklı alp'e dönüyor",
			_player.visual.sprite.sprite_frames == load("res://assets/sprites/alp_kuyak_frames.tres"))
	_game.set_flag("weapon:balta")
	_player.equip(load("res://data/weapons/axe.tres"))
	await _sheet_ready()
	_check("baltayla kuyaklı baltalı alp çiziliyor",
			_player.visual.sprite.sprite_frames == load("res://assets/sprites/alp_balta_kuyak_frames.tres"))
	await _tap(KEY_F)


func _test_heavy(light_damage: float, light_roll: Vector2) -> void:
	var damage := await _hit_damage()
	_check("kuyak hasarı daha çok azaltıyor (%.1f < %.1f)" % [damage, light_damage], damage < light_damage * 0.8)
	var roll := await _roll()
	_check("kuyakla takla daha yavaş (%.0f < %.0f)" % [roll.x, light_roll.x], roll.x < light_roll.x * 0.9)
	_check("kuyakla takla daha çok soluk ister (%.1f > %.1f)" % [roll.y, light_roll.y], roll.y > light_roll.y * 1.2)


func _test_heybe() -> void:
	# Zırhın çizimi arka planda gelir, süresi bilgisayara bağlıdır: o arada kimse alp'i vurmasın.
	for enemy in get_nodes_in_group("enemies"):
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	var heybe: Node = _level.heybe
	await _tap(KEY_I)
	heybe.show_tab(1)
	_check("zırhlar sekmesinde iki zırh", heybe.items.size() == 2 and heybe._mark(heybe.items[1]) == "*"
			and heybe.stats_label.text.begins_with("Savunma"))
	_check("kuyak ağır yazıyor", heybe._stats(heybe.items[1]).contains("Ağır"))
	heybe.select(0)
	await _tap(KEY_ENTER)
	await _sheet_ready()
	_check("Enter kaftanı giydiriyor", _player.armor.id == "kaftan" and _game.armor_id == "kaftan"
			and _player.visual.sprite.sprite_frames == load("res://assets/sprites/alp_uzun_frames.tres"))
	await _tap(KEY_I)
	await _tap(KEY_J)
	await _tap(KEY_I)
	heybe.select(1)
	await _tap(KEY_ENTER)
	_check("saldırırken zırh değişmiyor", _player.armor.id == "kaftan" and heybe.hint_label.text == "Zırh ancak dururken değişir")
	await _tap(KEY_I)
	await _frames(60)
	await _tap(KEY_I)
	heybe.select(1)
	await _tap(KEY_ENTER)
	await _tap(KEY_I)
	_check("kuyak yeniden giyiliyor", _player.armor.id == "kuyak")


func _test_saved() -> void:
	_save.save_game()
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	_check("giyilen zırh kayıttan geliyor", _player.armor.id == "kuyak" and not _level.has_node("FallenKuyak")
			and _player.visual.sprite.sprite_frames == load("res://assets/sprites/alp_kuyak_frames.tres"))


## Oyuncuya 100 hasarlık bir vuruş; düşen canı döndürür.
func _hit_damage() -> float:
	_player.restore()
	await _frames(70)
	var before: float = _player.health.current
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_light_1.tres")
	hit.damage = 30.0
	hit.direction = 1
	_player.hurtbox.receive(hit)
	var lost: float = before - _player.health.current
	await _until(func() -> bool: return _state() == "Idle", 120)
	_player.restore()
	return lost


## Takla: x hızı ve harcanan stamina.
func _roll() -> Vector2:
	_player.restore()
	await _frames(60)
	var before: float = _player.stamina.current
	await _tap(KEY_SHIFT)
	await _until(func() -> bool: return _state() == "Roll", 20)
	await _frames(2)
	var result := Vector2(absf(_player.velocity.x), before - _player.stamina.current)
	await _until(func() -> bool: return _state() == "Idle", 120)
	return result


func _state() -> String:
	return _player.state_machine.current.name


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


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


## Çizim arka planda yüklenir; testte saat oyundan hızlı aktığı için gerçek zamanla beklenir.
func _sheet_ready() -> void:
	var limit := Time.get_ticks_msec() + 10000
	while _player._sheet != "" and Time.get_ticks_msec() < limit:
		await physics_frame
