extends SceneTree
## Bölümün karolarını komşularına göre yeniden seçer, ot ve döküntü serper. Haritanın biçimi değişmez.
## Editörde karo ekleyip sildikten sonra çalıştır:
## godot --headless --path . -s res://tools/environment/paint_level.gd -- res://scenes/levels/oba/yagmalanmis_oba.tscn

const Tiles := preload("res://tools/environment/ground_tiles.gd")
const LAYERS := ["Tiles", "BackTiles", "Weeds", "Grass"]
## Aracın eklediği derinlik katmanları → çizim sırası
const DEPTH_LAYERS: Dictionary[String, int] = {"Bank": -6, "Tops": -4, "Lips": 0}
const ROCKS := "Rocks" ## Kayalar Tiles'ın içinde, Shade'in altındadır; derinde onlar da kararır
const WEEDS_OFFSET := Vector2(0, -5) ## Uzun ot yüzeyin gerisinde
const GRASS_OFFSET := Vector2(0, 7) ## Kısa ot yüzeyin ön kenarında
const SOLID: Array[StringName] = [&"earth", &"stone"]

var _ground: TileMapLayer
var _back: TileMapLayer
var _sky_top := -1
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
		_sky_top = level.sky_top
		_random.seed = 12
		_paint_ground()
		_paint_back()
		_scatter(level.get_node("Weeds"), level.get_node("Grass"))
		_paint_depth(level)
		var scene := PackedScene.new()
		scene.pack(level)
		print(path, ": ", error_string(ResourceSaver.save(scene, path)))
		level.free()


func _kind(layer: TileMapLayer, cell: Vector2i) -> StringName:
	var data := layer.get_cell_tile_data(cell)
	return data.get_custom_data("kind") if data != null else &""


func _is_solid(cell: Vector2i) -> bool:
	# Haritanın dışı dolu sayılır ki kenarda çizgi oluşmasın; göğü haritanın üstüne taşan bölümde (sky_top) üstü açıktır.
	var top := _ground.get_used_rect().position.y
	if cell.y < top and _sky_top >= 0 and _sky_top < top:
		return false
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


## Üst yüzey, ön kenar, kayalar ve arkadaki sırt. Çarpışma değişmez: ayak çizgisi yine karonun üst kenarıdır.
func _paint_depth(level: Node) -> void:
	level.get_node("Weeds").position = WEEDS_OFFSET
	level.get_node("Grass").position = GRASS_OFFSET
	var layers: Dictionary[String, TileMapLayer] = {}
	for id in DEPTH_LAYERS:
		layers[id] = _layer(level, level, id, DEPTH_LAYERS[id], _ground.get_index() + 1)
	layers[ROCKS] = _layer(level, _ground, ROCKS, 0, 0)
	for cell in _ground.get_used_cells():
		var kind := _kind(_ground, cell)
		var above := cell + Vector2i.UP
		if kind == &"wood":
			_set_strip(layers.Tops, above, &"plank_top", _ground.get_cell_atlas_coords(cell).x)
		if kind not in SOLID:
			continue
		if _is_solid(above):
			_paint_boulder(layers[ROCKS], cell)
			continue
		var ends := int(not _is_solid(cell + Vector2i.LEFT)) + 2 * int(not _is_solid(cell + Vector2i.RIGHT))
		var index := posmod(cell.x, Tiles.PHASES) + ends * Tiles.PHASES
		_set_strip(layers.Tops, above, &"top" if kind == &"earth" else &"slab_top", index)
		_set_strip(layers.Lips, cell, &"lip" if kind == &"earth" else &"slab_lip", index)
		if kind == &"earth" and _is_open_sky(above):
			_set_strip(layers.Bank, above, &"bank_base", posmod(cell.x, Tiles.PHASES))
			# Sırt, yanında daha yüksek zemin varsa ona yaslanır; alçalıyorsa söner.
			_set_strip(layers.Bank, above + Vector2i.UP, &"bank", index)


func _layer(level: Node, parent: Node, id: String, order: int, index: int) -> TileMapLayer:
	if not parent.has_node(id):
		var layer := TileMapLayer.new()
		layer.name = id
		layer.tile_set = _ground.tile_set
		layer.z_index = order
		layer.collision_enabled = false
		parent.add_child(layer)
		parent.move_child(layer, index)
		layer.owner = level
	var found: TileMapLayer = parent.get_node(id)
	found.clear()
	return found


func _is_open_sky(cell: Vector2i) -> bool:
	for y in range(cell.y, _ground.get_used_rect().position.y - 1, -1):
		if _is_solid(Vector2i(cell.x, y)) and _ground.get_used_rect().has_point(Vector2i(cell.x, y)) or _kind(_back, Vector2i(cell.x, y)) == &"wall":
			return false
	return true


func _paint_boulder(layer: TileMapLayer, cell: Vector2i) -> void:
	var right := cell + Vector2i.RIGHT
	if _random.randf() > 0.07 or layer.get_cell_source_id(cell) != -1:
		return
	# İki karonun da çevresi dolu toprak olmalı ki kaya kenardan taşmasın.
	for at: Vector2i in [cell, right]:
		for side: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if _kind(_ground, at + side) != &"earth":
				return
	var kind := _random.randi_range(0, 3) * 2
	_set_strip(layer, cell, &"boulder", kind)
	_set_strip(layer, right, &"boulder", kind + 1)


func _set_strip(layer: TileMapLayer, cell: Vector2i, strip: StringName, index: int) -> void:
	layer.set_cell(cell, 0, Vector2i(index, Tiles.STRIPS[strip].x))
