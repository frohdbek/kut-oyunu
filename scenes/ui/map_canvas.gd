class_name MapCanvas
extends Control
## Haritanın çizimi: gezilen bölgeler, aralarındaki yollar, işaretler ve seçim. Seçilen işaret ortaya gelir.

signal hovered(index: int)
signal clicked(index: int)

const MARKS := {
	alp = preload("res://assets/ui/frames/map_alp.png"), tree = preload("res://assets/ui/frames/map_tree.png"),
	post = preload("res://assets/ui/frames/map_post.png"), boss = preload("res://assets/ui/frames/map_boss.png"),
	kut = preload("res://assets/ui/frames/map_kut.png"),
}
const IMAGES := "res://assets/ui/maps/%s.png"
const MARK_SIZE := 9.0
const GOLD := Color("f6d36e")
const ROAD := Color("8c7f6e")
const ROAD_DIP := 14.0 ## Uzun yollar bölgelerin altından bu kadar aşağıdan geçer, px
const MARGIN := 30.0 ## Haritanın iki ucunda kalan boşluk, px
const NAME_SIZE := 9
const UNDER_NAME := 8.0 ## Yeraltı yolunun adı çiziminin bu kadar altındadır, px

@export var scroll_speed := 9.0 ## 1/sn

var world: WorldMap
var marks: Array[Dictionary] = [] ## {kind, at, title, note, is_stop, region, post}
var stops: Array[int] = [] ## Seçilebilen işaretler, batıdan doğuya
var selected := 0 ## stops içindeki yer
var _scroll := Vector2.ZERO
var _images: Dictionary[String, Texture2D] = {}
var _chunks: Dictionary[String, Array] = {}

@onready var names: Control = $"../Names" ## Bölge adlarının şeridi: haritadan ayrıdır, hiçbir işaret üstüne binmez


func _ready() -> void:
	names.draw.connect(_draw_names)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_scroll = _wanted_scroll() if UI.is_calm() else _scroll.lerp(_wanted_scroll(), 1.0 - exp(-scroll_speed * delta))
	queue_redraw()
	names.queue_redraw()


func show_map(map: WorldMap, new_marks: Array[Dictionary]) -> void:
	world = map
	marks = new_marks
	_chunks.clear()
	for region in world.regions:
		_chunks[region.id] = WorldMap.seen_chunks(region)
		if not _images.has(region.id):
			_images[region.id] = load(IMAGES % region.id)


## Kaydırma seçime anında varır.
func snap() -> void:
	_scroll = _wanted_scroll()


func is_known(region: Dictionary) -> bool:
	return not _chunks[region.id].is_empty()


func is_seen(region: Dictionary, tile: Vector2) -> bool:
	return WorldMap.chunk_of(tile - Vector2(0, 1)) in _chunks[region.id]


## Seçilen işaret yatayda ortaya gelir; dikeyde harita yalnızca derindeki yerler için iner.
func _wanted_scroll() -> Vector2:
	if stops.is_empty():
		return Vector2.ZERO
	var at: Vector2 = marks[stops[selected]].at
	var depth := maxf(_depth() - size.y, 0.0)
	var down := depth if _is_under(marks[stops[selected]].region) else clampf(at.y - size.y * 0.75, 0.0, depth) # Yeraltı yolunun adı dibindedir
	var last: Dictionary = world.regions.back()
	var width: float = WorldMap.to_map(last, Vector2(last.rect.end)).x
	return Vector2(clampf(at.x - size.x * 0.5, -MARGIN, maxf(width + MARGIN - size.x, -MARGIN)), down)


func _is_under(id: String) -> bool:
	return world.regions.any(func(region: Dictionary) -> bool: return region.id == id and region.is_under)


## Haritanın en derin yeri, px.
func _depth() -> float:
	var depth := 0.0
	for region in world.regions:
		depth = maxf(depth, WorldMap.to_map(region, Vector2(region.rect.end)).y + (UNDER_NAME + 3.0 if region.is_under else 0.0))
	return depth


