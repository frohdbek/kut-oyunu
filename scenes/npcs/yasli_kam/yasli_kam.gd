class_name YasliKam
extends Node2D
## Ölü kam (MD-41): davulun sahibi. Yalnızca ruh görür, ruh yaklaşınca konuşur. Üç yerde bekler, üçü sırayla
## yaşanır; atlanan karşılaşma yerinde durur. Sonuncusunda kamlık andını söyler, alp bedeniyle E ile yineler.
## And içildikten sonra eksik tanıkları (Taniklar) her gelişte birer sözle sezdirir.

@export_range(1, 3) var meeting := 1
@export_multiline var lines: PackedStringArray ## Karşılaşmanın sözleri, art arda
@export_multiline var early_line := "" ## Sırası gelmemişken (davul alınmamış, önceki karşılaşma eksik)
@export_multiline var second_missing_line := "" ## Üçüncüde: orman karşılaşması eksik
@export_multiline var late_line := "" ## Söyleyeceğini söylemişken
@export_multiline var oath_lines: PackedStringArray ## Alp'in yinelediği and
@export var hear_range := 64.0
@export var line_time := 3.8 ## Art arda sözlerin arası, sn
@export var call_range := 220.0 ## Söyleyecek sözü varken beden bu kadar yaklaşınca görünmeyen bir davul duyulur
@export var call_every := 3.2 ## Davulun arası, sn
@export var fade_time := 0.4
@export_range(0.0, 1.0) var seen_alpha := 0.8

var _is_seen := false
var _has_spoken := false ## Ruhun bu çıkışında
var _queue := PackedStringArray()
var _wait := 0.0
var _done := Callable() ## Son söz söylenince
var _oath_step := 0
var _hint := 0
var _call_left := 0.0

@onready var look: Interactable = $Look
@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	modulate.a = 0.0
	UI.write(look.prompt, "{interact}: Andı yinele")
	look.interacted.connect(_on_oath)
	look.enabled = false
	if _awaits_oath():
		_offer_oath()


func _physics_process(delta: float) -> void:
	_wait = maxf(_wait - delta, 0.0)
	_call_body(delta)
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player == null:
		return
	sprite.flip_h = player.global_position.x < global_position.x
	if not _queue.is_empty():
		if _wait <= 0.0:
			_say(_queue[0])
			_wait = UI.read_time(_queue[0], line_time)
			_queue.remove_at(0)
			if _queue.is_empty() and _done.is_valid():
				_done.call()
				_done = Callable()
		return
	if not _is_seen or _has_spoken or _wait > 0.0:
		return
	if player.spirit.global_position.distance_to(global_position + player.spirit.chest) <= hear_range:
		_has_spoken = true
		_meet()


func show_spirit(active: bool) -> void:
	_is_seen = active
	_has_spoken = false
	_fade()


## Bedendeki alp onu görmez, davulunu duyar.
func _call_body(delta: float) -> void:
	_call_left -= delta
	if _is_seen or _call_left > 0.0 or not _has_news():
		return
	var player: Player = get_tree().get_first_node_in_group(&"player")
	if player != null and player.global_position.distance_to(global_position) <= call_range:
		_call_left = call_every
		AudioManager.play_at(&"kam_davul", global_position)


## Bu karşılaşmanın sırası geldi ve henüz yaşanmadı.
func _has_news() -> bool:
	match meeting:
		1:
			return GameManager.knows_drum() and not GameManager.has_flag(Taniklar.FIRST_MEETING)
		2:
			return GameManager.has_flag(Taniklar.FIRST_MEETING) and not GameManager.has_flag(Taniklar.SECOND_MEETING)
	return GameManager.has_flag(Taniklar.SECOND_MEETING) and not GameManager.has_flag(Taniklar.SECRET)


## Ruh yanına geldi: sıradaki söz.
func _meet() -> void:
	match meeting:
		1:
			if not GameManager.knows_drum():
				_speak([early_line])
			elif GameManager.has_flag(Taniklar.FIRST_MEETING):
				_speak([late_line])
			else:
				_speak(lines, _remember.bind(Taniklar.FIRST_MEETING))
		2:
			if not GameManager.has_flag(Taniklar.FIRST_MEETING):
				_speak([early_line])
			elif GameManager.has_flag(Taniklar.SECOND_MEETING):
				_speak([late_line])
			else:
				_speak(lines, _remember.bind(Taniklar.SECOND_MEETING))
		3:
			if not GameManager.has_flag(Taniklar.FIRST_MEETING):
				_speak([early_line])
			elif not GameManager.has_flag(Taniklar.SECOND_MEETING):
				_speak([second_missing_line])
			elif GameManager.has_flag(Taniklar.OATH):
				_speak([_next_hint()])
			elif not GameManager.has_flag(Taniklar.SECRET):
				_speak(lines, _on_secret_told)


func _next_hint() -> String:
	var hints := Taniklar.missing_hints()
	if hints.is_empty():
		return late_line
	_hint += 1
	return hints[(_hint - 1) % hints.size()]


func _on_secret_told() -> void:
	_remember(Taniklar.SECRET)
	_offer_oath()


func _awaits_oath() -> bool:
	return meeting == 3 and GameManager.has_flag(Taniklar.SECRET) and not GameManager.has_flag(Taniklar.OATH)


## And beden ağzıyla içilir: kam bir kez bedene de görünür.
func _offer_oath() -> void:
	look.enabled = true
	_oath_step = 0
	_fade()


func _on_oath() -> void:
	if not _awaits_oath() or _oath_step >= oath_lines.size():
		return
	_say(oath_lines[_oath_step])
	_oath_step += 1
	AudioManager.play_at(&"kam_davul", global_position)
	if _oath_step < oath_lines.size():
		return
	look.enabled = false
	_remember(Taniklar.OATH)
	GameFeel.shake(1.5)
	_wait = line_time
	_speak([_next_hint()], _fade)


func _remember(flag: String) -> void:
	GameManager.set_flag(flag)
	SaveManager.save_game()


func _speak(words: PackedStringArray, done := Callable()) -> void:
	_queue = words.duplicate()
	_done = done


func _fade() -> void:
	var shown := _is_seen or look.enabled
	create_tween().tween_property(self, "modulate:a", seen_alpha if shown else 0.0, fade_time)


func _say(words: String) -> void:
	(owner as Level).hud.show_subtitle(words)
