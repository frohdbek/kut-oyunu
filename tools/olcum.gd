extends SceneTree
## Performans ölçümü: her yer için yükleme süresi, kare süresi ve görüntü belleği. Gerçek zamanda, eşitlemesiz çalışır.
## Çalıştırma (tek başına, başka iş koşmazken): godot --path . --disable-vsync --resolution 1920x1080 --windowed
##   -s res://tools/olcum.gd -- [yer adı]...   Kayıt ayrı bir APPDATA altında olmalı.

const PLACES := {
	oba = ["res://scenes/levels/oba/yagmalanmis_oba.tscn", Vector2(900, 288)],
	orman = ["res://scenes/levels/orman/kara_orman.tscn", Vector2(2680, 384)],
	yelbegen = ["res://scenes/levels/orman/kara_orman.tscn", "YelbegenArena", 90.0],
	magara = ["res://scenes/levels/magara/tepegoz_magarasi.tscn", Vector2(2180, 624)],
	tepegoz = ["res://scenes/levels/magara/tepegoz_magarasi.tscn", "TepegozArena", 170.0],
	ak_yazi = ["res://scenes/levels/yazi/ak_yazi.tscn", Vector2(3500, 320)],
	bayterek = ["res://scenes/levels/bayterek/bayterek_dallari.tscn", Vector2(544, 1440)],
	tamu = ["res://scenes/levels/tamu/tamu.tscn", Vector2(1330, 480)],
	erlik = ["res://scenes/levels/tamu/tamu.tscn", "ErlikArena", 200.0],
}
const SAMPLE := 3.0 ## Her ayarda ölçülen süre, sn

var _player: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	await process_frame
	var save: Node = root.get_node("SaveManager")
	var game: Node = root.get_node("GameManager")
	save.save_path = "user://olcum.json"
	save.delete_save()
	game.skip_boss_intros = true
	AudioServer.set_bus_mute(0, true)
	print("EKRAN KARTI ", RenderingServer.get_video_adapter_name(), " pencere ", root.size)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var wanted := OS.get_cmdline_user_args()
	for id: String in PLACES:
		if not wanted.is_empty() and id not in wanted:
			continue
		game.new_game()
		game.leave_giris()
		await _measure(id)
	save.delete_save()
	quit()


func _measure(id: String) -> void:
	var place: Array = PLACES[id]
	var began := Time.get_ticks_usec()
	var scene: PackedScene = load(place[0])
	var loaded := Time.get_ticks_usec()
	var level: Node = scene.instantiate()
	root.add_child(level)
	current_scene = level
	await process_frame
	await process_frame
	var opened := Time.get_ticks_usec()
	_player = level.player
	var at: Vector2 = place[1] if place[1] is Vector2 else level.get_node(place[1]).global_position + Vector2(place[2], 0)
	_player.respawn(at)
	_player.camera.reset_smoothing()
	await _sample(2.0)
	var row := "%-9s yükleme %5d ms, açılış %4d ms |" % [id, (loaded - began) / 1000, (opened - loaded) / 1000]
	for effects: int in [2, 0]:
		root.get_node("GraphicsSettings").effects = effects
		await _sample(0.5)
		row += " %s: %s |" % ["Yüksek" if effects == 2 else "Düşük", await _sample(SAMPLE)]
	print("%s görüntü belleği %d MB, çizim %d" % [row, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	level.queue_free()
	await process_frame
	await process_frame


## Kare süreleri: ortanca, %99 ve en uzun; ekran kartının ortalama payı (ms)
func _sample(seconds: float) -> String:
	var times: Array[float] = []
	var gpu := 0.0
	var began := Time.get_ticks_usec()
	var last := began
	while last - began < seconds * 1e6:
		_player.health.current = _player.health.max_health
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		gpu += RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
		last = now
	times.sort()
	return "%.1f / %.1f / %.0f ms, kart %.1f" % [times[times.size() / 2], times[int(times.size() * 0.99)], times[-1], gpu / times.size()]
