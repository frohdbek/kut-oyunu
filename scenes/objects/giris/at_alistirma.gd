class_name AtAlistirma
extends Node
## Boz At ile alp. Gün batımında (GunBatimi) at yürüyerek yaklaşılınca durur, ilk binişte şahlanır. O gece kutu bağlanır:
## Gözcü Sırtı'nda alp'i tanımaz, ruh düğümünü çözünce tanır (`knows_rider`). Gün batımından önceki yarım kayıtlarda
## yaklaşma, düğüm ve şahlanma Gözcü Sırtı'ndadır.

enum Step { SHY, KNOT, FREE, BUCK, RIDE, GONE }

const TAMED := "giris:alisti"
const SEAL := preload("res://scenes/objects/spirit/spirit_seal.tscn")
const BUCK_SIDES: Array[int] = [1, -1, 1] ## Atın alp'i attığı yanlar; tersine asılmak gerekir

@export var horse: Horse
@export var approaches := 3 ## Kaç sakin yaklaşmada durulur
@export var calm_reach := 62.0 ## Yürüyen alp bu kadar yaklaşınca sayılır, px
@export var loud_reach := 150.0 ## Koşan ya da vuran alp'ten bu kadar öteden kaçar, px
@export var loud_speed := 115.0 ## Bundan hızlı gelen ürkütür, px/sn
@export var step_away := 112.0
@export var range_from := 4240.0 ## Kaçarken kaldığı düzlük
@export var range_to := 5040.0
@export var buck_time := 1.5 ## Tersine asılmak için süre, sn
@export var buck_grace := 0.25 ## Bu süre içinde basılan tuş sayılmaz
@export var buck_rest := 0.75
@export var pull_time := 0.5 ## Asılan alp'in öbür yana yatıp eyere oturması, sn
@export var with_knot := true ## Kapalıysa yatışan at düğümsüz kabul eder
@export var tamed_flag := TAMED
@export var buck_facing := 1

var knows_rider := false ## Akşamdan alışkın: düğüm hemen görünür, çözülünce şahlanmaz

var step := Step.SHY
var calms := 0
var lesson := &"" ## Bölümün göstereceği ipucu

var _count := 0
var _has_shied := false
var _left := 0.0
var _player: Player
var _pulling: Tween
var _seat := Vector2.ZERO ## Atın çiziminin olağan yeri


func _ready() -> void:
	process_physics_priority = 110 # Attan sonra: şahlanma karesini bu verir
	if GameManager.has_flag(tamed_flag):
		step = Step.RIDE
	elif horse.is_free():
		step = Step.FREE


## Alp atı akşamdan tanıyor: yaklaşma oyunu yok, düğüm baştan bağlı.
func expect_rider() -> void:
	knows_rider = true
	if step == Step.SHY:
		_player = get_tree().get_first_node_in_group(&"player")
		_tie_knot()


func _physics_process(delta: float) -> void:
	_player = get_tree().get_first_node_in_group(&"player")
	if _player == null or GameFeel.is_frozen():
		return
	lesson = &""
	match step:
		Step.SHY:
			_watch()
		Step.KNOT:
			if _is_near(260.0):
				lesson = &"at_tanimaz" if knows_rider and _has_shied else &"at_dugum" if not knows_rider else &""
			if knows_rider and not _has_shied and _is_near(150.0) and not horse.is_free():
				_shy()
			if horse.is_free():
				step = Step.FREE
		Step.FREE:
			if _is_near(200.0) and not _player.is_spirit_out():
				lesson = &"at_bin"
			if _player.horse == horse:
				if knows_rider:
					GameManager.set_flag(tamed_flag)
					step = Step.RIDE
				else:
					_start_buck()
		Step.BUCK:
			_buck(delta)


func _is_near(reach: float) -> bool:
	return absf(_player.global_position.x - horse.global_position.x) < reach


func _is_loud() -> bool:
	var state := String(_player.state_machine.current.name)
	return absf(_player.velocity.x) > loud_speed or state.contains("Attack") or state == "Roll"


func _watch() -> void:
	if _is_near(260.0):
		lesson = &"at_yaklas"
	if horse.mode != Horse.Mode.WILD or _player.is_dead():
		return
	if _is_near(loud_reach) and _is_loud():
		AudioManager.play_at(&"horse_neigh", horse.global_position)
		_draw_away(1.5, 230.0)
	elif _is_near(calm_reach):
		calms += 1
		AudioManager.play_at(&"horse_snort", horse.global_position)
		if calms >= approaches and with_knot:
			_tie_knot()
		elif calms >= approaches:
			step = Step.FREE
			horse.accept()
		else:
			_draw_away(1.0, 90.0)


func _draw_away(share: float, speed: float) -> void:
	var side := 1.0 if horse.global_position.x >= _player.global_position.x else -1.0
	var goal := horse.global_position.x + side * step_away * share
	if goal > range_to or goal < range_from: # Düzlüğün ucu: alp'in öbür yanına geçer
		goal = _player.global_position.x - side * step_away * share
	horse.lead(goal, speed, horse.settle_wild)


