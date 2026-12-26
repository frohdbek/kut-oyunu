extends SceneTree
## Tamu testi: bölüm açılır, alp ocağın yanında yerde durur; Yer Ucu ile karşılıklı geçit; ocak dinlenme yeri;
## Yek; üst kattan otağa inilir ve geri çıkılır (karo haritasında arama).
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_tamu.gd

const TAMU := "res://scenes/levels/tamu/tamu.tscn"
const YER_UCU := "res://scenes/levels/yer_ucu/yer_ucu.tscn"
const SOLID: Array[StringName] = [&"earth", &"stone"]
const JUMP_ROWS := 3 ## Zıplamanın eriştiği karo (56 px)
const JUMP_COLS := 5

var _failures := 0
var _tiles: TileMapLayer
var _boards: Dictionary[Vector2i, bool] = {} ## Karo olmayan basamaklar: kıl köprüler ve batan taşlar


func _initialize() -> void:
	_run()


func _run() -> void:
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	var level: Node = load(TAMU).instantiate()
	root.add_child(level)
	await _frames(30)
	var player: CharacterBody2D = level.player
	_check("alp ocağın yanında yerde", player.is_on_floor())
	_check("bölümün tamamı yeraltı", level.deep_y < 0.0)
	# OD-26: alp'in kutu Tamu'yu aydınlatır, Peri Yüzüğü takılınca söner
	var kut: Node2D = player.get_node("KutLight")
	_check("alp'in kutu ışık saçıyor", kut.lit > 0.9 and kut._lights.size() == 2 and kut.global_position.distance_to(player.global_position) < 40.0)
	var game: Node = root.get_node("GameManager")
	var slots: Array = game.talisman_slots.duplicate()
	var ring: Resource = load("res://data/talismans/peri_yuzugu.tres")
	ring.grant(player)
	player.put_on(ring)
	await _frames(60)
	_check("Peri Yüzüğü takılıyken ışık yok", player.worn_talismans().has(ring) and kut.lit < 0.01)
	game.talisman_slots.assign(slots)
	await _frames(60)
	_check("yüzük çıkınca ışık dönüyor", kut.lit > 0.9)
	var graphics: Node = root.get_node("GraphicsSettings")
	var effects: int = graphics.effects
	graphics.effects = 0
	_check("Düşük efektte hale yok, ışık var", kut.self_modulate.a == 0.0 and kut._lights.keys()[0].energy > 0.5)
	graphics.effects = effects
	var exit: Node = level.get_node("ExitToYerUcu")
	_check("geçit Yer Ucu'na", exit.target_level == YER_UCU and exit.exit_id == "yer_tamu")
	_check("dinlenme yeri Erlik'in ocağı", level.get_node("Ocak").tree_id == "tamu_ocak")
	var yek: Node = level.get_node("Yek1")
	_check("Yek düşman ve kendi sayıları", yek.is_in_group(&"enemies") and yek.stats.display_name == "Yek")
	_check("Yek kendi çiziminde (OD-11d)", yek.visual.sprite.sprite_frames.resource_path.ends_with("yek_frames.tres"))
	# OD-11: Tamu'ya özgü düşmanlar yerde ve uyanık değil
	var misplaced: Array[String] = []
	var kinds := {}
	for enemy: CharacterBody2D in get_nodes_in_group(&"enemies"):
		kinds[enemy.stats.display_name] = true
		# Uçanlar (Kuzgun ailesi) yere basmaz
		var grounded: bool = enemy.is_on_floor() or enemy.get("on_ceiling") == true or "dive_attack" in enemy or enemy.stats.display_name == "Üzüt" or enemy.is_in_group(&"bosses")
		if not grounded or enemy.state_machine.current.name not in [&"Idle", &"Asleep", &"Landed"]:
			misplaced.append(enemy.name)
	_check("düşmanlar yerinde %s" % [misplaced], misplaced.is_empty())
	_check("Örs Kurbağası, Kordoy ve Aldaçı Tamu'da", kinds.has("Örs Kurbağası") and kinds.has("Kordoy") and kinds.has("Aldaçı"))
	_tiles = level.get_node("Tiles")
	for board: Node2D in get_nodes_in_group(&"traps"):
		var half: float = board.length * 0.5 if "creak_time" in board else 24.0 if "crack_sound" in board else 0.0
		for x in range(int(board.position.x - half), int(board.position.x + half), 16):
			_boards[_tiles.local_to_map(Vector2(x, board.position.y))] = true
	var start := _tiles.local_to_map(player.global_position + Vector2(0, -4))
	var otag := Vector2i(142, 101)
	var down := _reachable(start)
	_check("ocaktan otağa iniliyor", down.has(otag))
	var up := _reachable(otag)
	var top := 99
	for c: Vector2i in up:
		top = mini(top, c.y)
	_check("otağdan ocağa geri çıkılıyor (%d)" % top, up.has(start))
	for place: Array in [["kıl köprülerin altı", Vector2i(110, 41)], ["demirhanenin doğusu", Vector2i(225, 57)], ["Pay-Tengis'in batı kıyısı", Vector2i(20, 61)],
			["sarı çöl", Vector2i(200, 79)], ["adakların odası", Vector2i(30, 101)]]:
		_check("%s: gidiliyor ve dönülüyor" % place[0], down.has(place[1]) and _reachable(place[1]).has(start))
	# MD-01: hanın kendi boyundan saydıkları
	for enemy in get_nodes_in_group(&"enemies"):
		enemy.queue_free()
	var spot: Node = level.get_node("DamgaliTaslar")
	player.respawn(spot.global_position)
	await _frames(12)
	_check("alp damgalı taşların yanında", player.is_on_floor() and spot.look.player == player)
	for i in 2:
		spot.look.interacted.emit()
		await _frames(2)
	_check("damgalı taşlar okunuyor ve kayda geçiyor", "Yine de saydım" in level.hud.subtitle_label.text and root.get_node("GameManager").has_flag("tamu:boy_taslari"))
	# Kırık yazıt (MD-37): yarısı yoksa birleşmez; eski kayıtta alınmış yarı da olur
	var stone: Node = level.get_node("KirikYazit")
	var heybe: Node = level.get_node("Heybe")
	player.respawn(stone.global_position)
	await _frames(12)
	_check("alp kırık yazıta yetişiyor", stone.look.player == player)
	stone.look.interacted.emit()
	_check("yarısı olmayan birleştiremiyor", not game.has_flag(stone.flag) and stone.half.visible and "Kök…" in level.hud.subtitle_label.text)
	game.from_dict({"flags": ["esya:balbal_tasi"]}) # Taşı bu sürümden önce almış kayıt
	heybe.tab = heybe.Tab.GOODS
	var lore := func() -> String: return "".join(heybe._tab_items().map(func(item: Resource) -> String: return item.description))
	_check("eski kayıtta taş yarım görünüyor, sır yok", "…ü adadım" in lore.call() and not "Kökü" in lore.call())
	stone.look.interacted.emit()
	_check("iki parça birleşiyor, kayda geçiyor", game.has_flag(stone.flag) and stone.whole.visible and not stone.half.visible)
	stone.look.interacted.emit()
	_check("satır bütün okunuyor", "Kökü adadım, kutu adadım" in level.hud.subtitle_label.text)
	_check("Heybe'deki taş da tamamlandı, tek eşya", "Kökü adadım" in lore.call() and not "…ü adadım" in lore.call())
	game.from_dict({})
	save.load_game()
	_check("birleşme kayıttan geliyor", "Kökü adadım" in lore.call())
	_check("ataların yankısı: kök, tözdür (MD-02)", "Töz, kök" in level.get_node("YankiAdak").line)
	_check("Erlik'in yankısı: adak ve gün (MD-04)", "Günü geldi" in level.get_node("OtagYanki").line)
	level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _kind(cell: Vector2i) -> StringName:
	var data := _tiles.get_cell_tile_data(cell)
	return &"" if data == null else data.get_custom_data("kind")


