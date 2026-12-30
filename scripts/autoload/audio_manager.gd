extends Node
## Bütün sesler buradan çalınır. Efektler adlarıyla istenir: assets/audio/sfx/<ad>.wav veya <ad>_1, <ad>_2...
## çeşitleri. Dosyası olmayan ses sessizce atlanır. Müzik ve ortam sesi yumuşak geçişle değişir.

signal played(id: StringName)

const SFX_FOLDER := "res://assets/audio/sfx/"
const MUSIC := &"Music"
const SOUND := &"Sound" ## Efekt, ortam ve menü seslerinin ortak kanalı
const AMBIENCE := &"Ambience"
const WORLD := &"World"
const SILENT_DB := -60.0
const VOLUME_BUSES: Array[StringName] = [MUSIC, SOUND, AMBIENCE, WORLD] ## Ayarlardan gürlüğü değişen kanallar

@export var world_voices := 20 ## Aynı anda duyulabilecek konumlu ses sayısı
@export var flat_voices := 8
@export var hearing_distance := 420.0 ## Ekran merkezinden bu kadar uzaktaki ses duyulmaz, px
@export var pitch_variation := 0.07 ## Konumlu sesler her seferinde bu oranda farklı perdeden çalınır
@export var repeat_gap := 3 ## Aynı ses bu kadar fizik karesi içinde yinelenmez
@export var fade := 1.2
@export var intensity_fade := 1.5
@export var duck_attack := 600.0 ## Ağır darbede müziğin kısılma hızı, dB/sn
@export var duck_release := 22.0 ## Geri açılma hızı, dB/sn
@export var layer_db := 0.0 ## Öfke katmanının açıkken gürlüğü

var settings_path := "user://settings.cfg"
var music: AudioStream ## Çalan müziğin temeli; yoksa null
var ambience: AudioStream

var _world: Array[AudioStreamPlayer2D] = []
var _flat: Array[AudioStreamPlayer] = []
var _streams: Dictionary[StringName, Array] = {}
var _last_played: Dictionary[StringName, int] = {}
var _music_player: AudioStreamPlayer
var _ambience_player: AudioStreamPlayer
var _layers: AudioStreamSynchronized
var _intensity_tween: Tween
var _duckers: Array[AudioEffectAmplify] = [] ## Müzik ve ortam; ayardaki gürlüğe dokunmadan kısar
var _duck_db := 0.0
var _duck_hold := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in world_voices:
		var voice := AudioStreamPlayer2D.new()
		voice.bus = WORLD
		voice.max_distance = hearing_distance
		add_child(voice)
		_world.append(voice)
	for i in flat_voices:
		var voice := AudioStreamPlayer.new()
		voice.bus = SOUND
		add_child(voice)
		_flat.append(voice)
	for bus: StringName in [MUSIC, AMBIENCE]:
		var ducker := AudioEffectAmplify.new()
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), ducker)
		_duckers.append(ducker)
	load_settings()
	get_tree().node_added.connect(_on_node_added)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


func _process(delta: float) -> void:
	_duck_hold -= delta
	if _duck_hold <= 0.0:
		_duck_db = 0.0
	for ducker in _duckers:
		var speed := duck_attack if _duck_db < ducker.volume_db else duck_release
		ducker.volume_db = move_toward(ducker.volume_db, _duck_db, speed * delta)


## Dünyadaki bir noktadan gelen ses.
func play_at(id: StringName, at: Vector2) -> void:
	var stream := _request(id)
	if stream == null:
		return
	var voice: AudioStreamPlayer2D = _free_voice(_world)
	voice.stream = stream
	voice.global_position = at
	voice.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	voice.play()


## Konumu olmayan ses: menü, ödül, bölge adı.
func play(id: StringName) -> void:
	var stream := _request(id)
	if stream == null:
		return
	var voice: AudioStreamPlayer = _free_voice(_flat)
	voice.stream = stream
	voice.play()


## `layer` verilirse müzikle eş zamanlı ama sessiz başlar; set_music_intensity() ile açılır.
func play_music(stream: AudioStream, layer: AudioStream = null) -> void:
	if stream == music:
		return
	music = stream
	_layers = null
	if stream != null and layer != null:
		_layers = AudioStreamSynchronized.new()
		_layers.stream_count = 2
		_layers.set_sync_stream(0, stream)
		_layers.set_sync_stream(1, layer)
		_layers.set_sync_stream_volume(1, SILENT_DB)
	_music_player = _crossfade(_music_player, _layers if _layers != null else stream, MUSIC)


