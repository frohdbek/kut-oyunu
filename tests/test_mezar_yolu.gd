extends "res://tests/test_bayterek_genis.gd"
## GN-04 testi: Mezar Yolu. Oba'dan Kara Orman'a ve geri tuşlarla yürünür; salonun tabanı çöker, yaralamaz;
## kırılan duvarın ve kök köprünün ardına varılır ve dönülür; kayıtta kalır. Arçura Orman'dan geleni hemen fark etmez.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_mezar_yolu.gd

const MEZAR := "res://scenes/levels/oba/mezar_yolu.tscn"
const EAST := [[34, 14], [48, 14], [56, 14], [66, 14], [67.5, 16], [69, 19], [67.5, 22], [69, 25], [70, 28], [76, 31], [80, 31], "CurukTahta1", "CurukTahta2",
		[97, 31], [100, 28], [93, 25], [100, 22], [92, 19], [100, 16], [92, 13], [100, 10], [113, 10]]
const WEST := [[101, 10], [96, 22], [94, 25], [97, 31], [89, 31], "CurukTahta2", "CurukTahta1", [78, 31], [70, 28],
		[69, 25], [67.5, 22], [69, 19], [67.5, 16], [65, 14], [55, 14], [48, 14], [10, 14]]
const ARENA_WAY := [[60, 118], [78, 118], [97, 118], [108, 118]] ## Yeni arena (OT-139); kuyunun ışıkları test_mezar_dibi'nde
const UP := [[97, 64], [98.5, 61], [100.5, 58], [98.5, 55], [100.5, 52], [98.5, 49], [94, 46], [89, 46], [86.5, 43], [84.5, 40], [86.5, 38], [83.2, 36], [86.5, 33], [89, 31]]
const SHAFT_UP := [[40.5, 61], [38.5, 58], [40.5, 55], [38.5, 52], [40.5, 49], [38.5, 46], [40.5, 43], [38.5, 40], [40.5, 37], [38.5, 34], [40.5, 31], [44, 28]]
## OT-139: kuyunun kapağından batıya, sayılanların salonları, ağacın oyuğu
const COUNTED_DOWN := [[43, 28], [40.5, 31], [38.5, 34], [41, 37], [30, 37], [10, 37]]
const COUNTED_ON := [[12, 47], [19, 47], [26, 47],
		[30.5, 49], [28.8, 52], [31.2, 54]]
const DEEP_ON := [[15, 73], [26, 73], [29.8, 71], [28, 69], [30, 67], [30, 64], [34, 64]]
const DEEP_BACK := [[10, 73], [6.4, 73], [3.6, 70], [5.6, 67], [3.6, 64], [9, 62], [24, 62], [26.8, 59], [26, 56], [29.5, 54]]
const COUNTED_UP := [[29, 52], [30.5, 49], [26, 47], [19, 47], [10, 47], [6, 47], [5.2, 45], [6.3, 42], [5.2, 39], [9, 37],
		[30, 37], [39.5, 37], [38.5, 34], [40.5, 31], [44, 28]]
const PIT := [[17, 53], [15.5, 50], [11, 47]]
const MOTHER := [[79, 36], [71, 36], [68, 39], [64, 42], [47, 42], [64, 42], [68, 39], [71, 36], [84, 36], [86, 33], [89, 31]]

var _game: Node


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	await _quiet()
	await _open()
	_stand(Vector2(8, 14))
	await _frames(20)
	await _root_gate()
	_stand(Vector2(8, 14))
	await _frames(20)
	await _climb("Oba'dan Orman'a yol", EAST)
	await _climb("Orman'dan Oba'ya yol", WEST)
	await _floor()
	await _walls()
	await _close()
	await _open()
	_check("duvar ve kök köprü kayıtta", _level.get_node("AnaDuvari").is_broken and _level.get_node("KamKoprusu").is_open and _level.get_node("KokDuvari").is_open)
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Düşmanlar yerinde, iki ağızda da alp'e saldırmadan bekliyorlar.
func _quiet() -> void:
	_level = load(MEZAR).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	_check("on yedi düşman ve Albastı", get_node_count_in_group(&"enemies") == 18)
	for exit: Node2D in get_nodes_in_group(&"level_exits"):
		_player.respawn(exit.global_position + exit.arrival_offset)
		await _frames(90)
		var woken := get_nodes_in_group(&"enemies").filter(func(foe: Node) -> bool: return foe.state_machine.current.name != &"Idle")
		_check("%s: varışta kimse uyanmıyor %s" % [exit.name, woken], woken.is_empty() and _player.is_on_floor())
	await _close()


