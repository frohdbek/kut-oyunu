class_name NinniSalonu
extends Node2D
## Beşikler salonu: Albastı ninni söyledikçe beşikler sallanır, alp yürür. Ses kesilince dinler: o an kıpırdayanın
## üstüne tavandan saçı iner. Durana, kalkan tutana ve ruha dokunmaz. Kendisi görünmez. Albastı ölünce salon susar.
## Düğüm salonun sol alt köşesindedir (zemin).

enum Phase { SINGING, FADING, LISTENING, RISING }

const STILL_SPEED := 12.0 ## Bundan yavaş duran kıpırdamıyor sayılır, px/sn
const HINT := "Ninni sürerken yürü. Kesilince kıpırdama."

@export var size := Vector2(800, 256)
@export var sing_time := 5.4
@export var fade_time := 1.0 ## Ninninin ağırlaşıp kesilmesi: uyarı. Zorluk çarpar
@export var listen_time := 1.9
@export var grace := 0.22 ## Kesildikten sonra durmak için pay, sn
@export var lash_warn := 0.5 ## Saçın inmesinden önce, sn
@export var lash_time := 0.28

var phase := Phase.SINGING
var tempo := 1.0 ## Beşiklerin sallanışı bunu izler (`SallananBesik`)

var _left := 0.0
var _song_left := 0.0
var _is_inside := false
var _lash_x := 0.0
var _lash_age := -1.0 ## 0'dan küçükse saç yok
var _has_heard := false
var _sway := 0.0

@onready var hazard: Hazard = $Hazard
@onready var voice: AudioStreamPlayer2D = $Voice


func _ready() -> void:
	add_to_group(&"ninni")
	_left = sing_time


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	_sway += delta
	if AlbastiIzi.is_gone():
		tempo = move_toward(tempo, 0.0, delta)
		voice.stop()
		_lash_age = -1.0
		queue_redraw()
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	var was_inside := _is_inside
	_is_inside = player != null and not player.is_dead() and Rect2(0, -size.y, size.x, size.y + 80.0).has_point(to_local(player.global_position))
	if _is_inside and not was_inside:
		_enter()
	elif not _is_inside and was_inside:
		voice.stop()
	_left -= delta
	match phase:
		Phase.SINGING:
			tempo = move_toward(tempo, 1.0, delta * 1.6)
			if _left <= 0.0:
				_go(Phase.FADING, GameManager.warn_time(fade_time))
		Phase.FADING:
			tempo = clampf(_left / GameManager.warn_time(fade_time), 0.0, 1.0)
			voice.pitch_scale = lerpf(0.72, 1.0, tempo)
			if _left <= 0.0:
				_go(Phase.LISTENING, listen_time)
				_has_heard = false
				tempo = 0.0
				voice.stop()
				if _is_inside:
					AudioManager.play_at(&"ninni_kesik", player.global_position + Vector2(0, -120))
		Phase.LISTENING:
			if _is_inside and not _has_heard and _left < listen_time - grace and _is_moving(player):
				_hear(player)
			if _left <= 0.0 and _lash_age < 0.0:
				_go(Phase.SINGING, sing_time)
				_sing()
	if _is_inside and phase != Phase.LISTENING:
		voice.global_position = player.global_position + Vector2(150, -70)
	_run_lash(delta)
	queue_redraw()


func reset() -> void:
	_lash_age = -1.0
	_go(Phase.SINGING, sing_time)


func _go(next: Phase, time: float) -> void:
	phase = next
	_left = time


func _enter() -> void:
	_go(Phase.SINGING, sing_time)
	_sing()
	if not GameManager.has_flag("ipucu:ninni"):
		GameManager.set_flag("ipucu:ninni")
		(owner as Level).hud.show_subtitle(HINT)


func _sing() -> void:
	if _is_inside:
		voice.pitch_scale = 1.0
		voice.play()


func _is_moving(player: Player) -> bool:
	if player.is_spirit_out(): # Ruh sessizdir, beden diz çökmüştür
		return false
	return player.velocity.length() > STILL_SPEED or not player.is_on_floor()


func _hear(player: Player) -> void:
	_has_heard = true
	_lash_x = to_local(player.global_position).x
	_lash_age = 0.0
	AudioManager.play_at(&"sac_gerilme", player.global_position + Vector2(0, -60))


# Önce saç tavandan gerilerek iner, sonra kırbaç gibi yere vurur, sonra çekilir.
func _run_lash(delta: float) -> void:
	if _lash_age < 0.0:
		return
	var before := _lash_age
	_lash_age += delta
	var warn := GameManager.warn_time(lash_warn)
	hazard.position = Vector2(_lash_x, -40)
	if before < warn and _lash_age >= warn:
		AudioManager.play_at(&"sac_kamci", to_global(Vector2(_lash_x, -20)))
		GameFeel.shake(2.5)
		GameFeel.spawn_dust(get_parent(), to_global(Vector2(_lash_x, 0)), 0.9)
	if _lash_age >= warn and _lash_age < warn + lash_time:
		hazard.strike()
	elif _lash_age > warn + lash_time + 0.5:
		_lash_age = -1.0


func _draw() -> void:
	_draw_strands()
	if _lash_age < 0.0:
		return
	var warn := GameManager.warn_time(lash_warn)
	var reach := size.y
	if _lash_age < warn:
		reach = lerpf(size.y * 0.35, size.y * 0.62, _lash_age / warn)
		draw_rect(Rect2(_lash_x - 15, -2, 30, 2), Color(0.85, 0.12, 0.12, 0.35 + 0.35 * sin(_lash_age * 40.0)))
	elif _lash_age > warn + lash_time:
		reach = size.y * (1.0 - (_lash_age - warn - lash_time) / 0.5)
	for i in 13:
		var shift := (i - 6) * 2.1
		var points := PackedVector2Array()
		for step in 14:
			var t := step / 13.0
			points.append(Vector2(_lash_x + shift * (1.0 - t * 0.55) + sin(t * 9.0 + i + _sway * 16.0) * 2.4 * (1.0 - t * 0.4), -size.y + reach * t))
		draw_polyline(points, [Color("0b0a12"), Color("1d1a28"), Color("322d40")][i % 3], 2.0 if i % 2 else 1.0)


# Tavandan sarkan seyrek teller: dinlerken hepsi gerilip aşağı uzanır.
func _draw_strands() -> void:
	var stretch := (1.0 - tempo) if not AlbastiIzi.is_gone() else -0.5
	for i in int(size.x / 23.0):
		var x := i * 23.0 + fposmod(i * 7.7, 13.0)
		var length := (16.0 + fposmod(i * 17.3, 34.0)) * (1.0 + stretch * 0.9)
		var points := PackedVector2Array()
		for step in 6:
			var t := step / 5.0
			points.append(Vector2(x + sin(_sway * 1.3 + i + t * 3.0) * 4.0 * t * maxf(tempo, 0.12), -size.y + length * t))
		draw_polyline(points, Color("14121c") if i % 3 else Color("28243a"), 1.0)
