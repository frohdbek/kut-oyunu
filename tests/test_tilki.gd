extends SceneTree
## Siyah Tilki testi: Kurgan Yazısı'nda bekler, yaklaşanı görünce sıradaki durağa kaçar; yaya vuruş işlemez,
## atlı vuruş yakalar ve tilki ileride belirir; üç yakalanışta Kut verir, kayda geçer ve bir daha görünmez.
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
	_check("tilki ilk durakta, yerde bekliyor", tilki.is_on_floor() and not tilki.is_fleeing and absf(tilki.global_position.x - tilki.stops[0]) < 2.0)
	_player.respawn(tilki.global_position + Vector2(-150, -4))
	await _frames(20)
	_check("yaklaşanı görünce kaçıyor", tilki.is_fleeing and tilki.velocity.x > 100.0)
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 30.0
	hit.direction = 1
	_check("yaya vuruş işlemiyor", tilki.hurtbox.receive(hit) == 0 and tilki.catches == 0)
	await _frames(240)
	_check("kovalayan geride kalınca bekliyor", tilki.is_fleeing and is_zero_approx(tilki.velocity.x))
	for i in 30:
		if not tilki.is_fleeing:
			break
		_player.respawn(Vector2(tilki.global_position.x - 300.0, _player.global_position.y))
		await _frames(10)
	_check("sıradaki durağa varıp duruyor (%.0f)" % tilki.global_position.x, not tilki.is_fleeing and absf(tilki.global_position.x - tilki.stops[1]) < 8.0)
	var horse: Node = load("res://scenes/objects/horse/horse.tscn").instantiate()
	_player.horse = horse # yalnızca atlı sayılması için
	_check("atlı vuruş yakalıyor", tilki.hurtbox.receive(hit) == 1 and tilki.catches == 1)
	var before: float = tilki.global_position.x
	await _frames(90)
	_check("yakalanan tilki ileride beliriyor", tilki.visible and tilki.global_position.x > before + 300.0)
	var kut: int = _game.kut
	tilki.catch()
	tilki.catch()
	_check("üçüncü yakalanışta Kut veriyor", _game.kut == kut + tilki.reward_kut and _game.has_flag("tilki:kurgan"))
	_player.horse = null
	horse.free()
	_level.queue_free()
	await _frames(2)
	await _open()
	_check("yakalanan tilki bir daha görünmüyor", not _level.has_node("SiyahTilki"))
	_level.queue_free()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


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
