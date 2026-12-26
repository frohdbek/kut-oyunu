class_name SayimAgili
extends Node2D
## Sayım ağılı: dev uyurken eli yarıktan sarkar, koyunlarını dokuna dokuna sayar. Alp sürünün içinde yavaş durursa
## koyun sanılır; el inmişken sürüden ayrı kalan ya da koşan kapılır, bölmenin başına savrulur.
## Bölmedeki sayım bitince el taş kapıyı kaldırır, sürü sonraki bölmeye yürür. Sonuncusunda alp de sayılır, sayı tutmaz:
## el baştan sayarken sürü yer değiştirir, alp onunla yürür.
## Düğümün yeri ağılın sol alt köşesidir (zemin). Biten sayım kayda geçer.

enum Phase { GRAZE, WALK, REACH, COUNT, LIFT, SEIZE, RETIRE, DONE }

const HIDE_REACH := 27.0 ## Koyuna bundan yakın duran onun gölgesindedir, px
const CALM_SPEED := 112.0 ## Bundan hızlı giden duyulur, px/sn
const HAND_LENGTH := 64.0 ## Bilekten parmak ucuna, px
const BACK := 27.0 ## Koyunun sırtı yerden, px
const RECOUNT := "Sayı tutmadı. Baştan sayıyor."
const HINT := "El inince koyunların arasında dur."

@export var size := Vector2(784, 144)
@export var gates: Array[AgilKapisi]
@export var flock_size := 5
@export var walk_speed := 52.0
@export var stir_speed := 34.0 ## Yeniden sayımda sürünün yürüyüşü, px/sn
@export var stir_reach := 104.0
@export var hover_time := 0.42 ## Bir koyunun üstünde duraksama, sn
@export var pat_time := 0.26
@export var sniff_time := 1.3 ## Alp'in üstünde duraksama, sn
@export var notice_time := 0.45 ## Sürüden ayrı kalanı fark etmesi, sn. Zorluk çarpar
@export var grace := 1.6 ## Kapılan alp'e tanınan süre, sn
@export var seize_warn := 0.55 ## Kapmadan önceki uyarı, sn. Zorluk çarpar
@export var agil_id := "agil"
@export var arena: BossArena ## Yenilince el inmez, kapılar açıktır

var phase := Phase.GRAZE
var pen := 0 ## Sayımın sürdüğü bölme
var counted := 0
var sheep: Array[AnimatedSprite2D] = []

var _queue: Array[int] = [] ## Koyunun sırası; -1 alp
var _at := Vector2.ZERO ## Bilek
var _clock := 0.0
var _exposed := 0.0
var _is_inside := false
var _seize_x := 0.0
var _after := Phase.COUNT
var _has_struck := false
var _bleat := 2.0
var _rounds := 0 ## Bu bölmede biten sayım
var _stir := 0.0 ## Sürünün geriye kayması, px
var _stir_way := 1.0

@onready var hand: AnimatedSprite2D = $Clip/Hand
@onready var clip: Control = $Clip ## El yalnızca yarığın altında görünür
@onready var hazard: Hazard = $Hazard


func _ready() -> void:
	add_to_group(&"sayim")
	clip.position = Vector2(0, -size.y + 4.0)
	clip.size = Vector2(size.x, size.y + 8.0)
	for i in flock_size:
		var one := AnimatedSprite2D.new()
		one.sprite_frames = ($Koyun as AnimatedSprite2D).sprite_frames
		one.centered = false
		one.offset = ($Koyun as AnimatedSprite2D).offset
		one.z_index = 1 if i % 2 else -1
		one.modulate = Color(0.7, 0.72, 0.78) # Mangalın önünde parlamasın
		add_child(one)
		sheep.append(one)
	reset.call_deferred()


