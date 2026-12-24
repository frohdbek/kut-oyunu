class_name SunZone
extends Node2D
## Güneş dalının açık yeri: gölge (`Shade`) altında olmayan alp'i ışık ısıtır, ısı dolunca durmadan yakar.
## Gölgeye girince serinler. Ruh yanmaz ama bedeni açıkta bırakılan yanar.

@export var size := Vector2(640, 128) ## Sol üst köşesi düğümün yeridir
@export var grace := 1.5 ## Açıkta yanmadan durulan süre, sn
@export var cool_time := 0.9 ## Tam ısının gölgede dağılma süresi, sn
@export var damage := 5.0
@export var tick := 0.4
@export var color := Color(1.0, 0.72, 0.25)
@export var beam_gap := 46.0 ## Huzmelerin arası, px
@export_multiline var first_words := "" ## İlk yanışta altyazı

var heat := 0.0 ## 0 serin, 1 yanıyor

var _tick_left := 0.0
var _time := 0.0
var _has_spoken := false


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	queue_redraw()
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or player.is_dead():
		heat = 0.0
		return
	if not is_exposed(player.global_position + Vector2(0, -12)):
		heat = maxf(heat - delta / cool_time, 0.0)
		return
	heat = minf(heat + delta / grace, 1.0)
	if heat < 1.0:
		if heat > 0.5:
			player.visual.pulse(color, (heat - 0.5) * 0.8)
		_tick_left = 0.0
		return
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	_tick_left = tick
	player.visual.pulse(color, 0.9)
	GameFeel.spawn_particles(get_parent(), player.global_position + Vector2(0, -24), -player.facing, color, 4)
	AudioManager.play_at(&"broth_sizzle", player.global_position)
	if not _has_spoken and not first_words.is_empty() and owner is Level:
		(owner as Level).hud.show_subtitle(first_words)
	_has_spoken = true
	player.health.take_damage(damage)
	if player.health.is_empty():
		player.die()


func is_exposed(at: Vector2) -> bool:
	if not Rect2(global_position, size).has_point(at):
		return false
	return not get_tree().get_nodes_in_group(&"shades").any(func(shade: Shade) -> bool: return shade.covers(at))


func _draw() -> void:
	if GameFeel.effects_level() == 0:
		return
	var camera := get_viewport().get_camera_2d()
	var middle := camera.get_screen_center_position().x - global_position.x if camera != null else 0.0
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i in range(maxi(int((middle - 300.0) / beam_gap), 0), mini(int((middle + 300.0) / beam_gap), int(size.x / beam_gap))): # Görünen eğik huzmeler
		var x := i * beam_gap + 8.0 * sin(i * 2.1)
		var half := 12.0 + 7.0 * sin(i * 3.7)
		var glow := 0.09 + 0.05 * sin(_time * 0.8 + i * 1.7)
		var first := points.size()
		for row in 4: # Yanları, tepesi ve dibi eriyen huzme
			var t: float = [0.0, 0.35, 0.7, 1.0][row]
			var center := Vector2(x + 28.0 - 24.0 * t, size.y * t)
			for side in 3:
				points.append(center + Vector2((side - 1) * half * lerpf(0.8, 1.25, t), 0))
				colors.append(Color(1.0, 0.86, 0.5, glow if side == 1 and row in [1, 2] else 0.0))
		for row in 3:
			for side in 2:
				var at := first + row * 3 + side
				indices.append_array([at, at + 1, at + 3, at + 1, at + 4, at + 3])
	if not indices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors)
