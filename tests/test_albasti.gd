extends SceneTree
## Albastı savaşı testi.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_albasti.gd

const LEVEL := "res://scenes/levels/oba/mezar_yolu.tscn"
const ACTIVE := 2 # Hitbox.Phase.ACTIVE

var _failures := 0
var _game: Node
var _save: Node
var _level: Node2D
var _player: CharacterBody2D
var _arena: Node2D
var _boss: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	seed(5)
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	root.get_node("GameManager").skip_boss_intros = true # Giriş ayrı sınanıyor (test_boss_giris)
	await _open_level()

	await _test_start()
	await _test_claws()
	await _test_parry()
	await _test_slam()
	await _test_slam_poses()
	await _test_teleport()
	await _test_phase_two()
	await _test_clone()
	await _test_form_three()
	await _test_player_death()
	await _test_long_fight()
	await _test_victory()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_start() -> void:
	_check("savaş kendiliğinden başlamıyor", not _arena.is_fighting and _state() == "Idle"
			and not _level.hud.boss_panel.visible)
	# Gerçek giriş: ön odadan sağa yürüyüp arenaya in.
	_player.respawn(Vector2(_arena.position.x - 60.0, _arena.position.y - 80.0))
	_key(KEY_D, true)
	await _until(func() -> bool: return _arena.is_fighting, 200)
	_key(KEY_D, false)
	await _frames(5)
	_check("arenaya girince savaş başlıyor", _arena.is_fighting and _state() != "Idle"
			and _level.hud.boss_panel.visible)
	_freeze_boss()
	_key(KEY_A, true)
	for i in 4:
		_key(KEY_SPACE, true)
		await _frames(25)
		_key(KEY_SPACE, false)
		await _frames(25)
	_key(KEY_A, false)
	_check("kapı kaçışı engelliyor", _player.position.x > _arena.position.x)


func _test_claws() -> void:
	await _setup(45.0, "Attack")
	var damages := 0
	var last: float = _player.health.current
	for i in 120:
		await physics_frame
		if _player.health.current < last:
			damages += 1
			last = _player.health.current
		if _state() == "Chase":
			break
	_check("pençe kombosu hasar veriyor (%d isabet)" % damages, damages >= 1)


func _test_parry() -> void:
	await _setup(45.0, "Attack")
	await _until(func() -> bool: return _boss.hitbox.progress() > 0.9)
	_key(KEY_L, true)
	await _until(func() -> bool: return _state() == "Stunned", 30)
	_key(KEY_L, false)
	_check("pençe parry edilebiliyor", _state() == "Stunned")


func _test_slam() -> void:
	await _setup(150.0, "Slam")
	var top := _boss.position.y
	var marker_seen := false
	await _until(func() -> bool:
		top = minf(top, _boss.position.y)
		return _boss.slam_marker.visible)
	marker_seen = _boss.slam_marker.visible
	_check("oyuncunun üstüne yükseliyor, yer işaretli", marker_seen
			and absf(_boss.global_position.x - _player.global_position.x) < 20.0
			and _boss.position.y < -70.0)
	await _until(func() -> bool: return _boss.is_on_floor())
	await _frames(12)
	_check("yere çakılma hasar veriyor", _player.health.current < _player.health.max_health)

	await _setup(150.0, "Slam")
	await _until(func() -> bool: return _boss.slam_marker.visible)
	_key(KEY_A, true)
	await _tap(KEY_SHIFT)
	await _frames(60)
	_key(KEY_A, false)
	_check("takla ile çakılmadan kaçılıyor", _player.health.current == _player.health.max_health)
	_check("çakılma sonrası açık kalıyor", _state() == "Slam")


