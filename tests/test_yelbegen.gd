extends SceneTree
## Yelbegen savaşı testi.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_yelbegen.gd

const LEVEL := "res://scenes/levels/orman/kara_orman.tscn"
const ACTIVE := 2 # Hitbox.Phase.ACTIVE
const RECOVERY := 3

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
	seed(11)
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	root.get_node("GameManager").skip_boss_intros = true # Giriş ayrı sınanıyor (test_boss_giris)
	await _open_level()
	# Ulu Arçura ve iniş ayrı sınanıyor (test_mini_boss)
	_game.set_flag(LEVEL + ":ulu_arcura")
	_level.get_node("UluArcura").reset()
	_arena._show_boss(_boss.global_position)

	await _test_thorns()
	await _test_start()
	await _test_middle()
	await _test_bite()
	await _test_pound()
	await _test_charge()
	await _test_hide()
	await _test_breath()
	await _test_phase_two()
	await _test_phase_two_moves()
	await _test_devour_interrupted()
	await _test_player_death()
	await _test_long_fight()
	await _test_victory()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_thorns() -> void:
	var thorns: Node2D = _level.get_node("ThornWall")
	var seal: Node2D = _level.get_node("SealThorns")
	_player.respawn(thorns.position + Vector2(-60, 0))
	await _frames(5)
	_key(KEY_D, true)
	await _frames(70)
	_key(KEY_D, false)
	_check("dikenler bedeni durduruyor", _player.position.x < thorns.position.x)
	for foe: Node in get_nodes_in_group(&"enemies"):
		if foe != _boss:
			foe.process_mode = Node.PROCESS_MODE_DISABLED
	_player.respawn(Vector2(207.5 * 16, 42 * 16)) # Düğüm artık kök galerisinin sonunda (OT-139)
	await _frames(20)
	await _tap(KEY_Q)
	_key(KEY_D, true)
	await _until(func() -> bool: return _player.spirit.target == seal, 120)
	_key(KEY_D, false)
	await _tap(KEY_J)
	_check("ruh ardındaki düğümü çözüyor", seal.is_untied and thorns.is_open)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 60)
	_player.respawn(thorns.position + Vector2(-60, 0))
	await _frames(5)


func _test_start() -> void:
	_check("uyuyor, savaş başlamadı", not _arena.is_fighting and _state() == "Idle")
	_player.respawn(_level.get_node("AgacAvci").position) # Ay gölünü test_ay_golu dener
	await _frames(5)
	_key(KEY_D, true)
	await _until(func() -> bool: return _arena.is_fighting, 500)
	_key(KEY_D, false)
	await _frames(5)
	_check("avcının evinden arenaya yürününce uyanıyor", _arena.is_fighting and _state() == "Rise" and _level.hud.boss_panel.visible)
	_check("uyanırken soluğu koparılamıyor", not _boss.breath.can_be_untied())
	await _until(func() -> bool: return _state() == "Chase", 200)
	_check("doğrulup yürüyor", _state() == "Chase")
	_freeze_boss()
	_key(KEY_A, true)
	for i in 4:
		_key(KEY_SPACE, true)
		await _frames(25)
		_key(KEY_SPACE, false)
		await _frames(25)
	_key(KEY_A, false)
	_check("kapı kaçışı engelliyor", _player.position.x > _arena.position.x)


func _test_bite() -> void:
	await _setup(75.0, "Attack")
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 120)
	_check("ısırık hasar veriyor", _player.health.current < _player.health.max_health)
	await _setup(75.0, "Attack")
	await _until(func() -> bool: return _boss.hitbox.progress() > 0.9)
	_key(KEY_L, true)
	await _until(func() -> bool: return _state() == "Stunned", 30)
	_key(KEY_L, false)
	_check("ısırık parry edilebiliyor", _state() == "Stunned")


