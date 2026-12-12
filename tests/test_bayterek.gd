extends SceneTree
## Bayterek'in Dalları testi: bölüm açılır, alp kök dibinde yerde durur; Ak Yazı'nın kök kapısıyla karşılıklı
## geçit; beşinci katta kutsal ağaç; kök dibinden yuvaya kadar zıplanarak çıkılabilir (karo haritasında arama).
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_bayterek.gd

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
const AK := "res://scenes/levels/yazi/ak_yazi.tscn"
const SOLID: Array[StringName] = [&"earth", &"stone"]
const JUMP_ROWS := 3 ## Zıplamanın eriştiği karo (56 px)
const JUMP_COLS := 5
const NEST_ROW := 15 ## Yuvanın üstünde durulan satır

var _failures := 0
var _tiles: TileMapLayer


func _initialize() -> void:
	_run()


func _run() -> void:
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	var level: Node = load(BAYTEREK).instantiate()
	root.add_child(level)
	await _frames(30)
	var player: CharacterBody2D = level.player
	_check("alp kök dibinde yerde", player.is_on_floor())
	var exit: Node = level.get_node("ExitToYazi")
	_check("geçit Ak Yazı'ya", exit.target_level == AK and exit.exit_id == "yazi_bayterek")
	var trees := level.get_tree().get_nodes_in_group(&"sacred_trees").size()
	_check("tek kutsal ağaç beşinci katta (%d)" % trees, trees == 1 and level.has_node("TreeFifth"))
	var game: Node = root.get_node("GameManager")
	game.from_dict({"checkpoint_level": BAYTEREK, "checkpoint_tree": "bayterek_kok"})
	_check("kaldırılan ağaçta uyuyan Ak Yazı ağacında uyanıyor (OD2-05)", game.checkpoint_level == AK and game.checkpoint_tree == "ak_yazi")
	game.from_dict({})
	_tiles = level.get_node("Tiles")
	var start := _tiles.local_to_map(player.global_position + Vector2(0, -4))
	var reached := _reachable(start)
	var top := 9999
	for cell: Vector2i in reached:
		top = mini(top, cell.y)
	_check("kök dibinden yuvaya çıkılıyor (en üst satır %d)" % top, top <= NEST_ROW)
	_check("beşinci kat ağacına varılıyor", reached.has(_tiles.local_to_map(level.get_node("TreeFifth").global_position + Vector2(0, -4))))
	level.queue_free()
	await _frames(2)
	var ak: Node = load(AK).instantiate()
	root.add_child(ak)
	await _frames(5)
	var back: Node = ak.get_node("ExitToBayterek")
	_check("Ak Yazı'nın kök kapısı Bayterek'e", back.target_level == BAYTEREK and back.exit_id == "yazi_bayterek")
	ak.queue_free()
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
	var rect := _tiles.get_used_rect().expand(Vector2i.ZERO) # Göğün boş satırları da haritadır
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


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
