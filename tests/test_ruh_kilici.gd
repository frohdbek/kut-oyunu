extends SceneTree
## Ruh kılıcı: yaralar, kırar, keser, kol çeker; Tepegöz yenilmeden yoktur.

const ROOM := "res://scenes/levels/oba/yagmalanmis_oba.tscn"

var _failed := 0
var _level: Node
var _player: Node
var _game: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	_game.new_game()
	_game.skip_boss_intros = true
	_level = load(ROOM).instantiate()
	root.add_child(_level)
	_player = _level.get_node("Player")
	await _frames(20)
	call_group(&"enemies", &"set_physics_process", false)
	await _out()
	_check("Tepegöz'den önce ruhun kılıcı yok", not _player.spirit.has_blade() and not _player.spirit.slash())
	_game.set_flag(_game.TALISMAN + "peri_yuzugu")
	_check("eski kayıtta Tepegöz yenilmişse kılıç var", _player.spirit.has_blade())
	await _frames(4)
	_check("kılıç ruhun elinde görünüyor", _player.spirit.sprite.sprite_frames == _player.spirit.armed_frames)
	_check("kılıç ayrı bir çizim değil, savuruşun kareleri de kılıçlı (OT-208)", not _player.spirit.has_node("Blade") and _player.spirit.armed_frames.has_animation(&"Cut_active"))

	var log: Node2D = load("res://scenes/objects/traps/swinging_log.tscn").instantiate()
	var spike: Node2D = load("res://scenes/objects/traps/stalactite.tscn").instantiate()
	var thorn: Node2D = load("res://scenes/objects/thorn_wall.tscn").instantiate()
	for node: Node2D in [log, spike, thorn]:
		node.position = _player.spirit.global_position + Vector2(20, 0)
		_level.add_child(node)
	await _frames(2)
	var tin: float = _player.tin.current
	await _tap(&"heavy_attack")
	await _frames(3)
	_check("vuruş Tin yiyor", _player.tin.current < tin - 5.0)
	_check("asılı kütüğün ipini kesiyor", log.is_released)
	_check("sarkıtı düşürüyor", spike.state != 0)
	_check("dikeni kesiyor", thorn.is_open)
	for node: Node2D in [log, spike, thorn]:
		node.queue_free()
	await _frames(40)

	_player.tin.current = _player.tin.max_tin
	var wall: Node2D = load("res://scenes/objects/walls/breakable_wall.tscn").instantiate()
	wall.wall_id = "deneme"
	wall.position = _player.spirit.global_position + Vector2(26, 30)
	_level.add_child(wall)
	await _frames(3)
	for i in 2:
		await _tap(&"heavy_attack")
		await _frames(40)
	_check("kırılan duvarı yıkıyor", wall.is_broken)

	_player.tin.current = _player.tin.max_tin
	var lever: Node2D = load("res://scenes/objects/lever.tscn").instantiate()
	lever.lever_id = "deneme"
	lever.position = _player.spirit.global_position + Vector2(-20, 0)
	_level.add_child(lever)
	await _frames(4)
	_check("kol ruha hedef oluyor", _player.spirit.target == lever)
	await _tap(&"light_attack")
	await _frames(3)
	_check("ruh kolu çekiyor", lever.is_pulled)
	await _frames(30)

	_player.tin.current = _player.tin.max_tin
	var foe: Node2D = load("res://scenes/enemies/kara_golge/kara_golge.tscn").instantiate()
	foe.position = _player.spirit.global_position + Vector2(_player.spirit._facing * 26, 24)
	_level.add_child(foe)
	foe.set_physics_process(false)
	await _frames(3)
	var before: float = foe.health.current
	await _tap(&"heavy_attack")
	await _frames(20)
	_check("düşmanı yaralıyor (%.0f)" % (before - foe.health.current), foe.health.current < before)
	print("SONUÇ: ", "BAŞARILI" if _failed == 0 else "%d HATA" % _failed)
	quit(_failed)


func _out() -> void:
	_player.tin.current = _player.tin.max_tin
	await _tap(&"spirit")
	await _frames(15)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("ok    " if passed else "HATA  ", label)
	if not passed:
		_failed += 1
