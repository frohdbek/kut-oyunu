class_name YanginOrmani
extends Node2D
## Yakılarak geçilmiş ormanın derinliği: üç sıra ağaç, aralarında ışıklı duman, kor ve kıvılcım. Ağaçlar tek tektir;
## kamera yaklaştıkça ormanın kenarı yaklaşır. Açıklıklarda (`clearings`) duman çekilir, ağaç kalmaz, ufuktaki oba görünür.

const HAZE := preload("res://assets/backgrounds/yo_sis.png")
const LIGHT := preload("res://assets/sprites/light.png")
const FAR: Array[Texture2D] = [preload("res://assets/backgrounds/yo_uzak1.png"), preload("res://assets/backgrounds/yo_uzak2.png"),
		preload("res://assets/backgrounds/yo_uzak3.png"), preload("res://assets/backgrounds/yo_uzak4.png"), preload("res://assets/backgrounds/yo_uzak5.png")]
const MID: Array[Texture2D] = [preload("res://assets/backgrounds/yo_orta1.png"), preload("res://assets/backgrounds/yo_orta2.png"),
		preload("res://assets/backgrounds/yo_orta3.png"), preload("res://assets/backgrounds/yo_orta4.png"), preload("res://assets/backgrounds/yo_orta5.png")]
const TILE := 16.0
const HALF := 240.0

@export var from_column := 424.0 ## Ormanın batı ve doğu ucu, karo
@export var to_column := 735.0
@export var clearings: Array[Vector2] = [Vector2(509, 523), Vector2(637, 654)] ## Kameranın obayı gördüğü aralıklar, karo
@export var opening := 11.0 ## Duman açıklığa bu kadar kala çekilmeye başlar, karo
@export var foot := 66.0 ## Ağaçların dibi, ekran ortasından aşağıda, px
@export var edge_tint := Color(0.5, 0.52, 0.72) ## Bozkırdan bakınca ormanın kenarı gecenin rengindedir
@export var glow := Color(1.0, 0.36, 0.1)

var _time := 0.0
var _center := Vector2.ZERO
var _layers: Array[Node2D] = []


func _ready() -> void:
	process_priority = 200 # Kameradan sonra
	for entry: Array in [[_draw_haze.bind(0.12, 1.0), false], [_draw_trees.bind(FAR, 0.24, 40.0, 0.66, 0), false], [_draw_glow.bind(0.24, 150.0), true],
			[_draw_haze.bind(0.34, 0.5), false], [_draw_trees.bind(MID, 0.46, 88.0, 0.92, 1), false], [_draw_glow.bind(0.46, 330.0), true],
			[_draw_trees.bind(MID, 0.7, 190.0, 1.12, 2), false], [_draw_sparks, true]]:
		var layer := Node2D.new()
		layer.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		if entry[1]:
			layer.material = CanvasItemMaterial.new()
			layer.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			layer.material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		add_child(layer)
		layer.draw.connect(entry[0].bind(layer))
		_layers.append(layer)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	_time += delta
	_center = camera.get_screen_center_position()
	global_position = _center
	visible = _center.x > (from_column - 80.0) * TILE and _center.x < (to_column + 60.0) * TILE
	if visible:
		for layer in _layers:
			layer.queue_redraw()


## Ormanın içinde 1, açıklıkta ve dışarıda 0.
func cover() -> float:
	var x := _center.x / TILE
	var share := smoothstep(from_column - 6.0, from_column + 18.0, x) * (1.0 - smoothstep(to_column - 26.0, to_column, x))
	for gap in clearings:
		share *= maxf(smoothstep(gap.x, gap.x - opening, x), smoothstep(gap.y, gap.y + opening, x))
	return share


func _rand(i: int, salt: float) -> float:
	return fposmod(sin(i * 127.1 + salt * 311.7) * 43758.5453, 1.0)


