class_name DerinKaralti
extends Node2D
## Yelbegen'in ormanın derinindeki karaltısı (OT-207): kendisi görünmez. Yedi çift göz bir bir açılır, üç boyun karanlıktan
## uzanıp Ulu Arçura'yı kapar, sonra ağaçların ardında başlar iner kalkar. Değerleri YelbegenArena oynatır.
## Düğümün yeri bedenin ayağıdır; çamların ardında, arka planın önünde durur.

const HEADS := preload("res://assets/sprites/kesik_bas_frames.tres")
const SPOTS: Array[Vector2] = [Vector2(4, -170), Vector2(-46, -158), Vector2(54, -154), Vector2(-88, -134), Vector2(94, -128), Vector2(-28, -124), Vector2(34, -120)]
const HUNTERS: Array[int] = [5, 0, 6] ## Uzanan başlar
const BITES: Array[Vector2] = [Vector2(-16, -26), Vector2(6, -54), Vector2(24, -14)] ## Isırılan yerler, `prey` noktasına göre
const INK := Color(0.012, 0.022, 0.035)
const HIDE := Color(0.07, 0.1, 0.125)
const SCUTE := Color(0.13, 0.18, 0.21)

var shroud := 0.0 ## Arkadaki orman bu kadar kararır
var rise := 0.0 ## Boyunlar kalkar
var opened := 0.0 ## Açık göz çifti
var lids := 0.0 ## Hepsi birden kapanır
var reach := 0.0 ## Üç boyun ava uzanır
var is_shut := false ## Çeneler kapalı
var prey := Vector2.ZERO ## Avın yeri, düğüme göre
var feast := 0.0 ## Başlar iner kalkar
var is_near := false ## Uzanan boyunlar öne geçti (avın üstünde)

var _time := 0.0
var _front := Node2D.new()
var _dark := _spot([1.0, 0.85, 0.0])
var _shine := _spot([1.0, 0.22, 0.0])


func _ready() -> void:
	z_index = -5
	light_mask = 0
	_front.light_mask = 0
	_front.z_as_relative = false
	_front.z_index = 2
	_front.draw.connect(_draw_front)
	add_child(_front)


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
	_front.queue_redraw()


func _draw() -> void:
	draw_texture_rect(_dark, Rect2(-330, -330, 660, 440), false, Color(0.0, 0.012, 0.025, 0.94 * shroud))
	for i in SPOTS.size():
		if not (is_near and i in HUNTERS):
			_neck(self, i)


func _draw_front() -> void:
	if is_near:
		for i in HUNTERS:
			_neck(_front, i)


func _tip(i: int) -> Vector2:
	var rest := SPOTS[i] + Vector2(sin(_time * 0.9 + i) * 3.0, sin(_time * 1.3 + i * 2.0) * 2.0 + (1.0 - rise) * 70.0)
	if feast > 0.0: # Sırayla dalıp koparır, kalkıp yutar
		rest.y += feast * 66.0 * pow(maxf(sin(_time * 5.2 + i * 2.3), 0.0), 1.6)
		rest.x *= 1.0 - 0.45 * feast
	var hunter := HUNTERS.find(i)
	return rest if hunter < 0 else rest.lerp(prey + BITES[hunter], reach)


func _neck(on: CanvasItem, i: int) -> void:
	if rise <= 0.01:
		return
	var body := Vector2(4, -34)
	var tip := _tip(i)
	var is_hunting := reach > 0.05 and i in HUNTERS
	var bend := Vector2(lerpf(body.x, tip.x, 0.5) + signf(SPOTS[i].x + 1.0) * 26.0, minf(tip.y, body.y) - (46.0 if is_hunting else -34.0))
	var points := PackedVector2Array()
	for k in 19:
		var t := k / 18.0
		points.append(body.lerp(bend, t).lerp(bend.lerp(tip, t), t))
	var ink := Color(INK, rise)
	on.draw_polyline(points, ink, 17.0)
	on.draw_polyline(points, Color(HIDE, rise), 12.0)
	for k in range(2, 18, 2): # Sırtındaki pullar
		var side := (points[k + 1] - points[k]).normalized().orthogonal()
		on.draw_line(points[k] - side * 6.0, points[k] - side * 1.0, Color(SCUTE, rise), 1.0)
	var along := points[18] - points[15]
	var looks := 1.0 if along.x >= 0.0 else -1.0
	if not is_hunting:
		looks = -1.0
		along = Vector2(-1.0, 0.25)
	_head(on, tip, looks, clampf(Vector2(absf(along.x), along.y).angle(), -0.9, 1.1), is_hunting and not is_shut, i)


func _head(on: CanvasItem, at: Vector2, looks: float, tilt: float, is_open: bool, i: int) -> void:
	var frame: AtlasTexture = HEADS.get_frame_texture(&"Open" if is_open else &"Idle", 1 if is_open else 0)
	var size := frame.region.size
	on.draw_set_transform(at.round(), tilt * looks, Vector2(looks, 1.0))
	# Çizimin kesik boynu dışarıda kalır: baş, karaltının boynuna oturur
	var part := Rect2(frame.region.position + Vector2(size.x * 0.4, 0), Vector2(size.x * 0.6, size.y))
	on.draw_texture_rect_region(frame.atlas, Rect2(Vector2(-6, -size.y * 0.5), part.size), part, Color(0.2, 0.26, 0.32, rise))
	var open := clampf((opened - i) * 4.0, 0.0, 1.0) * (1.0 - lids)
	if fposmod(_time + i * 0.73, 3.4) < 0.08:
		open = 0.0
	if open > 0.0:
		var eye := Vector2(size.x * 0.17, -size.y * 0.18)
		on.draw_texture_rect(_shine, Rect2(eye - Vector2(18, 14), Vector2(36, 28)), false, Color(1.0, 0.58, 0.12, 0.6 * open))
		on.draw_rect(Rect2((eye - Vector2(3, 1)).round(), Vector2(6, 1.0 + roundf(open))), Color(1.0, 0.84, 0.36))
		on.draw_rect(Rect2((eye - Vector2(0, 1)).round(), Vector2(1, 1.0 + roundf(open))), Color(0.3, 0.05, 0.02))
	on.draw_set_transform(Vector2.ZERO)
