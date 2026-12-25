extends SceneTree
## Kırılabilir nesneler: her bölgede var, zeminde duruyor, vuruşla, taklayla ve atla kırılıyor; dinlenince dönüyor.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kirilabilir.gd

const REGIONS := {
	"res://scenes/levels/oba/yagmalanmis_oba.tscn": ["sandik", "comlek", "yayik", "tekerlek", "besik"],
	"res://scenes/levels/oba/mezar_yolu.tscn": ["comlek", "kemik", "as_kabi"],
	"res://scenes/levels/orman/kara_orman.tscn": ["kutuk", "mantar", "kovan"],
	"res://scenes/levels/magara/tepegoz_magarasi.tscn": ["kemik", "kazan", "kafa_kazik"],
	"res://scenes/levels/bayterek/bayterek_dallari.tscn": ["dal", "yuva", "kabuk_kova"],
	"res://scenes/levels/tamu/tamu.tscn": ["kara_comlek", "kara_kup", "curuf"],
	"res://scenes/levels/yazi/kurgan_yazisi.tscn": ["as_kabi", "kemik", "yel_calisi"],
	"res://scenes/levels/yazi/ak_yazi.tscn": ["tekerlek", "yel_calisi", "as_kabi"],
	"res://scenes/levels/yer_ucu/yer_ucu.tscn": ["tekerlek", "yel_calisi", "as_kabi"],
}

var _failures := 0
var _game: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	seed(3)
	_game = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	await _frames(2)
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	for path: String in REGIONS:
		await _test_region(path, REGIONS[path])
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_region(path: String, kinds: Array) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(5)
	_player = _level.player
	var all := get_nodes_in_group(&"breakables")
	var seen := {}
	var floating: Array[String] = []
	var tiles: TileMapLayer = _level.get_node("Tiles")
	for thing: Node2D in all:
		seen[str(thing.data.resource_path.get_file().get_basename())] = true
		var below := tiles.local_to_map(thing.position + Vector2(0, 4))
		if tiles.get_cell_source_id(below) == -1 or tiles.get_cell_source_id(below + Vector2i.UP) != -1:
			floating.append(str(thing.name))
	var label := path.get_file().get_basename()
	_check("%s: bölgeye uygun %d kırılabilir" % [label, all.size()], all.size() >= 9 and kinds.all(func(kind: String) -> bool: return seen.has(kind)))
	_check("%s: hepsi zeminde %s" % [label, floating], floating.is_empty())

	for enemy: Node in get_nodes_in_group(&"enemies"):
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	var jar: Node2D = all[0]
	_player.respawn(jar.position + Vector2(-26, -2))
	_player.facing = 1
	await _frames(10)
	_player.tin.drain(40.0)
	var tin: float = _player.tin.current
	await _tap(KEY_J)
	await _frames(25)
	_check("%s: hafif vuruş kırıyor, Tin kazandırmıyor" % label, jar.is_broken and not jar.sprite.visible and _player.tin.current < tin + 6.0)
	_level._reset_enemies()
	_check("%s: dinlenince yerine geliyor" % label, not jar.is_broken and jar.sprite.visible)

	if label == "kara_orman":
		_player.respawn(jar.position + Vector2(-40, -2))
		await _frames(10)
		_key(KEY_D, true)
		await _tap(KEY_SHIFT)
		await _frames(30)
		_key(KEY_D, false)
		_check("takla da kırıyor", jar.is_broken)
		_game.set_flag("giris:tulum") # Tulum bulunmadan kımız çıkmaz
		# Bin kırışta kımız ve Kut seyrek çıkar.
		var sips := 0
		var rewards := 0
		for i in 1000:
			_player.flask.set_charges(0)
			_game.goods["yarmak"] = 0
			jar.reset()
			jar.shatter(1)
			sips += _player.flask.charges
			rewards += int(_game.goods_count("yarmak") > 0)
		_check("kımız çok seyrek, yarmak sık (%d, %d / 1000), Kut çıkmıyor" % [sips, rewards], sips > 3 and sips < 45 and rewards > 350 and rewards < 530 and _game.kut == 0)
	_level.queue_free()
	await _frames(3)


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
