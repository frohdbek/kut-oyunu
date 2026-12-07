extends SceneTree
## Çevre testi: karolar komşularına uyuyor mu, kutsal ağaç ve Asena doğru davranıyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_environment.gd

const Tiles := preload("res://tools/environment/ground_tiles.gd")
const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const FOREST := "res://scenes/levels/orman/kara_orman.tscn"
const SOLID: Array[StringName] = [&"earth", &"stone"]

var _failures := 0
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var save := root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player

	_test_tiles(_level.tiles, "Oba")
	var forest: Node = load(FOREST).instantiate()
	_test_tiles(forest.get_node("Tiles"), "Kara Orman")
	_test_depth(_level, "Oba")
	_test_depth(forest, "Kara Orman")
	forest.free()
	_test_shade()
	await _test_light()
	await _test_asena()
	await _test_active_tree()

	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Harita elle değiştirilip boyama aracı çalıştırılmadıysa burada yakalanır.
func _test_tiles(ground: TileMapLayer, place: String) -> void:
	var wrong: Array[Vector2i] = []
	for cell in ground.get_used_cells():
		if _kind(ground, cell) not in SOLID:
			continue
		var mask := 0
		for bit in Tiles.NEIGHBORS:
			var next := cell + Tiles.NEIGHBORS[bit]
			if not ground.get_used_rect().has_point(next) or _kind(ground, next) in SOLID:
				mask |= bit
		if Tiles.masks()[ground.get_cell_atlas_coords(cell).x] != Tiles.clean_mask(mask):
			wrong.append(cell)
	_check("%s: toprak ve taş kenarları komşularına uyuyor %s" % [place, wrong.slice(0, 5)], wrong.is_empty())


## Yürünebilen her karonun üst yüzeyi ve ön kenarı olmalı; başka yerde olmamalı.
func _test_depth(level: Node, place: String) -> void:
	var ground: TileMapLayer = level.get_node("Tiles")
	var tops: TileMapLayer = level.get_node("Tops")
	var lips: TileMapLayer = level.get_node("Lips")
	var wrong: Array[Vector2i] = []
	for cell in ground.get_used_cells():
		if _kind(ground, cell) not in SOLID:
			continue
		var above := cell + Vector2i.UP
		var is_floor := ground.get_used_rect().has_point(above) and _kind(ground, above) not in SOLID
		var expected := "slab_" if _kind(ground, cell) == &"stone" else ""
		if _kind(lips, cell) != (StringName(expected + "lip") if is_floor else &"") or (is_floor and _kind(tops, above) != StringName(expected + "top")):
			wrong.append(cell)
	_check("%s: zeminin üst yüzeyi eksiksiz %s" % [place, wrong.slice(0, 5)], wrong.is_empty())
	var source: TileSetAtlasSource = ground.tile_set.get_source(0)
	_check("%s: karoların normal map'i var" % place, source.texture is CanvasTexture and source.texture.normal_texture != null)


func _test_light() -> void:
	var front: Node2D = _level.get_node("Background/Front")
	var deep_front: Node2D = _level.get_node("Background/DeepFront")
	await _frames(60)
	_check("yüzeyde ay ışığı ve yüzey ön planı", _level._moon.energy > 0.5 and front.modulate.a > 0.99
			and deep_front.modulate.a < 0.01 and _player.sight.color.is_equal_approx(_level.ambient))
	_player.respawn(Vector2(150 * 16, 35 * 16))
	await _frames(70)
	_check("kurganda ay söner, ön plan değişir", _level._moon.energy < 0.01 and front.modulate.a < 0.01
			and deep_front.modulate.a > 0.99 and _player.sight.color.is_equal_approx(_level.deep_ambient))
	_player.set_spirit_sight(true)
	await _frames(40)
	_check("ruh görüşü ortam renginin yerine geçer", _player.sight.color.is_equal_approx(_player.stats.sight_color))
	_player.set_spirit_sight(false)
	await _frames(40)
	_check("ruh dönünce ortam rengi geri gelir", _player.sight.color.is_equal_approx(_level.deep_ambient))
	_player.respawn(_level.spawn_point.global_position)
	await _frames(70)


func _test_shade() -> void:
	var shade: Image = _level.tiles.get_node("Shade").texture.get_image()
	_check("boşluk aydınlık, toprağın derini karanlık",
			shade.get_pixel(40, 10).a < 0.01 and shade.get_pixel(40, 20).a < 0.01 and shade.get_pixel(40, 25).a > 0.8)


func _test_asena() -> void:
	var tree: Node2D = _level.get_node("TreeEntrance")
	var asena: Area2D = tree.asena
	var subtitle: Label = _level.hud.subtitle_label
	_check("Asena uzaktayken görünmüyor", not asena.visual.visible and not subtitle.visible)
	_player.respawn(tree.global_position)
	await _frames(70)
	_check("ağaca gelince beliriyor ve oyuncuya dönüyor", asena.visual.visible
			and asena.sprite.animation == &"Sit" and asena.visual.scale.x > 0.0)
	_check("ilk sözünü söylüyor", subtitle.visible and subtitle.text == tree.guide_lines[0])
	_player.respawn(_level.spawn_point.global_position)
	await _frames(70)
	_check("uzaklaşınca kayboluyor", not asena.visual.visible)
	for i in tree.guide_lines.size():
		_player.respawn(tree.global_position)
		await _frames(70)
		_player.respawn(_level.spawn_point.global_position)
		await _frames(70)
	_check("sözleri sırayla bitiyor", subtitle.text == tree.guide_lines[-1])


func _test_active_tree() -> void:
	var tree: Node2D = _level.get_node("TreeEntrance")
	var other: Node2D = _level.get_node("TreeSteppe")
	_check("dinlenmeden önce ağaçlar sönük", not tree.light.visible and not other.light.visible)
	_level.rest(tree)
	_level.rest_menu.close()
	await _frames(3)
	_check("yalnızca dinlenilen ağaç ışık saçıyor", tree.light.visible and not other.light.visible)


func _kind(ground: TileMapLayer, cell: Vector2i) -> StringName:
	var data: TileData = ground.get_cell_tile_data(cell)
	return data.get_custom_data("kind") if data != null else &""


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
