extends SceneTree
## Takılma ölçümü: silah değiştirme (F), Heybe'den zırh ve silah seçme, geçide yaklaşma, geçiş ve uzaklaşma
## sırasındaki en uzun kareyi yazar. Başka iş koşmazken, ayrı bir APPDATA ile çalıştır:
## godot --path . --resolution 1920x1080 --windowed -s res://tools/takilma.gd

const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "magara/tepegoz_magarasi.tscn"

var _last := 0
var _worst := 0.0
var _player: Node


func _initialize() -> void:
	process_frame.connect(func() -> void:
		var now := Time.get_ticks_usec()
		_worst = maxf(_worst, (now - _last) / 1000.0)
		_last = now)
	_run()


func _run() -> void:
	await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 60
	AudioServer.set_bus_mute(0, true)
	var save: Node = root.get_node("SaveManager")
	var game: Node = root.get_node("GameManager")
	save.save_path = "user://takilma.json"
	save.delete_save()
	game.new_game()
	game.leave_giris()
	game.skip_boss_intros = true
	for flag: String in ["weapon:balta", "weapon:yay", "weapon:gurz", "weapon:mizrak", "weapon:comak", game.ARMOR + "kuyak",
			game.ARMOR + "golge_zirhi", game.ARMOR + "kam_elbisesi", game.ARMOR + "abasi"]:
		game.set_flag(flag)
	game.weapon_slots[1] = "balta"
	await root.get_node("ScreenFade").change_scene(ORMAN)
	_player = current_scene.get("player")
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	await _rest(4.0)
	await _measure("duruyor", func() -> void: pass, 1.0)
	for i in 4:
		await _measure("F ile silah", _press.bind(KEY_F), 0.6)
	var heybe: Node = current_scene.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node.has_method("use_selected"))[0]
	heybe.open()
	await _rest(0.6)
	for tab: int in [1, 0]:
		heybe.show_tab(tab)
		await _rest(0.4)
		for i: int in heybe.items.size():
			var what: String = heybe.items[i].display_name
			await _measure("seçince: " + what, heybe.select.bind(i), 0.3)
			_worst = 0.0
			var began := Time.get_ticks_msec()
			heybe.use_selected()
			while _player.get("_sheet") not in [null, ""] and Time.get_ticks_msec() - began < 2000:
				await process_frame
			var late := Time.get_ticks_msec() - began
			await _measure("kuşanınca (%d ms sonra): %s" % [late, what], func() -> void: pass, 0.4)
	heybe.close()
	var gate: Node2D
	for node in current_scene.find_children("*", "Area2D", true, false):
		if str(node.get("target_level")).ends_with(MAGARA):
			gate = node
	var near: Vector2 = gate.global_position + gate.arrival_offset * 3.0
	await _measure("geçide yaklaşınca (mağara yükleniyor)", _player.respawn.bind(near), 5.0)
	var far: Vector2 = _player.global_position - Vector2(2600, 0)
	await _measure("geçitten uzaklaşınca", _player.respawn.bind(far), 3.0)
	await _measure("yeniden yaklaşınca", _player.respawn.bind(near), 5.0)
	var old: Node = current_scene
	_player.respawn(gate.global_position)
	await _measure("geçiş", func() -> void: pass, 3.0)
	print("  geçti: ", current_scene != old and current_scene.scene_file_path.ends_with(MAGARA))
	save.delete_save()
	quit()


func _measure(what: String, action: Callable, time: float) -> void:
	_worst = 0.0
	action.call()
	await _rest(time)
	print("TAKILMA %-46s en uzun kare %6.1f ms" % [what, _worst])


func _rest(time: float) -> void:
	await create_timer(time, true, false, true).timeout


func _press(key: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key
		event.keycode = key
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame
