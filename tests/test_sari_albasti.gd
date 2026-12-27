extends "res://tests/test_albasti.gd"
## Sarı Albastı testi (OT-16): Oba'nın eski mezar odasının mini boss'u. Kız ve teke kılığı, post, duvara toslama, yalvarış.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_sari_albasti.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"


func _run() -> void:
	seed(5)
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_game.skip_boss_intros = true
	await _open_level()
	_enter_arena()
	await _until(func() -> bool: return _arena.is_fighting)
	_check("savaş başlıyor, kız kılığında", _arena.is_fighting and not _boss.is_goat)
	await _setup(45.0, "Attack")
	await _until(func() -> bool: return _state() == "Chase")
	_check("pençe yaralıyor", _player.health.current < _player.health.max_health)
	await _setup(45.0, "Attack")
	await _until(func() -> bool: return _boss.hitbox.progress() > 0.9)
	_key(KEY_L, true)
	await _until(func() -> bool: return _state() == "Stunned", 30)
	_key(KEY_L, false)
	_check("pençe parry ediliyor", _state() == "Stunned")

	await _setup(120.0, "Shift")
	await _until(func() -> bool: return _state() == "Chase", 120)
	_check("tekeye dönüyor", _boss.is_goat and _boss.visual.sprite.sprite_frames == _boss.boss_stats().goat_frames)
	_freeze_boss()
	await _setup(30.0, "")
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _frames(25)
	var through: float = before - _boss.health.current
	_check("post kılıcı tutuyor (%.1f)" % through, through > 0.0 and through < 15.0)
	_check("kutu yalnızca tekeyken koparılıyor", _boss.can_be_ripped())
	_boss.rip_kut(2.8)
	_check("ruh postu koparıyor: kız diz çöküyor, bitiriciye açık", not _boss.is_goat and _state() == "Stunned" and _boss.is_ripped
			and not _boss.can_be_ripped())

	_boss.take_shape(true)
	await _setup(150.0, "Charge")
	await _until(func() -> bool: return _state() == "Stunned", 400)
	_check("koşu yaralıyor", _player.health.current < _player.health.max_health)
	_check("duvara toslayınca kılığı düşüyor", _state() == "Stunned" and not _boss.is_goat)
	await _test_second_charge()
	_boss.take_shape(true)
	await _setup(110.0, "Hoof")
	await _until(func() -> bool: return _state() == "Chase", 200)
	_check("şahlanıp iniyor", _player.health.current < _player.health.max_health)

	await _setup(30.0, "")
	_boss.take_shape(false)
	_boss.health.current = _boss.health.max_health * 0.3 + 3.0
	await _tap(KEY_J)
	await _frames(20)
	_check("canı azalınca diz çöküp söz veriyor", _state() == "Plea" and _level.hud.subtitle_label.text.contains("Dokunma"))
	var pleading: float = _boss.health.current
	var cut := HitInfo.new()
	cut.attack = load("res://data/attacks/sword_heavy.tres")
	cut.damage = 42.0
	_check("yalvarırken vurulmuyor, koparılmıyor", _boss.hurtbox.receive(cut) == 0 and _boss.health.current == pleading and not _boss.can_be_ripped())
	_boss.set_physics_process(true)
	await _until(func() -> bool: return _state() == "Charge", 250)
	_check("sözü hile: tekeye dönüp koşuyor", _state() == "Charge" and _boss.is_goat)
	await _free_fight()
	await _win()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Öfkeli teke duvardan döner ve bir daha koşar; ikinci koşu da öbür duvara kadar sürer (OT-170).
func _test_second_charge() -> void:
	_boss.take_shape(true)
	_boss.is_enraged = true
	await _setup(150.0, "Charge")
	var farthest := -INF
	var nearest := INF
	var turns := 0
	var facing: int = _boss.facing
	for i in 700:
		await physics_frame
		_player.health.reset()
		farthest = maxf(farthest, _boss.position.x)
		nearest = minf(nearest, _boss.position.x)
		if _boss.facing != facing:
			facing = _boss.facing
			turns += 1
		if _state() != "Charge":
			break
	_boss.is_enraged = false
	_check("öfkeli teke ikinci koşuda takılmıyor: %d dönüş, %d px" % [turns, farthest - nearest], turns == 1 and farthest - nearest > 600.0 and _state() == "Stunned")


func _free_fight() -> void:
	var seen := {}
	var outside := false
	_boss.set_physics_process(true)
	_boss.health.reset()
	for i in 5400:
		await physics_frame
		seen[_state()] = true
		_player.health.reset()
		if i % 120 == 0:
			_key(KEY_A, i % 240 == 0)
			_key(KEY_D, i % 240 != 0)
		outside = outside or _boss.position.x < 0.0 or _boss.position.x > 832.0 or _boss.position.y > 2.0
	_key(KEY_A, false)
	_key(KEY_D, false)
	var missing := ["Chase", "Attack", "Shift", "Charge", "Hoof", "Teleport", "Stunned"].filter(func(move: String) -> bool: return not seen.has(move))
	_check("serbest dövüşte bütün hamleler %s" % [missing], missing.is_empty())
	_check("arenadan çıkmıyor", not outside)


func _win() -> void:
	var kut: int = _game.kut
	_boss.die()
	await _frames(60)
	_check("yenilince Kut, Alazlama ve yol", _game.kut == kut + _boss.stats.kut_reward and _level.get_node("Alazlama").visible
			and _arena.get_node("ExitDoor/CollisionShape2D").disabled)


func _open_level() -> void:
	_level = load(OBA).instantiate()
	root.add_child(_level)
	_player = _level.get_node("Player")
	_arena = _level.get_node("SariArena")
	_boss = _arena.get_node("Boss")
	await _frames(5)