## Havadaki bölüm kendi pozlarıyla oynar; karanlıktaki göz katmanı gövdeyle aynı karede kalır.
func _test_slam_poses() -> void:
	await _setup(150.0, "Slam")
	_boss.phase = 2
	_boss.show_form(2)
	var sprite: AnimatedSprite2D = _boss.visual.sprite
	var seen: Array[StringName] = []
	var eyes_match := true
	var eyes_seen := false
	while _state() == "Slam":
		await physics_frame
		if sprite.animation not in seen:
			seen.append(sprite.animation)
		eyes_seen = eyes_seen or _boss.eye_glow.visible
		eyes_match = eyes_match and _boss.eye_glow.animation == sprite.animation
	_boss.phase = 1
	_boss.show_form(1)
	seen.erase(&"Chase")
	seen.erase(&"Chase_move")
	_check("çakılma pozları sırayla oynuyor %s" % [seen], seen == [&"slam_windup", &"Slam_rise",
			&"Slam_hover", &"Slam_drop", &"slam_active", &"slam_recovery"])
	_check("parlayan gözler gövdeyi izliyor", eyes_seen and eyes_match)


func _test_teleport() -> void:
	await _setup(150.0, "Teleport")
	await _frames(5)
	_check("ışınlanırken vurulamıyor", _boss.is_intangible)
	await _until(func() -> bool: return _state() != "Teleport")
	_check("oyuncunun arkasında beliriyor", _boss.global_position.x < _player.global_position.x
			and _boss.facing == 1 and _state() == "Attack" and not _boss.is_intangible)
	await _setup(150.0, "Teleport")
	_player.global_position.x = _arena.global_position.x + 15.0
	await _until(func() -> bool: return _state() != "Teleport")
	_check("duvar dibinde arenanın içinde kalıyor",
			_boss.global_position.x > _player.global_position.x)


func _test_phase_two() -> void:
	await _setup(30.0, "")
	_boss.health.take_damage(_boss.health.max_health * 0.34 - 5.0)
	await _tap(KEY_J)
	await _frames(20)
	_check("üçte bir can gidince form 2", _boss.phase == 2 and _state() == "PhaseShift")
	_check("ilk çizim kambur", _boss.shown_form == 1)
	_check("dönüşürken alp yaralanmıyor", _player._hurt_protection_left > 3.0)
	_boss.set_physics_process(true)
	await _until(func() -> bool: return get_node_count_in_group(&"boss_minions") > 0)
	_check("dört ayak üstünde: çizim ve alçak vuruş alanı", _boss.shown_form == 2 and _boss.hurt_shape.shape.size.y < 90.0
			and _boss.hurt_shape.shape.size.x > 100.0)
	_check("klonlar çağrılıyor", get_node_count_in_group(&"boss_minions") == 2)
	await _until(func() -> bool: return _arena.darkness.strength >= 1.0)
	_check("arena kararıyor", is_equal_approx(_arena.darkness.strength, 1.0))

	_freeze_boss()
	_player.global_position.x = _arena.global_position.x + 190.0
	_boss.visual.tint = Color.WHITE
	_boss.global_position = _arena.global_position + Vector2(335.0, 0.0)
	await _frames(3)
	var dark: float = _boss.visual.visibility
	_boss.global_position = _arena.global_position + Vector2(416.0, 0.0)
	await _frames(3)
	_check("karanlıkta görünmüyor, ateş başında görünüyor (%.2f / %.2f)" % [dark, _boss.visual.visibility],
			dark < 0.1 and _boss.visual.visibility > 0.8)


	# Alçak gövde: yerden savrulan kılıç üstünden boşa geçmez
	for gap: float in [40.0, 62.0]:
		_boss.global_position = _player.global_position + Vector2(gap, 0.0)
		_boss.facing = -1
		_player.facing = 1
		await _frames(3)
		var before: float = _boss.health.current
		await _tap(KEY_J)
		await _frames(30)
		_check("kılıç dört ayaklıya değiyor (%d px)" % gap, _boss.health.current < before)


