extends SceneTree
## Geçitler testi (düzeltmeler): bölgeler arası geçitler duvarın içinden değil, görünür yollardan geçer;
## karo haritasında zıplanarak erişim aranır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_gecitler.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const AK := "res://scenes/levels/yazi/ak_yazi.tscn"
const SOLID: Array[StringName] = [&"earth", &"stone"]
const JUMP_ROWS := 3 ## Zıplamanın eriştiği karo (56 px)
const JUMP_COLS := 5

var _failures := 0
var _tiles: TileMapLayer


func _initialize() -> void:
	_run()


func _run() -> void:
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	# OD-01: Albastı'nın arenasından kuyunun basamaklarıyla tepedeki geçide çıkılır
	var oba: Node = load(OBA).instantiate()
	_tiles = oba.get_node("Tiles")
	var exit: Node2D = oba.get_node("ExitToForest")
	var gateway := _tiles.local_to_map(exit.position + exit.arrival_offset + Vector2(0, -4))
	var arena := Vector2i(80, 54)
	_check("arenadan geçide basamaklarla çıkılıyor", _reachable(arena).has(gateway))
	_check("geçitten arenaya iniliyor", _reachable(gateway).has(arena))
	var door: Node2D = oba.get_node("AlbastiArena/ExitDoor")
	_check("mühürlü kapı merdivenin ağzında", door.global_position.x < 90.0 * 16.0 and door.global_position.x > 87.0 * 16.0)
	_check("geçit tünelden ayrı (üstünde iki sıra kaya)", _solid(gateway + Vector2i(0, -3)) and _solid(gateway + Vector2i(0, -4)))
	oba.free()
	# OD-02: Ak Yazı'nın kök kapısı doğu kayasındaki ağza dayanır; çıkış kayanın içindeki geçitte
	var ak: Node = load(AK).instantiate()
	_tiles = ak.get_node("Tiles")
	var root_exit: Node2D = ak.get_node("ExitToBayterek")
	var gate: Node2D = ak.get_node("RootGate")
	var cell := _tiles.local_to_map(root_exit.position + Vector2(0, -8))
	_check("çıkış kayanın ağzında, açıkta", not _solid(cell) and not _solid(cell + Vector2i(0, -2)) and _solid(cell + Vector2i(0, -6)))
	_check("kök kapısı ağzın önünde", absf(gate.position.x - root_exit.position.x) < 100.0)
	ak.free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _kind(cell: Vector2i) -> StringName:
	var data := _tiles.get_cell_tile_data(cell)
	return &"" if data == null else data.get_custom_data("kind")


func _solid(cell: Vector2i) -> bool:
	return _kind(cell) in SOLID


## Alp'in durabileceği yer: kendisi ve üstündeki iki karo dolu değil, altı dolu ya da tahta.
func _stands(cell: Vector2i) -> bool:
	for up in 3:
		if _solid(cell + Vector2i(0, -up)):
			return false
	var below := _kind(cell + Vector2i.DOWN)
	return below in SOLID or below == &"wood"


## Yürüme, düşme ve zıplamayla erişilen duruş yerleri.
func _reachable(start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	var rect := _tiles.get_used_rect()
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for dx in range(-JUMP_COLS, JUMP_COLS + 1):
			for dy in range(-JUMP_ROWS, 40):
				var to := at + Vector2i(dx, dy)
				if seen.has(to) or not rect.has_point(to) or not _stands(to):
					continue
				if dy < 0 and not _clear_column(at, dy):
					continue
				if absi(dx) > 1 and dy >= 0 and dy < 1 and not _clear_row(at, dx):
					continue
				seen[to] = true
				queue.append(to)
	return seen


## Zıplarken başın üstü kaya olmamalı (tahtanın içinden geçilir).
func _clear_column(at: Vector2i, dy: int) -> bool:
	for up in range(1, -dy + 3):
		if _solid(at + Vector2i(0, -up)):
			return false
	return true


func _clear_row(at: Vector2i, dx: int) -> bool:
	var step := signi(dx)
	for i in range(1, absi(dx) + 1):
		if _solid(at + Vector2i(i * step, 0)) or _solid(at + Vector2i(i * step, -1)):
			return false
	return true



func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