func _test_pound() -> void:
	await _setup(75.0, "Pound")
	await _until(func() -> bool: return _boss.hitbox.phase == ACTIVE, 120)
	await _frames(8)
	_check("topuz hasar veriyor", _player.health.current < _player.health.max_health)
	await _setup(200.0, "Pound")
	await _until(func() -> bool: return _boss.hitbox.phase == ACTIVE, 120)
	await _frames(2)
	_check("iki toprak dalgası çıkıyor", get_node_count_in_group(&"projectiles") == 2)
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 90)
	_check("dalga yerde durana vuruyor", _player.health.current < _player.health.max_health)
	await _setup(200.0, "Pound")
	await _until(func() -> bool: return _boss.hitbox.phase == ACTIVE, 120)
	await _until(func() -> bool: return get_nodes_in_group(&"projectiles").any(
			func(wave: Node2D) -> bool: return absf(wave.global_position.x - _player.global_position.x) < 42.0), 90)
	_key(KEY_SPACE, true)
	await _frames(24)
	_key(KEY_SPACE, false)
	await _frames(60)
	_check("dalganın üstünden zıplanıyor", _player.health.current == _player.health.max_health)
	await _until(func() -> bool: return get_node_count_in_group(&"projectiles") == 0, 120)
	_check("dalgalar sönüyor", get_node_count_in_group(&"projectiles") == 0)


func _test_charge() -> void:
	await _setup(200.0, "Charge")
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 150)
	_check("koşu hasar veriyor", _player.health.current < _player.health.max_health)
	await _until(func() -> bool: return _boss.hitbox.phase == RECOVERY, 200)
	_check("duvarda duruyor (%.0f)" % _boss.position.x, _boss.position.x > 30.0 and _boss.position.x < 60.0)
	await _setup(200.0, "Charge")
	await _until(func() -> bool: return _boss.hitbox.phase == ACTIVE and _boss.global_position.x - _player.global_position.x < 102.0, 150)
	_key(KEY_D, true)
	await _tap(KEY_SHIFT)
	await _frames(40)
	_key(KEY_D, false)
	_check("takla ile içinden geçiliyor", _player.health.current == _player.health.max_health
			and _player.global_position.x > _boss.global_position.x)


func _test_hide() -> void:
	await _setup(40.0, "")
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _frames(25)
	var dealt: float = before - _boss.health.current
	var full: float = _player.weapon.light_combo[0].damage
	_check("kalın deri kılıcı tutuyor (%.1f / %.0f)" % [dealt, full], dealt > 0.0 and dealt < full * 0.5)


## Gerçek tuşlarla: ruhu çıkar, gezen soluğa yetiş, kopar, bedene dön ve bitirici vur.
func _test_breath() -> void:
	await _setup(130.0, "")
	_boss.health.reset()
	_player.tin.reset()
	_boss.breath.set_physics_process(true)
	var breath: Node2D = _boss.breath
	await _catch_breath()
	_check("ruh gezen soluğa yetişiyor", _player.spirit.target == breath)
	var tin: float = _player.tin.current
	await _tap(KEY_J)
	_check("soluğu kopunca diz çöküyor", _state() == "Breathless" and _boss.is_ripped
			and _player.tin.current < tin - _player.stats.rip_cost + 1.0)
	_boss.set_physics_process(true)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 60)
	_key(KEY_D, true)
	await _until(func() -> bool: return _boss.global_position.x - _player.global_position.x < 40.0, 120)
	_key(KEY_D, false)
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _until(func() -> bool: return _boss.health.current < before, 60)
	_check("bedene dönüp bitirici vurulabiliyor (%.0f)" % (before - _boss.health.current),
			before - _boss.health.current >= _player.weapon.execute_attack.damage * 1.2 and not _boss.is_ripped)
	await _frames(50)
	# Bitirici vuruş oyuncuyu öte yana geçirir; geri döner.
	await _tap(KEY_A if _player.global_position.x > _boss.global_position.x else KEY_D)
	before = _boss.health.current
	await _tap(KEY_J)
	await _until(func() -> bool: return _boss.health.current < before, 40)
	_check("diz çökmüşken tam hasar, açıklık sürüyor (%.0f)" % (before - _boss.health.current), _state() == "Breathless"
			and before - _boss.health.current >= _player.weapon.light_combo[0].damage * 0.99)
	await _until(func() -> bool: return _state() != "Breathless", 300)
	_check("doğrulunca soluk hemen geri koparılamıyor", _state() == "Chase" and not breath.can_be_untied())


