class_name DerinKaralti
extends Node2D
## Yelbegen'in ormanın derinindeki karaltısı (OT-207): kendisi görünmez. Yedi çift göz bir bir açılır, üç boyun karanlıktan
## uzanıp Ulu Arçura'yı ağızlarıyla kapar, sonra ağaçların ardında başlar iner kalkar. Değerleri YelbegenArena oynatır.
## Boyunlar oyun pikselinde bir ara resme çizilir (SubViewport), başlar `karanlik_bas` çizimidir (OT-214).
## Düğümün yeri bedenin ayağıdır; çamların ardında, arka planın önünde durur.

const HEADS := preload("res://assets/sprites/karanlik_bas_frames.tres")
const HEAD_FOOT := Vector2(20, 40) ## Çizimde boynun başa girdiği yer
const EYE := Vector2(16, -7) ## Göz çukuru, başın yerine göre
const FIELD := Rect2(-250, -270, 500, 300) ## Ara resmin düğüme göre yeri
const SPOTS: Array[Vector2] = [Vector2(-6, -186), Vector2(-64, -168), Vector2(66, -164), Vector2(-112, -128), Vector2(116, -122), Vector2(-46, -112), Vector2(44, -106)]
const HUNTERS: Array[int] = [5, 0, 6] ## Uzanan başlar
const BITES: Array[Vector2] = [Vector2(-30, -8), Vector2(2, -34), Vector2(34, 4)] ## Dişlerin geçtiği yerler, `prey` noktasına göre
const WAYS: Array[Vector2] = [Vector2(0.75, 0.66), Vector2(-0.3, 0.95), Vector2(-1.0, 0.12)] ## Hangi yönden ısırılır
const JAW := 33.0 ## Boyundan dişlere, px
const NAPE := 31 ## Uzanan boynun öne geçtiği yer, 40'ta
const INK := Color(0.012, 0.022, 0.03)
const HIDE: Array[Color] = [Color("0a1217"), Color("121f25"), Color("1a2e34")] ## Karından sırta
const SCUTE := Color("35575c")
const RIM := Color("6fa3a4") ## Sırta vuran ışık
const BELLY := Color("22302f")

var shroud := 0.0 ## Arkadaki orman bu kadar kararır
var rise := 0.0 ## Boyunlar kalkar
var opened := 0.0 ## Açık göz çifti
var lids := 0.0 ## Hepsi birden kapanır
var reach := 0.0 ## Üç boyun ava uzanır
var is_shut := false ## Çeneler kapalı
var prey := Vector2.ZERO ## Avın yeri, düğüme göre
var feast := 0.0 ## Başlar iner kalkar
var is_near := false ## Uzanan boyunlar öne geçti (avın üstünde)

var front_z := 2 ## Uzanan boyunların katmanı: önce avın önünde, sonra çamların ardında

var _time := 0.0
var _back := Node2D.new()
var _front := Node2D.new()
var _screens: Array[Sprite2D] = []
var _dark := _spot([1.0, 0.85, 0.0])
var _shine := _spot([1.0, 0.22, 0.0])


func _ready() -> void:
	z_index = -5
	light_mask = 0
	_back.draw.connect(_draw_back)
	_front.draw.connect(_draw_front)
	for brush: Node2D in [_back, _front]:
		var view := SubViewport.new()
		view.size = Vector2i(FIELD.size)
		view.transparent_bg = true
		view.disable_3d = true
		view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		brush.position = -FIELD.position
		view.add_child(brush)
		add_child(view)
		var screen := Sprite2D.new()
		screen.texture = view.get_texture()
		screen.centered = false
		screen.position = FIELD.position
		screen.light_mask = 0
		add_child(screen)
		_screens.append(screen)
	_screens[1].z_as_relative = false
	_screens[1].z_index = 2


