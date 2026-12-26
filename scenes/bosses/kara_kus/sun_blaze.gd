class_name SunBlaze
extends Node2D
## Kara Kuş'un sağ kanadı: ana güneşi yuvaya açar. Önce gök ağarır, bulutların gölgesi yerde belirir; sonra gölgesiz
## her yer yanar. Gölgeler yanarken ağır ağır kayar, alp de onlarla yürür. Güneş dalındaki (`SunZone`) dersin sınavıdır.

signal finished

@export var warn_time := 1.5
@export var burn_time := 2.6
@export var shade_half := 34.0
@export var damage := 8.0
@export var tick := 0.4
@export var drift := 26.0 ## Gölgelerin kayma hızı, px/sn
@export var height := 230.0
@export var light := Color(1.0, 0.5, 0.12)

var shades: Array[float] = [] ## Gölgelerin dünya x'i; düğümün yeri zemindir

var _drifts: Array[float] = []
var _bounds := Vector2.ZERO
var _elapsed := 0.0
var _tick_left := 0.0
var _cover := Node2D.new() ## Gölgeler ışığın üstüne değil, önüne çizilir


## Biri alp'in bir yanında, öbürü ötesinde iki gölge; ikisi de koşarak yetişilir uzaklıktadır.
func begin(target_x: float, left: float, right: float) -> void:
	warn_time = GameManager.warn_time(warn_time)
	_bounds = Vector2(left + shade_half, right - shade_half)
	var side := 1.0 if randf() < 0.5 else -1.0
	for offset: float in [side * randf_range(90.0, 150.0), -side * randf_range(190.0, 250.0)]:
		var x := clampf(target_x + offset, _bounds.x, _bounds.y)
		shades.append(x)
		_drifts.append(drift * (1.0 if randf() < 0.5 else -1.0))
	z_index = 5
	var unlit := CanvasItemMaterial.new() # Tutulmanın karanlığı alevi söndürmez
	unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_cover.material = unlit
	_cover.draw.connect(_draw_shades)
	add_child(_cover)
	var burning := unlit.duplicate() as CanvasItemMaterial
	burning.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = burning


func is_burning() -> bool:
	return _elapsed >= warn_time and _elapsed < warn_time + burn_time


func is_shaded(x: float) -> bool:
	return shades.any(func(shade: float) -> bool: return absf(x - shade) <= shade_half)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_elapsed += delta
	queue_redraw()
	_cover.queue_redraw()
	if _elapsed >= warn_time + burn_time + 0.4:
		finished.emit()
		queue_free()
		return
	if not is_burning():
		return
	for i in shades.size():
		var next := shades[i] + _drifts[i] * delta
		if next < _bounds.x or next > _bounds.y:
			_drifts[i] = -_drifts[i]
		shades[i] = clampf(next, _bounds.x, _bounds.y)
	var player: Player = get_tree().get_first_node_in_group(&"player")
	_tick_left -= delta
	if player == null or player.is_dead() or is_shaded(player.global_position.x) or _tick_left > 0.0:
		return
	_tick_left = tick
	player.wound(damage)
	player.visual.pulse(light, 0.9)
	GameFeel.spawn_particles(get_parent(), player.global_position + Vector2(0, -24), -player.facing, light, 5)
	AudioManager.play_at(&"broth_sizzle", player.global_position)
	if player.health.is_empty():
		player.die()


func _draw() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var warn := clampf(_elapsed / warn_time, 0.0, 1.0)
	var fade := clampf((warn_time + burn_time + 0.4 - _elapsed) / 0.4, 0.0, 1.0)
	var power := (0.1 * warn if not is_burning() and _elapsed < warn_time else 0.6 + 0.07 * sin(_elapsed * 21.0)) * fade
	var edges: Array[float] = shades.duplicate()
	edges.sort()
	var from := view.position.x - 20.0
	for x: float in edges + ([view.end.x + 20.0 + shade_half] as Array[float]):
		var to := x - shade_half
		if to > from:
			_light_slab(from, to, power)
		from = maxf(from, x + shade_half)


func _draw_shades() -> void:
	var amount := clampf(_elapsed / warn_time, 0.0, 1.0) * clampf((warn_time + burn_time + 0.4 - _elapsed) / 0.4, 0.0, 1.0)
	for x in shades:
		_draw_shade(x - global_position.x, amount)


func _light_slab(from: float, to: float, power: float) -> void:
	var a := from - global_position.x
	var b := to - global_position.x
	draw_polygon(PackedVector2Array([Vector2(a, -height), Vector2(b, -height), Vector2(b, 0), Vector2(a, 0)]),
			PackedColorArray([Color(light, power * 0.35), Color(light, power * 0.35), Color(light, power), Color(light, power)]))
	draw_rect(Rect2(a, -2, b - a, 4), Color(1.0, 0.66, 0.2, minf(power * 1.9, 1.0)))
	if is_burning():
		for i in int((b - a) / 14.0): # Zeminden kalkan alevcikler
			var x := a + i * 14.0 + 4.0 * sin(_elapsed * 5.0 + i)
			var tall := 7.0 + 6.0 * absf(sin(_elapsed * 9.0 + i * 1.7))
			draw_polygon(PackedVector2Array([Vector2(x - 3, 0), Vector2(x + 3, 0), Vector2(x + sin(_elapsed * 7.0 + i) * 3.0, -tall)]),
					PackedColorArray([Color(1.0, 0.55, 0.15, 0.8), Color(1.0, 0.55, 0.15, 0.8), Color(1.0, 0.95, 0.6, 0.2)]))


## Gölge: tepede küçük bir bulut, altında serin mavi sütun.
func _draw_shade(x: float, amount: float) -> void:
	_cover.draw_polygon(PackedVector2Array([Vector2(x - shade_half, -height + 84.0), Vector2(x + shade_half, -height + 84.0), Vector2(x + shade_half, 0), Vector2(x - shade_half, 0)]),
			PackedColorArray([Color(0.1, 0.14, 0.3, 0.5 * amount), Color(0.1, 0.14, 0.3, 0.5 * amount), Color(0.1, 0.14, 0.3, 0.22 * amount), Color(0.1, 0.14, 0.3, 0.22 * amount)]))
	_cover.draw_rect(Rect2(x - shade_half, -2, shade_half * 2.0, 4), Color(0.6, 0.8, 1.0, 0.9 * amount))
	for i in 7:
		var puff := Vector2(x + (i - 3) * 11.0, -height + 82.0 - 7.0 * sin(i / 6.0 * PI))
		_cover.draw_circle(puff, 11.0 + i % 3 * 2.0, Color(0.16, 0.18, 0.34, 0.95 * amount))
	for i in 7:
		_cover.draw_circle(Vector2(x + (i - 3) * 11.0 + 1.0, -height + 77.0 - 7.0 * sin(i / 6.0 * PI)), 7.0, Color(0.62, 0.66, 0.86, 0.9 * amount))
