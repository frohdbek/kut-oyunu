class_name GroundRelief
extends RefCounted
## Bölümün karolarına temasının büyük kabartmasını giydirir. Çarpışmaya ve haritaya dokunmaz; kabartması olmayan tema olduğu gibi kalır.

const PAINT := preload("res://scenes/levels/ground_relief.gdshader")
const SHADE := preload("res://scenes/levels/ground_shade.gdshader")
const GLOW: Dictionary[String, float] = {"oba": 1.25, "orman": 0.95, "magara": 1.1, "tamu": 0.5}
const STRENGTH: Dictionary[String, float] = {"oba": 0.8, "orman": 0.9, "magara": 1.0, "bayterek": 0.45, "tamu": 1.0}


static func dress(tiles: TileMapLayer, back: TileMapLayer) -> void:
	var relief := texture_of(tiles, "relief")
	if relief == null:
		return
	tiles.material = _paint(tiles, relief, false)
	if back != null:
		back.material = _paint(back, relief, true)


## Bütünü yeraltında olan bölümde direğin ardı da duvardır: direk karosu saydamdır, ardından gök görünmesin.
static func back_posts(back: TileMapLayer) -> void:
	var wall := TileMapLayer.new()
	wall.tile_set = back.tile_set
	wall.material = back.material
	wall.collision_enabled = false
	wall.show_behind_parent = true
	for cell in back.get_used_cells():
		if back.get_cell_tile_data(cell).get_custom_data("kind") != &"post":
			continue
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT]:
			var data := back.get_cell_tile_data(cell + side)
			if data != null and data.get_custom_data("kind") in [&"wall", &"rune"]:
				wall.set_cell(cell, 0, back.get_cell_atlas_coords(cell + side))
				break
	back.add_child(wall)


## `<tema>_<id>.png`; tema karo takımının adından okunur.
static func texture_of(tiles: TileMapLayer, id: String) -> Texture2D:
	var path := "res://assets/tiles/%s_%s.png" % [_theme(tiles), id]
	return load(path) if ResourceLoader.exists(path) else null


static func _theme(tiles: TileMapLayer) -> String:
	return tiles.tile_set.resource_path.get_file().trim_suffix("_tileset.tres")


static func _paint(layer: TileMapLayer, relief: Texture2D, is_wall: bool) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = PAINT
	paint.set_shader_parameter(&"relief", relief)
	paint.set_shader_parameter(&"deep", texture_of(layer, "deep"))
	paint.set_shader_parameter(&"is_wall", is_wall)
	paint.set_shader_parameter(&"glow", GLOW.get(_theme(layer), 1.0))
	paint.set_shader_parameter(&"strength", STRENGTH.get(_theme(layer), 1.0) * (1.0 if is_wall else 0.75))
	return paint
