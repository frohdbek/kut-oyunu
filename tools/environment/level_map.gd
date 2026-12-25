extends SceneTree
## Bölüm haritasını ASCII olarak döker ya da bir düzenleme dosyasını uygular.
## Döküm:   godot --headless --path . -s res://tools/environment/level_map.gd -- dump <bölüm.tscn> [çıktı.txt]
## Uygula:  godot --headless --path . -s res://tools/environment/level_map.gd -- apply <bölüm.tscn> <düzen.txt>
## Ardından paint_level.gd çalıştırılır (karolar komşularına göre seçilsin).
##
## Döküm harfleri: # toprak, S taş, = tahta, w arka duvar, r yazılı duvar, | direk, . boş.
## Düzen dosyası (satır satır, # ile başlayan satır yorum):
##   fill x0 y0 x1 y1 <harf>     dikdörtgeni doldurur (karo koordinatı, uçlar dahil).
##                               Ön katman: # S = _ (_ siler). Arka katman: w r | , (virgül siler)
##   row y x0 <dizi>             x0'dan başlayarak bir satırı harf harf yazar (aynı harfler)
##   add <ad> <sahne.tscn> x y [özellik=değer ...]   sahne örneği koyar; x y piksel. Değer Godot ifadesidir (str_to_var);
##                               @Ad bölümdeki düğümdür (bound=@Kapi), [@A,@B] düğüm listesi
##   move <ad> x y               düğümü taşır (piksel)
##   set <ad> özellik=değer ...  düğümün özelliğini değiştirir
##   remove <ad>                 düğümü siler
##   cut x sayı                  x'ten başlayan sütunları siler, sağdakiler sola kayar; aradaki nesneler önce `remove` ile kaldırılır
##   stretch x sayı              x sütununu çoğaltır: sağındaki her şey `sayı` karo kayar

const FRONT := {"#": Vector2i(0, 0), "S": Vector2i(0, 3), "=": Vector2i(0, 6)}
const BACK := {"w": Vector2i(0, 7), "r": Vector2i(0, 8), "|": Vector2i(0, 9)}
const KIND_CHAR := {&"earth": "#", &"stone": "S", &"wood": "=", &"wall": "w", &"rune": "r", &"post": "|"}


func _initialize() -> void:
	quit.call_deferred()
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("kullanım: dump|apply <bölüm.tscn> ...")
		return
	var level: Node = load(args[1]).instantiate(PackedScene.GEN_EDIT_STATE_MAIN)
	match args[0]:
		"dump":
			var text := _dump(level)
			if args.size() > 2:
				var file := FileAccess.open(args[2], FileAccess.WRITE)
				file.store_string(text)
			else:
				print(text)
		"apply":
			var ok := _apply(level, FileAccess.get_file_as_string(args[2]))
			if ok:
				var scene := PackedScene.new()
				scene.pack(level)
				print(args[1], ": ", error_string(ResourceSaver.save(scene, args[1])))
	level.free()


func _kind(layer: TileMapLayer, cell: Vector2i) -> StringName:
	var data := layer.get_cell_tile_data(cell)
	return data.get_custom_data("kind") if data != null else &""


func _dump(level: Node) -> String:
	var tiles: TileMapLayer = level.get_node("Tiles")
	var back: TileMapLayer = level.get_node("BackTiles")
	var rect := tiles.get_used_rect().merge(back.get_used_rect())
	var out := "rect %s\n" % rect
	var header := "     "
	for x in range(rect.position.x, rect.end.x):
		header += str(posmod(x, 10)) if posmod(x, 10) != 0 else str(posmod(x / 10, 10))
	out += header + "\n"
	for y in range(rect.position.y, rect.end.y):
		var line := "%4d " % y
		for x in range(rect.position.x, rect.end.x):
			var cell := Vector2i(x, y)
			var kind := _kind(tiles, cell)
			if kind == &"":
				kind = _kind(back, cell)
			line += KIND_CHAR.get(kind, ".")
		out += line + "\n"
	out += "\n# düğümler (ad, sahne/tür, piksel, karo)\n"
	for child in level.get_children():
		if child is TileMapLayer:
			continue
		var kind_name: String = child.scene_file_path.get_file() if child.scene_file_path != "" else child.get_class()
		var at := ""
		if child is Node2D:
			var p: Vector2 = child.position
			at = "(%d, %d) karo (%d, %d)" % [p.x, p.y, floori(p.x / 16), floori(p.y / 16)]
		out += "%s  %s  %s\n" % [child.name, kind_name, at]
	return out