func _draw_haze(on: Node2D, scroll: float, strength: float) -> void:
	var alpha := cover() * strength
	if alpha < 0.01:
		return
	var slide := _center.x * scroll + (0.0 if UI.is_calm() else _time * 7.0)
	on.draw_texture_rect_region(HAZE, Rect2(-HALF - 40.0, foot - 226.0, HALF * 2.0 + 80.0, 260.0), Rect2(slide, 0, HALF * 2.0 + 80.0, 260), Color(1, 1, 1, alpha))
	on.draw_rect(Rect2(-HALF - 40.0, foot + 34.0, HALF * 2.0 + 80.0, 190.0), Color(0.047, 0.035, 0.063, alpha))


## Bu ağacı bir açıklıktan bakan görür mü? Uzak sıra dumanla açılır, yakın sıralar yerleriyle.
func _is_in_gap(x: float, scroll: float) -> bool:
	return clearings.any(func(gap: Vector2) -> bool: return x > gap.x * TILE * scroll - HALF * 0.85 and x < gap.y * TILE * scroll + HALF * 0.85)


func _draw_trees(on: Node2D, images: Array[Texture2D], scroll: float, spacing: float, size: float, salt: int) -> void:
	var left := _center.x * scroll - HALF - 90.0
	var fade := cover() if salt == 0 else 1.0
	for i in range(floori(left / spacing), ceili((left + HALF * 2.0 + 180.0) / spacing)):
		var x := (i + _rand(i, salt + 1.0) * 0.8) * spacing
		if x < from_column * TILE * scroll + 20.0 or x > to_column * TILE * scroll or salt > 0 and _is_in_gap(x, scroll):
			continue
		var image := images[int(_rand(i, salt + 5.0) * images.size())]
		var tall := size * lerpf(0.82, 1.12, _rand(i, salt + 9.0))
		var alpha := fade
		if salt == 0: # Kenarda duranlar dumandan önce de seçilir
			alpha = maxf(fade, 1.0 - smoothstep(from_column + 6.0, from_column + 20.0, _center.x / TILE))
		if alpha < 0.01:
			continue
		var box := image.get_size() * tall
		on.draw_texture_rect(image, Rect2(Vector2(x - _center.x * scroll - box.x * 0.5, foot + salt * 5.0 - box.y).round(), box.round()), false, Color(edge_tint.lerp(Color.WHITE, clampf(fade * 1.4, 0.0, 1.0)) if salt == 0 else Color.WHITE, alpha))


## Ağaçların arasında yanan yerler: nefes alan sıcak ışık.
func _draw_glow(on: Node2D, scroll: float, spacing: float) -> void:
	var share := cover()
	var left := _center.x * scroll - HALF - 120.0
	for i in range(floori(left / spacing), ceili((left + HALF * 2.0 + 240.0) / spacing)):
		var x := (i + _rand(i, 21.0) * 0.7) * spacing
		if x < from_column * TILE * scroll or x > to_column * TILE * scroll:
			continue
		var beat := 1.0 if UI.is_calm() else 0.82 + 0.12 * sin(_time * (3.0 + _rand(i, 4.0) * 3.0) + i) + 0.06 * sin(_time * 13.0 + i * 2.0)
		var box := Vector2(150, 96) * lerpf(0.7, 1.25, _rand(i, 8.0))
		on.draw_texture_rect(LIGHT, Rect2(Vector2(x - _center.x * scroll, foot - 14.0) - box * 0.5, box), false, Color(glow, 0.5 * beat * share))


func _draw_sparks(on: Node2D) -> void:
	var share := cover()
	if share < 0.05 or UI.is_calm():
		return
	for i in 34:
		var speed := 0.09 + _rand(i, 3.0) * 0.1
		var rise := fposmod(_time * speed + _rand(i, 6.0), 1.0)
		var turn := floorf(_time * speed + _rand(i, 6.0))
		var x := fposmod(_rand(i + int(turn) * 41, 2.0) * 560.0 - _center.x * 0.6, 560.0) - 280.0 + sin(rise * 9.0 + i) * 7.0 + rise * 26.0
		var bright := sin(rise * PI) * share * (0.6 + 0.4 * sin(_time * 11.0 + i * 3.0))
		on.draw_rect(Rect2(Vector2(x, foot - rise * 215.0).round(), Vector2.ONE * (2.0 if i % 5 == 0 else 1.0)), Color(1.0, 0.55, 0.2, bright))
