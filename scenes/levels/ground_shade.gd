class_name GroundShade
extends Sprite2D
## Toprağın ve taşın içini, boşluktan uzaklaştıkça karartır. TileMapLayer'ın çocuğu olarak konur.

const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT,
		Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]

@export var color := Color(0.035, 0.033, 0.06)
@export var depth := 4 ## Kaç karo içeride tamamen kararır
@export_range(0.0, 1.0) var strength := 0.96


func _ready() -> void:
	var tiles: TileMapLayer = get_parent()
	var area := tiles.get_used_rect()
	# Karo başına bir piksel; doğrusal büyütme yumuşak geçişi verir.
	var image := Image.create_empty(area.size.x, area.size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(color, strength))
	var distance: Dictionary[Vector2i, int] = {}
	var queue: Array[Vector2i] = []
	for y in area.size.y:
		for x in area.size.x:
			if not _is_solid(tiles, area.position + Vector2i(x, y)):
				distance[Vector2i(x, y)] = 0
				queue.append(Vector2i(x, y))
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		var steps := distance[cell]
		image.set_pixelv(cell, Color(color, clampf((steps - 1.0) / (depth - 1.0), 0.0, 1.0) * strength))
		if steps >= depth:
			continue
		for side in SIDES:
			var next := cell + side
			if Rect2i(Vector2i.ZERO, area.size).has_point(next) and not distance.has(next):
				distance[next] = steps + 1
				queue.append(next)
	texture = ImageTexture.create_from_image(image)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	centered = false
	position = Vector2(area.position * tiles.tile_set.tile_size)
	scale = Vector2(tiles.tile_set.tile_size)
	var relief := GroundRelief.texture_of(tiles, "relief")
	if relief != null:
		var paint := ShaderMaterial.new()
		paint.shader = GroundRelief.SHADE
		paint.set_shader_parameter(&"relief", relief)
		material = paint


# Tek yönlü tahta platformlar boşluk sayılır.
func _is_solid(tiles: TileMapLayer, cell: Vector2i) -> bool:
	var data := tiles.get_cell_tile_data(cell)
	return data != null and data.get_collision_polygons_count(0) > 0 and not data.is_collision_polygon_one_way(0, 0)