## Kutu bağlı at sahibini tanımaz: bir kez şahlanır, sonra yine başını eğer.
func _shy() -> void:
	_has_shied = true
	AudioManager.play_at(&"horse_neigh", horse.global_position)
	horse.sprite.play(&"Rear")
	await horse.sprite.animation_finished
	if horse.mode == Horse.Mode.WILD:
		horse.sprite.play(&"Graze")


func _tie_knot() -> void:
	step = Step.KNOT
	var seal: SpiritSeal = SEAL.instantiate()
	seal.seal_id = "giris_at"
	seal.bound = horse
	seal.position = horse.global_position + Vector2(0, -34)
	owner.add_child(seal)
	seal.owner = owner
	seal.show_spirit(_player.is_spirit_out())


func _start_buck() -> void:
	step = Step.BUCK
	_player.input_locked = true
	_player.velocity = Vector2.ZERO
	_seat = horse.sprite.position
	_left = -buck_rest
	horse.sprite.play(&"Idle")
	horse.is_bucking = true


func _buck(delta: float) -> void:
	if _player.horse != horse or _player.is_dead():
		_stop_buck(Step.FREE)
		return
	_player.velocity.x = 0.0
	_player.facing = buck_facing
	if _left < 0.0: # İki şahlanma arasında kısa soluk
		_left += delta
		if _left >= 0.0 and _count >= BUCK_SIDES.size():
			GameManager.set_flag(tamed_flag)
			_stop_buck(Step.RIDE)
		elif _left >= 0.0:
			_left = buck_time
			if BUCK_SIDES[_count] != buck_facing:
				horse.sprite.play(&"Rear")
			AudioManager.play_at(&"horse_neigh", horse.global_position)
			GameFeel.shake(2.0)
		return
	_left -= delta
	var side := BUCK_SIDES[_count]
	lesson = &"at_sol" if side > 0 else &"at_sag"
	_toss(side, sin(clampf(1.0 - _left / buck_time, 0.0, 1.0) * PI))
	if _left > buck_time - buck_grace:
		return
	var pull := int(Input.is_action_just_pressed(&"move_right")) - int(Input.is_action_just_pressed(&"move_left"))
	if pull == -side:
		_count += 1
		_pull(pull)
		AudioManager.play_at(&"horse_snort", horse.global_position)
		_left = -buck_rest
	elif pull == side or _left <= 0.0:
		_throw(side)


## Asılamayan düşer; can gitmez, hemen yeniden binebilir. Geçilen şahlanmalar sayılır.
func _throw(side: int) -> void:
	_stop_buck(Step.FREE)
	AudioManager.play_at(&"horse_neigh", horse.global_position)
	_player.dismount()
	_player.velocity = Vector2(side * 120.0, -120.0)
	_player.stagger_duration = 0.7
	_player.visual.hurt_pose = &"Hurt_launch"
	_player.state_machine.transition_to(&"Hurt")


## Atın attığı yana savrulur: at dikilince ardına, çifte atınca boynuna doğru. Yan ekrandadır, atın yüzü nereye dönükse dönsün.
func _toss(side: int, swing: float) -> void:
	_player.visual.position = Vector2(side * 11.0, -3.0) * swing
	_player.visual.rotation = side * 0.46 * swing
	if side == buck_facing: # Ardını kaldırır
		horse.sprite.play(&"Idle")
		horse.sprite.rotation = side * 0.3 * swing
		horse.sprite.position = _seat + Vector2(side * 4.0, -5.0) * swing
	elif not horse.sprite.is_playing():
		horse.sprite.play(&"Rear")


## Basılan yana asılır: gövde önce o yana yatar, sonra eyere oturur; at da iner.
func _pull(way: int) -> void:
	_pulling = create_tween().set_parallel()
	_pulling.tween_property(_player.visual, "rotation", way * 0.24, pull_time * 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pulling.tween_property(_player.visual, "position", Vector2(way * 3.0, 0.0), pull_time * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pulling.tween_property(horse.sprite, "rotation", 0.0, pull_time * 0.5)
	_pulling.tween_property(horse.sprite, "position", _seat, pull_time * 0.5)
	_pulling.tween_callback(horse.sprite.play.bind(&"Idle")).set_delay(pull_time * 0.3)
	_pulling.chain().tween_property(_player.visual, "rotation", 0.0, pull_time * 0.6).set_trans(Tween.TRANS_SINE)
	_pulling.tween_property(_player.visual, "position", Vector2.ZERO, pull_time * 0.6).set_trans(Tween.TRANS_SINE)


func _sit() -> void:
	if _pulling != null:
		_pulling.kill()
	_player.visual.position = Vector2.ZERO
	_player.visual.rotation = 0.0
	horse.sprite.rotation = 0.0
	horse.sprite.position = _seat


func _stop_buck(next: Step) -> void:
	step = next
	horse.is_bucking = false
	_sit()
	_player.input_locked = false


## Oba kapısı: at ateşten ürker, alp iner, at doğuya kaçar.
func bolt(goal_x: float) -> void:
	step = Step.GONE
	if _player.horse == horse:
		_player.dismount()
		_player.state_machine.transition_to(&"Idle")
	if horse.mode == Horse.Mode.ABSENT:
		return
	horse.startle()
	AudioManager.play_at(&"horse_neigh", horse.global_position)
	await get_tree().create_timer(0.7).timeout
	horse.lead(goal_x, 280.0, horse.leave)
