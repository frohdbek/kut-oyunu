extends SceneTree
## Düşman testlerinin ortak tabanı: deneme bölümü, düşmanı kurma, tuşlar ve sayaçlar.
## Alt sınıf `_test()` yazar; alanın zemini y = 256.

const ARENA := Vector2(2450.0, 256.0)
const IDLE := 0 ## `Hitbox.Phase`: sınıfın adı burada yazılamaz, test autoload'lardan önce derlenir
const WINDUP := 1
const ACTIVE := 2
const RECOVERY := 3

var failures := 0
var level: Node2D
var player: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var save_manager := root.get_node("SaveManager") # Testler gerçek kayda dokunmaz
	save_manager.save_path = "user://test_save.json"
	save_manager.delete_save()
	save_manager.load_game()
	level = load("res://scenes/levels/test_level.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	await process_frame
	call_group(&"enemies", &"queue_free")
	player = level.get_node("Player")
	await frames(5)
	place(0.0)
	await frames(20)
	await _test()
	print("SONUÇ: %s" % ("BAŞARILI" if failures == 0 else "%d HATA" % failures))
	quit(failures)


func _test() -> void:
	pass


## Alp'i alanın ortasından `x` uzağa koyar; canı bitmez.
func place(x: float, facing := 1) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_J, KEY_K, KEY_L, KEY_SHIFT, KEY_Q, KEY_SPACE]:
		key(code, false)
	player.respawn(ARENA + Vector2(x, 0.0))
	player.facing = facing
	player.health.max_health = 99999.0
	player.health.reset()


func spawn(path: String, x: float) -> Node2D:
	var enemy: Node2D = load(path).instantiate()
	enemy.position = ARENA + Vector2(x, 0.0)
	level.add_child(enemy)
	return enemy


func attack_of(enemy: Node2D) -> String:
	return enemy.hitbox.attack.animation if enemy.hitbox.phase != IDLE else ""


## `condition` tutana dek bekler; tuttuysa true.
func until(condition: Callable, limit := 600) -> bool:
	for i in limit:
		if condition.call():
			return true
		await physics_frame
	return false


func hit(enemy: Node2D, damage := 20.0, attack := "sword_light_1") -> float:
	var before: float = enemy.health.current
	var info := HitInfo.new()
	info.attack = load("res://data/attacks/%s.tres" % attack)
	info.damage = damage
	info.direction = 1
	enemy.hurtbox.receive(info)
	return before - enemy.health.current


func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func tap(code: Key) -> void:
	key(code, true)
	await frames(2)
	key(code, false)


func frames(count: int) -> void:
	for i in count:
		await physics_frame


func check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	failures += int(not passed)
