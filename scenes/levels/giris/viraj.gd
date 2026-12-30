class_name Viraj
extends Node2D
## Yolun dönemeci (OT-211): alp `from` ile `to` arasında yürürken ufuk sola döner ve sağdan aynadaki yansıması gelir.
## `from` yanında ufuk olduğu gibidir, `to` ötesinde yansımadır; yer yalnızca kameradan okunur, geri yürüyünce aynen geri döner.
## Yinelenen sırtları (Parallax2D) kendi çizer: dikiş, görüntünün kendi kenarıdır, bu yüzden hiçbir yerde kopmaz.

const MARGIN := 24.0 ## Dikiş ekranın bu kadar dışında doğar ve ölür, px
const SWEEP := 720.0 ## Ufuktaki tek parçaların (oba, dağ, nöbet yeri) dönemeçte aldığı yol, px

var from := 0.0
var to := 0.0
var turn := 0.0 ## 0 düz, 1 dönülmüş

var _layers: Array[Parallax2D] = []
var _images: Array[Sprite2D] = []
var _sheets: Array[Node2D] = []


## Ekranın ortası bu x'teyken dönemecin ne kadarı dönülmüştür, 0–1.
static func share(x: float, start: float, end: float) -> float:
	return smoothstep(0.0, 1.0, inverse_lerp(start, end, x))


func setup(back: Node, start: float, end: float, names: Array[String]) -> void:
	from = start
	to = end
	process_priority = 199 # Kameradan sonra, ufuktaki parçalardan önce
	for id in names:
		var layer: Parallax2D = back.get_node(id)
		var image: Sprite2D = layer.get_child(0)
		var sheet := Node2D.new()
		sheet.top_level = true
		sheet.z_as_relative = layer.z_as_relative
		sheet.z_index = layer.z_index
		sheet.texture_filter = image.texture_filter
		sheet.draw.connect(_draw_layer.bind(_layers.size()))
		layer.add_sibling.call_deferred(sheet)
		_layers.append(layer)
		_images.append(image)
		_sheets.append(sheet)


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	turn = share(camera.get_screen_center_position().x, from, to)
	for i in _layers.size():
		var sheet := _sheets[i]
		sheet.visible = turn > 0.0 and _layers[i].visible
		_images[i].self_modulate.a = 0.0 if turn > 0.0 else 1.0
		if sheet.visible:
			sheet.modulate = _layers[i].modulate * _images[i].modulate
			sheet.queue_redraw()


func _draw_layer(i: int) -> void:
	var center := get_viewport().get_camera_2d().get_screen_center_position().x
	var width := get_viewport_rect().size.x
	var pace := _layers[i].scroll_scale.x
	var way := turn * (width + MARGIN * 2.0 + pace * absf(from - to)) # Bu katmanın dönemeçte sola kayması
	var seam := center + width * 0.5 + MARGIN + pace * (from - center) - way
	var low := center - width
	var high := center + width
	var shift := _images[i].global_position.x - way
	if turn < 1.0:
		_tile(i, shift, low, minf(high, seam))
	else:
		seam = center - width * 0.5 - MARGIN + pace * (to - center) # Artık yalnızca aynanın eksenidir
	_sheets[i].draw_set_transform(Vector2(seam * 2.0, 0.0), 0.0, Vector2(-1, 1))
	_tile(i, shift, seam * 2.0 - high, seam * 2.0 - (maxf(low, seam) if turn < 1.0 else low))
	_sheets[i].draw_set_transform(Vector2.ZERO)


## Katmanın `low` ile `high` arasında kalan parçasını döşer.
func _tile(i: int, origin: float, low: float, high: float) -> void:
	var texture := _images[i].texture
	var period := _layers[i].repeat_size.x
	var size := texture.get_size()
	var y := _images[i].global_position.y
	var x := origin + floorf((low - origin) / period) * period
	while x < high:
		var left := maxf(x, low)
		var right := minf(x + size.x, high)
		if right > left:
			_sheets[i].draw_texture_rect_region(texture, Rect2(left, y, right - left, size.y), Rect2(left - x, 0.0, right - left, size.y))
		x += period
