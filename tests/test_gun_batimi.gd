extends SceneTree
## Girişin ilk bölümü: gün batımı baştan sona tuşlarla oynanır. Açılış, Boz At, dörtnal, domuz (ölüp dönmek dahil),
## korlar ve gözcü ateşi; sonunda Gözcü Sırtı açılır. Her parçanın süresini yazar.

const Pilot := preload("res://tests/pilot.gd")

const RETRY := 1206.0 ## Yarım kalan dövüşün başı, karo

var _failures := 0
var _level: Node
var _p: Node2D
var _pilot: RefCounted
var _game: Node
var _ticks := 0
var _part := 0


func _initialize() -> void:
	physics_frame.connect(func() -> void: _ticks += 1)
	_run()


func _run() -> void:
	await process_frame
	root.get_node("UI").scenes_seen.clear() # Önceki koşudan kalan
	seed(3)
	_game = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_gun_batimi.json"
	root.get_node("UI").settings_path = "user://test_gun_batimi.cfg"
	save.delete_save()
	_game.new_game()
	await _open()
	var total := _ticks
	await _test_opening()
	await _test_taming()
	await _test_gallop()
	await _test_boar()
	await _test_fire()
	total = _ticks - total
	_check("bölüm 7 dakikayı aşmıyor (%.0f sn)" % (total / 60.0), total < 7 * 60 * 60)
	await _test_retry()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open() -> void:
	change_scene_to_file(_game.START_LEVEL)
	await _until(func() -> bool: return current_scene != null and current_scene.has_method(&"progress"), 300)
	await _frames(2)
	_level = current_scene
	_p = _level.player
	_pilot = Pilot.new(self, _p)
	_part = _ticks


func _took(part: String) -> float:
	var time := (_ticks - _part) / 60.0
	_part = _ticks
	print("SÜRE %s: %.1f sn" % [part, time])
	return time


func _test_opening() -> void:
	_check("açılışta tuşlar kilitli, kamera uzakta", _p.input_locked and _level.is_opening and _p.camera.position.x < -900.0)
	await _until(func() -> bool: return not _level.is_opening, 60 * 60)
	_check("denetim kamera daha varmadan geçiyor", not _p.input_locked and _p.camera.position.distance_to(_p.camera_rest) < 40.0)
	await _frames(60)
	_check("açılış biterken zemin alt dörtte birde (%.0f)" % _ground_line(), absf(_ground_line() - 203.0) < 3.0)
	var time := _took("açılış")
	_check("açılış 40–60 sn", time > 40.0 and time < 60.0)
	_check("oba sağlam, ruh bağlı, tulum yok", _p.is_kut_bound and _p.flask.charges == 0)


func _test_taming() -> void:
	var horse: Node2D = _level.horse
	var taming: Node = _level.taming
	_check("atta ruh düğümü yok", get_nodes_in_group(&"spirit_seals").is_empty() and not taming.with_knot)
	for i in 6:
		if taming.step != 0:
			break
		var side := 1 if horse.global_position.x > _p.global_position.x else -1
		var calms: int = taming.calms
		await _pilot.walk(side, func() -> bool: return taming.calms > calms, 1200)
		await _until(func() -> bool: return horse.mode != 5, 400)
	_check("yürüyene üçüncüde duruyor", taming.step == 2)
	var way := 1 if horse.global_position.x > _p.global_position.x else -1
	await _pilot.walk(way, func() -> bool: return (_p.global_position.x - horse.global_position.x) * way > -4.0, 400, false)
	await _frames(20)
	_pilot.tap(&"interact")
	for i in 3:
		await _until(func() -> bool: return taming._count == i and taming.step == 3 and taming._left > 0.0 and taming._left < 1.1, 300)
		await _press(&"move_left" if taming.BUCK_SIDES[i] > 0 else &"move_right", 3)
	await _until(func() -> bool: return taming.step == 4, 120)
	_check("tersine asılan ata alışıyor", taming.step == 4 and _p.horse == horse)
	_check("Oba'nın atı sayılmıyor, gece yeniden bulunacak", not _game.has_flag("at:boz_at"))
	_took("evcilleştirme")


