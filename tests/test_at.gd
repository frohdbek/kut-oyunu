extends SceneTree
## At testi: Boz At bulunmadan otlar, ruh düğümü çözülünce binilir. Dörtnal, atlı vuruş,
## inme, bölge dışına çıkınca inme, vurulunca düşme, dinlenince ve kayıtta kazığa dönme.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_at.gd

const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const BLADE := "res://data/attacks/kara_golge_1.tres"

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D
var _horse: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _open_level()
	for name in ["KaraKurt1", "KaraKurt2", "KaraKurt3"]:
		_level.get_node(name).queue_free()
	# Dörtnal obanın içine dek uzanır; oradaki gölgeler sınanan inişi bölmesin
	call_group(&"enemies", &"set_physics_process", false)
	_test_drawings()
	await _test_wild()
	await _test_mount()
	await _test_gallop()
	await _test_ride_attack()
	await _test_dismount()
	await _test_zone()
	await _test_call()
	await _test_fall()
	await _test_save()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_drawings() -> void:
	var missing: Array[String] = []
	for weapon: Resource in _player.weapons:
		var sheets: Array = [weapon.frames]
		for armor: Resource in _player.armors:
			if armor.frames.has(weapon.id):
				sheets.append(armor.frames[weapon.id])
		for frames: SpriteFrames in sheets:
			for animation in ["Ride", "Ride_move", "ride_windup", "ride_active", "ride_recovery"]:
				if not frames.has_animation(animation):
					missing.append("%s/%s" % [frames.resource_path.get_file(), animation])
	_check("her silah ve zırhla atlı alp çizili %s" % [missing], missing.is_empty())
	var horse_frames: SpriteFrames = _horse.sprite.sprite_frames
	_check("atın çizimleri var", ["Idle", "Graze", "Walk", "Trot", "Gallop", "Halt", "Jump", "Rear"].all(horse_frames.has_animation))
	_check("Ride_move atın adımlarıyla aynı kare sayısında", ["Walk", "Trot", "Gallop"].all(func(gait: String) -> bool:
		return horse_frames.get_frame_count(gait) == _player.weapon.frames.get_frame_count(&"Ride_move")))


func _test_wild() -> void:
	_check("at bulunmadan kutsuz otluyor, binilmiyor", _horse.mode == _horse.Mode.WILD
			and not _horse.take.enabled and _horse.sprite.animation == &"Graze")
	var seal: Node2D = _level.get_node("SpiritSealHorse")
	seal.untie()
	await _frames(5)
	_check("düğüm çözülünce at kutuna kavuşuyor", _game.has_flag("at:boz_at") and _horse.take.enabled
			and _horse.sprite.animation == &"Rear")
	await _until(func() -> bool: return _horse.sprite.animation == &"Idle", 120)
	_check("şahlandıktan sonra kazığında bekliyor", _horse.mode == _horse.Mode.WAITING)


func _test_mount() -> void:
	_player.respawn(_horse.global_position + Vector2(-8.0, 0.0))
	await _frames(20)
	_check("yanındayken E: Bin yazıyor", _horse.take.prompt.visible)
	await _tap(KEY_E)
	await _frames(5)
	_check("E ile biniliyor", _state() == &"Ride" and _player.horse == _horse and _horse.mode == _horse.Mode.RIDDEN)
	await _frames(10)
	_check("binen tuş hemen indirmiyor", _state() == &"Ride")


