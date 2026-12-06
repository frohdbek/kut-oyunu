extends SceneTree
## Bölümün karolarını komşularına göre yeniden seçer, ot ve döküntü serper. Haritanın biçimi değişmez.
## Editörde karo ekleyip sildikten sonra çalıştır:
## godot --headless --path . -s res://tools/environment/paint_level.gd -- res://scenes/levels/oba/yagmalanmis_oba.tscn

const Tiles := preload("res://tools/environment/ground_tiles.gd")
const LAYERS := ["Tiles", "BackTiles", "Weeds", "Grass"]
const SOLID: Array[StringName] = [&"earth", &"stone"]

var _ground: TileMapLayer
var _back: TileMapLayer
var _random := RandomNumberGenerator.new()


func _initialize() -> void:
	quit.call_deferred()
	for path in OS.get_cmdline_user_args():
		var level: Node = load(path).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
		if not LAYERS.all(level.has_node):
			printerr("%s: şu katmanlar gerekli: %s" % [path, LAYERS])
			level.free()
			continue
		_ground = level.get_node("Tiles")
		_back = level.get_node("BackTiles")
		_random.seed = 12
		_paint_ground()
		_paint_back()
		_scatter(level.get_node("Weeds"), level.get_node("Grass"))
		var scene := PackedScene.new()
		scene.pack(level)
		print(path, ": ", error_string(ResourceSaver.save(scene, path)))
		level.free()


func _kind(layer: TileMapLayer, cell: Vector2i) -> StringName:
	var data := layer.get_cell_tile_data(cell)
	return data.get_custom_data("kind") if data != null else &""


func _is_solid(cell: Vector2i) -> bool:
	# Haritanın dışı dolu sayılır ki kenarda çizgi oluşmasın.
	return not _ground.get_used_rect().has_point(cell) or _kind(_ground, cell) in SOLID


func _paint_ground() -> void:
	for cell in _ground.get_used_cells():
		var kind := _kind(_ground, cell)
		if kind == &"wood":
			var left := _kind(_ground, cell + Vector2i.LEFT) == &"wood"
			var right := _kind(_ground, cell + Vector2i.RIGHT) == &"wood"
			_set_strip(_ground, cell, &"wood", 4 if not left and not right else 0 if not left else 3 if not right else 1 + cell.x % 2)
			continue
		if kind not in SOLID:
			continue
		var mask := 0
		for bit in Tiles.NEIGHBORS:
			if _is_solid(cell + Tiles.NEIGHBORS[bit]):
				mask |= bit
		var first := Tiles.EARTH_ROW if kind == &"earth" else Tiles.STONE_ROW
		var variant: int = [0, 0, 0, 1, 1, 2][_random.randi_range(0, 5)]
		_ground.set_cell(cell, 0, Vector2i(Tiles.masks().find(Tiles.clean_mask(mask)), first + variant))


func _paint_back() -> void:
	for cell in _back.get_used_cells():
		match _kind(_back, cell):
			&"wall":
				var rare := _random.randf()
				_set_strip(_back, cell, &"wall", 7 if rare > 0.992 else 6 if rare > 0.98 else 5 if rare > 0.94 else _random.randi_range(0, 4))
			&"rune":
				_set_strip(_back, cell, &"rune", _random.randi_range(0, Tiles.STRIPS[&"rune"].y - 1))
			&"post":
				# Direk, taşıdığı platforma kadar uzar.
				var top := cell + Vector2i.UP
				if _kind(_ground, top) == &"wood" and _kind(_back, top) == &"":
					_set_strip(_back, top, &"post", 1)
				var above := _kind(_back, cell + Vector2i.UP) == &"post"
				var below := _kind(_back, cell + Vector2i.DOWN) == &"post"
				_set_strip(_back, cell, &"post", 0 if not above else 1 if below else 2)


func _scatter(weeds: TileMapLayer, grass: TileMapLayer) -> void:
	weeds.clear()
	grass.clear()
	for cell in _ground.get_used_cells():
		var kind := _kind(_ground, cell)
		if kind not in SOLID:
			continue
		var above := cell + Vector2i.UP
		var below := cell + Vector2i.DOWN
		if not _is_solid(above) and cell.y > 0:
			if kind == &"stone":
				if _random.randf() < 0.22:
					_set_strip(weeds, above, &"rubble", _random.randi_range(0, 4) if _random.randf() < 0.3 else _random.randi_range(0, 3))
			else:
				if _random.randf() < 0.75:
					_set_strip(grass, above, &"grass", _random.randi_range(0, 5))
				if _random.randf() < 0.45:
					_set_strip(weeds, above, &"weeds", _random.randi_range(0, 7) if _random.randf() < 0.25 else _random.randi_range(0, 4))
		if not _is_solid(below) and _kind(_ground, below) == &"":
			# Tavan: köşede ağ, düzlükte kök
			if _is_solid(below + Vector2i.LEFT) and _random.randf() < 0.5:
				_set_strip(weeds, below, &"hanging", 3)
			elif _is_solid(below + Vector2i.RIGHT) and _random.randf() < 0.5:
				_set_strip(weeds, below, &"hanging", 4)
			elif _random.randf() < 0.25:
				_set_strip(weeds, below, &"hanging", _random.randi_range(0, 2))


func _set_strip(layer: TileMapLayer, cell: Vector2i, strip: StringName, index: int) -> void:
	layer.set_cell(cell, 0, Vector2i(index, Tiles.STRIPS[strip].x))
