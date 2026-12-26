class_name WindZone
extends Node2D
## Yandan esen yel: aralıklarla eser, alp'i `push` yönünde sürükler. Ruh bedensizdir, yel onu tutmaz.
## Esmeden önce çizgileri uçuşmaya başlar. Blok tutan alp az sürüklenir (`PlayerStats.wind_block_ratio`).
## `knot_id` verilirse yelin düğümü vardır: ruh düğümü (`SpiritSeal`, bound = yel) ya da Yel Soluğu büyüsü çözer, yel bir
## daha esmez (kayda geçer).

const FLAG := "yel:"

@export var size := Vector2(320, 96) ## Sol üst köşesi düğümün yeridir
@export var push := -70.0 ## Alp'e eklenen hız, px/sn
@export var warn_time := 0.8
@export var blow_time := 2.2
@export var rest_time := 1.9 ## 0 ise hiç durmadan eser
@export var phase := 0.0
@export var knot_id := ""
@export var knot_at := Vector2(160, 60) ## Düğümün yeri, sol üst köşeye göre
@export var streaks := 22
@export var color := Color(0.86, 0.92, 1.0, 0.5)

var is_still := false
var strength := 0.0 ## 0 durgun, 1 tam esiyor

var _time := 0.0
var _drift := 0.0


func _ready() -> void:
	add_to_group(&"wind_things")
	_time = phase
	is_still = not knot_id.is_empty() and GameManager.has_flag(FLAG + knot_id)


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_time += delta
	strength = move_toward(strength, _wish(), delta * 2.5)
	_drift += delta * signf(push) * (40.0 + 380.0 * strength)
	queue_redraw()
	if is_still or not is_blowing():
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player != null and Rect2(global_position, size).has_point(player.global_position + Vector2(0, -12)):
		player.wind += push * strength


## Kuvvetin bu andaki hedefi; uyarı sırasında yalnızca çizgiler kıpırdar.
func _wish() -> float:
	if is_still:
		return 0.0
	if rest_time <= 0.0:
		return 1.0
	var t := fposmod(_time, rest_time + warn_time + blow_time)
	return 0.0 if t < rest_time else 0.25 if t < rest_time + warn_time else 1.0


func is_blowing() -> bool:
	return strength > 0.3


func has_knot() -> bool:
	return not knot_id.is_empty() and not is_still


## Yel Soluğu'nun değmesi gereken yer.
func blow_point() -> Vector2:
	return global_position + knot_at


## Ruh, yelin ortasındaki düğümü çözdü.
func open(instant := false) -> void:
	if instant:
		is_still = true
	else:
		be_blown()


func be_blown() -> void:
	if not has_knot():
		return
	is_still = true
	GameManager.set_flag(FLAG + knot_id)
	SaveManager.save_game()
	AudioManager.play_at(&"seal_untie", blow_point())
	GameFeel.spawn_dust(get_parent(), blow_point(), 1.0)
	for seal: Node in get_tree().get_nodes_in_group(&"spirit_seals"):
		if seal is SpiritSeal and seal.bound == self and seal.can_be_untied(): # Büyü çözdüyse düğüm de gider
			seal.is_untied = true
			seal.hide()


func _draw() -> void:
	if strength > 0.02:
		for i in streaks if GameFeel.effects_level() > 0 else floori(streaks * 0.5):
			var x := fposmod(i * 71.3 + _drift * (0.7 + 0.1 * (i % 5)), size.x)
			var y := fposmod(i * 37.9, size.y - 8.0) + 4.0 + sin(x * 0.03 + i) * 3.0
			var length := (10.0 + i % 4 * 8.0) * (0.4 + strength)
			var edge := minf(minf(x, size.x - x) / 30.0, 1.0)
			draw_line(Vector2(x, y), Vector2(x - signf(push) * length, y + sin(x * 0.03 + i + 0.4) * 2.0), Color(color, color.a * strength * edge), 1.0)
	if has_knot(): # Yelin kendi üstüne dolandığı yer
		for i in 5:
			var turn := _time * (2.4 + i * 0.3) + i * 1.3
			draw_arc(knot_at, 4.0 + i * 3.2, turn, turn + 3.6, 14, Color(color, 0.85 - i * 0.12), 1.5)
