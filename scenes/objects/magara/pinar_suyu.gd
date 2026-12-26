class_name PinarSuyu
extends BlackWater
## Peri pınarı: çobanın kepeneğiyle bağlanmış kaynak. Su soluk alır gibi kabarır, çekilir; salları (`Sal`) taşır.
## Kepeneğin dört ucu bağlıdır: `knots` düğüm (`PinarDugumu`, bound = bu düğüm) çözülünce kepenek düşer, su `full` yüksekliğine çıkıp orada kalır.
## Düğümün yeri suyun ortası ve en yüksek hâlidir. Düşen, son bastığı yere ya da sala atılır.

@export var bottom := 210.0 ## Havuzun dibi düğümün bu kadar altında, px
@export var low := 112.0 ## Çekilmiş su bu kadar aşağıda, px
@export var full := -96.0 ## Bağ çözülünce suyun yeri, px
@export var low_time := 3.4
@export var high_time := 3.0
@export var move_time := 3.0 ## Kabarma ve çekilme, sn
@export var settle_time := 4.0
@export var knots := 4
@export var cloak: Node2D ## Kepenek

var level_y := 0.0 ## Suyun düğümün doğduğu yere göre yeri, px
var is_low := false
var is_free := false
var turns := 0 ## Kaç kez çekildi: sallar yanını bununla seçer

var _home_y := 0.0
var _clock := 0.0
var _stage := 0 ## 0 yüksek, 1 çekilir, 2 alçak, 3 kabarır
var _opened := 0


func _ready() -> void:
	add_to_group(&"pinar")
	_home_y = global_position.y
	_stage = 2
	turns = 1
	_place(low)


func surface_y() -> float:
	return global_position.y + SURFACE


func _physics_process(delta: float) -> void:
	_time += delta
	for i in range(_ripples.size() - 1, -1, -1):
		_ripples[i].y += delta
		if _ripples[i].y > 1.4:
			_ripples.remove_at(i)
	if not is_free:
		_breathe(delta)
	queue_redraw()
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or player.is_dead():
		return
	var at := to_local(player.global_position)
	if player.is_on_floor() and at.y < SWALLOW - 8.0 and absf(at.x) < size.x * 0.5 + SHORE_REACH and at.y > -260.0:
		if not get_tree().get_nodes_in_group(&"sallar").any(func(raft: Sal) -> bool: return raft.is_ridden()):
			_shore = player.global_position
	if absf(at.x) < size.x * 0.5 and at.y > SWALLOW and at.y < size.y + 40.0 and _shore != Vector2.INF:
		_swallow(player, at.x)


func _breathe(delta: float) -> void:
	_clock += delta
	var length: float = [high_time, move_time, low_time, move_time][_stage]
	var part := clampf(_clock / length, 0.0, 1.0)
	match _stage:
		1: _place(lerpf(0.0, low, smoothstep(0.0, 1.0, part)))
		3: _place(lerpf(low, 0.0, smoothstep(0.0, 1.0, part)))
	is_low = _stage == 2
	if part < 1.0:
		return
	_clock = 0.0
	_stage = (_stage + 1) % 4
	if _stage == 2:
		turns += 1
	if _is_heard() and _stage % 2 == 1:
		AudioManager.play_at(&"pinar_cekil" if _stage == 1 else &"pinar_yuksel", Vector2(global_position.x, surface_y()))


func _is_heard() -> bool:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	return player != null and player.global_position.distance_to(Vector2(global_position.x, _home_y)) < size.x * 0.5 + 300.0


func _place(y: float) -> void:
	level_y = y
	global_position.y = _home_y + y
	size.y = bottom - y


## Bir düğüm çözüldü.
func open(instant := false) -> void:
	_opened += 1
	if _opened < knots:
		if cloak != null: # Her çözülen uçta başka yana sarkar
			var lean := (-0.05 if _opened % 2 else 0.05) * _opened
			if instant:
				cloak.rotation = lean
			else:
				create_tween().set_trans(Tween.TRANS_BACK).tween_property(cloak, "rotation", lean, 0.8)
				AudioManager.play_at(&"straw_burst", cloak.global_position)
		return
	is_free = true
	if cloak != null: # Yolu kesen keçe kalkar
		cloak.get_node("Cloth").queue_free()
	is_low = false
	if instant:
		_place(full)
		if cloak != null:
			cloak.hide()
		return
	AudioManager.play_at(&"pinar_bosal", Vector2(global_position.x, _home_y))
	GameFeel.shake(5.0)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	if cloak != null:
		tween.tween_property(cloak, "position:y", cloak.position.y + 150.0, 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tween.parallel().tween_property(cloak, "rotation", 0.7, 1.3)
		tween.parallel().tween_property(cloak, "modulate:a", 0.0, 0.5).set_delay(0.8)
	tween.parallel().tween_method(_place, level_y, full, settle_time).set_trans(Tween.TRANS_SINE)


# Son basılan yer su altında kaldıysa en yakın sal.
func _landing(from: Vector2) -> Vector2:
	var best := _shore
	if best.y > surface_y() + 4.0:
		best = Vector2.INF
	for raft: Sal in get_tree().get_nodes_in_group(&"sallar"):
		if best == Vector2.INF or is_free and raft.global_position.distance_to(from) < best.distance_to(from):
			best = raft.global_position
	return best


# Kaynağın ağzından taşan iplikler; çözülünce gür akar.
func _draw() -> void:
	super()
	if cloak == null:
		return
	_draw_ropes()
	var from := to_local(cloak.get_parent().to_global(cloak.position)) if not is_free else Vector2(to_local(cloak.global_position).x, -level_y - 60.0)
	var top := from.y + (118.0 if not is_free else 0.0)
	for i in 7 if not is_free else 16:
		var x := from.x - 34.0 + i * (11.0 if not is_free else 4.6)
		for y in range(int(top), int(SURFACE) + 2, 3):
			if fposmod(y * 0.9 - _time * 130.0 + i * 31.0, 46.0) < (17.0 if not is_free else 34.0):
				draw_rect(Rect2(x + roundf(sin(y * 0.09 + i)), y, 1 if not is_free else 2, 3), Color(shine, 0.4 + 0.25 * sin(_time * 5.0 + i)))


# Düğümden kepeneğin ucuna giden ip: hangi düğümün neyi tuttuğu görünür.
func _draw_ropes() -> void:
	if is_free:
		return
	for knot: Node in get_tree().get_nodes_in_group(&"pinar_dugumu"):
		if knot.is_untied:
			continue
		var from := to_local(knot.global_position)
		var to := to_local(cloak.to_global(Vector2(46.0 if knot.global_position.x > cloak.global_position.x else -46.0, 8.0 if knot.global_position.y < _home_y else 112.0)))
		var points := PackedVector2Array()
		for i in 13:
			var t := i / 12.0
			points.append(from.lerp(to, t) + Vector2(0, sin(t * PI) * from.distance_to(to) * 0.09))
		draw_polyline(points, Color("241c1a"), 3.0)
		draw_polyline(points, Color("8d7a5c"), 1.0)