func _test_phase_two() -> void:
	await _setup(40.0, "")
	_boss.health.reset()
	_boss.health.take_damage(_boss.health.max_health * 0.5 - 2.0)
	await _tap(KEY_J)
	await _frames(20)
	_check("yarı canda üç başı düşüyor", _boss.phase == 2 and _state() == "PhaseShift" and _boss.is_intangible
			and _boss.visual.sprite.sprite_frames == _boss.stats.wounded_frames)
	_check("faz 2'de can tam doluyor ve artıyor (OD-14, OT-61)", _boss.health.max_health == _boss.stats.max_health * _boss.stats.health_scale
			and _boss.health.current == _boss.health.max_health)
	_boss.set_physics_process(true)
	await _until(func() -> bool: return _state() == "Devour", 330)
	_check("faz 2'de dev büyüyor", _boss.visual.size_scale > 1.1)
	var fallen := get_nodes_in_group(&"falling_trees").filter(func(tree: Node) -> bool: return tree.is_fallen)
	_check("kükreyince çevredeki ağaçlar devriliyor (OD2-13, %d)" % fallen.size(), fallen.size() >= 5
			and fallen.all(func(tree: Node2D) -> bool: return absf(tree.rotation_degrees) > 60.0))
	_check("faz 2'de daha hızlı ve sert", _boss.hitbox.tempo > 1.1 and _boss.hitbox.power > 1.05 and _boss.current_combo().size() >= 2)
	_player.global_position.x = _arena.global_position.x + 60.0
	await _until(func() -> bool: return _boss.is_dark, 300)
	await _frames(80)
	_check("kesilmezse ayı yutuyor, vuruşu ağırlaşıyor, arena kararmıyor", _boss.is_dark and _arena.darkness.strength <= 0.01 and _boss.hitbox.power > 1.2)
	_boss._dark_left = 0.1
	await _frames(100)
	_check("ay bir süre sonra geri dönüyor", not _boss.is_dark and _arena.darkness.strength <= 0.01 and is_equal_approx(_boss.hitbox.power, _boss.stats.phase_two_power))


## OT-20, OT-21: kopan başlar, boyun yağmuru, yer yaran ve ay soluğu.
func _test_phase_two_moves() -> void:
	_boss.phase = 2
	var heads := get_nodes_in_group(&"severed_heads")
	_check("kopan üç baş arenada diri (%d)" % heads.size(), heads.size() == 3)
	await _setup(300.0, "")
	var head: Node2D = heads[0]
	head.global_position = _player.global_position + Vector2(24, 0)
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 160)
	_check("kopan baş yaklaşanı ısırıyor", _player.health.current < _player.health.max_health)
	await _frames(40)
	await _tap(KEY_J)
	await _frames(20)
	_check("bir vuruş başı susturuyor", head.is_quiet)
	head.global_position.x = _arena.global_position.x + 600.0

	await _setup(170.0, "Strike")
	var strikes := {}
	for i in 60 * 5:
		await physics_frame
		_player.health.reset() if i < 20 else null
		for node: Node in _arena.get_children():
			if str(node.get_script().resource_path if node.get_script() else "").ends_with("head_strike.gd"):
				strikes[node] = true
		if _state() != "Strike":
			break
	_check("boyun yağmurunda dört baş iniyor, duranı yaralıyor", strikes.size() == 4 and _player.health.current < _player.health.max_health)
	await _test_answers(head)

	for guard: bool in [false, true]:
		await _crush(guard, -1.0)
		_check("yer yaran %s yaralıyor ve savuruyor" % ("kalkan tutanı da" if guard else "duranı"), _player.health.current < _player.health.max_health
				and absf(_player.velocity.x) > 150.0)
	await _crush(false, 0.12)
	_check("tam zamanında takla kurtarıyor", _player.health.current == _player.health.max_health)
	await _crush(false, 0.27)
	_check("erken takla kurtarmıyor", _player.health.current < _player.health.max_health)

	await _setup(170.0, "")
	_boss.swallow_moon()
	_boss._dark_left = _boss.stats.dark_time - _boss.stats.moon_delay
	_check("ay karnındayken ay soluğu sırada", _boss.can_spew())
	_boss.state_machine.transition_to(&"MoonBreath")
	_boss.set_physics_process(true)
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 300)
	_check("ay soluğu yaralıyor", _player.health.current < _player.health.max_health)
	await _until(func() -> bool:
		_player.health.reset()
		return _state() != "MoonBreath", 900)
	_check("ışık sönüyor, ay kurtuluyor, soluğu yeniden koparılabiliyor (%s %s)" % [_state(), _boss.is_dark], _state() == "Chase" and not _boss.is_dark and _boss.breath.can_be_untied())
	await _sweep()
	_boss.phase = 1


