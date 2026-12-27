extends SceneTree
## Erlik savaşı kazanılabilir mi (OD2-22)? Bir sürücü savaşı tuşlarla, oyuncu gibi oynar: takla atar, vurur, kımız
## içer, ruhuyla hanın kutunu söker, birliği açıp kapatarak Tin'ini yönetir. Ustalığı (takla atma olasılığı) ikinci sayıdır.
## Form süreleri ve toplamı da ölçülür: oyunun en uzun boss savaşı olmalı.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_erlik_savas.gd  [-- tohum ustalık]

const TAMU := "res://scenes/levels/tamu/tamu.tscn"
const ATTEMPTS := 12 ## Sürücü denemelerin %35 kadarını kazanır (20 tohumda, iki sürümde ölçüldü); altısı şansa kalıyordu
const LEVELS := {&"vitality": 7, &"strength": 6, &"endurance": 6} ## Tamu'ya varan alp'in orta halli gelişimi

@warning_ignore("unused_private_class_variable")
var _failures := 0
var _player: Node
var _boss: Node
var _arena: Node
var _skill := 1.0 ## Saldırıyı görünce takla atma olasılığı
var _seen_attack: Object
var _will_dodge := false
var _cooldown := 0
var _flasks_used := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame # Önce autoload'lar hazır olsun
	var args := OS.get_cmdline_user_args()
	seed(int(args[0]) if args.size() > 0 else 11)
	_skill = float(args[1]) if args.size() > 1 else 1.0
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	if OS.has_environment("ZORLUK"): # 0 kolay, 1 orta, 2 zor; verilmezse zor
		game.set_difficulty(int(OS.get_environment("ZORLUK")))
	game.skip_boss_intros = true
	for attribute: StringName in LEVELS:
		game.levels[attribute] = LEVELS[attribute]
	game.weapon_levels["kilic"] = 2
	for i in 2: # Yolda bulunan beş ata tılsımından ikisi
		game.set_flag("%ssavas_%d" % [game.TIN_RELIC, i])
	var level: Node = load(TAMU).instantiate()
	root.add_child(level)
	await _frames(10)
	for node in get_nodes_in_group(&"enemies"):
		if node.name != &"Boss":
			node.queue_free()
	_player = level.player
	_arena = level.get_node("ErlikArena")
	_boss = _arena.get_node("Boss")
	var won := false
	var times := [0.0, 0.0, 0.0]
	if OS.has_environment("SAVAS_IZ"):
		_player.health.changed.connect(func(now: float, _most: float) -> void:
			if now < _player.health.max_health and _arena.is_fighting:
				print("iz %d. form %.0f can, durum %s, boss %s %s faz %d, uzaklık %.0f, alev %d" % [_boss.phase, now, _player.state_machine.current.name,
						_boss.state_machine.current.name, _boss.hitbox.attack.animation if _boss.hitbox.attack != null else "", _boss.hitbox.phase,
						_boss.global_position.x - _player.global_position.x, get_nodes_in_group(&"projectiles").size()]))
	for attempt in ATTEMPTS:
		times = [0.0, 0.0, 0.0]
		_flasks_used = 0
		await _frames(400 if attempt > 0 else 5) # Ölüm ekranı bitsin, alp ağaçta dirilsin
		_player.respawn(_arena.global_position + Vector2(110, 0))
		await _until(func() -> bool: return _arena.is_fighting, 120)
		while _arena.is_fighting and not _player.is_dead() and times[0] + times[1] + times[2] < 900.0:
			times[clampi(_boss.phase, 1, 3) - 1] += 1.0 / 60.0
			await _think()
		_release()
		won = _boss == null or not is_instance_valid(_boss) or _boss.is_dead()
		print("deneme %d: %s, formlar %.0f + %.0f + %.0f sn, can %.0f, Tin %.0f, kımız %d, boss canı %.0f" % [attempt + 1,
				"kazandı" if won else "yenildi", times[0], times[1], times[2], _player.health.current, _player.tin.max_tin,
				_player.flask.max_charges - _player.flask.charges, _boss.health.current if is_instance_valid(_boss) else 0.0])
		if won:
			break
	_check("Erlik savaşı kazanılıyor", won)
	var total: float = times[0] + times[1] + times[2]
	_check("savaş uzun (%.0f sn)" % total, total > 80.0)
	_check("ama bitmez değil", total < 600.0)
	for i in 3:
		_check("form %d kendi savaşı (%.0f sn)" % [i + 1, times[i]], times[i] > 15.0)
	var health: float = load("res://data/enemies/erlik.tres").max_health
	for other: String in ["albasti", "yelbegen", "tepegoz", "kara_kus"]:
		# Yelbegen'in yarısı ilk formda gider, ikinci form canı `health_scale` kat doldurur; ötekiler dolmaz
		var filled: float = 1.0 - load("res://data/enemies/yelbegen.tres").phase_two_ratio + load("res://data/enemies/yelbegen.tres").health_scale if other == "yelbegen" else 1.0
		_check("canı %s'den çok" % other, health > load("res://data/enemies/%s.tres" % other).max_health * filled * 1.2)
	level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Bir karelik oyun: önce savunma, sonra fırsat.