func _test_clone() -> void:
	var clones := get_nodes_in_group(&"boss_minions")
	_check("klonlar sahnede", clones.size() == 2)
	if clones.size() < 2:
		return
	clones[1].set_physics_process(false)
	_player.health.reset()
	_player.global_position = clones[0].global_position - Vector2(35.0, 0.0)
	_player.facing = 1
	await _until(func() -> bool: return not is_instance_valid(clones[0]), 300)
	_check("klon saldırdıktan sonra dağılıyor", not is_instance_valid(clones[0]))
	await _frames(40)
	_player.global_position = clones[1].global_position - Vector2(30.0, 0.0)
	_player.facing = 1
	await _frames(5)
	clones[1].set_physics_process(true)
	clones[1].set_physics_process(false)
	await _tap(KEY_J)
	await _frames(15)
	_check("kılıç klonun içinden geçiyor (OD-12)", is_instance_valid(clones[1]) and not clones[1].is_dead())
	_check("klon bedendeyken yarı saydam", is_instance_valid(clones[1]) and clones[1].visual.modulate.a < 0.9)
	if is_instance_valid(clones[1]):
		clones[1].rip_kut(1.0)
		await _frames(2)
	_check("ruh kutunu koparınca klon dağılıyor", not is_instance_valid(clones[1]) or clones[1].is_dead())


## OD2-10: form 3'te Albastı hayalettir; kılıç işlemez, ruh kutunu koparınca bir süre ete kemiğe bürünür.
func _test_form_three() -> void:
	await _setup(30.0, "")
	_boss.is_intangible = false
	_boss.health.current = _boss.health.max_health * 0.33 + 4.0
	await _tap(KEY_J)
	await _frames(20)
	_check("son üçte birde form 3'e geçiyor", _boss.phase == 3 and _state() == "PhaseShift")
	_boss.set_physics_process(true)
	await _until(func() -> bool: return _state() == "Chase", 420)
	_check("saçtan yükselen: çizim değişti", _boss.shown_form == 3 and _boss.visual.outline.a > 0.0)
	_check("hayalete dönüşüyor, klonlar gidiyor", _boss.is_ghost and _boss._clones.is_empty())
	await _frames(25)
	_check("hayalet yarı saydam", _boss.visual.modulate.a < 0.6)
	await _setup(30.0, "")
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _frames(25)
	_check("kılıç hayaletin içinden geçiyor, nedeni yazıyor", is_equal_approx(_boss.health.current, before)
			and _level.hud.subtitle_label.text.contains("ruh"))
	_check("ruh kutunu koparabiliyor", _boss.can_be_ripped())
	_boss.rip_kut(2.8)
	_boss.set_physics_process(true)
	_check("kutu kopunca diz çöküyor, yeniden koparılamıyor", _state() == "Stunned" and not _boss.can_be_ripped())
	_player.facing = 1
	await _tap(KEY_J)
	await _frames(25)
	_check("ete kemiğe bürününce kılıç işliyor", _boss.health.current < before)
	var solid := 0
	while not _boss.is_ghost and solid < 1200:
		await physics_frame
		_player.health.reset()
		solid += 1
	_check("bir süre sonra yeniden hayalet oluyor (%.1f sn)" % (solid / 60.0), _boss.is_ghost and solid > 240 and solid < 900)


func _test_player_death() -> void:
	_boss.set_physics_process(true)
	_boss.summon_clones()
	_player.die()
	await _frames(230)
	_check("ölünce savaş sıfırlanıyor", not _arena.is_fighting and _state() == "Idle"
			and _boss.phase == 1 and _boss.health.current == _boss.health.max_health
			and not _level.hud.boss_panel.visible)
	_check("form çizimi başa dönüyor", _boss.shown_form == 1 and _boss.lights.shown > 0)
	_check("karanlık ve klonlar gidiyor", _arena.darkness.strength <= 0.0
			and get_node_count_in_group(&"boss_minions") == 0)