func _apply(level: Node, text: String) -> bool:
	var tiles: TileMapLayer = level.get_node("Tiles")
	var back: TileMapLayer = level.get_node("BackTiles")
	var line_no := 0
	for raw in text.split("\n"):
		line_no += 1
		var line := raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var parts := line.split(" ", false)
		match parts[0]:
			"fill":
				var x0 := int(parts[1])
				var y0 := int(parts[2])
				var x1 := int(parts[3])
				var y1 := int(parts[4])
				for y in range(mini(y0, y1), maxi(y0, y1) + 1):
					for x in range(mini(x0, x1), maxi(x0, x1) + 1):
						_put(tiles, back, Vector2i(x, y), parts[5])
			"row":
				var y := int(parts[1])
				var x0 := int(parts[2])
				var chars := parts[3]
				for i in chars.length():
					if chars[i] != "?":
						_put(tiles, back, Vector2i(x0 + i, y), chars[i])
			"add":
				var node: Node = load(parts[2]).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
				node.name = parts[1]
				if node is Node2D:
					node.position = Vector2(float(parts[3]), float(parts[4]))
				var anchor := level.get_node_or_null("SpawnPoint")
				level.add_child(node)
				if anchor != null:
					level.move_child(node, anchor.get_index())
				node.owner = level
				_set_props(level, node, parts.slice(5))
			"move":
				var node: Node2D = level.get_node(parts[1])
				node.position = Vector2(float(parts[2]), float(parts[3]))
			"set":
				_set_props(level, level.get_node(parts[1]), parts.slice(2))
			"stretch":
				_stretch(level, int(parts[1]), int(parts[2]))
			"cut":
				if not _cut(level, int(parts[1]), int(parts[2])):
					return false
			"remove":
				var node := level.get_node(parts[1])
				level.remove_child(node)
				node.free()
			_:
				printerr("satır %d anlaşılmadı: %s" % [line_no, line])
				return false
	return true


func _stretch(level: Node, column: int, count: int) -> void:
	for layer: TileMapLayer in level.find_children("*", "TileMapLayer", false):
		var moved := {}
		var copied := {}
		for cell in layer.get_used_cells():
			var tile := [layer.get_cell_source_id(cell), layer.get_cell_atlas_coords(cell), layer.get_cell_alternative_tile(cell)]
			if cell.x > column:
				moved[cell] = tile
			elif cell.x == column:
				copied[cell] = tile
		for cell: Vector2i in moved:
			layer.erase_cell(cell)
		for cell: Vector2i in moved:
			layer.set_cell(cell + Vector2i(count, 0), moved[cell][0], moved[cell][1], moved[cell][2])
		for cell: Vector2i in copied:
			for i in range(1, count + 1):
				layer.set_cell(cell + Vector2i(i, 0), copied[cell][0], copied[cell][1], copied[cell][2])
	for child in level.get_children():
		if child is Node2D and not child is TileMapLayer and child.position.x >= (column + 1) * 16.0:
			child.position.x += count * 16.0


func _cut(level: Node, column: int, count: int) -> bool:
	var from := column * 16.0
	var to := (column + count) * 16.0
	for child in level.get_children():
		if child is Node2D and not child is TileMapLayer and child.position.x >= from and child.position.x < to:
			printerr("cut: %s kesilen sütunların içinde" % child.name)
			return false
	for layer: TileMapLayer in level.find_children("*", "TileMapLayer", false):
		var moved := {}
		for cell in layer.get_used_cells():
			if cell.x >= column + count:
				moved[cell] = [layer.get_cell_source_id(cell), layer.get_cell_atlas_coords(cell), layer.get_cell_alternative_tile(cell)]
			if cell.x >= column:
				layer.erase_cell(cell)
		for cell: Vector2i in moved:
			layer.set_cell(cell - Vector2i(count, 0), moved[cell][0], moved[cell][1], moved[cell][2])
	for child in level.get_children():
		if child is Node2D and not child is TileMapLayer and child.position.x >= to:
			child.position.x -= count * 16.0
	return true


func _put(tiles: TileMapLayer, back: TileMapLayer, cell: Vector2i, c: String) -> void:
	if c == "_" or c == ".":
		tiles.erase_cell(cell)
	if c == "," or c == ".":
		back.erase_cell(cell)
	if FRONT.has(c):
		tiles.set_cell(cell, 0, FRONT[c])
	elif BACK.has(c):
		back.set_cell(cell, 0, BACK[c])


func _set_props(level: Node, node: Node, props: Array) -> void:
	for prop in props:
		var eq: int = prop.find("=")
		var key: String = prop.substr(0, eq)
		var text: String = prop.substr(eq + 1).replace("\\s", " ")
		if text.begins_with("[@"): # Düğüm listesi
			var list: Array = node.get(key).duplicate()
			list.clear()
			for id in text.trim_prefix("[").trim_suffix("]").split(","):
				list.append(level.get_node(id.substr(1)))
			node.set(key, list)
			continue
		node.set(key, level.get_node(text.substr(1)) if text.begins_with("@") else str_to_var(text))
