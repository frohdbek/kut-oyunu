extends SceneTree
## Harita ekranının bölge çizimlerini ve verisini üretir: assets/ui/maps/<bölge>.png, data/world_map.tres.
## Bir piksel 2×2 karodur; çizim doğrudan bölümün Tiles ve BackTiles katmanlarından çıkar. Bölüm değişince yeniden çalıştır:
## godot --headless --path . -s res://tools/ui/build_map.gd, ardından --import. `tests/test_harita.gd` eskiyeni yakalar.

const Palette := preload("res://tools/sprites/palette.gd")
const OUTPUT := "res://assets/ui/maps/"
const DATA := "res://data/world_map.tres"
const MAP_SCRIPT := "res://scenes/ui/world_map.gd"
const TILES_PER_PIXEL := 2
const SURFACE := 66 ## Yer çizgisinin haritadaki yüksekliği, px
const GAP := 9 ## Bölgelerin arası, px

## Batıdan doğuya bölgeler: [bölüm, ad, yüzey satırı (karo), yer çizgisinden aşağı kayma (px), renk dizisi].
## Altıncı değeri olan bölge yeraltı yoludur: komşularının altına, haritada o x'e konur ve sırayı ilerletmez
const REGIONS := [
	["res://scenes/levels/giris/gozcu_sirti.tscn", "Gözcü Sırtı", 33, 0, Palette.NAVY],
	["res://scenes/levels/oba/yagmalanmis_oba.tscn", "Yağmalanmış Oba", 20, 0, Palette.NAVY],
	["res://scenes/levels/oba/mezar_yolu.tscn", "Mezar Yolu", 14, 29, Palette.NAVY, 333],
	["res://scenes/levels/yazi/kurgan_yazisi.tscn", "Kurgan Yazısı", 20, 0, Palette.SHADE],
	["res://scenes/levels/orman/kara_orman.tscn", "Kara Orman", 24, 0, Palette.FOREST],
	["res://scenes/levels/magara/tepegoz_magarasi.tscn", "Tepegöz'ün Mağarası", 24, 0, Palette.LEATHER],
	["res://scenes/levels/yazi/ak_yazi.tscn", "Ak Yazı", 20, 0, Palette.MOSS],
	["res://scenes/levels/bayterek/bayterek_dallari.tscn", "Bayterek'in Dalları", 124, 0, Palette.BONE],
	["res://scenes/levels/yer_ucu/yer_ucu.tscn", "Yer Ucu", 20, 0, Palette.ASH],
	["res://scenes/levels/tamu/tamu.tscn", "Tamu", 12, 12, Palette.CRIMSON],
	["res://scenes/levels/kok/kokun_dibi.tscn", "Kökün Dibi", 20, 57, Palette.CRIMSON],
]

const TREES := {
	giris_agac = "Yalnız ağaç", giris = "Oba'nın girişi", bozkir = "Bozkırın başı", orman_agzi = "Orman ağzı", orman_ici = "Orman içi", avci_evi = "Avcının evi",
	magara_ocak = "Çobanın ocağı", mezar_dibi = "Mezarın dibi", mezar_demirli = "Demirli oda", agil = "Çobanın ağılı", magara_ici = "Mağaranın derini",
	bayterek_besinci = "Göğün beşinci katı", bayterek_gunes = "Güneş dalı", tamu_ocak = "Erlik'in ocağı", tamu_abra = "Kara denizin kıyısı", tamu_otag = "Otağın önü", kurgan_yazisi = "Balbal dizisi",
	ak_yazi = "Bayterek'in dibi", yer_ucu = "Kökün yanı",
}


func _initialize() -> void:
	quit.call_deferred()
	DirAccess.make_dir_recursive_absolute(OUTPUT)
	var data: Resource = load(MAP_SCRIPT).new()
	var x := 0
	for entry: Array in REGIONS:
		var level: Node = load(entry[0]).instantiate()
		var image := draw(level, entry[4])
		var region := describe(level, entry, left_of(entry, x))
		image.save_png(OUTPUT + region.id + ".png")
		data.regions.append(region)
		x += advance(entry, image)
		print("%s: %d×%d" % [region.id, image.get_width(), image.get_height()])
		level.free()
	print(DATA, ": ", error_string(ResourceSaver.save(data, DATA)))


static func left_of(entry: Array, x: int) -> int:
	return entry[5] if entry.size() > 5 else x


static func advance(entry: Array, image: Image) -> int:
	return 0 if entry.size() > 5 else image.get_width() + GAP


## Bölgenin haritadaki yeri ve işaretleri. İşaretlerin yeri karo cinsindendir.
static func describe(level: Node, entry: Array, x: int) -> Dictionary:
	var rect: Rect2i = level.get_node("Tiles").get_used_rect()
	var region := {
		id = (entry[0] as String).get_file().get_basename(), level = entry[0], name = entry[1],
		offset = Vector2(x - rect.position.x / float(TILES_PER_PIXEL), SURFACE + entry[3] - entry[2] / float(TILES_PER_PIXEL)),
		rect = rect, color = entry[4][3], trees = {}, tree_names = {}, posts = {}, exits = {}, boss = {}, is_under = entry.size() > 5,
	}
	for node in level.get_children():
		if not node is Node2D:
			continue
		var at: Vector2 = (node.position / 16.0).snapped(Vector2(0.5, 0.5))
		if "tree_id" in node:
			region.trees[node.tree_id] = at
			region.tree_names[node.tree_id] = TREES[node.tree_id]
		elif "post_id" in node:
			region.posts[node.post_id] = at
		elif "exit_id" in node:
			region.exits[node.exit_id] = at
		elif "boss_id" in node and not str(node.boss_id).is_empty():
			region.boss = {id = node.boss_id, at = at, level = entry[0] if node.flag_level.is_empty() else node.flag_level}
	return region


static func draw(level: Node, ramp: Array) -> Image:
	var tiles: TileMapLayer = level.get_node("Tiles")
	var back: TileMapLayer = level.get_node("BackTiles")
	var rect := tiles.get_used_rect()
	var size := Vector2i(ceili(rect.size.x / float(TILES_PER_PIXEL)), ceili(rect.size.y / float(TILES_PER_PIXEL)))
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	var solid := {}
	for y in size.y:
		for x in size.x:
			var count := 0
			var wood := 0
			var wall := 0
			for i in TILES_PER_PIXEL * TILES_PER_PIXEL:
				var cell := rect.position + Vector2i(x, y) * TILES_PER_PIXEL + Vector2i(i % TILES_PER_PIXEL, i / TILES_PER_PIXEL)
				var data := tiles.get_cell_tile_data(cell)
				if data != null:
					if data.get_custom_data("kind") == &"wood":
						wood += 1
					else:
						count += 1
				elif back.get_cell_source_id(cell) != -1:
					wall += 1
			if count >= 2:
				solid[Vector2i(x, y)] = true
			elif wood > 0:
				image.set_pixel(x, y, Palette.GOLD[1])
			elif wall > 0:
				image.set_pixel(x, y, Palette.OUTLINE)
	for at: Vector2i in solid:
		var shade: Color = ramp[1].lerp(ramp[0], 0.35)
		if at.y > 0 and not solid.has(at + Vector2i.UP):
			shade = ramp[3] # Basılan yer
		elif [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN].any(func(side: Vector2i) -> bool:
				return Rect2i(Vector2i.ZERO, size).has_point(at + side) and not solid.has(at + side)):
			shade = ramp[2]
		elif (at.x * 7 + at.y * 13) % 11 == 0:
			shade = ramp[1]
		image.set_pixelv(at, shade)
	return image