func _draw() -> void:
	if world == null:
		return
	draw_set_transform(-_scroll.round())
	_draw_roads()
	for region in world.regions:
		_draw_region(region)
		if region.is_under and is_known(region):
			var spot := _under_name(region)
			draw_string(get_theme_default_font(), spot, tr(region.name), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, _name_color(region))
	for mark in marks:
		if not mark.is_stop and _is_whole(mark):
			_draw_mark(mark, 0.4)
	for mark in marks:
		if mark.is_stop and _is_whole(mark):
			_draw_mark(mark, 1.0)
	if not stops.is_empty():
		_draw_selection(marks[stops[selected]])
	draw_set_transform(Vector2.ZERO)
	_draw_edges()


func _draw_region(region: Dictionary) -> void:
	var image := _images[region.id]
	var origin := WorldMap.to_map(region, Vector2(region.rect.position))
	var cell := Vector2.ONE * WorldMap.CHUNK * WorldMap.SCALE
	for chunk: int in _chunks[region.id]:
		var tile := Vector2(chunk % WorldMap.ROW, chunk / WorldMap.ROW) * WorldMap.CHUNK - Vector2(region.rect.position)
		var part := Rect2(tile * WorldMap.SCALE, cell).intersection(Rect2(Vector2.ZERO, image.get_size()))
		if part.has_area():
			draw_texture_rect_region(image, Rect2(origin + part.position, part.size), part)


## Kenarda yarısı kesilen işaret çizilmez; yerini kenardaki ok söyler.
func _is_whole(mark: Dictionary) -> bool:
	var box := _mark_rect(mark)
	return box.position.y >= roundf(_scroll.y) and box.end.y <= roundf(_scroll.y) + size.y


func _name_color(region: Dictionary) -> Color:
	return (region.color as Color).lightened(0.3)