func _test_gallop() -> void:
	Input.action_press(&"move_left")
	var news := [0.0]
	var gaps := [0.0]
	var tell := func() -> void:
		gaps[0] = maxf(gaps[0], _ticks / 60.0 - news[0])
		news[0] = _ticks / 60.0
	var struck := [0]
	for post: Node in get_nodes_in_group(&"talim"):
		post.struck.connect(func() -> void: struck[0] += 1)
	news[0] = _ticks / 60.0
	var marks: Array = [150, 222, 268, 312, 330, 402, 441, 476, 500, 556, 604, 650, 712, 736, 760, 784, 806, 822, 858, 900, 925, 941, 976, 1004]
	var flat := 0
	for i in 60 * 110:
		var at: float = _level.progress()
		while not marks.is_empty() and at > marks[0]:
			marks.pop_front()
			tell.call()
		if at > 1018.0:
			break
		var x := _p.global_position.x
		if _p.is_on_floor() and _level._ground_at(x - 48.0) - _level._ground_at(x - 20.0) > 24.0:
			_press(&"jump", 12)
		for post: Node2D in get_nodes_in_group(&"talim"):
			if not post.is_struck and x - post.global_position.x > 0.0 and x - post.global_position.x < 88.0 and not Input.is_action_pressed(&"light_attack"):
				_press(&"light_attack", 3)
		flat += int(absf(_p.velocity.x) < 100.0)
		await _frames(1)
	var time := _took("dörtnal")
	await _frames(30)
	_check("dörtnalda zemin alt dörtte birde (%.0f)" % _ground_line(), absf(_ground_line() - 203.0) < 12.0)
	_check("dörtnal en az 60 sn", time >= 60.0)
	_check("her 10 saniyede yeni bir şey (en uzun ara %.1f sn)" % gaps[0], gaps[0] <= 10.0)
	_check("hendekler atlanıyor, at durmuyor (%d yavaş kare)" % flat, flat < 90 and _p.horse != null)
	_check("hedeflerin çoğu vuruluyor (%d)" % struck[0], struck[0] >= 4)


func _test_boar() -> void:
	var arena: Node = _level.arena
	var boar: Node = arena.boss
	await _until(func() -> bool: return arena.is_fighting, 60 * 90)
	var silence := _took("sessiz yol")
	_check("kaçıştan domuza 25–75 sn sessizlik", silence > 25.0 and silence < 75.0)
	_check("domuz bekliyor, kayıt alındı", _game.has_flag("giris:gb:domuz"))
	await _until(func() -> bool: return not arena.is_blocked(), 1500)
	Input.action_release(&"move_left")
	await _until(func() -> bool: return absf(_p.velocity.x) < 1.0, 200)
	# İlk vuruş attan düşürmez, ikincisi düşürür; at kendi gelir, domuz bekler
	_p.is_invulnerable = false
	_hurt(12.0)
	await _frames(4)
	_check("ilk vuruş yalnızca yaralar", _p.horse != null and _p.health.current < _p.health.max_health)
	await _frames(90)
	_hurt(12.0)
	await _frames(4)
	_check("ikincisi attan düşürür", _p.horse == null)
	_check("dövüşte zemin can barının üstünde (%.0f)" % _ground_line(), _ground_line() > 170.0 and _ground_line() < 215.0)
	var health: float = _p.health.current
	await _frames(300)
	_check("yaya kalana saldırmıyor", is_equal_approx(_p.health.current, health) and boar.state_machine.current.name == &"Chase")
	_check("at kendi geldi", absf(_level.horse.global_position.x - _p.global_position.x) < 90.0)
	await _fight(false)
	_check("domuz yenildi, alp sağ", boar.is_dead() and not _p.is_dead())
	var time := _took("dövüş")
	_check("dövüş kısa (%.0f sn)" % time, time < 110.0)
	_check("korlar dövüşte derinin altında", boar.embers.reveal < 0.05)
	await _until(func() -> bool: return boar.embers.reveal > 0.95, 600)
	_check("hava kararınca korlar açıkta, beden duruyor", boar.visible and boar.embers.reveal > 0.95 and _level.clock.hour > 0.8)
	await _until(func() -> bool: return not arena.is_blocked(), 600)
	await _frames(120)
	_check("korlar sönmüyor", boar.embers.reveal > 0.95 and boar.visible)
	_took("korlar")


## Domuzu tuşlarla yener: üstüne sürer, vurur, geçer, döner; koşunun ve dalganın üstünden atlar.
func _fight(clumsy: bool) -> void:
	var arena: Node = _level.arena
	var boar: Node = arena.boss
	var way := -1
	for i in 60 * 150:
		await _frames(1)
		if boar.is_dead() or _p.is_dead():
			break
		if _p.input_locked:
			continue
		var gap: float = boar.global_position.x - _p.global_position.x
		if _p.horse == null:
			var off: float = _level.horse.global_position.x - _p.global_position.x
			_steer(0 if absf(off) < 14.0 else int(signf(off)))
			if absf(off) < 14.0 and _p.can_interact() and i % 12 == 0:
				_pilot.tap(&"interact")
			continue
		if gap * way < -170.0 or arena.is_at_edge(_p):
			way = int(signf(gap))
		_steer(way)
		var charging: bool = boar.state_machine.current.name == &"Charge" and boar.hitbox.phase == 2
		var danger: bool = charging and gap * boar.facing < 0.0 and absf(gap) < 170.0
		for wave: Node2D in get_nodes_in_group(&"projectiles"):
			var off := wave.global_position.x - _p.global_position.x
			danger = danger or (absf(off) < 120.0 and off * way > 0.0)
		if danger and not clumsy and _p.is_on_floor():
			_press(&"jump", 4)
		if absf(gap) < 84.0 and gap * way > -10.0 and not charging and not clumsy and not Input.is_action_pressed(&"light_attack"):
			_press(&"light_attack", 3)
	_steer(0)