## Yapay zekâ kendi hâline bırakılır: iki dakikalık dövüşte tüm hamleler görülmeli, arenadan çıkmamalı.
func _test_long_fight() -> void:
	_enter_arena()
	await _until(func() -> bool: return _arena.is_fighting)
	seed(5) # Dövüş önceki denemelerin harcadığı zarlara bağlı kalmasın
	var seen := {}
	var out_of_bounds := false
	var direction_key := KEY_D
	for i in 7200:
		await physics_frame
		seen[_state()] = true
		_player.health.reset()
		if i == 1800:
			_boss.health.take_damage(_boss.health.max_health * 0.34)
		if i == 4200:
			_boss.health.take_damage(_boss.health.max_health * 0.33)
		if i % 400 == 0 and _boss.can_be_ripped():
			_boss.rip_kut(2.8)
		if i % 90 == 0:
			_key(direction_key, false)
			direction_key = [KEY_A, KEY_D].pick_random()
			_key(direction_key, true)
		if i % 70 == 0:
			_key(KEY_J, true)
		if i % 70 == 3:
			_key(KEY_J, false)
		if _boss.health.current < (_boss.health.max_health * 0.4 if i < 4200 else 100.0):
			_boss.health.heal(150.0) # Test oyuncusu ölümsüz; boss da ölmesin.
		var local: Vector2 = _boss.position
		out_of_bounds = out_of_bounds or local.x < 0.0 or local.x > 832.0 or local.y > 2.0 or local.y < -256.0
	_key(direction_key, false)
	_key(KEY_J, false)
	var missing: Array[String] = []
	for move: String in ["Chase", "Attack", "Slam", "Teleport", "PhaseShift", "Summon", "Lash", "Dash", "Fade", "Stunned"]:
		if not seen.has(move):
			missing.append(move)
	_check("uzun dövüşte tüm hamleler kullanılıyor %s" % [missing], missing.is_empty())
	_check("boss arenadan çıkmıyor", not out_of_bounds)
	_level.restart()
	await _frames(100)


func _test_victory() -> void:
	_enter_arena()
	await _until(func() -> bool: return _arena.is_fighting)
	var kut: int = _game.kut
	_freeze_boss()
	_boss.health.take_damage(_boss.health.max_health - 1.0)
	_boss.phase = 2
	_player.global_position = _boss.global_position - Vector2(30.0, 0.0)
	_player.facing = 1
	await _frames(5)
	await _tap(KEY_J)
	await _frames(20)
	_boss.set_physics_process(true)
	_check("boss ölüyor ve Kut veriyor", _boss.is_dead() and _game.kut == kut + _boss.stats.kut_reward)
	_check("zaferle savaş bitiyor", not _arena.is_fighting and not _level.hud.boss_panel.visible
			and _level.hud.title_label.visible)
	await _frames(340)
	_level.restart()
	await _frames(5)
	_check("yenilen boss dirilmiyor", _boss.is_dead() and not _boss.visible)

	kut = _game.kut
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	_check("zafer ve Kut kayıtta", _game.kut == kut and _arena.is_defeated())
	_enter_arena()
	await _frames(30)
	_check("yeniden girince savaş yok", not _arena.is_fighting and not is_instance_valid(_boss))


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	_player = _level.get_node("Player")
	_arena = _level.get_node("AlbastiArena")
	_boss = _arena.get_node("Boss")
	await _frames(5)


func _enter_arena() -> void:
	_player.respawn(_arena.global_position + Vector2(90.0, 0.0))


## Oyuncuyu arenanın ortasına, boss'u `gap` px sağına koyup istenen hamleyi başlatır.
func _setup(gap: float, move: String) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_L, KEY_SHIFT]:
		_key(code, false)
	_freeze_boss()
	await _frames(40)
	_player.respawn(_arena.global_position + Vector2(220.0, 0.0))
	_player.facing = 1
	_boss.global_position = _player.global_position + Vector2(gap, 0.0)
	_boss.velocity = Vector2.ZERO
	_boss.facing = -1
	await _frames(3)
	if not move.is_empty():
		_boss.state_machine.transition_to(move)
		_boss.set_physics_process(true)


func _freeze_boss() -> void:
	_boss.state_machine.transition_to(&"Chase")
	_boss.set_physics_process(false)


func _state() -> String:
	return _boss.state_machine.current.name


func _until(condition: Callable, limit := 600) -> void:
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
