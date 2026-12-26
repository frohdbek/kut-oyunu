class_name AyGolu
extends Node2D
## Ay gölü: üstündeki dalların (`GolDali`) yansısını, ayı ve ayın yolunu suya çizer. Yelbegen ayı ısırdıkça
## ay kararır, yansılar söner; oyuncu bir sonraki dalı görmek için bekler. Dev ölünce ay bütün kalır.
## Düğümün yeri suyun ortası, kıyının hizasıdır; suyun kendisi `BlackWater`.

const SURFACE := 7.0
const MOON_ON_SKY := Vector2(120, 62) ## Göğün resmindeki ay, ekran pikseli
const MOON_SIZE := 16.0
const MOON_DEPTH := 50.0 ## Ayın sudaki yeri, px

@export var size := Vector2(288, 120)
@export var bright_time := 7.0 ## Ayın açık kaldığı süre, sn
@export var dark_time := 2.6
@export var bite_time := 0.9 ## Isırığın gelişi ve gidişi, sn
@export var phase := 0.0 ## sn
@export var look_down := 34.0 ## Göl kıyısında kamera bu kadar aşağı bakar, px; dala çıkan alp'i izlemez, su hep görünür
@export var arena: BossArena ## Yenilince ay bütün kalır
@export var silver := Color(0.78, 0.92, 0.88)

var light := 1.0 ## Ayın açıklığı, 0–1
var _time := 0.0
var _is_inside := false
var _was_biting := false
var _sky: Node2D


func _ready() -> void:
	add_to_group(&"ay_golu")
	_time = phase
	var layer := CanvasLayer.new()
	layer.layer = -9
	add_child(layer)
	_sky = Node2D.new()
	layer.add_child(_sky)
	_sky.draw.connect(_draw_sky)


func is_whole() -> bool:
	return arena != null and arena.is_defeated()


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var at := to_local(player.global_position)
	var was_inside := _is_inside
	_is_inside = absf(at.x) < size.x * 0.5 + 90.0 and at.y < 60.0 and at.y > -260.0
	if _is_inside != was_inside:
		_let_go(player)
	if _is_inside and not player.is_spirit_out():
		player.camera_rest = Player.CAMERA_REST + Vector2(0, look_down + clampf(-at.y, 0.0, 110.0))
		player.camera.position = player.camera.position.lerp(player.camera_rest, 1.0 - exp(-7.0 * delta))
	_time += delta # Göller aynı aya bakar: saat uzaktakinde de yürür
	var bite := 0.0 if is_whole() else _bite()
	light = 1.0 - bite
	if not _is_inside and absf(at.x) > size.x * 0.5 + 420.0:
		return
	if bite > 0.0 and not _was_biting and _leads():
		AudioManager.play(&"ay_isirik")
	elif bite < 0.5 and _was_biting and bite > 0.0 and _leads() and _phase_time() > bright_time + bite_time + dark_time and _phase_time() - delta <= bright_time + bite_time + dark_time + bite_time * 0.5:
		AudioManager.play(&"ay_donus")
		_was_biting = false
	_was_biting = bite > 0.0
	for bough: GolDali in get_tree().get_nodes_in_group(&"gol_dali"):
		if _covers(bough):
			bough.is_clear = is_whole()
	_sky.visible = _leads()
	_sky.queue_redraw()
	queue_redraw()


func _phase_time() -> float:
	return fposmod(_time, bright_time + dark_time + bite_time * 2.0)


func _bite() -> float:
	var now := _phase_time() - bright_time
	if now < 0.0:
		return 0.0
	return smoothstep(0.0, 1.0, minf(now / bite_time, (dark_time + bite_time * 2.0 - now) / bite_time))


# Kıyıda iki göl birden alp'i görür: sesi ve göğü yalnızca ilki yürütür.
func _leads() -> bool:
	for lake: AyGolu in get_tree().get_nodes_in_group(&"ay_golu"):
		if lake._is_inside:
			return lake == self
	return false


func _covers(bough: Node2D) -> bool:
	return absf(to_local(bough.global_position).x) < size.x * 0.5 + 16.0


# Gölden çıkınca kamera olağan yerine döner.
func _let_go(player: Player) -> void:
	if _is_inside or get_tree().get_nodes_in_group(&"ay_golu").any(func(lake: AyGolu) -> bool: return lake._is_inside):
		return
	player.camera_rest = Player.CAMERA_REST
	if not player.is_spirit_out():
		create_tween().set_trans(Tween.TRANS_SINE).tween_property(player.camera, "position", player.camera_rest, 0.8)