func _think() -> void:
	_cooldown -= 1
	var gap: float = _boss.global_position.x - _player.global_position.x
	var side := 1 if gap > 0.0 else -1
	var state: StringName = _player.state_machine.current.name
	if state == &"Spirit":
		await _guide_spirit()
		return
	var danger := _danger(gap)
	if danger != 0 and _cooldown <= 0 and state in [&"Idle", &"Run", &"Block", &"Sprint"]:
		_hold(&"move_right", danger > 0)
		_hold(&"move_left", danger < 0)
		await physics_frame
		await _tap(&"roll")
		_cooldown = 14
		return
	var low: bool = _player.health.current < _player.health.max_health * 0.45
	# Kımız uzun açıklıklarda içilir: saplı kılıç, diz çökme ya da uzak mesafe
	var calm: bool = (_boss.hitbox.phase == 3 and _boss.hitbox.attack.recovery > 1.2) or _boss.kneel_left > 1.2 or \
			(absf(gap) > 170.0 and _boss.hitbox.phase == 0)
	if low and _player.flask.charges > 0 and calm and state in [&"Idle", &"Run"]:
		_release()
		await _tap(&"heal")
		return
	# Form 2: kılıç açıklığı için ruhu çıkar
	if _boss.phase == 2 and _boss.can_be_ripped() and _is_opening(gap) and _player.tin.current > 60.0 and state in [&"Idle", &"Run"]:
		_release()
		await _tap(&"spirit")
		return
	# Form 3: Tin dolunca birleş, azalınca kendiliğinden biter
	if _boss.phase == 3 and not _player.is_united and not _boss.is_shifting() and _player.tin.current > _player.tin.max_tin * 0.75 and absf(gap) < 120.0:
		await _tap(&"unity")
		return
	if absf(gap) > 44.0:
		_walk(side)
	else:
		_walk(0)
		if _player.facing != side:
			_walk(side)
		elif _player.stamina.current > 38.0 and not _boss.is_shifting() and _cooldown <= 0 and _safe_to_hit():
			await _tap(&"light_attack")
			_cooldown = 6
	await physics_frame


func _safe_to_hit() -> bool:
	return _boss.hitbox.phase != 1 or _boss.hitbox.windup_left() > 0.6


func _is_opening(gap: float) -> bool:
	if absf(gap) > 190.0 or not get_nodes_in_group(&"projectiles").is_empty():
		return false
	return (_boss.hitbox.phase == 3 and _boss.hitbox.attack.recovery > 0.6) or _boss._cooldown_left > 0.7


## Kaçılacak yön (takla): 0 tehlike yok. Vuruşun içinden, boss'a doğru yuvarlanılır.
func _danger(gap: float) -> int:
	var hitbox: Node = _boss.hitbox
	var side := 1 if gap > 0.0 else -1
	for node in get_nodes_in_group(&"projectiles"):
		if "warn_time" in node:
			var off: float = node.global_position.x - _player.global_position.x
			if absf(off) < 20.0 and node._age > node.warn_time - 0.2:
				return (-1 if off > 0.0 else 1) if _roll_dice(node) else 0
	if hitbox.phase != 1 or hitbox.attack == null or hitbox.attack.animation == "call":
		return 0
	if hitbox.windup_left() > 0.19 or absf(gap) > hitbox.attack.offset.x + hitbox.attack.size.x * 0.5 + hitbox.attack.lunge_speed * hitbox.attack.active + 12.0:
		return 0
	return side if _roll_dice(hitbox) else 0


## Her tehlike için bir kez zar atar: oyuncu bazen geç kalır.
func _roll_dice(source: Object) -> bool:
	if source != _seen_attack or source == _boss.hitbox and _cooldown < -20:
		_seen_attack = source
		_will_dodge = randf() < _skill
		_cooldown = 0
	return _will_dodge


func _guide_spirit() -> void:
	var spirit: Node = _player.spirit
	var at: Vector2 = _boss.hurtbox.global_position - spirit.global_position
	if not _boss.can_be_ripped() or (_boss.hitbox.phase == 1 and _boss.hitbox.windup_left() < 0.3 and at.length() > 60.0):
		_release()
		await _tap(&"spirit")
		await _until(func() -> bool: return not _player.is_spirit_out(), 60)
		return
	_hold(&"move_right", at.x > 8.0)
	_hold(&"move_left", at.x < -8.0)
	_hold(&"move_up", at.y < -8.0)
	_hold(&"move_down", at.y > 8.0)
	if spirit.target == _boss:
		await _tap(&"light_attack")
	await physics_frame


## Yolunun üstünde alev varsa bekler.
func _walk(direction: int) -> void:
	for node in get_nodes_in_group(&"projectiles"):
		var ahead: float = (node.global_position.x - _player.global_position.x) * direction
		if "warn_time" in node and ahead > -8.0 and ahead < 34.0:
			direction = 0
	_hold(&"move_right", direction > 0)
	_hold(&"move_left", direction < 0)


func _hold(action: StringName, pressed: bool) -> void:
	if pressed and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not pressed and Input.is_action_pressed(action):
		Input.action_release(action)


func _release() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		_hold(action, false)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await physics_frame


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