## Ortadan kenara üç basamakta sönen yuvarlak leke.
func _spot(alphas: Array[float]) -> GradientTexture2D:
	var spot := GradientTexture2D.new()
	spot.width = 128
	spot.height = 128
	spot.fill = GradientTexture2D.FILL_RADIAL
	spot.fill_from = Vector2(0.5, 0.5)
	spot.fill_to = Vector2(1.0, 0.5)
	spot.gradient = Gradient.new()
	spot.gradient.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	spot.gradient.colors = PackedColorArray(alphas.map(func(alpha: float) -> Color: return Color(1, 1, 1, alpha)))
	return spot


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	_back.queue_redraw()
	_front.queue_redraw()
	_screens[1].z_index = front_z


func _draw() -> void:
	draw_texture_rect(_dark, Rect2(-330, -330, 660, 440), false, Color(0.0, 0.012, 0.025, 0.94 * shroud))


func _draw_back() -> void:
	for i: int in [3, 4, 1, 2, 0, 5, 6]:
		_neck(_back, i, 0, NAPE if is_near and i in HUNTERS else 40)


func _draw_front() -> void:
	if is_near:
		for i in HUNTERS:
			_neck(_front, i, NAPE, 40)


func _tip(i: int) -> Vector2:
	var rest := SPOTS[i] + Vector2(sin(_time * 0.9 + i) * 3.0, sin(_time * 1.3 + i * 2.0) * 2.0 + (1.0 - rise) * 70.0)
	if feast > 0.0: # Sırayla dalıp koparır, kalkıp yutar
		rest.y += feast * 66.0 * pow(maxf(sin(_time * 5.2 + i * 2.3), 0.0), 1.6)
		rest.x *= 1.0 - 0.45 * feast
	var hunter := HUNTERS.find(i)
	return rest if hunter < 0 else rest.lerp(prey + BITES[hunter] - WAYS[hunter].normalized() * JAW, reach)


## Başın baktığı yön; avlanan baş ısırdığı yere döner.
func _way(i: int) -> Vector2:
	var rest := Vector2(-1.0, 0.28 + 0.16 * sin(i * 2.1) + 0.05 * sin(_time * 1.1 + i))
	if feast > 0.0:
		rest = rest.lerp(Vector2(-0.45, 1.0), feast * maxf(sin(_time * 5.2 + i * 2.3), 0.0))
	var hunter := HUNTERS.find(i)
	return rest if hunter < 0 else rest.normalized().lerp(WAYS[hunter].normalized(), reach)


