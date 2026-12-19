extends SceneTree
## OT-01..04: zıplamanın bedeli, platformdan aşağı inme, düşmanın bedeninden geçilmemesi.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_beden.gd

const FLOOR := Vector2(2450.0, 256.0)

var _failures := 0
var _level: Node2D
var _player: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	root.get_node("SaveManager").save_path = "user://test_save.json"
	root.get_node("SaveManager").delete_save()
	_level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(_level)
	await process_frame
	call_group(&"enemies", &"queue_free")
	_player = _level.get_node("Player")
	await _frames(20)
	await _test_jump_cost()
	await _test_drop()
	for enemy in ["kara_golge", "kalkanli_golge", "kazanci", "kulakli", "kara_kurt", "arcura", "yek", "temir_kan"]:
		await _test_body(enemy)
	await _test_passable("uzut")
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_jump_cost() -> void:
	var full: float = _player.stamina.current
	await _press(&"jump", 4)
	_check("zıplamak stamina harcıyor (%.0f)" % (full - _player.stamina.current),
			is_equal_approx(full - _player.stamina.current, _player.stats.jump_stamina_cost))
	await _frames(80)
	_player.stamina.drain(999.0)
	var y: float = _player.position.y
	await _press(&"jump", 6)
	_check("stamina yokken zıplanmıyor", absf(_player.position.y - y) < 1.0)
	await _frames(150)


func _test_drop() -> void:
	_player.respawn(Vector2(32.5 * 16.0, 13.0 * 16.0))
	await _frames(20)
	_check("platformda duruyor", absf(_player.position.y - 13.0 * 16.0) < 1.0)
	var full: float = _player.stamina.current
	Input.action_press(&"move_down")
	await _press(&"jump", 4)
	await _frames(40)
	_check("aşağı ve zıpla platformdan indiriyor (%.0f)" % _player.position.y, absf(_player.position.y - 256.0) < 1.0)
	_check("inmek stamina harcamıyor", is_equal_approx(_player.stamina.current, full))
	var y: float = _player.position.y
	await _press(&"jump", 8)
	_check("sağlam zeminde aşağı basılıyken yine zıplıyor", _player.position.y < y - 8.0)
	Input.action_release(&"move_down")
	await _frames(60)


## Düşman yürümez (durumu işlemez); alp iki yandan yürür, koşar, üstünden atlar, taklayla geçer.
func _test_body(id: String) -> void:
	var enemy: Node2D = load("res://scenes/enemies/%s/%s.tscn" % [id, id]).instantiate()
	enemy.position = FLOOR
	_level.add_child(enemy)
	await _frames(2)
	enemy.state_machine.transition_to(&"Chase")
	enemy.set_physics_process(false)
	enemy.hitbox.process_mode = Node.PROCESS_MODE_DISABLED
	for side: int in [-1, 1]:
		_player.respawn(FLOOR + Vector2(side * 60.0, 0.0))
		await _frames(5)
		await _hold([_toward(side)], 120)
		_check("%s: %s yandan yürüyerek geçilmiyor" % [id, "sol" if side < 0 else "sağ"],
				(_player.position.x - FLOOR.x) * side > 0.0)
	_player.respawn(FLOOR + Vector2(-60.0, 0.0))
	await _frames(5)
	await _hold([&"move_right", &"roll"], 90)
	_check("%s: koşarak geçilmiyor" % id, _player.position.x < FLOOR.x)
	await _frames(60)
	if id not in ["kalkanli_golge", "arcura"]:
		_player.respawn(FLOOR + Vector2(-34.0, 0.0))
		await _frames(5)
		Input.action_press(&"move_right")
		await _press(&"roll", 4)
		await _frames(30)
		Input.action_release(&"move_right")
		_check("%s: taklayla geçiliyor" % id, _player.position.x > FLOOR.x)
	if id in ["kara_golge", "kalkanli_golge", "kara_kurt"]:
		_player.respawn(FLOOR + Vector2(-40.0, 0.0))
		await _frames(5)
		Input.action_press(&"move_right")
		Input.action_press(&"jump")
		await _frames(45)
		Input.action_release(&"jump")
		await _frames(20)
		Input.action_release(&"move_right")
		_check("%s: üstünden zıplanıyor" % id, _player.position.x > FLOOR.x)
	enemy.queue_free()
	await _frames(40)


func _test_passable(id: String) -> void:
	var enemy: Node2D = load("res://scenes/enemies/%s/%s.tscn" % [id, id]).instantiate()
	enemy.position = FLOOR
	_level.add_child(enemy)
	await _frames(2)
	_check("%s yol kesmiyor (ruhani)" % id, not enemy.blocks_body())
	enemy.queue_free()


func _toward(side: int) -> StringName:
	return &"move_right" if side < 0 else &"move_left"


func _hold(actions: Array, frames: int) -> void:
	for action: StringName in actions:
		Input.action_press(action)
	await _frames(frames)
	for action: StringName in actions:
		Input.action_release(action)
	await _frames(2)


func _press(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _frames(frames)
	Input.action_release(action)
	await _frames(1)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(title: String, passed: bool) -> void:
	print("%s  %s" % ["ok  " if passed else "HATA", title])
	_failures += int(not passed)
