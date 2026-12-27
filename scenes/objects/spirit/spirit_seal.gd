class_name SpiritSeal
extends Node2D
## Yalnızca ruhun çözebildiği düğüm. Çözülünce bağladığı şey açılır ve kayıtta açık kalır.
## `hold_time` verilen düğüm bir süre sonra yeniden bağlanır; beden o arada perdeyi geçerse bir daha bağlanmaz.

const CROSS_RANGE := 48.0 ## Beden perdeye bundan yakınken öte yana geçerse geçmiş sayılır, px
const CLEAR_MARGIN := 16.0 ## Beden bu kadar yakınken perde üstüne kapanmaz, px

@export var seal_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var bound: Node2D ## open(instant) bilen nesne: perde, sallanan kütük, kök köprü
@export var hold_time := 0.0 ## 0 ise kalıcı. Değilse bağlı nesne close() da bilmeli
@export var dormant_alpha := 0.3 ## Bedendeyken belli belirsiz görünür
@export var needs_item: GoodsData ## Doluysa ruh düğümü ancak bu eşya heybedeyken çözer
@export_multiline var refusal := "" ## Eşya yokken altyazıda beliren söz
@export var lack := "" ## Eşya yokken adım kutusunda: ne gerek, nerede
@export var ask_reach := Vector2(110, 90)
@export var untie_time := 0.5
@export var timer_color := Color(1.0, 0.68, 0.2)
@export var timed_tint := Color(2.6, 1.0, 0.3) ## Süreli düğüm altın rengi görünür

var is_untied := false

var _hold_left := 0.0
var _start_side := 0.0
var _hold_total := 1.0

@onready var visual: Node2D = $Visual


func _ready() -> void:
	if needs_item != null:
		add_to_group(&"item_asks")
	visual.modulate.a = dormant_alpha
	if hold_time > 0.0:
		visual.modulate = Color(timed_tint, dormant_alpha)
	if bound is Horse and (bound as Horse).is_free(): # Eski kayıt: at Oba'dayken çözülmüş olabilir
		is_untied = true
		hide()
		return
	if GameManager.has_flag(_flag()):
		is_untied = true
		hide()
		bound.open.call_deferred(true)


func _physics_process(delta: float) -> void:
	if _hold_left <= 0.0:
		return
	_hold_left = maxf(_hold_left - delta, 0.0)
	queue_redraw()
	var player: Player = get_tree().get_first_node_in_group(&"player")
	var away := player.global_position - bound.global_position
	var is_near := away.length() < CROSS_RANGE
	if is_near and absf(away.x) > CLEAR_MARGIN and signf(away.x) != _start_side:
		_hold_left = 0.0
		_settle()
	elif _hold_left == 0.0:
		if is_near and absf(away.x) <= CLEAR_MARGIN:
			_hold_left = delta
			return
		is_untied = false
		bound.close()
		AudioManager.play_at(&"seal_tie", bound.global_position)


func _draw() -> void:
	if _hold_left > 0.0:
		draw_arc(Vector2.ZERO, 17.0, -PI * 0.5, -PI * 0.5 + TAU * _hold_left / _hold_total, 24, timer_color, 2.0)


func show_spirit(active: bool) -> void:
	visual.modulate.a = 1.0 if active else dormant_alpha


func can_be_untied() -> bool:
	return not is_untied


func ask(player: Player) -> ItemAsk:
	var away := (player.global_position - global_position).abs()
	if is_untied or player.horse != null or away.x > ask_reach.x or away.y > ask_reach.y:
		return null
	var is_out := player.is_spirit_out()
	return ItemAsk.of(needs_item, "Düğümün yanına uç. {light_attack}: çöz" if is_out else "{spirit}: ruhunu çıkar, düğümü ruh çözer", lack)


func untie() -> void:
	if needs_item != null and not needs_item.is_owned():
		AudioManager.play_at(&"ring_glance", global_position)
		if owner is Level:
			(owner as Level).hud.show_subtitle(refusal)
		return
	is_untied = true
	AudioManager.play_at(&"seal_untie", global_position)
	bound.open()
	if hold_time > 0.0:
		var player: Player = get_tree().get_first_node_in_group(&"player")
		_start_side = signf(player.global_position.x - bound.global_position.x)
		_hold_total = hold_time * (1.0 + player.talisman_total(&"knot_hold_bonus"))
		_hold_left = _hold_total
	else:
		_settle()


# Artık geri bağlanmaz.
func _settle() -> void:
	GameManager.set_flag(_flag())
	SaveManager.save_game()
	create_tween().tween_property(self, "modulate:a", 0.0, untie_time)


func _flag() -> String:
	return "%s:%s" % [owner.scene_file_path if owner != null else "", seal_id]