func _solid(cell: Vector2i) -> bool:
	return _kind(cell) in SOLID


## Alp'in durabileceği yer: kendisi ve üstündeki iki karo dolu değil, altı dolu ya da tahta.
func _stands(cell: Vector2i) -> bool:
	for up in 3:
		if _solid(cell + Vector2i(0, -up)):
			return false
	var below := _kind(cell + Vector2i.DOWN)
	return below in SOLID or below == &"wood" or _boards.has(cell + Vector2i.DOWN)


## Yürüme, düşme ve zıplamayla erişilen duruş yerleri.
func _reachable(start: Vector2i) -> Dictionary:
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	var rect := _tiles.get_used_rect()
	while not queue.is_empty():
		var at: Vector2i = queue.pop_front()
		for dx in range(-JUMP_COLS, JUMP_COLS + 1):
			for dy in range(-JUMP_ROWS, 16):
				var to := at + Vector2i(dx, dy)
				if seen.has(to) or not rect.has_point(to) or not _stands(to):
					continue
				if dy < 0 and not _clear_column(at, dy):
					continue
				if absi(dx) > 1 and dy >= 0 and dy < 1 and not _clear_row(at, dx):
					continue
				seen[to] = true
				queue.append(to)
	return seen


## Zıplarken başın üstü kaya olmamalı (tahtanın içinden geçilir).
func _clear_column(at: Vector2i, dy: int) -> bool:
	for up in range(1, -dy + 3):
		if _solid(at + Vector2i(0, -up)):
			return false
	return true


func _clear_row(at: Vector2i, dx: int) -> bool:
	var step := signi(dx)
	for i in range(1, absi(dx) + 1):
		if _solid(at + Vector2i(i * step, 0)) or _solid(at + Vector2i(i * step, -1)):
			return false
	return true


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