func _test_gallop() -> void:
	var stamina: float = _player.stamina.current
	Input.action_press(&"move_left")
	await _frames(20)
	var early: float = absf(_player.velocity.x)
	await _frames(70)
	var full: float = absf(_player.velocity.x)
	_check("at yavaş hızlanıyor (%.0f → %.0f)" % [early, full], early < full * 0.6)
	_check("dörtnal yayadan ve koşudan hızlı, stamina harcamıyor (%.0f)" % full,
			full > _player.stats.sprint_speed * 1.3 and _player.stamina.current >= stamina)
	_check("at binenin altında dörtnala kalkıyor", _horse.global_position == _player.global_position
			and _horse.sprite.animation == &"Gallop" and _player.visual.sprite.animation == &"Ride_move")
	_check("atın adımı binenle aynı karede", _horse.sprite.frame == _player.visual.sprite.frame)
	await _tap(KEY_Q)
	await _tap(KEY_L)
	_check("atlıyken ruh çıkmıyor, blok yok", _state() == &"Ride")
	await _tap(KEY_SPACE)
	await _frames(6)
	_check("atla zıplanıyor", not _player.is_on_floor() and _state() == &"Ride" and _horse.sprite.animation == &"Jump")
	await _until(func() -> bool: return _player.is_on_floor(), 90)
	Input.action_release(&"move_left")
	Input.action_press(&"move_right")
	await _frames(8)
	_check("at birden dönmüyor, önce yavaşlıyor", _player.velocity.x < 0.0 and absf(_player.velocity.x) < full)
	Input.action_release(&"move_right")
	Input.action_press(&"move_left")
	await _frames(90)


func _test_ride_attack() -> void:
	await _tap(KEY_J)
	await _frames(2)
	_check("hafif saldırı atlı vuruş", _state() == &"RideAttack" and _player.hitbox.attack == _player.weapon.ride_attack)
	var fast: float = _player.hitbox.damage_multiplier
	_check("dörtnalda vuruş daha çok yaralıyor (x%.2f)" % fast, fast > 1.3)
	_check("atlı vuruş yere seriyor", _player.weapon.ride_attack.force == 2)
	_check("vururken at koşmayı sürdürüyor", absf(_player.velocity.x) > _player.stats.ride_speed * 0.8)
	await _until(func() -> bool: return _state() == &"Ride", 90)
	_check("vuruştan sonra eyere dönüyor", _state() == &"Ride")
	Input.action_release(&"move_left")
	await _until(func() -> bool: return is_zero_approx(_player.velocity.x), 120)
	await _tap(KEY_J)
	await _frames(2)
	_check("dururken vuruş zayıf (x%.2f)" % _player.hitbox.damage_multiplier, _player.hitbox.damage_multiplier < 0.8)
	await _until(func() -> bool: return _state() == &"Ride", 90)


func _test_dismount() -> void:
	await _frames(int(_player.stats.dismount_delay * 60.0) + 2) # Eyere yeni dönen alp hemen inmez
	await _tap(KEY_E)
	await _frames(5)
	_check("E ile iniliyor", _state() == &"Idle" and _player.horse == null)
	var left: Vector2 = _horse.global_position
	_player.respawn(left + Vector2(300, -4))
	await _frames(120)
	_check("at bırakıldığı yerde bekliyor", _horse.mode == _horse.Mode.WAITING and _horse.global_position.distance_to(left) < 2.0)
	await _until(func() -> bool: return _horse.sprite.animation == &"Graze", 600)
	_check("bekleyen at otluyor", _horse.sprite.animation == &"Graze")


func _mount_again() -> void:
	_player.respawn(_horse.global_position)
	await _frames(10)
	_player.mount_horse(_horse)
	await _frames(25)


func _test_zone() -> void:
	await _mount_again()
	var zone: Node2D = _horse.zone
	var outside := Vector2(zone.global_position.x - zone.size.x * 0.5 - 30.0, 320.0)
	_player.global_position = outside
	await _frames(5)
	_check("ata binilen yerin dışında alp iniyor", _player.horse == null and _state() != &"Ride")
	_check("ata binilen yer bozkırı kapsıyor", zone.contains(_horse.home) and zone.contains(Vector2(2208, 320)))
	_check("bozkırın dışında bırakılan at kayboluyor", _horse.mode == _horse.Mode.ABSENT)
	# OT-09: mağara girişindeki kuyu atlıyı taşımıyor
	_player.respawn(Vector2(2500, 316))
	await _frames(10)
	await _call()
	_check("kaybolan at ıslıkla geri geliyor", _horse.mode == _horse.Mode.WAITING and _horse.visible)
	_player.mount_horse(_horse)
	await _frames(10)
	Input.action_press(&"move_right")
	await _until(func() -> bool: return _player.global_position.y > 400.0 or _player.global_position.x > 2860.0, 400)
	Input.action_release(&"move_right")
	_check("at kuyunun üstünden yürümüyor, düşüyor %s" % (_player.global_position / 16.0), _player.global_position.y > 400.0)
	await _frames(60)
	_check("kuyunun dibinde yaya", _player.horse == null)
	_player.respawn(_horse.home)
	await _frames(10)
	await _call()


