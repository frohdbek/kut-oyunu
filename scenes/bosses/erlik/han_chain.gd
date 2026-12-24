class_name HanChain
extends Node2D
## Hanın ruhu: Erlik'in otağında zincire vurulmuş, Erlik'e verdiğinin rehini. Ruh görür ve zinciri çözer
## (SpiritSeal gibi davranır), yalnızca savaşta. Kalıcı çözüldüğü yer kökün dibidir (KokHan). Erlik borcunu almaya döner, diz çöker. Zincir bir süre sonra yeniden bağlanır.
## Erlik ikinci forma geçerken hanın kutunu çekip üstüne giyer (`be_taken`); zincir boş kalır.

@export_multiline var line := "" ## Ruh yaklaşınca söylediği. Suçunu saklar: ne dediğini söylemez (MD-33)
@export var hear_range := 60.0
@export var forget_range := 170.0 ## Zaferden sonra bedenle de duyulur; bu kadar uzaklaşıp dönünce yineler
@export var rebind_time := 10.0
@export var dormant_alpha := 0.25
@export var color := Color(0.95, 0.35, 0.2)

var _rebind_left := 0.0
var _time := 0.0
var _is_seen := false
var _has_spoken := false ## Savaş boyunca bir kez; savaştan sonra ruhun her çıkışında
var _taker: Node2D ## Hanın kutunu çeken Erlik
var _taken_time := 0.0
var _taken := 0.0 ## 0 yerinde, 1 Erlik'in üstünde

var _ghost := AnimatedSprite2D.new() ## Diz çökmüş hanın soluk biçimi

@onready var arena: BossArena = get_parent()


func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scenes/bosses/erlik/silhouette.gdshader")
	_ghost.material = paint
	_ghost.sprite_frames = preload("res://assets/sprites/kara_golge_frames.tres")
	_ghost.centered = false
	_ghost.offset = Vector2(-48, -76)
	_ghost.flip_h = true
	add_child(_ghost)
	_ghost.play(&"Stunned")


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	_rebind_left -= delta
	if _taker != null and _taken < 1.0:
		_taken = minf(_taken + delta / _taken_time, 1.0)
	queue_redraw()
	_try_speak()


func _try_speak() -> void:
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player == null or _taker != null or line.is_empty():
		return
	if arena.is_defeated(): # Savaşta kaçırılan söz burada kaybolmaz
		var away := player.global_position.distance_to(global_position)
		if away > forget_range:
			_has_spoken = false
		elif not _has_spoken and away <= hear_range:
			_speak()
	if not _is_seen or _has_spoken:
		return
	if player.spirit.global_position.distance_to(global_position + player.spirit.chest) <= hear_range:
		_speak()


func _speak() -> void:
	_has_spoken = true
	(arena.owner as Level).hud.show_subtitle(line)


func _draw() -> void:
	_ghost.visible = _taken < 1.0
	if _taken >= 1.0:
		return
	var alpha := 1.0 if _is_seen or _taker != null else dormant_alpha
	if _taker != null:
		var goal := to_local(_taker.global_position + Vector2(0, -44))
		var slide := _taken * _taken * _taken
		for i in 12: # Zinciri ardından sürüklenir
			draw_arc(Vector2(0, -20).lerp(goal, slide * i / 12.0), 3.0, 0.0, TAU, 8, Color(color, 0.8), 1.0)
		var lift := goal + Vector2(0, 30)
		_ghost.position = Vector2.ZERO.lerp(lift, slide) + Vector2(randf_range(-1, 1), 0) * _taken * 2.0
		_ghost.scale = Vector2.ONE * lerpf(1.0, 1.9, slide) # Büyüyüp Erlik'i kaplar
		_ghost.modulate = GameFeel.unlit_color(Color(0.1, 0.36, 1.0, 0.85))
		draw_set_transform(_ghost.position)
	else:
		_ghost.position = Vector2.ZERO
		_ghost.scale = Vector2.ONE
		_ghost.modulate = GameFeel.unlit_color(Color(0.12, 0.34, 0.9, 0.5 * alpha + 0.18))
	if _rebind_left > 0.0:
		return
	# Yerden yükselen zincir halkaları
	for i in 5:
		var at := Vector2(sin(_time * 2.0 + i) * 1.5, -4 - i * 6)
		draw_arc(at, 3.0, 0.0, TAU, 8, Color(color, alpha), 1.0)


func show_spirit(active: bool) -> void:
	_is_seen = active
	if active and not arena.is_fighting:
		_has_spoken = false


func can_be_untied() -> bool:
	var boss := arena.get_node_or_null(^"Boss") as ErlikHan
	return _taker == null and _rebind_left <= 0.0 and arena.is_fighting and boss != null and boss.phase == 1 and not boss.is_collecting() and not boss.is_dead()


func untie() -> void:
	_rebind_left = rebind_time
	var player: Player = get_tree().get_first_node_in_group(&"player")
	player.tin.drain(player.rip_cost())
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake * 1.5)
	GameFeel.spawn_particles(arena, global_position + Vector2(0, -20), 1, color, 16)
	AudioManager.play_at(&"seal_untie", global_position)
	(arena.get_node(^"Boss") as ErlikHan).collect()


## Erlik hanın kutunu `duration` sürede kendine çeker.
func be_taken(by: Node2D, duration: float) -> void:
	_taker = by
	_taken_time = maxf(duration, 0.01)
	_taken = 0.0
	AudioManager.play_at(&"kut_stretch", global_position)


func reset() -> void:
	_taker = null
	_taken = 0.0
	_rebind_left = 0.0
	_has_spoken = false
