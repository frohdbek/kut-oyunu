extends "res://tools/trailer/cekim.gd"
## Dördüncü tanıtım videosunun çekimleri: her sahne ruhun bedenden ayrılmasını anlatır, oyuncu gerçek tuşlarla oynatılır.
## Çalıştırma: tools/trailer/cek.sh -s sahne <çekim adı>...

const KURT := "res://scenes/enemies/kara_kurt/kara_kurt.tscn"
const KALKANLI := "res://scenes/enemies/kalkanli_golge/kalkanli_golge.tscn"
const OKCU := "res://scenes/enemies/abasi_okcu/abasi_okcu.tscn"
const GOLGE := "res://scenes/enemies/kara_golge/kara_golge.tscn"

var _cam: Camera2D ## Kurgunun kamerası; oyunun sarsıntısını da taşır
var _spot := Callable() ## Kameranın baktığı yer
var _ease := 0.12
var _at := Vector2.ZERO
var _shows_bars := false


## Kamera `spot` noktasına bakar. `closeness` 0.25'in katıysa her piksel 1080p'de tam sayı kadar yer kaplar.
func _film(spot: Callable, closeness := 1.25, smooth := 0.12) -> void:
	_spot = spot
	_ease = smooth
	if _cam == null:
		_cam = Camera2D.new()
		_level.add_child(_cam)
		_cam.limit_left = _player.camera.limit_left
		_cam.limit_right = _player.camera.limit_right
		_cam.limit_bottom = _player.camera.limit_bottom
		_cam.limit_top = _player.camera.limit_top
		physics_frame.connect(_aim)
	_cam.zoom = Vector2.ONE * closeness
	_at = _spot.call()
	_cam.make_current()
	_aim()
	_cam.reset_smoothing()


func _aim() -> void:
	if not is_instance_valid(_cam):
		return
	_at = _at.lerp(_spot.call(), _ease)
	_cam.global_position = _at
	_cam.offset = root.get_node("GameFeel").shake_offset
	if _shows_bars:
		_trim_hud()


