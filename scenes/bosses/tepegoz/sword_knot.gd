class_name SwordKnot
extends Node2D
## Duvardaki kılıcı tutan üç bağdan birinin düğümü (OT-144). Her bağ devin bir formunda gevşer: gözü açıkken birincisi,
## kör olunca ikincisi, diz çökünce sonuncusu. Zamanında çözülmeyen bağ sonraki formda da çözülür; oyuncu kilitlenmez.

@export var form := 1 ## Bağın gevşediği form
@export var stake := Vector2(-50, -10) ## Bağın kayadaki kazığı, düğüme göre
@export var hold := Vector2(28, 30) ## Bağın kılıcı tuttuğu yer, düğüme göre
@export var dormant_alpha := 0.35
@export var color := Color(0.6, 0.92, 1.0)
@export var thread := Color("d9a63f") ## Peri anasının altın ipliği: yüzükle aynı

var is_ready := false
var is_untied := false

var _time := 0.0
var _is_seen := false
var _fall := 0.0 ## Çözülen bağın düşüşü, 0–1

@onready var sword: KinsizKilic = get_parent()


func _physics_process(delta: float) -> void:
	_time += delta
	if is_untied:
		_fall = move_toward(_fall, 1.0, delta * 2.2)
	queue_redraw()


func _draw() -> void:
	draw_circle(stake, 3.0, Color("0a0912"))
	draw_circle(stake + Vector2(-0.5, -0.5), 1.8, Color("595b72"))
	if is_untied:
		var hang := ease(_fall, 2.0)
		var swing := sin(_time * 3.0) * 3.0 * (1.0 - minf(_time * 0.02, 1.0))
		_cord(stake, hold.lerp(stake + Vector2(swing, 26), hang), 0.0)
		return
	var tense := sin(_time * 26.0) * 0.8 if is_ready else 0.0
	_cord(stake, Vector2(0, tense), 1.0)
	_cord(Vector2(0, tense), hold, 1.0)
	var alpha := (1.0 if _is_seen else 0.7) if is_ready else dormant_alpha
	var tone := color if is_ready else thread
	var pulse := (1.5 + sin(_time * 5.0) * 0.25) if is_ready else 1.0
	draw_circle(Vector2.ZERO, 6.0 * pulse, Color(tone, 0.22 * alpha))
	draw_circle(Vector2.ZERO, 3.2, Color("0a0912"))
	draw_arc(Vector2.ZERO, 4.0 * pulse, 0.0, TAU, 12, Color(tone, alpha), 1.0)
	draw_line(Vector2(-3, -3), Vector2(3, 3), Color(tone, maxf(alpha, 0.6)), 2.0)
	draw_line(Vector2(-3, 3), Vector2(3, -3), Color(tone, maxf(alpha, 0.6)), 2.0)


## Burulmuş iplik: iki renk, gergin değilse sarkar.
func _cord(from: Vector2, to: Vector2, tight: float) -> void:
	var count := maxi(int(from.distance_to(to) / 3.0), 1)
	var last := from
	for i in range(1, count + 1):
		var t := i / float(count)
		var at := from.lerp(to, t) + Vector2(0, sin(t * PI) * (1.0 - tight) * 5.0)
		draw_line(last, at, Color("1c0f0a"), 3.0)
		draw_line(last, at, thread if i % 2 else thread.darkened(0.45), 1.4)
		last = at


func show_spirit(active: bool) -> void:
	_is_seen = active


func can_be_untied() -> bool:
	return is_ready and not is_untied


func untie() -> void:
	is_untied = true
	is_ready = false
	_time = 0.0
	AudioManager.play_at(&"seal_untie", global_position)
	sword.loosen()


func restore() -> void:
	is_untied = false
	is_ready = false
	_fall = 0.0