func _draw_sky() -> void:
	if light < 1.0:
		_shade(_sky, MOON_ON_SKY, MOON_SIZE + 1.0, Color(0.03, 0.055, 0.075))


# Isırık sağdan gelir: kenarı yedi dişli.
func _shade(canvas: CanvasItem, moon: Vector2, radius: float, tint: Color) -> void:
	var reach := (1.0 - light) * radius * 2.15
	for y in range(-int(radius), int(radius) + 1):
		var half := sqrt(maxf(radius * radius - y * y, 0.0))
		var tooth := absf(fposmod(y / radius * 3.5, 1.0) - 0.5) * 9.0
		var from := maxf(radius - reach + tooth + absf(y) * 0.18, -half)
		if from < half:
			canvas.draw_rect(Rect2(moon.x + from, moon.y + y, half - from + 1.0, 1), tint)


func _draw() -> void:
	var left := -size.x * 0.5
	var glow := 0.12 + 0.88 * light
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		var moon := Vector2(to_local(camera.get_screen_center_position()).x - 240.0 + MOON_ON_SKY.x, SURFACE + MOON_DEPTH)
		_draw_moon(moon, left, glow)
	for bough: GolDali in get_tree().get_nodes_in_group(&"gol_dali"):
		if _covers(bough):
			_draw_mirror(bough, glow)
	for knot: GolDugumu in get_tree().get_nodes_in_group(&"gol_dugumu"):
		if _covers(knot) and not knot.is_untied:
			_draw_knot(knot)


func _draw_moon(moon: Vector2, left: float, glow: float) -> void:
	for y in range(-14, 15): # Dalganın yırttığı ay
		var half := sqrt(196.0 - y * y)
		var sway := sin(y * 0.55 + _time * 2.2) * 2.2
		var from := clampf(moon.x - half + sway, left, -left)
		var to := clampf(moon.x + half + sway, left, -left)
		if to > from and (y + int(_time * 3.0)) % 5 != 0:
			draw_rect(Rect2(from, moon.y + y, to - from, 1), Color(silver, 0.62 * glow))
	if light < 1.0 and absf(moon.x) < -left - 16.0:
		_shade(self, moon, 15.0, Color(0.015, 0.035, 0.06, 0.95))
	for i in 16: # Ayın suya düşen yolu
		var y := SURFACE + 5.0 + i * 3.6
		var half := (4.0 + i * 0.5) * (0.6 + 0.4 * sin(_time * 2.6 + i * 1.9))
		var x := moon.x + sin(_time * 1.3 + i * 0.8) * 3.0
		if absf(x) + half < -left:
			draw_rect(Rect2(x - half, y, half * 2.0, 1), Color(silver, 0.4 * glow))


# Düğümün aynası: mavi ışıldar, sönüp yanar.
func _draw_knot(knot: GolDugumu) -> void:
	var image := (knot.get_node("Visual/Sprite") as Sprite2D).texture
	var frame := image.get_size()
	var at := to_local(knot.global_position)
	var y := SURFACE * 2.0 - at.y
	var pulse := 0.75 + 0.25 * sin(_time * 3.0)
	for ring in 3:
		draw_circle(Vector2(at.x, y), 9.0 + ring * 6.0, Color(0.3, 0.7, 1.0, 0.13 * light * pulse))
	for row in int(frame.y):
		var sway := roundf(sin((y - row) * 0.4 + _time * 2.0) * 1.3)
		draw_texture_rect_region(image, Rect2(at.x - frame.x * 0.5 + sway, y + frame.y * 0.5 - row, frame.x, 1), Rect2(0, row, frame.x, 1), Color(1.7, 2.1, 2.4, light * pulse))


# Dalın aynası: satır satır ters çizilir, dalgayla kıpırdar.
func _draw_mirror(bough: GolDali, glow: float) -> void:
	var image := bough.sprite.texture
	var frame := image.get_size()
	var at := to_local(bough.global_position) + bough.sprite.offset
	for row in int(frame.y):
		var y := SURFACE * 2.0 - (at.y + row)
		if y < SURFACE + 2.0:
			continue
		var sway := roundf(sin(y * 0.32 + _time * 2.0) * (0.8 + y * 0.012))
		draw_texture_rect_region(image, Rect2(at.x + sway, y, frame.x, 1), Rect2(0, row, frame.x, 1), Color(1.35, 1.95, 2.0, 0.92 * light * glow))
	draw_rect(Rect2(at.x + 6.0 + sin(_time * 2.0) * 1.5, SURFACE * 2.0 - at.y - 5.0, frame.x - 12.0, 1), Color(silver, 0.85 * light))