## OT-17: kök yolu kapalı; Çalınan Can olmadan ruh düğümü çözemez. Arenanın iki kuyusu da iki yönde geçilir.
func _root_gate() -> void:
	var wall: Node2D = _level.get_node("KokDuvari")
	var seal: Node2D = _level.get_node("KokDugumu")
	_reach_knot(seal, Vector2(88, 31))
	_stand(Vector2(88, 31))
	await _frames(10)
	Input.action_press(&"move_right")
	await _frames(90)
	Input.action_release(&"move_right")
	_check("kök duvarı bedeni durduruyor", _player.global_position.x < wall.global_position.x)
	seal.untie()
	_check("can olmadan düğüm çözülmüyor", not seal.is_untied and not wall.is_open)
	var arena: Node2D = _level.get_node("AlbastiArena")
	var reward: Node2D = _level.get_node("CalinanCan")
	_check("Albastı yaşarken can ortada yok, arka kapı kapalı", not reward.visible and not arena.get_node("ExitDoor/CollisionShape2D").disabled)
	_game.set_flag(arena._flag())
	arena.boss.queue_free()
	arena._open_exit()
	await _frames(5)
	_stand(Vector2(43, 28))
	await _frames(20)
	for i in 60: # Kuyudan basamak basamak iner: sağa sola yürür
		var side := &"move_left" if i % 2 == 0 else &"move_right"
		Input.action_press(side)
		await _frames(45)
		Input.action_release(side)
		if _player.global_position.y > 62 * 16:
			break
	_check("taş kapak kuyuyu tutuyor", absf(_player.global_position.y - 37 * 16) < 4.0)
	await _counted()
	_check("kuyudan yaralanmadan iniliyor", _player.global_position.y > 62 * 16 and _player.health.current >= _player.health.max_health)
	_stand(Vector2(56, 118))
	await _frames(10)
	await _climb("arenanın içinden arkasına", ARENA_WAY)
	_check("can yoldayken alınıyor", load("res://data/items/calinan_can.tres").is_owned())
	_level.get_node("DonusKapisi").open(true)
	_stand(Vector2(106, 64))
	await _frames(10)
	await _climb("arenanın ardından kök duvarına", UP)
	_stand(Vector2(36, 64))
	await _climb("kuyudan salona geri", SHAFT_UP)
	seal.untie()
	await _frames(5)
	_check("canla düğüm çözülüyor, kök duvarı açılıyor", seal.is_untied and wall.is_open)



