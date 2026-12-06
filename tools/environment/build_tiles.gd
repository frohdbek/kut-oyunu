extends SceneTree
## Her bölgenin karo resmini ve TileSet'ini üretir.
## Çalıştırma: godot --headless --path . -s res://tools/environment/build_tiles.gd (ardından --import)

const Tiles := preload("res://tools/environment/ground_tiles.gd")
const IMAGE := "res://assets/tiles/%s_tiles.png"
const TILE_SET := "res://assets/tiles/%s_tileset.tres"
const FULL := Vector4(-8, -8, 8, 8)
const PLANK := Vector4(-8, -8, 8, -3)


func _initialize() -> void:
	quit.call_deferred()
	for theme: String in Tiles.THEMES:
		Tiles.atlas(theme).save_png(IMAGE % theme)
		var file := FileAccess.open(TILE_SET % theme, FileAccess.WRITE)
		file.store_string(_tile_set(IMAGE % theme))
		print("%s karoları yazıldı: %d kenar birleşimi" % [theme, Tiles.masks().size()])


## Kaynak metin olarak yazılır ki yeni resim içe aktarılmadan da üretilebilsin.
func _tile_set(image_path: String) -> String:
	var cells := ""
	for row in Tiles.STONE_ROW + Tiles.VARIANTS:
		for column in Tiles.COLUMNS:
			cells += _cell(Vector2i(column, row), FULL, &"earth" if row < Tiles.STONE_ROW else &"stone")
	for strip in Tiles.STRIPS:
		for i in Tiles.STRIPS[strip].y:
			cells += _cell(Vector2i(i, Tiles.STRIPS[strip].x), PLANK if strip == &"wood" else Vector4.ZERO, strip)
	return """[gd_resource type="TileSet" format=3]

[ext_resource type="Texture2D" path="%s" id="image"]

[sub_resource type="TileSetAtlasSource" id="source"]
texture = ExtResource("image")
%s
[resource]
physics_layer_0/collision_layer = 1
physics_layer_0/collision_mask = 0
custom_data_layer_0/name = "kind"
custom_data_layer_0/type = %d
sources/0 = SubResource("source")
""" % [image_path, cells, TYPE_STRING_NAME]


func _cell(at: Vector2i, box: Vector4, kind: StringName) -> String:
	var prefix := "%d:%d/0" % [at.x, at.y]
	var text := "%s = 0\n" % prefix
	if box != Vector4.ZERO:
		text += "%s/physics_layer_0/polygon_0/points = PackedVector2Array(%d, %d, %d, %d, %d, %d, %d, %d)\n" % [
				prefix, box.x, box.y, box.z, box.y, box.z, box.w, box.x, box.w]
	if box == PLANK:
		text += "%s/physics_layer_0/polygon_0/one_way = true\n" % prefix
	return text + "%s/custom_data_0 = &\"%s\"\n" % [prefix, kind]