func _zoom(to: float, time: float) -> void:
	create_tween().tween_property(_cam, "zoom", Vector2.ONE * to, time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Yalnızca barlar: yazı, kemer ve ipucu görünmez.
func _bars() -> void:
	_level.hud.visible = true
	_shows_bars = true
	_trim_hud()


func _trim_hud() -> void:
	for child: Node in _level.hud.get_children():
		if child is CanvasItem and child.name not in [&"HealthBar", &"StaminaBar", &"TinBar", &"Medallion", &"Emblem", &"BossPanel"]:
			child.hide()


func _spawn(path: String, at: Vector2, facing := -1) -> Node2D:
	var foe: Node2D = load(path).instantiate()
	foe.position = at
	if &"start_facing" in foe:
		foe.start_facing = facing
	_level.add_child(foe)
	return foe


func _until(done: Callable, limit := 300) -> void:
	for i in limit:
		if done.call():
			return
		await physics_frame


func _state() -> StringName:
	return _player.state_machine.current.name


## Beden durunca ruhu çıkarır: sarsılırken ya da vururken basılan tuş boşa gider.
func _leave() -> void:
	await _until(func() -> bool: return _state() in [&"Idle", &"Run"], 90)
	_heal()
	await _tap(&"spirit")
	await _until(func() -> bool: return _player.is_spirit_out(), 20)
	_mark("ruh")


func _return() -> void:
	if _player.is_spirit_out():
		await _tap(&"spirit")
	await _until(func() -> bool: return not _player.is_spirit_out(), 80)
	_mark("don")


func _free_hands() -> void:
	for action: StringName in [&"move_right", &"move_left", &"move_up", &"move_down", &"block"]:
		_hold(action, false)


## Ruhu hedefe uçurur ve koparır ya da çözer. `point` verilirse önce oradan geçer.
func _reach(goal: Node2D, limit := 240, via := Vector2.INF, grabs := true) -> void:
	for i in limit:
		if not _player.is_spirit_out():
			break
		var spirit: Node2D = _player.spirit
		var to: Vector2 = spirit.point_of(goal)
		if via != Vector2.INF:
			to = via
			if spirit.global_position.distance_to(via) < 14.0:
				via = Vector2.INF
		var away := to - spirit.global_position
		_hold(&"move_right", away.x > 7.0)
		_hold(&"move_left", away.x < -7.0)
		_hold(&"move_up", away.y < -7.0)
		_hold(&"move_down", away.y > 7.0)
		if grabs and via == Vector2.INF and spirit.target == goal and away.length() < 30.0:
			break
		await physics_frame
	_free_hands()
	if grabs and _player.is_spirit_out():
		_mark("kopar")
		await _tap(&"light_attack")


func _ready_boss(path: String, arena_name: String, start_x: float) -> Node:
	_game.new_game()
	_game.leave_giris()
	_game.set_flag(ORMAN + ":ulu_arcura")
	await _open(path)
	for enemy in get_nodes_in_group(&"enemies"):
		if enemy.name != &"Boss":
			enemy.queue_free()
	var arena: Node = _level.get_node(arena_name)
	_player.respawn(arena.global_position + Vector2(start_x, 0))
	await _until(func() -> bool: return arena.is_fighting)
	return arena


# --- Açılış ve final ----------------------------------------------------------

## Dev yakalar, ağzına kaldırır; ruh yüzüğü koparır, el açılır, alp göze saplar. Tek kesintisiz çekim.
func _avuc() -> void:
	var arena := await _ready_boss(MAGARA, "TepegozArena", 110.0)
	var boss: Node = arena.boss
	await _until(func() -> bool: return boss.state() == &"Chase", 400)
	boss.set_physics_process(false)
	_player.respawn(arena.global_position + Vector2(230, 0))
	_player.facing = 1
	boss.global_position = _player.global_position + Vector2(70, 0)
	boss.facing = -1
	_bars()
	_film(func() -> Vector2: return Vector2(boss.global_position.x - 26.0, arena.global_position.y - 92.0), 1.25, 0.2)
	await _frames(30)
	_mark("basla")
	await _tap(&"light_attack")
	await _frames(20)
	boss.boss_stats().bites = 9
	boss.choose_attack(&"grab")
	boss.state_machine.transition_to(&"Attack")
	boss.set_physics_process(true)
	await _until(func() -> bool: return boss.state() == &"Eat", 200)
	_mark("avuc")
	_heal()
	await _frames(34)
	await _leave()
	await _frames(40)
	await _reach(boss.ring)
	_mark("acildi")
	await _return()
	await _strike_eye(boss)
	await _frames(90)


func _strike_eye(boss: Node) -> void:
	for i in 90:
		var gap: float = boss.eye.global_position.x - _player.global_position.x
		if absf(gap) < 34.0:
			break
		_walk(1 if gap > 0.0 else -1)
		await physics_frame
	_walk(0)
	await _frames(2)
	_mark("vurus")
	_hold(&"heavy_attack", true)
	await _frames(26)
	_hold(&"heavy_attack", false)
	await _frames(50)
	for i in 3:
		await _tap(&"light_attack")
		await _frames(16)


# --- Ruhun ne işe yaradığı -----------------------------------------------------

## Kalkan kılıcı tutar; ruh kutu koparır, kalkan düşer, beden döner ve bitirir.
func _kalkan() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(OBA, Vector2(1480, 320))
	_keep_only([])
	var foe := _spawn(KALKANLI, _player.global_position + Vector2(76, 0))
	_player.facing = 1
	_film(func() -> Vector2: return _player.global_position + Vector2(44, -52), 1.5)
	await _frames(24)
	foe.set_physics_process(false)
	_mark("basla")
	_walk(1)
	await _until(func() -> bool: return absf(foe.global_position.x - _player.global_position.x) < 44.0, 60)
	_walk(0)
	_mark("seker")
	for i in 2:
		await _tap(&"light_attack")
		await _frames(19)
	await _leave()
	await _frames(6)
	await _reach(foe, 160, foe.global_position + Vector2(-6, -74))
	foe.set_physics_process(true)
	await _frames(24)
	await _return()
	await _frames(4)
	await _tap(&"light_attack")
	await _frames(150)


## İki kemer: beden ışıktan geçemez, ruh geçer ve düğümü çözer.
func _kemer() -> void:
	_game.new_game()
	_game.set_flag("giris:sahne:kesilen_agac")
	_game.set_flag("giris:sahne:dusus")
	for i in range(1, 10):
		_game.set_flag("giris:oda:%d" % i)
	await _open(GIRIS, Vector2(10330, 352))
	_level.asena_line.hide()
	_level.tip_box.hide()
	_keep_only([])
	_player.facing = 1
	_film(func() -> Vector2: return _player.global_position.lerp(_player.spirit.global_position if _player.is_spirit_out() else _player.global_position, 0.5) + Vector2(54, -44), 1.5, 0.06)
	await _frames(40)
	_mark("basla")
	_walk(1)
	await _until(func() -> bool: return _player.global_position.x > 10374.0, 90)
	await _frames(14)
	_walk(0)
	await _frames(8)
	await _leave()
	await _frames(14)
	await _reach(_level.get_node("Dugum1"))
	await _frames(20)
	await _return()
	_walk(1)
	await _frames(120)
	_walk(0)


## Bedel: ruh ilerideki okçuya giderken kurtlar diz çökmüş bedene varır.
func _bedel() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(KURGAN, Vector2(2620, 320))
	_keep_only([])
	_player.facing = 1
	_film(func() -> Vector2: return Vector2(2662, 262), 1.25)
	var bow := _spawn(OKCU, _player.global_position + Vector2(176, 0))
	bow.set_physics_process(false)
	await _frames(40)
	_mark("basla")
	await _leave()
	_hold(&"move_right", true)
	_hold(&"move_up", true)
	await _frames(24)
	_hold(&"move_up", false)
	var wolves := [_spawn(KURT, _player.global_position + Vector2(-196, 0), 1), _spawn(KURT, _player.global_position + Vector2(-236, 0), 1)]
	await _frames(2)
	for wolf: Node in wolves:
		wolf.state_machine.transition_to(&"Chase")
	await _until(func() -> bool: return not _player.is_spirit_out(), 300)
	_mark("vuruldu")
	_free_hands()
	await _frames(16)
	await _fight(wolves[0], 200, 40.0)


# --- Bosslar -------------------------------------------------------------------

## Açılış ve final: alp devin önünde diz çöker, topuz bedenin üstüne kalkarken ruh soluğu koparır.
func _yel_ruh() -> void:
	var arena := await _ready_boss(ORMAN, "YelbegenArena", 110.0)
	var boss: Node = arena.boss
	await _until(func() -> bool: return boss.state() == &"Chase", 400)
	boss.set_physics_process(false)
	_player.respawn(arena.global_position + Vector2(250, 0))
	_player.facing = 1
	boss.global_position = _player.global_position + Vector2(104, 0)
	boss.facing = -1
	_bars()
	_film(func() -> Vector2: return Vector2(arena.global_position.x + 306.0, arena.global_position.y - 88.0), 1.25)
	await _frames(20)
	boss.visual.set_motion(0.0)
	_mark("basla")
	await _tap(&"light_attack") # Derisi kılıcı tutar
	await _frames(20)
	await _leave()
	for i in 260: # Ruh önce başların hizasına yükselir, sonra gezen soluğa yetişip son anı bekler
		if i == 34:
			boss.state_machine.transition_to(&"Pound")
			boss.set_physics_process(true)
			_mark("kalkar")
		var away: Vector2 = boss.breath.global_position + (Vector2(-46, 34) if i < 60 else Vector2(-16, 10)) - _player.spirit.global_position
		_hold(&"move_right", away.x > 6.0)
		_hold(&"move_left", away.x < -6.0)
		_hold(&"move_up", away.y < -6.0)
		_hold(&"move_down", away.y > 6.0)
		if i < 36:
			await physics_frame
			continue
		if boss.hitbox.windup_left() < 0.07:
			break
		await physics_frame
	_free_hands()
	_mark("kopar")
	await _tap(&"light_attack")
	await _frames(22)
	await _return()
	for i in 90:
		if absf(boss.global_position.x - _player.global_position.x) < 62.0:
			break
		_walk(1)
		await physics_frame
	_walk(0)
	_mark("vurus")
	_hold(&"heavy_attack", true)
	await _frames(24)
	_hold(&"heavy_attack", false)
	await _frames(40)
	for i in 4:
		await _tap(&"light_attack")
		await _frames(18)
	await _frames(40)


## Hayalet: kılıç içinden geçer. Ruh kutunu koparınca ete bürünür.
func _al_ruh() -> void:
	var arena := await _ready_boss(MEZAR, "AlbastiArena", 110.0)
	var boss: Node = arena.boss
	await _until(func() -> bool: return boss.state_machine.current.name == &"Chase", 500)
	_heal()
	for share: float in [0.4, 0.4]:
		boss.phase += 1
		boss.health.take_damage(boss.health.max_health * 0.34)
		boss.state_machine.transition_to(&"PhaseShift")
		await _until(func() -> bool: return boss.state_machine.current.name != &"PhaseShift", 700)
	_level.hud.visible = false
	boss.set_physics_process(false)
	_player.respawn(arena.global_position + Vector2(250, 0))
	_player.facing = 1
	boss.global_position = _player.global_position + Vector2(66, 0)
	boss.facing = -1
	_bars()
	_film(func() -> Vector2: return Vector2(_player.global_position.x + 46.0, arena.global_position.y - 84.0), 1.25)
	boss.become_ghost()
	await _frames(40)
	_mark("basla")
	for i in 2:
		await _tap(&"light_attack")
		await _frames(18)
	boss.state_machine.transition_to(&"Dash")
	boss.set_physics_process(true)
	await _until(func() -> bool: return boss.hitbox.phase == 1 and boss.hitbox.windup_left() < 0.1, 120)
	_walk(1)
	await _tap(&"roll")
	await _frames(24)
	_walk(0)
	_mark("atildi")
	await _leave()
	await _frames(4)
	await _reach(boss, 200)
	await _frames(16)
	await _return()
	await _fight(boss, 200, 44.0)


## Kara Kuş: fırtınada dalış ve tüy yağmuru
func _kus() -> void:
	var arena := await _ready_boss(BAYTEREK, "KaraKusArena", 760.0)
	var boss: Node = arena.boss
	boss.storm_moves = [&"dives", &"rain"] as Array[StringName]
	await _frames(60)
	boss.health.take_damage(boss.health.max_health * 0.35)
	_bars()
	_film(func() -> Vector2: return Vector2(lerpf(_player.global_position.x, boss.global_position.x, 0.35), arena.global_position.y - 96.0), 1.0, 0.05)
	_mark("basla")
	await _fight(boss, 760, 60.0)


## Dev sıçrayıp alp'in durduğu yere iner.
func _sicrayis() -> void:
	var arena := await _ready_boss(MAGARA, "TepegozArena", 150.0)
	var boss: Node = arena.boss
	await _until(func() -> bool: return boss.state() == &"Chase", 1200) # Uyanışı bitsin, yoksa sıçrayışı keser
	_mark("uyandi")
	boss.set_physics_process(false)
	_player.respawn(arena.global_position + Vector2(250, 0))
	_player.facing = 1
	boss.global_position = _player.global_position + Vector2(190, 0)
	boss.facing = -1
	_bars()
	_film(func() -> Vector2: return Vector2(arena.global_position.x + 290.0, arena.global_position.y - 100.0), 1.0)
	await _frames(20)
	boss.state_machine.transition_to(&"Leap")
	boss.set_physics_process(true)
	_mark("basla")
	await _until(func() -> bool: return boss.leap_marker.visible, 90)
	_hold(&"roll", true) # Koşar, son anda takla atar: dev boş kalan yere iner
	_walk(-1)
	await _until(func() -> bool: return not boss.leap_marker.visible or boss.global_position.y > arena.global_position.y - 90.0 and boss.velocity.y > 0.0, 90)
	_mark("iner")
	await _frames(16)
	_hold(&"roll", false)
	await _frames(4)
	await _tap(&"roll")
	await _until(func() -> bool: return not boss.leap_marker.visible, 60)
	_mark("indi")
	await _frames(20)
	_walk(0)
	await _frames(30)
	await _strike_eye(boss)


func _bozkir() -> void:
	await _dortnal(AK_YAZI, 175)


## Savuşturma, yakından
func _savus() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(KURGAN, Vector2(2620, 320))
	_keep_only([])
	var foe := _spawn(GOLGE, _player.global_position + Vector2(60, 0))
	_player.facing = 1
	_film(func() -> Vector2: return _player.global_position + Vector2(30, -46), 1.75)
	await _frames(10)
	_mark("basla")
	await _fight(foe, 300, 40.0, true)


func _cember() -> void:
	physics_frame.connect(func() -> void:
		if _cam == null and is_instance_valid(_player) and get_nodes_in_group(&"enemies").size() == 3:
			_film(func() -> Vector2: return _player.global_position + Vector2(10, -52), 1.5))
	await _buyu("alazlama", KURGAN, Vector2(2620, 320), [-86.0, 84.0, 112.0], 4)


func _hortum() -> void:
	physics_frame.connect(func() -> void:
		if _cam == null and is_instance_valid(_player) and get_nodes_in_group(&"enemies").size() == 3:
			_film(func() -> Vector2: return _player.global_position + Vector2(70, -58), 1.25))
	await _buyu("yel_solugu", OBA, Vector2(1480, 320), [80.0, 105.0, 130.0], 6)


func _boz_kurt() -> void:
	physics_frame.connect(func() -> void:
		if _cam == null and is_instance_valid(_player) and get_nodes_in_group(&"enemies").size() == 3:
			_film(func() -> Vector2: return _player.global_position + Vector2(84, -56), 1.25))
	await _buyu("bori_cagrisi", AK_YAZI, Vector2(3500, 320), [130.0, 170.0, 215.0], 20)


# --- Açılış ve final ----------------------------------------------------------

## Yutpa kalkanın arkasındaki alp'i diri diri yutar, karnına içeriden eller dayanır. Ruh karından çıkıp kutu koparır,
## canavar bedeni kusar, alp bitirir. Tek kesintisiz çekim: açılış yutulmada kesilir, final kaldığı yerden sürer.
func _yutma() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(TAMU)
	var beast: Node = _level.get_node("Yutpa")
	_keep_only(["Yutpa"])
	beast.set_physics_process(false)
	var spot: Vector2 = beast.global_position
	_player.respawn(spot + Vector2(-118, 0))
	await _frames(20)
	_player.facing = 1
	beast.facing = -1
	beast.visual.set_facing(-1)
	_film(func() -> Vector2: return beast.global_position + Vector2(-12, -34) if beast.is_holding() and not _player.is_spirit_out() else spot + Vector2(-70, -46), 2.0, 0.1)
	beast.hold_time = 9.0
	beast.digest_damage = 2.0
	_hold(&"block", true)
	await _frames(20)
	beast.target = _player
	beast.stats = beast.stats.duplicate()
	beast.stats.combo = [beast.swallow_attack] as Array[AttackData]
	beast.state_machine.transition_to(&"Attack")
	beast.set_physics_process(true)
	_mark("basla")
	await _until(func() -> bool: return beast.is_holding(), 400)
	_mark("yuttu")
	_hold(&"block", false)
	await _frames(12)
	_zoom(3.0, 0.9) # Karna sokulur: eller içeriden dayanır
	await _frames(138)
	await _tap(&"spirit")
	await _until(func() -> bool: return _player.is_spirit_out(), 40)
	_mark("ruh")
	_zoom(2.0, 0.6)
	await _frames(4)
	_hold(&"move_up", true)
	_hold(&"move_left", true)
	await _frames(24)
	_free_hands()
	await _frames(8)
	await _reach(beast, 120)
	await _frames(14)
	await _return()
	beast.health.current = 1.0
	await _frames(6)
	_player.facing = 1
	await _until(func() -> bool: return _state() in [&"Idle", &"Run"], 60)
	for i in 60:
		if absf(beast.global_position.x - _player.global_position.x) < 70.0:
			break
		_walk(1)
		await physics_frame
	_walk(0)
	_mark("vurus")
	_hold(&"heavy_attack", true)
	await _frames(26)
	_hold(&"heavy_attack", false)
	await _frames(150)


## Devin eli koyunları sayar; sürünün içinde duran alp'i de koyun sanır
func _sayim() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(MAGARA, Vector2(640, 1758))
	_keep_only([])
	var fold: Node2D = _level.get_node("SayimAgili")
	_player.facing = 1
	_film(func() -> Vector2: return Vector2(fold.sheep[2].global_position.x + 6.0, fold.global_position.y - 66.0), 1.5, 0.06)
	_mark("basla")
	for i in 1500: # Sürüyle yürür, dördüncü koyunun yanında durur
		if fold.phase == 3:
			break
		var gap: float = fold.sheep[3].global_position.x - 14.0 - _player.global_position.x
		_walk(signf(gap) if absf(gap) > 7.0 else 0.0)
		await _frames(1)
	_walk(0)
	_mark("iner")
	await _until(func() -> bool: return not fold._queue.is_empty() and fold._queue[0] == -1, 600)
	_mark("koklar")
	await _until(func() -> bool: return fold._queue.is_empty() or fold._queue[0] != -1, 300)
	_mark("saydi")
	await _frames(100)


## Bayterek'in bulut katı: alp dalın üstünde koşar, yıldırımlar ardından ve önünden iner
func _firtina() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(BAYTEREK, Vector2(1112, 1790))
	_keep_only([])
	_player.facing = 1
	_film(func() -> Vector2: return _player.global_position + Vector2(40, -70), 1.25)
	await _frames(240) # Gök kararsın
	for child in _level.get_children():
		if child is Node2D and absf(child.global_position.x - 1310.0) < 60.0 and absf(child.global_position.y - 1792.0) < 20.0 and not child.has_method("reset"):
			print("gizlenen ", child.name)
			child.hide()
	_hold(&"roll", true)
	_walk(1)
	var strikes := [98, 128, 149, 173, 203, 227] # Koşunun başından vuruş anına, kare
	var gaps := [-78.0, -72.0, 125.0, -72.0, -76.0, 130.0] # Alp'e göre yeri
	var warn: float = _game.warn_time(0.95)
	for frame in 250:
		if frame == 78:
			_mark("basla")
		for i in strikes.size():
			if frame == maxi(strikes[i] - roundi(warn * 60.0), 12):
				var mark: Node2D = _level.get_node("Yildirim%d" % (i + 1))
				var ahead: float = strikes[i] - frame
				mark.reset()
				mark.position = Vector2(_player.global_position.x + _player.stats.sprint_speed * ahead / 60.0 + gaps[i], 1792)
				mark._enter(1, ahead / 60.0)
		await _frames(1)
	_hold(&"roll", false)
	_walk(0)


## Yelbegen'in karaltısı: yedi başın gözleri açılır, üç ağız Ulu Arçura'yı kapıp çamların ardına çeker.
## Oyunun kendi sahnesidir, yalnızca bekleyişleri müziğe göre kısadır.
func _kapma() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open(ORMAN)
	_keep_only(["UluArcura", "Boss"])
	var arena: Node = _level.get_node("YelbegenArena")
	var herald: Node2D = arena.herald
	_game.skip_boss_intros = false # Sahnenin kendisi çekilir
	_game.set_flag("giris:" + herald.defeat_flag())
	arena.eye_time = 0.085
	arena.stare_time = 0.04
	arena.drag_time = 0.72
	_player.respawn(arena.global_position + Vector2(110, 0))
	await _until(func() -> bool: return arena.is_fighting)
	await _frames(30)
	herald.set_physics_process(false)
	herald.global_position = arena.global_position + Vector2(400, 0)
	_player.respawn(herald.global_position + Vector2(-112, 0))
	_player.facing = 1
	herald.health.current = herald.health.max_health * 0.3
	await _frames(10)
	herald._has_yielded = true
	herald.yielded.emit()
	await _frames(4)
	_film(func() -> Vector2: return herald.global_position + Vector2(-6, -92), 1.25)
	if arena.intro is CanvasLayer:
		arena.intro.hide()
	_level.hud.visible = false
	await _until(func() -> bool: return arena._deep != null and arena._deep.opened > 0.0, 300)
	_mark("gozler")
	await _until(func() -> bool: return arena._deep.is_shut, 300)
	_mark("isirdi")
	await _until(func() -> bool: return arena._deep.front_z == -4, 300)
	_mark("cekti")
	await _frames(60)