## Kalın, pullu boyun: karnı koyu, sırtı kenar ışıklı. Gövdeden yükselir, başa ağzın yönünden girer.
## Uzanan boynun yalnızca başa yakın ucu (`from`–`to`) avın önündedir, gerisi arkasından gelir.
func _neck(on: CanvasItem, i: int, from: int, to: int) -> void:
	if rise <= 0.01:
		return
	var tip := _tip(i)
	var way := _way(i).normalized()
	var spread := signf(SPOTS[i].x + 1.0)
	var root := Vector2(4.0 + SPOTS[i].x * 0.22, -18)
	var lift := root + Vector2(spread * 34.0, -78.0)
	var enter := tip - way * 46.0 + Vector2(0, -8)
	var points: Array[Vector2] = []
	for k in 41:
		points.append(root.bezier_interpolate(lift, enter, tip, k / 40.0))
	var fade := Color(1, 1, 1, smoothstep(0.0, 0.5, rise))
	var wide := func(k: int) -> float: return lerpf(17.0, 10.5, k / 40.0) * (0.85 if i in [3, 4] else 1.0)
	for k in range(from, to + 1):
		on.draw_circle(points[k], wide.call(k) + 1.5, INK * fade)
	var back := PackedVector2Array() # Sırt: boynun yukarı bakan yanı
	for k in 41:
		var along := (points[mini(k + 1, 40)] - points[maxi(k - 1, 0)]).normalized()
		var side := along.orthogonal()
		if side.dot(Vector2(-0.35, -1.0)) < 0.0:
			side = -side
		back.append(side)
	for k in range(from, to + 1):
		on.draw_circle(points[k], wide.call(k), HIDE[0] * fade)
	for k in range(from, to + 1):
		on.draw_circle(points[k] + back[k] * wide.call(k) * 0.24, wide.call(k) * 0.76, HIDE[1] * fade)
	for k in range(from, to + 1):
		on.draw_circle(points[k] + back[k] * wide.call(k) * 0.46, wide.call(k) * 0.5, HIDE[2] * fade)
	for k in range(maxi(from + from % 2, 2), to, 2):
		var size: float = wide.call(k)
		var along := (points[k + 1] - points[k]).normalized()
		var at := points[k]
		# Pul sıraları: birbirinin arasına giren kısa yaylar
		for row in 3:
			var out := 0.66 - row * 0.42 + (0.2 if k % 4 == 0 else 0.0)
			var scale_at := at + back[k] * size * out
			on.draw_line(scale_at - back[k] * 2.6, scale_at + along * 2.4, SCUTE.darkened(row * 0.24) * fade, 1.0)
			on.draw_line(scale_at + along * 2.4, scale_at + back[k] * 2.6, SCUTE.darkened(row * 0.24) * fade, 1.0)
		on.draw_line(at - back[k] * size * 0.62, at - back[k] * size * 0.96, BELLY * fade, 1.0) # Karın halkaları
		if k % 4 == 0: # Sırt dikenleri
			var spine := at + back[k] * (size - 1.0)
			on.draw_colored_polygon(PackedVector2Array([spine - along * 3.0, spine + along * 3.0, spine + back[k] * 6.0 - along * 4.0]), SCUTE * fade)
			on.draw_line(spine - along * 3.0, spine + back[k] * 6.0 - along * 4.0, RIM * fade, 1.0)
	for k in range(maxi(from, 1), to): # Kenar ışığı kesik kesik
		if k % 4 != 3:
			on.draw_line(points[k] + back[k] * wide.call(k), points[k + 1] + back[k + 1] * wide.call(k + 1), RIM * fade, 1.0)
	if to == 40:
		_head(on, tip, way, i, fade)


func _head(on: CanvasItem, at: Vector2, way: Vector2, i: int, fade: Color) -> void:
	var looks := 1.0 if way.x >= 0.0 else -1.0
	var tilt := Vector2(absf(way.x), way.y).angle()
	var mouth := &"Shut"
	if i in HUNTERS and reach > 0.02 and feast <= 0.0:
		mouth = &"Bite" if is_shut else &"Wide" if reach > 0.35 else &"Open"
	elif feast > 0.0:
		mouth = &"Wide" if sin(_time * 5.2 + i * 2.3) > 0.55 else &"Bite"
	elif fposmod(_time * 0.6 + i * 0.37, 2.0) < 0.55:
		mouth = &"Open"
	on.draw_set_transform(at.round(), tilt * looks, Vector2(looks, 1.0))
	var frame: AtlasTexture = HEADS.get_frame_texture(mouth, 0)
	on.draw_texture_rect_region((frame.atlas as CanvasTexture).diffuse_texture, Rect2(-HEAD_FOOT, frame.region.size), frame.region, fade)
	var open := clampf((opened - i) * 4.0, 0.0, 1.0) * (1.0 - lids)
	if fposmod(_time + i * 0.73, 3.4) < 0.08:
		open = 0.0
	if open > 0.0:
		on.draw_texture_rect(_shine, Rect2(EYE - Vector2(20, 16), Vector2(40, 32)), false, Color(1.0, 0.55, 0.12, 0.42 * open))
		on.draw_colored_polygon(PackedVector2Array([EYE + Vector2(-4, 0), EYE + Vector2(0, -2.4 * open), EYE + Vector2(5, 1), EYE + Vector2(0, 2.0 * open)]), Color(1.0, 0.8, 0.3))
		on.draw_rect(Rect2(EYE + Vector2(0, -2), Vector2(1, 4)), Color(0.25, 0.04, 0.02))
	on.draw_set_transform(Vector2.ZERO)
