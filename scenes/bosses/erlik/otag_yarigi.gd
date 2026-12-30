class_name OtagYarigi
extends Node2D
## Erlik'in tahtının ardındaki yarık: han diz çökünce açılır, içinden kökün dibinin soğuk ışığı sızar.
## `amount` 0 kapalı, 1 bütünüyle açık. Açıkken yolu kendi gösterir: ışık yere yayılır, toz geçide çekilir, içeriden
## kök çıtırtısı ve soluk gelir. Yakınında oyalanan alp'e ışık bir kez daha dalga dalga gelir (`pulse`).

@export var tall := 132.0
@export var wide := 30.0
@export var light := Color(0.36, 0.86, 0.9)
@export var amount := 0.0

@export_group("Yol")
@export var reach := 560.0 ## Yerdeki ışığın uzandığı yer, px
@export var tunnel := 176.0 ## Yarıktan geçidin ağzına kadar, px; ışık oraya da sürer
@export var wave_reach := 900.0 ## Dalganın vardığı yer, px
@export var wave_time := 3.2
@export var sigh_every := 6.5 ## Soluğun arası, sn
@export var nudge_after := 35.0 ## Alp yakınında bu kadar oyalanınca ışık bir kez daha atar, sn

const NEAR := 900.0 ## Alp bu kadar yakınken süre sayılır, px
const MOTES := 34

var has_nudged := false

var _time := 0.0
var _sigh_left := 1.6
var _waited := 0.0
var _wave := 1.0 ## 0 yarıkta, 1 sönmüş
var _player: Player

@onready var glow: FlickerLight = $Glow
@onready var wave: FlickerLight = $Wave
@onready var mouth: FlickerLight = $Mouth ## Geçidin ağzındaki ışık: yol tahtın yanından oraya iner
@onready var _glow_scale := glow.scale


func _process(delta: float) -> void:
	_time += delta
	visible = amount > 0.0
	var swell := _swell()
	glow.lit = minf(amount * (0.8 + 0.6 * swell), 1.0)
	glow.scale = _glow_scale * (1.0 + 0.3 * swell)
	mouth.lit = glow.lit
	wave.lit = sin(_wave * PI) * amount if _wave < 1.0 else 0.0
	wave.position.x = -wave_reach * _wave
	if not visible:
		return
	queue_redraw()
	if amount >= 1.0:
		_call(delta)


func open(time: float) -> void:
	AudioManager.play_at(&"root_grow", global_position)
	create_tween().tween_property(self, "amount", 1.0, 0.0 if UI.is_calm() else time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Işık yarıkta kabarır, yerden alp'e doğru yürüyüp söner.
func pulse() -> void:
	_wave = 0.0
	_sigh()
	create_tween().tween_property(self, "_wave", 1.0, wave_time)


func _call(delta: float) -> void:
	_sigh_left -= delta
	if _sigh_left <= 0.0:
		_sigh()
	if has_nudged:
		return
	if _player == null:
		_player = get_tree().get_first_node_in_group(&"player") as Player
		return
	if _player.input_locked or _player.global_position.distance_to(global_position) > NEAR:
		return
	_waited += delta
	if _waited >= nudge_after:
		has_nudged = true
		pulse()


func _sigh() -> void:
	_sigh_left = sigh_every * randf_range(0.85, 1.25)
	AudioManager.play_at(&"yarik_soluk", global_position + Vector2(0, -40))


func _swell() -> float:
	return sin(clampf(_wave * 2.6, 0.0, 1.0) * PI)


func _draw() -> void:
	if amount <= 0.0:
		return
	_draw_path()
	var girth := wide * (1.0 + 0.22 * _swell())
	for layer: Array in [[1.0, Color(0.01, 0.02, 0.04)], [0.74, Color(light.darkened(0.55), 1.0)], [0.42, light.darkened(0.15)], [0.14, light.lightened(0.45)]]:
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in 13: # Kaya dümdüz yarılmaz: iki kıyı da kırık kırık iner
			var t := i / 12.0
			var y := -tall * (0.5 + (t - 0.5) * minf(amount * 1.3, 1.0))
			var bend := sin(i * 1.1) * 4.0 + sin(i * 2.9) * 1.6
			var half: float = girth * 0.5 * amount * layer[0] * pow(sin(clampf(t * 0.86 + 0.12, 0.0, 1.0) * PI), 0.7) * (0.85 + 0.2 * absf(sin(i * 3.7)))
			left.append(Vector2(bend - half, y).round())
			right.append(Vector2(bend + half, y).round())
		right.reverse()
		left.append_array(right)
		if left.size() > 3 and wide * amount * layer[0] > 2.0:
			draw_colored_polygon(left, layer[1])
	for i in 14: # Aşağıdan yükselen toz
		var life := fposmod(_time * 0.22 + i * 0.137, 1.0)
		var at := Vector2(sin(i * 4.1 + _time) * wide * (0.4 + life * 0.9), -tall * (0.05 + life * 0.95))
		draw_rect(Rect2(at.round(), Vector2.ONE * (2.0 if i % 3 == 0 else 1.0)), Color(light.lightened(0.4), sin(life * PI) * amount))


## Yere yayılan ışık ve geçide çekilen toz: yön buradan okunur.
func _draw_path() -> void:
	var far := reach * amount
	var bright := light.lightened(0.25)
	for row: Array in [[0.0, 1.0, 0.95], [-1.0, 3.0, 0.4], [-4.0, 8.0, 0.14], [-12.0, 14.0, 0.05]]: # Yerden yükseklik, kalınlık, güç
		var top: float = row[0] - row[1]
		var power: float = row[2] * (1.0 + 0.4 * _swell())
		draw_polygon(PackedVector2Array([Vector2(-far, top), Vector2(0, top), Vector2(0, row[0]), Vector2(-far, row[0])]),
				PackedColorArray([Color(bright, 0.0), Color(bright, power), Color(bright, power), Color(bright, 0.0)]))
		draw_rect(Rect2(0, top, tunnel, row[1]), Color(bright, power))
	for i in MOTES:
		var life := fposmod(_time * (0.13 + 0.05 * fposmod(i * 0.37, 1.0)) + i * 0.618, 1.0)
		var from := far * (0.35 + 0.65 * fposmod(i * 0.29, 1.0))
		var x := lerpf(-from, tunnel, life * life)
		var y := -4.0 - 26.0 * fposmod(i * 0.47, 1.0) - sin(_time * 1.3 + i * 2.0) * 3.0 - life * 8.0
		var tail := 2.0 + life * 7.0 # Geçide yaklaştıkça hızlanır, uzar
		draw_rect(Rect2(Vector2(x - tail, y).round(), Vector2(roundf(tail), 1.0 + i % 2)), Color(light.lightened(0.3), sin(life * PI) * amount))