func stop_music() -> void:
	play_music(null)


func set_music_intensity(active: bool) -> void:
	if _layers == null:
		return
	if _intensity_tween != null:
		_intensity_tween.kill()
	var layers := _layers
	_intensity_tween = create_tween()
	_intensity_tween.tween_method(
			func(gain: float) -> void: layers.set_sync_stream_volume(1, linear_to_db(maxf(gain, 0.001))),
			db_to_linear(layers.get_sync_stream_volume(1)),
			db_to_linear(layer_db) if active else 0.0, intensity_fade)


## `seconds` verilirse ses o kadar sürede değişir (yangından Oba'ya).
func play_ambience(stream: AudioStream, seconds := fade) -> void:
	if stream == ambience:
		return
	ambience = stream
	_ambience_player = _crossfade(_ambience_player, stream, AMBIENCE, seconds)


## Ağır darbede müzik ve ortam bir an çekilir; darbe öne çıkar.
func duck(db: float, hold: float) -> void:
	if db < _duck_db or _duck_hold <= 0.0 and db < 0.0:
		_duck_db = db
		_duck_hold = hold


## Yeraltında dünya sesleri yankılanır.
func set_echo(active: bool) -> void:
	AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(WORLD), 0, active)


## Kanal gürlüğü 0–1 arasıdır ve ayar dosyasında saklanır.
func get_volume(bus: StringName) -> float:
	return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(bus))


func set_volume(bus: StringName, volume: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(bus), clampf(volume, 0.0, 1.0))


func save_settings() -> void:
	var file := ConfigFile.new()
	SafeConfig.read(file, settings_path) # Aynı dosyadaki görüntü ayarları korunur.
	for bus: StringName in VOLUME_BUSES:
		file.set_value("audio", bus, get_volume(bus))
	var error := SafeConfig.save(file, settings_path)
	if error != OK:
		push_error("Ayarlar yazılamadı: %s" % error_string(error))


func load_settings() -> void:
	var file := ConfigFile.new()
	if SafeConfig.read(file, settings_path) != OK:
		return
	for bus: StringName in VOLUME_BUSES:
		set_volume(bus, float(file.get_value("audio", bus, get_volume(bus))))


## Çalınacak dosyayı seçer. Ses yoksa veya az önce çalındıysa null döner.
## Sesi çalmadan önce diskten okur.
func prepare(id: StringName) -> void:
	if not id.is_empty() and not _streams.has(id):
		_streams[id] = _load_variants(id)


func _request(id: StringName) -> AudioStream:
	if id.is_empty():
		return null
	var now := Engine.get_physics_frames()
	if now - _last_played.get(id, -repeat_gap) < repeat_gap:
		return null
	prepare(id)
	if _streams[id].is_empty():
		return null
	_last_played[id] = now
	played.emit(id)
	return _streams[id].pick_random()


func _load_variants(id: StringName) -> Array:
	var single := "%s%s.wav" % [SFX_FOLDER, id]
	if ResourceLoader.exists(single):
		return [load(single)]
	var variants := []
	while ResourceLoader.exists("%s%s_%d.wav" % [SFX_FOLDER, id, variants.size() + 1]):
		variants.append(load("%s%s_%d.wav" % [SFX_FOLDER, id, variants.size() + 1]))
	return variants


## Boştaki çalar; hepsi doluysa en eskisi. Verilen çalar sıranın sonuna geçer.
func _free_voice(voices: Array) -> Node:
	var chosen: Node = voices[0]
	for voice: Node in voices:
		if not voice.playing:
			chosen = voice
			break
	voices.erase(chosen)
	voices.append(chosen)
	return chosen


func _crossfade(old: AudioStreamPlayer, stream: AudioStream, bus: StringName, seconds := fade) -> AudioStreamPlayer:
	if old != null:
		var tween := create_tween()
		tween.tween_property(old, "volume_linear", 0.0, seconds)
		tween.tween_callback(old.queue_free)
	if stream == null:
		return null
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = bus
	player.volume_linear = 0.0
	add_child(player)
	player.play()
	create_tween().tween_property(player, "volume_linear", 1.0, seconds)
	return player


func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		if not node.pressed.is_connected(_on_button_pressed):
			node.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	play(&"ui_select")


# Menü açılırken ilk düğmenin seçilmesi ses çıkarmaz, yalnızca tuşla gezinmek çıkarır.
func _on_focus_changed(_control: Control) -> void:
	if Input.is_action_pressed(&"ui_up") or Input.is_action_pressed(&"ui_down"):
		play(&"ui_move")
