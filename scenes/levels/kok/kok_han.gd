class_name KokHan
extends Node2D
## Kökün dibindeki zincirli han (docs/hikaye_son.md, Bölüm 6). Zincirinde altı düğüm durur: beş tanık ve and.
## Bulunan çözülmüş, eksik olan kızıldır. Kızıla dokunan ruha han o konudan kaçar; altısı da tamsa zincir çözülür
## ve han ilk kez kendi ağzıyla söyler.

signal spoke(line: String)
signal freed

@export var red := Color(0.95, 0.3, 0.18)
@export var pale := Color(0.6, 0.85, 1.0)
@export var dormant_alpha := 0.35
@export var arc_radius := Vector2(46, 40) ## Düğümlerin hanın çevresindeki yayı
@export_multiline var confession := "Ben verdim."

var is_free := false

var _time := 0.0
var _is_seen := false
var _loose := 0.0 ## Çözülünce zincirin düşüşü, 0–1
var _ghost := AnimatedSprite2D.new()


func _ready() -> void:
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://scenes/bosses/erlik/silhouette.gdshader")
	_ghost.material = paint
	_ghost.sprite_frames = preload("res://assets/sprites/kara_golge_frames.tres")
	_ghost.centered = false
	_ghost.offset = Vector2(-48, -76)
	add_child(_ghost)
	_ghost.play(&"Stunned")
	for i in Taniklar.LIST.size():
		var knot := KokDugumu.new()
		knot.name = "Dugum%d" % (i + 1)
		knot.han = self
		knot.witness = i
		var turn := lerpf(PI, TAU, i / float(Taniklar.LIST.size() - 1))
		knot.position = Vector2(cos(turn) * arc_radius.x, -22 + sin(turn) * arc_radius.y)
		add_child(knot)


func _process(delta: float) -> void:
	_time += delta
	if is_free:
		_loose = minf(_loose + delta / 0.9, 1.0)
	queue_redraw()


func show_spirit(active: bool) -> void:
	_is_seen = active


## Ruh bir düğüme dokundu.
func touch(witness: int) -> void:
	if is_free:
		return
	if not Taniklar.is_complete():
		AudioManager.play_at(&"seal_tie", global_position)
		GameFeel.shake(1.0)
		spoke.emit(Taniklar.LIST[witness].han)
		return
	is_free = true
	AudioManager.play_at(&"seal_untie", global_position)
	GameFeel.shake(3.0)
	GameFeel.spawn_particles(get_parent(), global_position + Vector2(0, -24), 1, pale, 18)
	_ghost.play(&"Idle")
	spoke.emit(confession)
	freed.emit()


func _draw() -> void:
	var alpha := 1.0 if _is_seen or is_free else dormant_alpha
	_ghost.modulate = GameFeel.unlit_color(Color(0.12, 0.34, 0.9, 0.5 * alpha + 0.2))
	if _loose >= 1.0:
		return
	var last := Vector2(-arc_radius.x, 0)
	for i in Taniklar.LIST.size() + 1: # Halkalar düğümden düğüme, iki ucu yerde
		var next := Vector2(arc_radius.x, 0)
		if i < Taniklar.LIST.size():
			next = (get_node("Dugum%d" % (i + 1)) as Node2D).position
		for link in 4:
			var at := last.lerp(next, link / 4.0) + Vector2(sin(_time * 1.6 + i + link), 0)
			at.y = lerpf(at.y, 0.0, _loose * _loose)
			draw_arc(at, 2.6, 0.0, TAU, 8, Color(red.darkened(0.35), alpha * (1.0 - _loose)), 1.0)
		last = next
	if is_free:
		return
	for i in Taniklar.LIST.size():
		var at: Vector2 = (get_node("Dugum%d" % (i + 1)) as Node2D).position
		if Taniklar.is_found(i): # Çözülmüş: ucu açık, soluk
			draw_arc(at, 5.0, 0.6, TAU - 0.6, 12, Color(pale, alpha * 0.8), 1.0)
		else:
			var beat := 0.75 + 0.25 * sin(_time * 4.0 + i)
			draw_circle(at, 5.5 * beat, Color(red, alpha * 0.4))
			draw_arc(at, 5.0, 0.0, TAU, 12, Color(red, alpha), 2.0)
			draw_line(at + Vector2(-3, -3), at + Vector2(3, 3), Color(red, alpha), 1.5)
			draw_line(at + Vector2(3, -3), at + Vector2(-3, 3), Color(red, alpha), 1.5)
