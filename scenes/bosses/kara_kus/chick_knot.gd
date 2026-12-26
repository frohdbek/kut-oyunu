class_name ChickKnot
extends Node2D
## Kara Kuş'un yuvadaki yavrusu. Boynundaki kara düğümün ipi ananın göğsüne uzanır: savaşın anahtarı budur, ip ilk
## bakışta görünür. Ruh düğümü çözünce (SpiritSeal gibi davranır) ana yavrusuna iner, diz çöker; düğüm bir süre sonra
## yeniden bağlanır. Üçüncü formda düğüm ikiye bölünür, biri güneşin biri ayındır: ana ancak ikisi birden çözükken iner
## (`KaraKus.loosen`). O sırada çevresindeki halka kalan süreyi gösterir.

@export var retie_time := 9.0
@export var split_time := 16.0 ## Üçüncü formda bir yarının çözük kaldığı süre: öbür yavruya koşmaya yeter
@export var dormant_alpha := 0.62
@export var color := Color(0.62, 0.3, 0.95)
@export var half_color := Color(1.0, 0.72, 0.25) ## Üçüncü formda düğümün rengi: gün ya da ay
@export var neck := Vector2(6, -32)

var _retie_left := 0.0
var _hold := 1.0
var _time := 0.0
var _is_seen := false
var _tug := -1.0 ## İpten anaya yürüyen parıltı (giriş sahnesi, çözülme)

## Karanlıkta kendi rengini koruma payı (Eclipse açar)
var shine := 0.0:
	set(value):
		shine = value
		if is_node_ready():
			sprite.modulate = Color.WHITE.lerp(Color(1.5, 1.5, 1.6), value)

@onready var arena: BossArena = get_parent()
@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	if sprite.flip_h:
		neck.x = -neck.x


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	if arena.is_defeated(): # Ana yenildi: düğüm bir daha bağlanmaz
		if sprite.animation != &"Free":
			sprite.play(&"Free")
			queue_redraw()
		return
	if _tug >= 0.0:
		_tug += delta / 1.1
		if _tug > 1.0:
			_tug = -1.0
	if _retie_left > 0.0:
		var boss := _boss()
		# Ana göğün içindeyken inemez: o arada yarım kalan düğümün süresi işlemez
		if not is_split() or boss.is_grounded() or boss.can_descend():
			_retie_left -= delta
		if _retie_left <= 0.0:
			sprite.play(&"Idle")
			AudioManager.play_at(&"seal_tie", global_position)
	queue_redraw()


func _draw() -> void:
	var boss := _boss()
	if arena.is_defeated() or boss == null or boss.is_dead():
		return
	var tone := half_color if is_split() else color
	if _retie_left > 0.0:
		draw_arc(neck + Vector2(0, 4), 19.0, -PI * 0.5, -PI * 0.5 + TAU * _retie_left / _hold, 32, tone, 2.0)
		return
	var alpha := 1.0 if _is_seen else dormant_alpha
	if arena.is_fighting:
		_draw_cord(boss, tone, alpha)
	for ring: Array in [[9.0, 0.18], [6.0, 0.4]]:
		draw_circle(neck, ring[0] + sin(_time * 4.0) * 0.8, Color(tone, ring[1] * alpha))
	draw_circle(neck, 3.0, Color(0.05, 0.02, 0.08))
	draw_circle(neck, 1.5, tone.lightened(0.3))


## Yavrunun boynundan ananın göğsüne inen kara ip; ortası sarkar, uzadıkça gerilir.
func _draw_cord(boss: KaraKus, tone: Color, alpha: float) -> void:
	var to := to_local(boss.global_position + Vector2(boss.facing * 14.0, -46.0))
	var span := neck.distance_to(to)
	var sag := Vector2(0, clampf(38.0 - span * 0.04, 6.0, 24.0) + sin(_time * 1.7) * 4.0)
	var line := PackedVector2Array()
	for i in 25:
		var t := i / 24.0
		line.append(neck.lerp(to, t) + sag * 4.0 * t * (1.0 - t))
	for i in line.size(): # Yuvanın içine gömülmesin
		line[i].y = minf(line[i].y, -3.0)
	if is_split(): # Tutulmanın karanlığında ip kendi ışığıyla yanar
		draw_polyline(line, Color(tone, 0.16), 11.0)
		draw_polyline(line, Color(tone, 0.28), 7.0)
	draw_polyline(line, Color(0.04, 0.02, 0.07, alpha), 5.0 if is_split() else 4.0)
	draw_polyline(line, tone.lightened(0.25) if is_split() else Color(tone, 0.85 * alpha), 2.5 if is_split() else 1.0)
	if _tug >= 0.0:
		var at := line[clampi(roundi(_tug * 24.0), 0, 24)]
		for ring: Array in [[11.0, 0.25], [6.0, 0.5], [2.5, 1.0]]:
			draw_circle(at, ring[0], Color(tone.lightened(0.35), ring[1]))


func knot_point() -> Vector2:
	return to_global(neck)


func show_spirit(active: bool) -> void:
	_is_seen = active


func is_loose() -> bool:
	return _retie_left > 0.0


## Üçüncü form: düğüm iki yavru arasında bölünmüştür.
func is_split() -> bool:
	var boss := _boss()
	return boss != null and boss.phase == 3


func can_be_untied() -> bool:
	var boss := _boss()
	return _retie_left <= 0.0 and arena.is_fighting and boss != null and boss.can_loosen()


func untie() -> void:
	hold(split_time if is_split() else retie_time)
	_tug = 0.0
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if not is_split(): # Bölünen düğümün yarısı Tin istemez: ruh öbür yarıya da yetişebilmeli
		player.tin.drain(player.rip_cost())
	GameFeel.hit_stop(player.stats.rip_hit_stop)
	GameFeel.shake(player.stats.rip_shake)
	GameFeel.spawn_particles(arena, global_position + neck, 1, half_color if is_split() else color, 18)
	AudioManager.play_at(&"seal_untie", global_position)
	_boss().loosen()


## Düğüm bu kadar süre çözük kalır.
func hold(time: float) -> void:
	_retie_left = time
	_hold = time
	sprite.play(&"Free")


## Giriş sahnesi: yavru öter, ip boynundan anaya doğru çekilir.
func cry_out() -> void:
	sprite.play(&"Chirp")
	_tug = 0.0


func calm() -> void:
	if _retie_left <= 0.0:
		sprite.play(&"Idle")


func reset() -> void:
	_retie_left = 0.0
	_tug = -1.0
	sprite.play(&"Idle")


func _boss() -> KaraKus:
	var boss := arena.get_node_or_null(^"Boss") as KaraKus
	return boss if boss != null and not boss.is_queued_for_deletion() else null