func _test_fire() -> void:
	Input.action_press(&"move_left")
	await _until(func() -> bool:
		if _p.horse == null and _p.can_interact():
			_pilot.tap(&"interact")
		return _level.progress() > 1736.0, 60 * 60)
	Input.action_release(&"move_left")
	await _until(func() -> bool: return absf(_p.velocity.x) < 1.0, 200)
	_took("son bozkır")
	_check("son bozkırda zemin alt dörtte birde (%.0f)" % _ground_line(), absf(_ground_line() - 203.0) < 12.0)
	_check("ufuktaki kayın gece devrilecek ağacın kendisi", _level.clock.kayin.sprite_frames == load("res://assets/sprites/ak_kayin_frames.tres"))
	_check("yıldızlı gece, obanın ışıkları yanık", _level.clock.night.modulate.a > 0.95 and _level.clock.lamps.get_child(0).modulate.a > 0.4)
	_check("ateşe varınca bağlama ipucu", _level._find_lesson() == &"bagla")
	_pilot.tap(&"interact")
	await _until(func() -> bool: return _level._is_sleeping, 200)
	_check("inince at bağlanıyor", _level._is_sleeping and _p.input_locked)
	var gozcu: String = _game.GOZCU
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == gozcu, 2700)
	_took("ateş ve uyku")
	_check("uyku Gözcü Sırtı'na açılıyor, kayıt orada", current_scene != null and current_scene.scene_file_path == gozcu and _game.current_level() == gozcu)
	await _until(func() -> bool: return not current_scene.player.input_locked, 900)
	_check("uyanınca gece ve kopuk ip", current_scene.get_node_or_null("KopukIp") != null)


## Ölen alp dövüşün başında, at üstünde ve canı dolu uyanır; tuşa basan açılışı geçer.
func _test_retry() -> void:
	_game.new_game()
	await _open()
	await _frames(90)
	Input.action_press(&"jump")
	var press := InputEventAction.new()
	press.action = &"jump"
	press.pressed = true
	Input.parse_input_event(press)
	await _frames(6)
	Input.action_release(&"jump")
	_check("açılış tuşla geçiliyor", not _level.is_opening and not _p.input_locked)
	for flag in ["giris:gb:alisti", "giris:gb:boz_at", "giris:gb:domuz"]:
		_game.set_flag(flag)
	await _open()
	_check("yarım kalan oyun domuzun önünde, atlı", _p.horse != null and absf(_level.progress() - RETRY) < 12.0)
	Input.action_press(&"move_left")
	await _until(func() -> bool: return _level.arena.is_fighting and not _level.arena.is_blocked(), 2400)
	Input.action_release(&"move_left")
	_level.arena.boss.health.take_damage(200.0)
	_p.health.take_damage(_p.health.current - 1.0)
	_p.ride_guard_bonus = 0
	_hurt(12.0)
	_check("alp öldü", _p.is_dead())
	await _until(func() -> bool: return not _p.is_dead(), 900)
	await _frames(30)
	var boar: Node = _level.arena.boss
	_check("dövüşün başında, atlı, canı dolu", _p.horse != null and absf(_level.progress() - RETRY) < 12.0 and _p.health.current == _p.health.max_health)
	_check("domuz baştan başlıyor", boar.health.current == boar.health.max_health and not _level.arena.is_fighting and _game.dropped_amount == 0)
	_game.set_flag(_level.scene_file_path + ":yaban_domuzu")
	await _open()
	_check("yenildikten sonra dönen: beden yerinde, kor yanıyor, yol açık", _level.arena.boss.embers.reveal == 1.0 and _level.arena.exit_door.get_child(0).disabled and _level.progress() > 1310.0)


## Alp'in bastığı yerin ekrandaki yüksekliği, üstten px.
func _ground_line() -> float:
	return _p.global_position.y - _p.camera.get_screen_center_position().y + 135.0


func _hurt(damage: float) -> void:
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/domuz_charge.tres")
	hit.damage = damage
	hit.direction = 1
	_p.hurtbox.receive(hit)


func _steer(way: int) -> void:
	for side: int in [-1, 1]:
		var action := &"move_left" if side < 0 else &"move_right"
		if side == way:
			Input.action_press(action)
		else:
			Input.action_release(action)


func _press(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _frames(frames)
	Input.action_release(action)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _until(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call():
			return true
		await physics_frame
	return false


func _check(what: String, ok: bool) -> void:
	print("%s  %s" % ["TAMAM" if ok else "HATA ", what])
	_failures += int(not ok)