func reset() -> void:
	if phase == Phase.DONE:
		return
	pen = 0
	counted = 0
	_queue.clear()
	_rounds = 0
	_stir = 0.0
	_exposed = 0.0
	_at = Vector2(100, _hidden_y())
	for gate in gates:
		gate.lift(0.0)
	for i in sheep.size():
		sheep[i].position = Vector2(48 + i * 31, 0)
		sheep[i].play(&"Idle")
		sheep[i].frame = i % 5
	_go(Phase.GRAZE)
	if GameManager.has_flag(_flag()) or arena != null and arena.is_defeated():
		_finish()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null:
		return
	var at := to_local(player.global_position)
	_is_inside = not player.is_dead() and Rect2(0, -size.y, size.x, size.y + 40.0).has_point(at)
	_clock += delta
	_talk(delta)
	match phase:
		Phase.GRAZE: # Sürü alp gelene dek otlar
			if _is_inside and absf(at.x - _middle()) < 120.0:
				if not GameManager.has_flag("ipucu:agil"):
					GameManager.set_flag("ipucu:agil")
					(owner as Level).hud.show_subtitle(HINT)
				_go(Phase.WALK)
		Phase.WALK:
			if _walk(delta) and _is_inside and at.x > _pen_start() and absf(at.x - _middle()) < 170.0 and _clock > 1.0:
				_go(Phase.REACH)
				AudioManager.play_at(&"el_iner", to_global(Vector2(_middle(), -size.y)))
				_at.x = sheep[0].position.x
		Phase.REACH:
			_reach_to(Vector2(sheep[0].position.x, -BACK - HAND_LENGTH - 30.0), delta, 95.0)
			_watch(player, at, delta)
			if phase == Phase.REACH and _clock > 1.1:
				_queue.clear()
				for i in sheep.size():
					_queue.append(i)
				if pen == gates.size() - 1 or _is_hidden(player, at):
					_queue.insert(sheep.size() - 1, -1) # Alp sondan bir önce sayılır
				_go(Phase.COUNT)
		Phase.COUNT:
			_count(player, at, delta)
			if phase == Phase.COUNT:
				_watch(player, at, delta)
		Phase.SEIZE:
			_seize(player, at, delta)
		Phase.LIFT:
			_lift(delta)
		Phase.RETIRE:
			_reach_to(Vector2(_at.x, _hidden_y()), delta, 210.0)
			if _clock > 0.9:
				pen += 1
				if pen >= gates.size():
					_finish()
				else:
					_go(Phase.WALK)
		Phase.DONE:
			_reach_to(Vector2(_at.x, _hidden_y()), delta, 210.0)
	hand.position = _at - clip.position
	hand.visible = _at.y > _hidden_y() + 2.0
	queue_redraw()


func _go(next: Phase) -> void:
	phase = next
	_clock = 0.0


func _hidden_y() -> float:
	return -size.y - HAND_LENGTH - 24.0


func _middle() -> float:
	return (sheep[0].position.x + sheep[-1].position.x) * 0.5


func _pen_start() -> float:
	return 0.0 if pen == 0 else gates[pen - 1].global_position.x - global_position.x


# Sürü kapıya doğru sırayla yürür; varınca otlar.
func _walk(delta: float) -> bool:
	var goal := gates[pen].global_position.x - global_position.x - 34.0
	var is_there := true
	for i in sheep.size():
		var x := goal - (sheep.size() - 1 - i) * 31.0
		var one := sheep[i]
		if one.position.x < x - 0.5:
			is_there = false
			one.position.x = move_toward(one.position.x, x, walk_speed * delta * (0.92 + 0.04 * i))
			if one.animation != &"Walk":
				one.play(&"Walk")
				one.frame = i % 6
		elif one.animation != &"Idle":
			one.play(&"Idle")
			one.frame = i % 5
	if not is_there:
		_clock = 0.0
	return is_there


func _reach_to(goal: Vector2, delta: float, pace: float) -> void:
	_at.x = move_toward(_at.x, goal.x, 260.0 * delta)
	_at.y = move_toward(_at.y, goal.y, pace * delta)


func _count(player: Player, at: Vector2, delta: float) -> void:
	if _rounds > 0:
		_wander(delta)
	if _queue.is_empty() and pen == gates.size() - 1 and _rounds < 2: # Sayı bir fazla çıktı
		if _rounds == 0:
			(owner as Level).hud.show_subtitle(RECOUNT)
			AudioManager.play_at(&"el_iner", to_global(_at))
		_rounds += 1
		for i in sheep.size():
			_queue.append(i)
		if _rounds == 2:
			_queue.insert(2, -1)
		_clock = -0.5
		return
	if _queue.is_empty():
		_rounds = 0
		for one in sheep:
			one.flip_h = false
		for one in sheep:
			one.play(&"Idle")
		_go(Phase.LIFT)
		return
	var is_alp := _queue[0] == -1
	if is_alp and not _is_hidden(player, at):
		return
	var x := at.x if is_alp else sheep[_queue[0]].position.x
	var top := (44.0 if is_alp else BACK) + HAND_LENGTH - 8.0
	var hover := sniff_time if is_alp else hover_time
	if _clock < hover:
		hand.play(&"Idle")
		_reach_to(Vector2(x, -top - 24.0), delta, 170.0)
	elif _clock < hover + pat_time:
		_at = Vector2(x, move_toward(_at.y, -top, 420.0 * delta))
		if hand.animation != &"Pat":
			hand.play(&"Pat")
			AudioManager.play_at(&"el_sayar", to_global(Vector2(x, -30)))
			counted += 1
			if is_alp:
				GameFeel.shake(1.5)
			else:
				sheep[_queue[0]].play(&"Duck")
	else:
		if not is_alp:
			sheep[_queue[0]].play(&"Idle")
		_queue.pop_front()
		_clock = 0.0


# Yeniden sayımda sürü geriye, sonra ileriye yürür.
func _wander(delta: float) -> void:
	var before := _stir
	_stir = clampf(_stir + stir_speed * _stir_way * delta, 0.0, stir_reach)
	for one in sheep:
		one.position.x -= _stir - before
		one.flip_h = _stir_way > 0.0
		if one.animation == &"Idle":
			one.play(&"Walk")
	if _stir >= stir_reach or _stir <= 0.0:
		_stir_way = -_stir_way


