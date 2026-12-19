class_name WindowLight
extends Node2D
## Gövdenin kabuğundaki yarıklardan giren ışık. Yarıkları arka duvardaki boşluklardan kendisi bulur; her birinden
## aynı yöne eğik bir huzme iner, ilk basamağa çarpıp orada kalır. Göğün huzmesi duvarın önüne düşmez (`Atmosphere`).

@export var slant := 34.0 ## Huzmenin düşeyden sağa eğimi, derece
@export var reach := 210.0 ## Huzmenin boyu, px
@export var color := Color(1.0, 0.88, 0.62)
@export var strength := 0.46
@export var motes := 7 ## Huzme başına uçuşan toz

const CELL := 16.0
const RAYS := 14

var windows: Array[Rect2] = []

var _beams: Array[PackedVector2Array] = [] ## Her yarık için: başlangıç, bitiş, başlangıç, bitiş...
var _time := 0.0


func _ready() -> void:
	var blend := CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = blend
	z_index = 2
	var level := owner as Level
	await level.ready
	_find(level.get_node(^"BackTiles"), level.tiles)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## Yanları, üstü ve altı duvar olan dar boşluk yarıktır; kırık gövdenin ağzı sayılmaz.
func _find(wall: TileMapLayer, ground: TileMapLayer) -> void:
	for cell in wall.get_used_cells():
		var top := cell + Vector2i.DOWN
		if _is_wall(wall, top) or not _is_slit(wall, ground, top):
			continue
		var rows := 1
		while _is_slit(wall, ground, top + Vector2i(0, rows)):
			rows += 1
		if not _is_wall(wall, top + Vector2i(0, rows)):
			continue
		var slit := Rect2(Vector2(top) * CELL, Vector2(CELL, rows * CELL))
		windows.append(slit)
		_beams.append(_cast(slit, ground))


func _is_wall(wall: TileMapLayer, cell: Vector2i) -> bool:
	return wall.get_cell_source_id(cell) != -1


func _is_slit(wall: TileMapLayer, ground: TileMapLayer, cell: Vector2i) -> bool:
	return (not _is_wall(wall, cell) and ground.get_cell_source_id(cell) == -1
			and _is_wall(wall, cell + Vector2i.LEFT) and _is_wall(wall, cell + Vector2i.RIGHT))


## Işık yarığın sol alt köşesiyle sağ üst köşesi arasından yan yana ışınlarla iner; basamak keser.
func _cast(slit: Rect2, ground: TileMapLayer) -> PackedVector2Array:
	var aim := Vector2.DOWN.rotated(-deg_to_rad(slant))
	var beam := PackedVector2Array()
	for i in RAYS + 1:
		var from := Vector2(slit.position.x, slit.end.y).lerp(Vector2(slit.end.x, slit.position.y), float(i) / RAYS)
		var length := 0.0
		while length < reach:
			var cell := Vector2i(((from + aim * (length + 3.0)) / CELL).floor())
			if ground.get_cell_source_id(cell) != -1:
				break
			length += 3.0
		beam.append_array([from, from + aim * length])
	return beam


func _draw() -> void:
	var view := (get_canvas_transform().affine_inverse() * get_viewport_rect()).grow(reach)
	for index in windows.size():
		var slit := windows[index]
		if not view.has_point(slit.get_center()):
			continue
		var breath := 0.88 + 0.12 * sin(_time * 0.5 + index * 1.9) # Önünden geçen bulut
		for ring in 3: # Yarığın kamaşan kenarı
			draw_rect(slit.grow(1.0 + ring * 3.0), Color(color, (0.2 - ring * 0.055) * breath))
		var beam := _beams[index]
		for i in RAYS:
			var quad := PackedVector2Array([beam[i * 2], beam[i * 2 + 1], beam[i * 2 + 3], beam[i * 2 + 2]])
			var edge := sin((i + 0.5) / RAYS * PI) * 0.75 + 0.25
			var shade := (0.82 + 0.18 * sin(i * 2.3 + index + _time * 0.35)) * edge * strength * breath
			var left := clampf(1.0 - quad[0].distance_to(quad[1]) / reach, 0.0, 1.0)
			var right := clampf(1.0 - quad[3].distance_to(quad[2]) / reach, 0.0, 1.0)
			if quad[0].distance_to(quad[1]) < 1.0 or quad[3].distance_to(quad[2]) < 1.0:
				continue
			draw_polygon(quad, PackedColorArray([Color(color, shade), Color(color, shade * left), Color(color, shade * right), Color(color, shade)]))
			if left > 0.05 and absf(quad[1].y - quad[2].y) < 3.0: # Basamağa düşen ışık
				draw_line(quad[1], quad[2], Color(color, minf(shade * left * 3.0, 0.8)), 2.0)
		if GameFeel.effects_level() > 0:
			_draw_motes(beam, index)


## Yalnızca huzmenin içinde görünen toz.
func _draw_motes(beam: PackedVector2Array, salt: int) -> void:
	for i in motes:
		var ray := (i * 5 + salt) % (RAYS + 1)
		var way := fposmod(_time * (0.03 + 0.008 * (i % 4)) + i * 0.37 + salt * 0.21, 1.0)
		var at := beam[ray * 2].lerp(beam[ray * 2 + 1], way) + Vector2(sin(_time * 0.7 + i * 2.0) * 3.0, 0.0)
		draw_rect(Rect2(at.floor(), Vector2.ONE), Color(1.0, 0.96, 0.82, 0.75 * sin(way * PI)))