## OT-61: 2. formun her hamlesinin bir karşılığı var.
func _test_answers(head: Node2D) -> void:
	await _setup(170.0, "Strike")
	var stuck: Node = null
	for i in 200:
		await physics_frame
		for node: Node in _arena.get_children():
			if node.has_method("_neck") and node.boss != null and node._has_landed:
				stuck = node
		if stuck != null:
			break
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 30.0
	hit.direction = 1
	var before: float = _boss.health.current
	stuck.hurtbox.receive(hit)
	_check("saplı kalan boyun tam yaralanıyor (%.0f)" % (before - _boss.health.current), before - _boss.health.current >= 29.0)

	await _setup(200.0, "")
	head.is_quiet = false
	head._set_mode(&"Idle", 1.0)
	head.global_position = _boss.global_position
	_boss.state_machine.transition_to(&"HeadThrow")
	_boss.set_physics_process(true)
	await _until(func() -> bool: return head._mode == &"Thrown", 120)
	_check("dev kopan başını savuruyor", head._mode == &"Thrown")
	await _until(func() -> bool: return head.global_position.distance_to(_player.global_position + Vector2(0, -24)) < 88.0, 90)
	await _tap(KEY_J)
	await _until(func() -> bool: return _state() == "Breathless", 120)
	_check("geri vurulan baş devi dize getiriyor", _state() == "Breathless" and _boss.is_ripped)
	await _setup(200.0, "")
	head.is_quiet = false
	head._set_mode(&"Idle", 1.0)
	head.global_position = _boss.global_position
	_boss.state_machine.transition_to(&"HeadThrow")
	_boss.set_physics_process(true)
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 200)
	_check("savrulan baş duranı yaralıyor", _player.health.current < _player.health.max_health)
	await _until(func() -> bool: return head._mode != &"Thrown", 120)
	head.global_position.x = _arena.global_position.x + 600.0

	await _setup(200.0, "Crush")
	await _until(func() -> bool: return _boss.is_club_stuck(), 200)
	hit.damage = 30.0
	hit.is_glancing = false
	before = _boss.health.current
	_boss.hurtbox.receive(hit)
	_check("topuzu saplıyken deri açık (%.0f)" % (before - _boss.health.current), before - _boss.health.current >= 29.0)


## lead: vuruşa bu kadar kala takla (sn); eksi ise takla yok.
func _crush(guard: bool, lead: float) -> void:
	await _setup(220.0, "Crush")
	_player.velocity = Vector2.ZERO
	if guard:
		_key(KEY_L, true)
	if lead > 0.0:
		await _until(func() -> bool: return _boss.hitbox.windup_left() <= lead, 200)
		await _tap(KEY_SHIFT)
	await _until(func() -> bool: return _boss.hitbox.phase == RECOVERY, 200)
	_key(KEY_L, false)


