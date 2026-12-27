class_name KuyuDerinligi
extends Node2D
## Dönen canların kuyusunun derinliği (OT-166): duvarın yırtığından görünen uzak kuyu, içinde ağır ağır yükselen soluk canlar.
## Uzak katmanlar kameradan geri kalır. Albastı yaşarken canlar soğuk ve durgundur, ölünce ısınıp yükselir.
## Çıkıntıların kenarında bekleyen can, sıradaki basamağı gösterir. Düğüm kuyunun sol üst köşesidir.

const DEEP := Color("0b0e1e")
const FAR := [Color("1c2140"), Color("2b3054")] ## Uzak ve orta halka
const COLD := Color(0.42, 0.55, 0.8)
const WARM := Color(1.0, 0.68, 0.36)

@export var size := Vector2(192, 896)
@export var ledges: PackedVector3Array ## Çıkıntılar: sol x, sağ x, üst y (yerel)

var _time := 0.0

@onready var lives: Node2D = $Lives
@onready var near: Node2D = $Near


func _ready() -> void:
	lives.draw.connect(_draw_lives)
	near.draw.connect(_draw_ledges)


func _physics_process(delta: float) -> void:
	_time += delta
	var camera := get_viewport().get_camera_2d()
	if camera == null or absf(camera.global_position.x - global_position.x - size.x * 0.5) > 420.0:
		return
	queue_redraw()
	lives.queue_redraw()
	near.queue_redraw()


## Katmanın kameradan geri kalması, px
func _lag(depth: float) -> float:
	var camera := get_viewport().get_camera_2d()
	return 0.0 if camera == null else (camera.get_screen_center_position().y - global_position.y) * depth


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), DEEP)
	for layer in 2:
		var depth := 0.55 - layer * 0.25
		var step := 74.0 + layer * 34.0
		var inset := 62.0 - layer * 20.0
		var lag := fposmod(_lag(depth), step)
		for i in int(size.y / step) + 2:
			var y := i * step + lag - step
			for side in 2: # Halka halka daralan duvar
				var bulge := 8.0 * sin(i * 2.1 + side + layer)
				var width := inset + bulge
				var box := Rect2(0.0 if side == 0 else size.x - width, y, width, step * 0.62).intersection(Rect2(Vector2.ZERO, size))
				if box.has_area():
					draw_rect(box, FAR[layer])
					draw_rect(Rect2(box.position, Vector2(box.size.x, 1)), FAR[layer].lightened(0.14))
			var arch := Rect2(inset, y + step * 0.5, size.x - inset * 2.0, 2.0).intersection(Rect2(Vector2.ZERO, size))
			if arch.has_area(): # Karşı duvarın kemeri
				draw_rect(arch, FAR[layer].lightened(0.06))


func _draw_lives() -> void:
	var is_free := AlbastiIzi.is_gone()
	for i in 14: # Dipten vuran ışık
		var half := 36.0 - i * 2.4
		lives.draw_rect(Rect2(size.x * 0.5 - half, 0, half * 2.0, size.y), Color(WARM if is_free else COLD, 0.018))
	for i in 46:
		var depth := 0.15 + fposmod(i * 0.618, 1.0) * 0.5 # Büyük olan uzakta: geri kalır, küçük ve soluktur
		var speed := (10.0 + 16.0 * (1.0 - depth)) if is_free else 1.5
		var y := fposmod(i * 173.0 - _time * speed + _lag(depth), size.y)
		var x := 58.0 + fposmod(i * 61.7, 76.0) + sin(_time * 0.5 + i * 1.7) * (5.0 - depth * 5.0)
		var beat := 0.72 + 0.28 * sin(_time * 2.1 + i * 2.3)
		var color := WARM.lerp(COLD, 0.25 + depth * 0.4) if is_free else COLD
		var shine := (1.9 - depth * 1.9) * beat * (1.0 if is_free else 0.4)
		var big := 2.0 if depth < 0.32 else 1.0
		lives.draw_circle(Vector2(x, y), big * 3.6, Color(color, shine * 0.2))
		lives.draw_rect(Rect2(x - big * 0.5, y - big * 0.5, big, big * 1.6), Color(color, shine))
		if is_free:
			lives.draw_rect(Rect2(x, y + big * 2.0, 1, 4.0 * big), Color(color, shine * 0.3))


## Çıkıntının kenarındaki bekleyen canlar ve ışıyan kıyısı.
func _draw_ledges() -> void:
	if not AlbastiIzi.is_gone():
		return
	for i in ledges.size():
		var ledge := ledges[i]
		var is_left := ledge.x < size.x * 0.5
		var edge := ledge.y - 5.0 if is_left else ledge.x + 5.0
		var beat := 0.75 + 0.25 * sin(_time * 2.4 + i)
		near.draw_rect(Rect2(ledge.x, ledge.z, ledge.y - ledge.x, 1), Color(WARM, 0.55 * beat))
		near.draw_circle(Vector2(edge, ledge.z - 4.0), 13.0, Color(WARM, 0.09 * beat))
		near.draw_circle(Vector2(edge, ledge.z - 4.0), 6.0, Color(WARM, 0.2 * beat))
		near.draw_rect(Rect2(edge - 1.5, ledge.z - 6.0, 3, 4), Color(1.0, 0.86, 0.58, 0.95 * beat))
		near.draw_rect(Rect2(edge - 0.5, ledge.z - 9.0 - beat, 1, 3), Color(WARM, 0.8 * beat))
