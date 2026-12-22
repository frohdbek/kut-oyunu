extends SceneTree
## Atlı geçiş testi (OD2-04): her bozkır baştan sona atla geçilir, alp hendekte ya da kuyu ağzında attan düşmez;
## at her yerden (hendeğin dibinden de) çağrılır, toprağa gömülmez.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_binis.gd

const Pilot := preload("res://tests/pilot.gd")
const STEPPES := {
	"res://scenes/levels/yazi/kurgan_yazisi.tscn": 5900.0,
	"res://scenes/levels/yazi/ak_yazi.tscn": 5840.0,
	"res://scenes/levels/yer_ucu/yer_ucu.tscn": 3700.0,
}

var _failures := 0
var _level: Node2D
var _player: CharacterBody2D
var _horse: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var game := root.get_node("GameManager")
	var save := root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	await _frames(2) # SaveManager açılışta kendi kaydını yükler
	for path: String in STEPPES:
		game.from_dict({})
		game.set_flag("at:boz_at")
		_level = load(path).instantiate()
		root.add_child(_level)
		await _frames(10)
		for exit in get_nodes_in_group(&"level_exits"):
			exit.monitoring = false
		_player = _level.player
		_horse = _level.get_node("BozAt")
		if _level.has_node("YaziGate"): # Devrik kayın ormandan devrilmiş sayılır; kapalıyken atı da durdurur
			_level.get_node("YaziGate").open(true)
		var place := path.get_file().get_basename()
		await _test_ride(place, STEPPES[path])
		await _test_calls(place)
		_level.queue_free()
		await _frames(3)
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_ride(place: String, goal: float) -> void:
	_player.respawn(_horse.home)
	await _frames(10)
	_player.mount_horse(_horse, true)
	var fell := [Vector2.ZERO]
	var pilot: RefCounted = Pilot.new(self, _player)
	for way: int in [1, -1]:
		var target: float = goal if way > 0 else _horse.home.x
		await pilot.walk(way, func() -> bool:
			if _player.horse == null:
				fell[0] = _player.global_position / 16.0
				return true
			return (_player.global_position.x - target) * way > 0.0, 4200, false)
		_check("%s: at %s geçiyor, alp düşmüyor (karo %d%s)" % [place, "doğuya" if way > 0 else "batıya", int(_player.global_position.x / 16.0),
				"" if fell[0] == Vector2.ZERO else ", düştü %s" % fell[0]], _player.horse != null and (_player.global_position.x - target) * way > 0.0)
		if _player.horse == null:
			return
	_player.dismount()
	await _frames(5)


## Alp bozkırın her 30 karosunda ıslık çalar; at gelip yanında durur.
func _test_calls(place: String) -> void:
	var zone: Node2D = _horse.zone
	var tiles: TileMapLayer = _level.tiles
	var deaf: Array[int] = []
	var buried: Array[int] = []
	var x := int(_horse.home.x / 16.0) + 5
	var last := int((zone.global_position.x + zone.size.x * 0.5) / 16.0) - 4
	while x < last:
		var y := int((zone.global_position.y - zone.size.y * 0.5) / 16.0) + 1
		while tiles.get_cell_source_id(Vector2i(x, y)) != -1: # Geçidin üstündeki kaya
			y += 1
		while tiles.get_cell_source_id(Vector2i(x, y)) == -1:
			y += 1
		_player.respawn(Vector2(x * 16 + 8, y * 16))
		await _frames(12)
		if _player.is_on_floor() and _player.global_position.y < zone.global_position.y + zone.size.y * 0.5:
			_player._buffers[&"call_horse"] = 0.2
			await _until(func() -> bool: return _horse.mode == _horse.Mode.WAITING and absf(_horse.global_position.x - _player.global_position.x) < 48.0, 240)
			if absf(_horse.global_position.x - _player.global_position.x) > 48.0:
				deaf.append(x)
			if tiles.get_cell_source_id(tiles.local_to_map(_horse.global_position + Vector2(0, -6))) != -1:
				buried.append(x)
		x += 13
	_check("%s: at her yerden çağrılıyor %s" % [place, deaf], deaf.is_empty())
	_check("%s: at toprağa gömülmüyor %s" % [place, buried], buried.is_empty())


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