## Alçak savurma ayakta duranı vurur, zıplayanın altından geçer.
func _sweep() -> void:
	for jumps: bool in [false, true]:
		await _setup(90.0, "")
		for head: Node2D in get_nodes_in_group(&"severed_heads"): # Savrulmuş baş araya girmesin
			head.global_position.x = _arena.global_position.x + 600.0
		_boss.set_physics_process(true)
		_boss.state_machine.transition_to(&"Attack")
		_boss.hitbox.start(_boss.stats.phase_two_combos[1][0], _boss.facing)
		await _until(func() -> bool: return _boss.hitbox.windup_left() < 0.2, 120)
		if jumps:
			_key(KEY_SPACE, true)
		await _until(func() -> bool: return _boss.hitbox.phase == RECOVERY, 60)
		_key(KEY_SPACE, false)
		var is_hurt: bool = _player.health.current < _player.health.max_health
		_check("topuz savurması %s" % ("zıplayanın altından geçiyor" if jumps else "ayakta duranı vuruyor"), is_hurt != jumps)
		_freeze_boss()
		await _frames(30)


func _test_devour_interrupted() -> void:
	await _setup(130.0, "Devour")
	await _frames(40)
	await _catch_breath()
	await _tap(KEY_J)
	_check("ay yutarken soluğu koparılabiliyor", _state() == "Breathless" and not _boss.is_dark)
	await _frames(100)
	_check("ay kurtuluyor", _arena.darkness.strength <= 0.01)
	await _until(func() -> bool: return _state() != "Breathless", 60 * 3)
	_check("bu kez daha uzun diz çöküyor", _state() == "Breathless")
	await _tap(KEY_Q)


func _test_player_death() -> void:
	_boss.state_machine.transition_to(&"Devour")
	_player.die()
	await _frames(230)
	_check("ölünce savaş sıfırlanıyor", not _arena.is_fighting and _state() == "Idle" and _boss.phase == 1
			and _boss.health.current == _boss.health.max_health and _boss.health.max_health == _boss.stats.max_health
			and _boss.visual.size_scale == 1.0 and not _level.hud.boss_panel.visible)
	_check("ağaçlar yine ayakta", get_nodes_in_group(&"falling_trees").all(func(tree: Node2D) -> bool: return tree.rotation == 0.0))
	_check("başları ve ay geri geliyor", _arena.darkness.strength <= 0.01 and not _boss.is_dark
			and _boss.visual.sprite.sprite_frames != _boss.stats.wounded_frames)


## Yapay zekâ kendi hâline bırakılır: en az iki dakikalık dövüşte tüm hamleler görülmeli, arenadan çıkmamalı.
## Hamle seçimi zardır: eksik kalan varsa her faz en çok LONGEST kare daha sürer.
const FIRST_MOVES := ["Rise", "Chase", "Attack", "Pound", "Charge"]
const SECOND_MOVES := ["PhaseShift", "Devour", "Strike", "HeadThrow", "Crush", "MoonBreath"]
const LONGEST := 7200