func _call() -> void:
	_player._buffers[&"call_horse"] = 0.2
	await _frames(3)
	await _until(func() -> bool: return _horse.mode == _horse.Mode.WAITING, 400)


func _test_fall() -> void:
	await _mount_again()
	_player.global_position.x -= 200.0
	await _frames(3)
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = 20.0
	hit.direction = 1
	_player.hurtbox.receive(hit)
	await _frames(2)
	_check("atlıyken vurulan alp attan düşüyor", _player.horse == null and _state() == &"Hurt"
			and _player.stagger_duration == _player.stats.ride_fall_duration)
	_check("at şahlanıyor ama kaçmıyor", _horse.mode == _horse.Mode.WAITING and _horse.sprite.animation == &"Rear")
	await _frames(60)
	await _mount_again()
	_player.die()
	await _frames(5)
	_check("ölünce attan iniliyor", _player.horse == null)
	var left: Vector2 = _horse.global_position
	_level.restart()
	await _frames(5)
	_check("dirilince at bırakıldığı yerde", _horse.mode == _horse.Mode.WAITING and _horse.global_position.distance_to(left) < 20.0)


## OD-17: bozkırda ıslıkla çağrılan at koşup gelir; bölgenin dışında gelmez.
func _test_call() -> void:
	var zone: Node2D = _horse.zone
	var far: Vector2 = _horse.home + Vector2(-360.0, 0.0)
	_check("çağrılacak yer bozkırda", zone.contains(far))
	_player.respawn(far)
	await _frames(10)
	await _tap(KEY_H)
	await _frames(3)
	_check("H ile ıslık: at çağrılıyor", _horse.mode == _horse.Mode.CALLED)
	await _until(func() -> bool: return _horse.mode == _horse.Mode.WAITING, 300)
	_check("at koşup alp'in yanına geliyor (%.0f px)" % absf(_horse.global_position.x - _player.global_position.x),
			absf(_horse.global_position.x - _player.global_position.x) < 40.0)
	await _tap(KEY_E)
	await _frames(5)
	_check("gelen ata biniliyor", _player.horse == _horse)
	await _frames(int(_player.stats.dismount_delay * 60.0) + 2)
	await _tap(KEY_E)
	await _frames(5)
	_check("inince at yanında kalıyor", _horse.mode == _horse.Mode.WAITING)
	var outside := Vector2(zone.global_position.x - zone.size.x * 0.5 - 60.0, 320.0)
	_player.respawn(outside)
	await _frames(10)
	await _tap(KEY_H)
	await _frames(3)
	_check("bozkırın dışında at gelmiyor, nedeni yazıyor", _horse.mode == _horse.Mode.WAITING
			and _level.hud.subtitle_label.text.contains("At"))


func _test_save() -> void:
	_save.save_game()
	_level.queue_free()
	await _frames(2)
	_save.load_game()
	await _open_level()
	_check("bulunan at kayıtta kalıyor", _horse.mode == _horse.Mode.WAITING and _horse.take.enabled)
	_check("atın düğümü yeniden bağlanmıyor", not _level.get_node("SpiritSealHorse").visible)


func _state() -> StringName:
	return _player.state_machine.current.name


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_horse = _level.get_node("BozAt")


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
