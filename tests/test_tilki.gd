extends SceneTree
## Siyah Tilki testi (OT-58): düşman değil tutsak; ruh üç kazıktaki bağını çözünce özgür kalır, kayda geçer.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_tilki.gd

const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"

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
	await _open()
	var tilki: Node = _level.get_node("SiyahTilki")
	await _frames(30)
	_check("tilki ilk kazıkta, yerde, bağlı", tilki.is_on_floor() and tilki.is_bound and absf(tilki.global_position.x - tilki.stops[0]) < 2.0)
	_check("düşman değil, vurulacak yeri yok (OT-58)", not tilki.is_in_group(&"enemies") and not tilki.has_node("Hurtbox"))
	_player.respawn(tilki.global_position + Vector2(-60, -4))
	await _frames(40)
	_check("yaklaşınca kaçmıyor, sesleniyor", tilki.is_bound and is_zero_approx(tilki.velocity.x) and _level.hud.subtitle_label.text.contains("kılıcını indir"))
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.spirit.target == tilki.bond, 60)
	_key(KEY_D, true)
	await _until(func() -> bool: return _player.spirit.target == tilki.bond, 60)
	_key(KEY_D, false)
	await _tap(KEY_J)
	await _frames(5)
	_check("ruh bağı çözüyor", tilki.knots == 1 and not tilki.is_bound)
	await _tap(KEY_Q)
	await _frames(300)
	_check("yol gösterirken geride kalanı bekliyor", not tilki.is_bound and is_zero_approx(tilki.velocity.x) and tilki.global_position.x > tilki.stops[0] + 200.0)
	await _lead(tilki)
	_check("ikinci kazıkta yeniden bağlanıyor (%.0f)" % tilki.global_position.x, tilki.is_bound and absf(tilki.global_position.x - tilki.stops[3]) < 10.0)
	tilki.untie()
	await _lead(tilki)
	_check("üçüncü kazık son durakta", tilki.is_bound and absf(tilki.global_position.x - tilki.stops[6]) < 10.0)
	var kut: int = _game.kut
	tilki.untie()
	_check("son bağ çözülünce özgür: Kut veriyor, in açılıyor", _game.kut == kut + tilki.reward_kut and _game.has_flag("tilki:kurgan") and tilki.is_free)
	await _frames(130)
	_check("ruhu göğe çıkıyor", not is_instance_valid(tilki))
	_level.queue_free()
	await _frames(2)
	await _open()
	_check("özgür kalan tilki bir daha görünmüyor", not _level.has_node("SiyahTilki"))
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Tilkinin ardından gider: yeniden bağlanana kadar.
func _lead(tilki: Node2D) -> void:
	for i in 400:
		if tilki.is_bound:
			return
		_player.respawn(Vector2(tilki.global_position.x - 120.0, 260.0))
		await _frames(8)


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(3)
	_key(code, false)


func _open() -> void:
	_level = load(KURGAN).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