## OT-139: köprü ruhla açılır, yarığa düşen çıkar, saklı duvarın ardına varılır, dipteki kol kapağı düşürür.
func _counted() -> void:
	var bridge: Node2D = _level.get_node("SayilanKopru")
	var seal: Node2D = _level.get_node("SayilanDugum")
	_reach_knot(seal, Vector2(13, 47))
	_stand(Vector2(12, 47))
	await _frames(20)
	_check("yarık köprüsüz atlanmıyor", not await _hop([26, 47], true))
	_stand(Vector2(19, 53))
	await _frames(20)
	await _climb("yarığa düşen çıkıyor", PIT)
	var wall: Node2D = _level.get_node("SakliDuvar")
	for i in wall.strength:
		var hit := HitInfo.new()
		hit.attack = load("res://data/attacks/kam_davul.tres").duplicate()
		hit.attack.force = 1
		hit.direction = -1
		wall.hurtbox.receive(hit)
	_stand(Vector2(19, 53))
	await _frames(20)
	await _climb("saklı taşa gidiş dönüş", [[7, 53], [17, 53]])
	seal.untie()
	await _frames(90)
	_check("kök köprü yarığı örtüyor", bridge.is_open)
	_stand(Vector2(44, 28))
	await _frames(20)
	await _climb("sayılanların salonundan batıya", COUNTED_DOWN)
	for i in 20: # Batı kuyusundan iner
		var side := &"move_left" if i % 2 == 0 else &"move_right"
		Input.action_press(side)
		await _frames(45)
		Input.action_release(side)
		if _player.global_position.y > 46 * 16:
			break
	await _climb("yarıktan ağacın oyuğuna", COUNTED_ON)
	await _wander("dizinin bittiği salona", &"move_left", 61.5)
	await _climb("salonun batısına", [[8, 62]])
	await _wander("boş çukurlara", &"move_left", 72.5)
	await _climb("çukurlardan ağaca", DEEP_ON)
	await _climb("ağacın odasının batısına", [[31, 64]])
	await _wander("ağaçtan çukurlara", &"move_left", 72.5)
	await _climb("çukurlardan geri", DEEP_BACK)
	await _climb("aşağıdan salona geri", COUNTED_UP)
	var lid: Node2D = _level.get_node("TasKapak")
	_level.get_node("KapakKolu").pull()
	await _frames(90)
	_check("dipteki kol kapağı düşürüyor", lid.is_open)
	_stand(Vector2(36, 64))
	await _frames(10)



## Kuyuyu sağa sola yürüyerek iner.
func _wander(label: String, first: StringName, row: float) -> void:
	for i in 24:
		var side := first if i % 2 == 0 else (&"move_right" if first == &"move_left" else &"move_left")
		Input.action_press(side)
		await _frames(45)
		Input.action_release(side)
		if _player.global_position.y > row * 16:
			break
	_check("%s iniliyor %s" % [label, (_player.global_position / 16.0).round()], _player.global_position.y > row * 16)


func _floor() -> void:
	var pit: Node2D = _level.get_node("CokenTaban")
	for node in get_nodes_in_group(&"traps"):
		node.reset()
	await _frames(3)
	_player.respawn(Vector2(52, 13.8) * 16)
	var health: float = _player.health.current
	await _frames(170)
	_check("salonun tabanı çöküyor, düşüş yaralamıyor (%s)" % (_player.global_position / 16.0).round(), pit.is_open
			and _player.global_position.y > 27 * 16 and _player.health.current >= health)
	await _climb("çukurdan salona geri", [[66, 28], [69, 25], [67.5, 22], [69, 19], [67.5, 16], [65, 14], [56, 14], [48, 14]])
	await _climb("alt salonun ucu", [[65, 14]])


func _walls() -> void:
	var wall: Node2D = _level.get_node("AnaDuvari")
	_stand(Vector2(82.5, 36))
	await _frames(20)
	Input.action_press(&"move_left")
	await _frames(120)
	Input.action_release(&"move_left")
	_check("duvar sağlamken durduruyor", _player.global_position.x > wall.global_position.x)
	for i in wall.strength:
		var hit := HitInfo.new()
		hit.attack = load("res://data/attacks/kam_davul.tres").duplicate()
		hit.attack.force = 1
		hit.direction = -1
		wall.hurtbox.receive(hit)
	await _frames(5)
	_check("ağır vuruş duvarı yıkıyor", wall.is_broken)
	_stand(Vector2(82.5, 36))
	await _climb("ana ile çocuğun mezarına gidiş dönüş", MOTHER)
	var seal: Node2D = _level.get_node("KamDugumu")
	_reach_knot(seal, Vector2(90, 19))
	_stand(Vector2(93, 19))
	await _frames(20)
	_check("boşluk köprüsüz atlanmıyor", not await _hop([75, 19], true))
	seal.untie()
	await _frames(90)
	_stand(Vector2(92, 19))
	await _climb("kök köprüden kamın oyuğuna gidiş dönüş", [[83, 19], [74, 19], [83, 19], [92, 19]])


func _open() -> void:
	_level = load(MEZAR).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	for enemy in get_nodes_in_group(&"enemies"):
		if not "arena" in enemy:
			enemy.queue_free()
	await _frames(2)