func _test_long_fight() -> void:
	_enter_arena()
	await _until(func() -> bool: return _arena.is_fighting)
	var seen := {}
	var out_of_bounds := false
	var direction_key := KEY_D
	var was_seen := func(move: String) -> bool: return seen.has(move)
	var turned := -1 # İkinci fazın başladığı kare
	for i in 7800 + LONGEST * 2:
		if turned >= 0 and i >= turned + 5700 and (SECOND_MOVES.all(was_seen) or i >= turned + 5700 + LONGEST):
			break
		await physics_frame
		seen[_state()] = true
		_player.health.reset()
		if turned < 0:
			_boss.health.reset() # Alp'in vuruşları ilk fazı erken bitirmesin
		if turned < 0 and i >= 2100 and (FIRST_MOVES.all(was_seen) or i >= 2100 + LONGEST):
			turned = i
			_boss.health.take_damage(_boss.health.max_health * 0.5)
		if i % 90 == 0:
			_key(direction_key, false)
			direction_key = [KEY_A, KEY_D].pick_random()
			_key(direction_key, true)
		# Boss'un bedeni yol keser: duvara sıkışan alp ancak taklayla çıkar, yoksa uzak hamleler hiç gelmez.
		if i % 180 == 40:
			_key(KEY_SHIFT, true)
		if i % 180 == 44:
			_key(KEY_SHIFT, false)
		if i % 70 == 0:
			_key(KEY_J, true)
		if i % 70 == 3:
			_key(KEY_J, false)
		if _boss.health.current < 100.0:
			_boss.health.heal(150.0) # Test oyuncusu ölümsüz; boss da ölmesin.
		var local: Vector2 = _boss.position
		out_of_bounds = out_of_bounds or local.x < 0.0 or local.x > 640.0 or absf(local.y) > 2.0
	_key(direction_key, false)
	_key(KEY_J, false)
	_key(KEY_SHIFT, false)
	var missing: Array[String] = []
	for move: String in FIRST_MOVES + SECOND_MOVES:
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
	_boss.phase = 2
	_boss.health.take_damage(_boss.health.max_health - 1.0)
	_player.global_position = _boss.global_position - Vector2(40.0, 0.0)
	_player.facing = 1
	await _frames(5)
	await _tap(KEY_J)
	await _frames(20)
	_boss.set_physics_process(true)
	_check("boss ölüyor ve Kut veriyor", _boss.is_dead() and _game.kut == kut + _boss.stats.kut_reward)
	_check("zaferle savaş bitiyor", not _arena.is_fighting and not _level.hud.boss_panel.visible
			and _level.hud.title_label.visible and not _boss.breath.can_be_untied())
	await _frames(220)
	_level.restart()
	await _frames(5)
	_check("yenilen boss dirilmiyor", _boss.is_dead() and not _boss.visible)
	kut = _game.kut
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	_check("zafer, Kut ve açılan diken kayıtta", _game.kut == kut and _arena.is_defeated() and _level.get_node("ThornWall").is_open)
	_enter_arena()
	await _frames(30)
	_check("yeniden girince savaş yok", not _arena.is_fighting and not is_instance_valid(_boss))


func _catch_breath() -> void:
	await _tap(KEY_Q)
	var held := {}
	for i in 200:
		if _player.spirit.target == _boss.breath:
			break
		var away: Vector2 = _boss.breath.global_position - _player.spirit.global_position
		var wanted := {KEY_A: away.x < -8.0, KEY_D: away.x > 8.0, KEY_W: away.y < -8.0, KEY_S: away.y > 8.0}
		for code: Key in wanted:
			if held.get(code, false) != wanted[code]:
				_key(code, wanted[code])
				held[code] = wanted[code]
		await physics_frame
	for code: Key in held:
		_key(code, false)


func _test_middle() -> void:
	var lost: Array = await _middle_hit()
	_check("devin ortasındaki vuruş deriye işliyor", lost[0] > 0.0)

## OD-03/04: alp boss'un tam ortasındayken hafif vuruş gövdeye ulaşır.
func _middle_hit() -> Array:
	await _setup(0.0, "")
	_boss.health.reset()
	if "_guard_left" in _boss:
		_boss._guard_left = 0.0
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _frames(14)
	return [before - _boss.health.current]


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	_player = _level.get_node("Player")
	_arena = _level.get_node("YelbegenArena")
	_boss = _arena.get_node("Boss")
	await _frames(5)


func _enter_arena() -> void:
	_player.respawn(_arena.global_position + Vector2(90.0, 0.0))


## Oyuncuyu arenanın ortasına, boss'u `gap` px sağına koyup istenen hamleyi başlatır.
func _setup(gap: float, move: String) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_W, KEY_J, KEY_L, KEY_SHIFT, KEY_SPACE]:
		_key(code, false)
	_freeze_boss()
	await _frames(40)
	_player.respawn(_arena.global_position + Vector2(250.0, 0.0))
	_player.facing = 1
	_boss.global_position = _player.global_position + Vector2(gap, 0.0)
	_boss.velocity = Vector2.ZERO
	_boss.facing = -1
	_boss.breath.restore()
	call_group(&"projectiles", &"queue_free")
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
