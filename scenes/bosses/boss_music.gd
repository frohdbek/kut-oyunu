class_name BossMusic
extends Node
## Boss müziklerinin yuvaları (OT-157): her formun kendi dosyası olabilir. Ad: <boss>_<form>, zafer anı <boss>_son.
## Önce oyunun yanındaki `muzik` klasörüne, sonra projenin içine bakılır; .ogg, .mp3 ve .wav okunur.
## Formun dosyası yoksa bir önceki formunki sürer; o da yoksa arenanın eski müziği ve öfke katmanı çalar.
## Yuvaların listesi ve ölçüleri: docs/muzik_listesi.md

const BUILT_IN := "res://assets/audio/music/boss/"
const LOOPS := "donus.json" ## Dönüş yeri baştan başka olan parçalar: ad → saniye
const TYPES: Array[String] = ["ogg", "mp3", "wav"]

static var outside := "" ## Oyunun yanındaki klasör; testler değiştirir

var form := 0 ## Çalan form; 0 müzik yok

var _arena: BossArena
var _tracks: Dictionary[int, AudioStream] = {} ## Oyuncunun kendi parçaları: form → parça
var _end: AudioStream


static func folders() -> Array[String]:
	if outside.is_empty():
		outside = OS.get_executable_path().get_base_dir().path_join("muzik")
	return [outside, BUILT_IN]


## Yuvadaki parça; yoksa null. Son sesi döngüsüz, öbürleri döngülüdür.
static func find(slot: String, loops := true) -> AudioStream:
	for folder in folders():
		for type in TYPES:
			var path := folder.path_join("%s.%s" % [slot, type])
			var stream := _read(path, type)
			if stream != null:
				_set_loop(stream, loops, _loop_start(folder, slot))
				return stream
	return null


static func _read(path: String, type: String) -> AudioStream:
	if path.begins_with("res://"):
		return load(path) if ResourceLoader.exists(path) else null
	if not FileAccess.file_exists(path):
		return null
	var stream: AudioStream
	match type:
		"ogg": stream = AudioStreamOggVorbis.load_from_file(path)
		"mp3": stream = AudioStreamMP3.load_from_file(path)
		"wav": stream = AudioStreamWAV.load_from_file(path)
	if stream == null or stream.get_length() <= 0.0:
		push_warning("Müzik okunamadı: " + path)
		return null
	return stream


static func _loop_start(folder: String, slot: String) -> float:
	var path := folder.path_join(LOOPS)
	if not FileAccess.file_exists(path):
		return 0.0
	var starts: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return maxf(float(starts.get(slot, 0.0)), 0.0) if starts is Dictionary else 0.0


static func _set_loop(stream: AudioStream, loops: bool, start: float) -> void:
	if stream is AudioStreamWAV:
		var wave := stream as AudioStreamWAV
		wave.loop_mode = AudioStreamWAV.LOOP_FORWARD if loops else AudioStreamWAV.LOOP_DISABLED
		wave.loop_begin = int(start * wave.mix_rate)
		wave.loop_end = int(wave.get_length() * wave.mix_rate)
	elif stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
		stream.set(&"loop", loops)
		stream.set(&"loop_offset", start)


func setup(arena: BossArena) -> void:
	_arena = arena
	for i in range(1, arena.boss.form_count() + 1):
		var track := find("%s_%d" % [arena.boss_id, i])
		if track != null:
			_tracks[i] = track
	_end = find(arena.boss_id + "_son", false)


func start() -> void:
	_play(_arena.boss.form())


func stop() -> void:
	form = 0
	AudioManager.stop_music()


## Savaş kazanıldı: varsa kapanış parçası bir kez çalar.
func play_end() -> void:
	if _end != null:
		AudioManager.play_music(_end)


## Formun parçası; yoksa kendinden önceki en yakın formunki.
func track_for(which: int) -> AudioStream:
	for i in range(which, 0, -1):
		if _tracks.has(i):
			return _tracks[i]
	return null


func _process(_delta: float) -> void:
	if form != 0 and is_instance_valid(_arena.boss) and not _arena.boss.is_dead() and _arena.boss.form() != form:
		_play(_arena.boss.form())


func _play(which: int) -> void:
	form = which
	var track := track_for(which)
	if track != null:
		AudioManager.play_music(track)
	else:
		AudioManager.play_music(_arena.music, _arena.rage_music)