## Yeraltı yolunun adı kendi çiziminin dibinde, ortadadır.
func _under_name(region: Dictionary) -> Vector2:
	var from := WorldMap.to_map(region, Vector2(region.rect.position)).x
	var width := get_theme_default_font().get_string_size(tr(region.name), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
	return Vector2(roundf(from + (region.rect.size.x * WorldMap.SCALE - width) * 0.5), WorldMap.to_map(region, Vector2(region.rect.end)).y + UNDER_NAME)


func _draw_names() -> void:
	if world == null:
		return
	var boxes := name_boxes()
	for region in world.regions:
		if boxes.has(region.id):
			var box := boxes[region.id]
			names.draw_string(get_theme_default_font(), Vector2(box.position.x, names.size.y - 3.0), tr(region.name), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, _name_color(region))


## Şeritte yazılan adlar. Kenarda daralan bölgenin adı komşusununkine binecekse yazılmaz.
func name_boxes() -> Dictionary[String, Rect2]:
	var boxes: Dictionary[String, Rect2] = {}
	var last := ""
	for region in world.regions:
		var box := _name_box(region)
		if not box.has_area():
			continue
		if not last.is_empty() and boxes[last].grow(3.0).intersects(box):
			if box.end.x > size.x * 0.5:
				continue
			boxes.erase(last)
		boxes[region.id] = box
		last = region.id
	return boxes


## Adın şeritteki yeri: bölgenin ekranda görünen parçasının altında ortalanır; sığmayan ve kapalı olan boş döner.
func _name_box(region: Dictionary) -> Rect2:
	if region.is_under or not is_known(region):
		return Rect2()
	var from := WorldMap.to_map(region, Vector2(region.rect.position)).x
	var to: float = from + region.rect.size.x * WorldMap.SCALE
	var font := get_theme_default_font()
	var width := font.get_string_size(tr(region.name), HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
	var left := maxf(from - _scroll.x, 0.0)
	var right := minf(to - _scroll.x, size.x)
	if right - left < minf(width, to - from) * 0.6:
		return Rect2()
	return Rect2(roundf(clampf((left + right - width) * 0.5, 2.0, maxf(size.x - width - 2.0, 2.0))), 0.0, width, names.size.y)


## Bölgeleri bağlayan yollar; öbür ucu gezilmemiş yolun ağzında soru işareti durur.
func _draw_roads() -> void:
	var ends := {}
	for region in world.regions:
		for id: String in region.exits:
			if not ends.has(id):
				ends[id] = []
			ends[id].append({at = WorldMap.to_map(region, region.exits[id] - Vector2(0, 1)), seen = is_seen(region, region.exits[id])})
	for id: String in ends:
		var pair: Array = ends[id]
		if pair.size() < 2 or not (pair[0].seen or pair[1].seen):
			continue
		var from: Vector2 = pair[0].at
		var to: Vector2 = pair[1].at
		if not (pair[0].seen and pair[1].seen):
			var known := from if pair[0].seen else to
			var side := signf((from + to - known).x - known.x)
			draw_string(get_theme_default_font(), (known + Vector2(side * 6.0 - 2.0, 3.0)).round(), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, ROAD)
		elif absf(from.x - to.x) > 60.0:
			var depth := maxf(from.y, to.y) + ROAD_DIP
			_dotted(from, Vector2(from.x, depth))
			_dotted(Vector2(from.x, depth), Vector2(to.x, depth))
			_dotted(Vector2(to.x, depth), to)
		else:
			_dotted(from, to)


func _dotted(from: Vector2, to: Vector2) -> void:
	var steps := maxi(roundi(from.distance_to(to) / 4.0), 1)
	for i in steps + 1:
		draw_rect(Rect2(from.lerp(to, i / float(steps)).round(), Vector2(2, 1)), ROAD)


func _mark_rect(mark: Dictionary) -> Rect2:
	return Rect2((mark.at + Vector2(-MARK_SIZE * 0.5, -MARK_SIZE)).round(), Vector2(MARK_SIZE, MARK_SIZE))


func _draw_mark(mark: Dictionary, alpha: float) -> void:
	draw_texture(MARKS[mark.kind], _mark_rect(mark).position, Color(1, 1, 1, alpha))


## Seçili işaretin çevresinde yavaşça açılıp kapanan altın köşeler.
func _draw_selection(mark: Dictionary) -> void:
	var breath := 0.0 if UI.is_calm() else roundf(0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006))
	var box := _mark_rect(mark).grow(2.0 + breath)
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]:
		var at := box.position + (box.size - Vector2.ONE) * corner
		var inward := Vector2.ONE - corner * 2.0
		for i in 4:
			draw_rect(Rect2(at + Vector2(inward.x * i, 0), Vector2.ONE), GOLD)
			draw_rect(Rect2(at + Vector2(0, inward.y * i), Vector2.ONE), GOLD)


## Görünmeyen yanda seçilebilecek işaret varsa kenarda ok.
func _draw_edges() -> void:
	for side: int in [-1, 1]:
		var is_hidden := stops.any(func(i: int) -> bool:
			var x: float = marks[i].at.x - _scroll.x
			return x < 0.0 if side < 0 else x > size.x)
		if is_hidden:
			var tip := Vector2(3.0 if side < 0 else size.x - 3.0, size.y * 0.5)
			draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-side * 5, -5), tip + Vector2(-side * 5, 5)]), GOLD)
	for i in stops: # Yukarıda ya da derinde kalan işaretin hizasında ok
		var spot := _mark_rect(marks[i]).get_center() - _scroll
		if _is_whole(marks[i]) or spot.x < 8.0 or spot.x > size.x - 8.0:
			continue
		var down := 1.0 if spot.y > size.y * 0.5 else -1.0
		var tip := Vector2(roundf(spot.x), size.y - 1.0 if down > 0.0 else 1.0)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-4, -down * 4), tip + Vector2(4, -down * 4)]), GOLD)


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	var at: Vector2 = event.position + _scroll.round()
	for i in stops.size():
		if not _is_whole(marks[stops[i]]) or not _mark_rect(marks[stops[i]]).grow(2.0).has_point(at):
			continue
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit(i)
			return
		if event is InputEventMouseMotion and i != selected:
			hovered.emit(i)
			return