func _is_hidden(player: Player, at: Vector2) -> bool:
	if not _is_inside or not player.is_on_floor() or absf(player.velocity.x) > CALM_SPEED or player.is_spirit_out():
		return false
	return sheep.any(func(one: AnimatedSprite2D) -> bool: return absf(one.position.x - at.x) < HIDE_REACH)


func _watch(player: Player, at: Vector2, delta: float) -> void:
	if not _is_inside or at.x < _pen_start() + 14.0 or _is_hidden(player, at):
		_exposed = move_toward(_exposed, 0.0, delta * 2.0)
		return
	_exposed += delta
	if _exposed < GameManager.warn_time(notice_time):
		return
	_exposed = 0.0
	_seize_x = at.x
	_has_struck = false
	_after = phase
	_go(Phase.SEIZE)
	hand.play(&"Idle")
	AudioManager.play_at(&"sapanci_alert", player.global_position)


# Sürüden ayrı kalanın üstüne gider, durur, iner.
func _seize(player: Player, at: Vector2, delta: float) -> void:
	var warn := GameManager.warn_time(seize_warn)
	if _clock < warn:
		if _clock < warn * 0.6:
			_seize_x = at.x
		_reach_to(Vector2(_seize_x, -HAND_LENGTH - 62.0), delta, 240.0)
		return
	if _clock < warn + 0.16:
		_at = Vector2(_seize_x, move_toward(_at.y, -HAND_LENGTH + 4.0, 620.0 * delta))
		if hand.animation != &"Pat":
			hand.play(&"Pat")
			AudioManager.play_at(&"el_kapar", to_global(Vector2(_seize_x, -20)))
		return
	if not _has_struck:
		_has_struck = true
		GameFeel.shake(5.0)
		GameFeel.spawn_dust(get_parent(), to_global(Vector2(_seize_x, 0)), 1.6)
		hazard.position = Vector2(_seize_x, -28)
		if absf(at.x - _seize_x) < 34.0 and at.y > -70.0 and _is_inside:
			hazard.strike(-1)
			if not player.is_dead():
				_throw_back(player, at)
	if _clock > warn + 0.75:
		_exposed = -grace
		_clock = 0.0
		phase = _after
		hand.play(&"Idle")


func _throw_back(player: Player, at: Vector2) -> void:
	hand.play(&"Grip")
	var goal := _pen_start() + 26.0
	var time := 0.75
	player.fling(Vector2(clampf((goal - at.x) / time, -360.0, 0.0), -player.stats.rise_gravity() * time * 0.42), time + 0.3)


# El kapının tepesini kavrar, kaldırır.
func _lift(delta: float) -> void:
	var gate := gates[pen]
	var x := gate.global_position.x - global_position.x
	if _clock < 0.7:
		_reach_to(Vector2(x, -88.0 - 40.0), delta, 170.0)
		return
	if hand.animation != &"Grip":
		hand.play(&"Grip")
		AudioManager.play_at(&"gate", gate.global_position)
	var part := smoothstep(0.0, 1.0, (_clock - 0.7) / 1.0)
	gate.lift(part)
	_at = Vector2(x, -128.0 - AgilKapisi.RISE * part)
	if part >= 1.0:
		_go(Phase.RETIRE)


func _finish() -> void:
	phase = Phase.DONE
	_at.y = _hidden_y()
	for gate in gates:
		gate.lift(1.0)
	if arena == null or not arena.is_defeated():
		GameManager.set_flag(_flag())
	for i in sheep.size():
		if sheep[i].position.x < gates[-1].global_position.x - global_position.x - 200.0:
			sheep[i].position.x = size.x - 200.0 + i * 33.0
		sheep[i].play(&"Idle")


func _talk(delta: float) -> void:
	_bleat -= delta
	if _bleat <= 0.0 and _is_inside:
		_bleat = randf_range(2.6, 5.5)
		AudioManager.play_at(&"koyun", to_global(sheep.pick_random().position + Vector2(0, -20)))


func _flag() -> String:
	return "%s:%s" % [owner.scene_file_path, agil_id]


# Tavandaki kara yarık, elin yerdeki gölgesi, kapma uyarısı.
func _draw() -> void:
	for x in range(8, int(size.x) - 8, 4):
		var deep := 9.0 + 6.0 * sin(x * 0.045) + 4.0 * sin(x * 0.19 + 1.0)
		draw_rect(Rect2(x, -size.y - 2.0, 4, deep), Color("08070b"))
		draw_rect(Rect2(x, -size.y - 2.0 + deep, 4, 2), Color("17131a", 0.8))
	if not hand.visible:
		return
	var near := clampf((_at.y - _hidden_y()) / size.y, 0.0, 1.0)
	var tint := Color(0.0, 0.0, 0.0, 0.42 * near)
	if phase == Phase.SEIZE and not _has_struck:
		tint = Color(0.8, 0.1, 0.1, 0.4 + 0.3 * sin(_clock * 34.0))
	draw_rect(Rect2(_at.x - 26.0, -1.0, 52.0, 3.0), tint)
	draw_rect(Rect2(_at.x - 18.0, 2.0, 36.0, 1.0), tint)
