class_name RoadMusic
extends Node
## Yoldaki mini boss'un müziği (OT-164): arenası olmayan Tuğrul, Temir Kan ve Yutpa için. Alp'i görünce `<yuva>_1` başlar,
## canı yarıya inince `_2` gelir, yenilince `_son` bir kez çalar. Dosya yoksa hiçbir şey değişmez: bölgenin sesi sürer.
## Yuvaların yeri ve ölçüsü BossMusic ile aynıdır (docs/muzik_listesi.md).

const FAR := 620.0 ## Bundan uzaklaşan alp dövüşten kaçmıştır, px
const PATIENCE := 4.0 ## Kaçınca ya da gözden kaybolunca müziğin susma süresi, sn
const RAGE_AT := 0.5

var _tracks: Array[AudioStream] = []
var _end: AudioStream
var _playing: AudioStream
var _away := 0.0
var _is_over := false

@onready var _foe: Enemy = get_parent()


func _ready() -> void:
	for form in [1, 2]:
		_tracks.append(BossMusic.find("%s_%d" % [_foe.music_slot, form]))
	_end = BossMusic.find(_foe.music_slot + "_son", false)
	_foe.died.connect(_on_died)


func _exit_tree() -> void:
	_stop()


func _physics_process(delta: float) -> void:
	if _is_over:
		return
	if _foe.is_dead() or _foe.target == null or _foe.target.is_dead():
		_stop()
		return
	var is_near: bool = _foe.global_position.distance_to(_foe.target.global_position) < FAR
	var is_fighting := is_near and _foe.state_machine.current.name != &"Idle"
	_away = 0.0 if is_fighting else _away + delta
	if is_fighting:
		_play(_track())
	elif _away > PATIENCE:
		_stop()


## İkinci parçası olmayan dövüş birincisiyle sürer.
func _track() -> AudioStream:
	var is_raging := _foe.health.current <= _foe.health.max_health * RAGE_AT
	return _tracks[1] if is_raging and _tracks[1] != null else _tracks[0]


func _play(track: AudioStream) -> void:
	if track == null or track == _playing:
		return
	_playing = track
	AudioManager.play_music(track)


## Yalnızca kendi parçasını susturur: araya giren boss'un müziğine dokunmaz.
func _stop() -> void:
	if _playing != null and AudioManager.music == _playing:
		AudioManager.stop_music()
	_playing = null


func _on_died(_who: Enemy) -> void:
	_is_over = true
	_stop()
	if _end != null:
		AudioManager.play_music(_end)
