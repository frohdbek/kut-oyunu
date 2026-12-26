extends SceneTree
## GN-02 testi: Bayterek'in katları. Alp kök dibinden yuvaya bütün katları gerçek tuşlarla tırmanır (kaz, Demir Kazık'ın
## yıldızları, ay basamakları dahil); yel, yıldırım, güneş ve gölge, Yayuçı'nın soruları, kartal sureti, yeni ödüller.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_bayterek_genis.gd

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
const TRIES := 6
## Tırmanışın durakları: karo (x, zemin satırı) ya da basılacak düğümün adı
const TRUNK := [[48.5, 161], [40, 158], [47, 155], [57, 152], "CurukKertik2", [40, 146], [47, 143], [57, 140], "CurukKertik5", [40, 134],
		[47, 131], [57, 128], "CurukKertik8", [40, 122], [47, 119], [57, 116], [50, 113], [56, 111], [66, 112]]
const CLOUDS := [[98, 112], "Bulut1", "Bulut2", "Bulut3", [94, 100], [80, 100], "Bulut4", "Bulut5", [64, 100], [42, 100], "Bulut6", "Bulut7", [29, 91]]
const POLE := [[103, 91], [102, 88], [105, 85], [101.5, 82], [96, 79], [76, 79]]
const MOON := [[19.5, 79], [19.5, 76], "AyBasamak1", "AyBasamak2", "AyBasamak3", [36, 64], [60, 64], "AyBasamak4", "AyBasamak5", "AyBasamak6",
		"AyBasamak7", [86, 61], [101.5, 61]]
const SUN := [[101.5, 58], [105, 55], [101.5, 52], [96, 49], [64, 49], "CurukDal", [53, 49], [26, 49]]
const NEST := [[20, 46], [24.5, 43], [30, 40], [43, 40], [47.5, 37], [52.5, 34], [47.5, 31], [52.5, 28], [47.5, 25], [52.5, 22], [49, 19], [49, 16]]
const HIDDEN := [[35.5, 64], "AyGizli1", "AyGizli2", [18, 65]]
const HOLLOW := [[26, 49], [15.5, 56], [18, 53], [21, 51], [26, 49]]

var _failures := 0
var _save: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	root.get_node("GameManager").skip_boss_intros = true
	await _open()
	_floors()
	await _lightning()
	await _sun()
	await _climbs()
	await _riddle()
	await _rewards()
	_stand(Vector2(25, 49))
	await _climb("yuvaya çıkış", NEST) # En son: yuvada savaş başlar
	await _effigy()
	await _close()
	await _open()
	_check("yel düğümü, kazlar ve bulut kapısı kayıtta", _level.get_node("YelDugumu").is_still and _level.get_node("GokKazi").is_awake
			and _level.get_node("KazInis").is_awake and _level.get_node("BulutKapi").is_open)
	await _close()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _floors() -> void:
	var floors: Array = _level.get_node("Katlar").floors
	var skies := {}
	for look: Resource in floors:
		skies[look.sky.resource_path] = true
	_check("sekiz kat, yedi ayrı gök (%d, %d)" % [floors.size(), skies.size()], floors.size() == 8 and skies.size() == 7)


func _climbs() -> void:
	for i in 7: # Yıldırım ayrı sınandı, tırmanışı rastlantıya bırakmasın
		_level.get_node("Yildirim%d" % (i + 1)).queue_free()
	await _frames(2)
	_stand(Vector2(44, 164))
	await _climb("gövdenin dokuz kertiği", TRUNK)
	await _climb("bulut katı (yel eserken)", CLOUDS)
	await _goose()
	await _climb("Demir Kazık'a basamaklar", POLE)
	await _wheel()
	await _climb("yıldızlardan sonra bulut kapısı önü", [[30, 79]])
	_check("kapı kapalıyken geçilmiyor", not await _hop([22, 79]))
	_stand(Vector2(19.5, 79))
	await _climb("ay dalı", MOON)
	await _climb("güneş dalı", SUN)
	_stand(Vector2(25, 49))
	await _climb("gürz kovuğunun önü ve geri çıkış", HOLLOW)
	await _hidden()
	await _descent()


func _goose() -> void:
	var goose: Node2D = _level.get_node("GokKazi")
	var seal: Node2D = _level.get_node("KazDugumu")
	_reach_knot(seal, Vector2(30, 91))
	_check("kaz uykuda", not goose.is_awake)
	seal.untie()
	_stand(Vector2(29, 91))
	_check("kazın sırtına çıkılıyor", await _hop("GokKazi"))
	for i in 900:
		await physics_frame
		if goose.global_position.x > 82 * 16:
			break
	await _frames(30)
	_check("kaz alp'i karşı dala taşıyor (%d)" % int(_player.global_position.x / 16.0), _player.is_on_floor() and _player.global_position.x > 81 * 16)
	await _climb("kazdan inilen dal", [[90, 91]])


func _wheel() -> void:
	var wheel: Node2D = _level.get_node("DemirKazik")
	var over := false
	for attempt in TRIES:
		_stand(Vector2(74.4, 79))
		await _frames(attempt * 17) # Her denemede başka bir anda
		var on: Node2D = null
		for i in 900: # Yakına gelen ilk basamağa
			await physics_frame
			for step: Node2D in wheel.steps:
				var away := step.global_position - _player.global_position
				if away.x < -50.0 and away.x > -100.0 and absf(away.y) < 34.0:
					on = step
			if on != null:
				break
		if on == null or not await _hop(on):
			continue
		for i in 900:
			await physics_frame
			if not _player.is_on_floor() or _player.global_position.x < 56.8 * 16 and absf(_player.global_position.y - 79 * 16) < 40.0:
				break
		if _player.is_on_floor() and await _hop([50, 79], true):
			over = true
			break
	_check("Demir Kazık'ın yıldızlarıyla karşıya geçiliyor", over)


func _hidden() -> void:
	var seal: Node2D = _level.get_node("AyDugumu")
	_reach_knot(seal, Vector2(34.6, 64))
	_stand(Vector2(35.5, 64))
	await _frames(20)
	seal.untie()
	await _frames(20)
	_check("bulut çekilince gizli basamaklar sönmüyor", _level.get_node("AyGizli1").is_held and _level.get_node("AyGizli2").is_held)
	var begin := Engine.get_physics_frames()
	await _climb("ayın önü açılınca ata tılsımına", HIDDEN, 1)
	_check("süre yetiyor (%.1f sn)" % ((Engine.get_physics_frames() - begin) / 60.0), Engine.get_physics_frames() - begin < seal.hold_time * 60.0)


func _descent() -> void:
	var goose: Node2D = _level.get_node("KazInis")
	var seal: Node2D = _level.get_node("KazInisDugumu")
	_reach_knot(seal, Vector2(14.6, 79))
	seal.untie()
	_stand(Vector2(15, 79))
	_check("iniş kazına biniliyor", await _hop("KazInis"))
	await _frames(1200)
	_check("kök dibine iniyor", _player.is_on_floor() and _player.global_position.y > 160 * 16)


func _lightning() -> void:
	_stand(Vector2(82, 112))
	_player.health.reset()
	_check("yıldırım işaretin içindekini vuruyor", await _hurt(400))
	_player.health.reset()


func _sun() -> void:
	_player.respawn(Vector2(79 * 16 + 8, 49 * 16 - 2))
	_check("gölgesiz yer yakıyor", await _hurt(200))
	_player.respawn(Vector2(74 * 16 + 8, 49 * 16 - 2))
	await _frames(70)
	_check("yaprağın gölgesi koruyor", not await _hurt(200))
	var furled: Node2D = _level.get_node("GolgeDali")
	_check("kıvrık dal korumuyor", not furled.covers(furled.global_position))
	_reach_knot(_level.get_node("GolgeDugumu"), Vector2(51, 49))
	furled.open()
	_check("düğümü çözülen dal gölge veriyor", furled.covers(furled.global_position + Vector2(0, -12)))
	furled.close()


func _riddle() -> void:
	var sage: Node2D = _level.get_node("Yayuci")
	var gate: Node2D = _level.get_node("BulutKapi")
	var menu: Node = sage.menu
	_stand(Vector2(38, 79))
	await _frames(10)
	for answers: Array in [[1, 1, 2], [1, 0, 2]]:
		sage.look.interacted.emit()
		for answer: int in answers:
			if menu.buttons().size() > answer:
				menu.choose(answer)
			await process_frame
		await _frames(120)
		var right: bool = answers[1] == 0
		_check("%s cevaplar: kapı %s" % ["doğru" if right else "yanlış", "açık" if right else "kapalı"], gate.is_open == right)
		sage.reset()
	_check("Böri Çağrısı beliriyor", _level.get_node("BoriCagrisi").visible)
	_stand(Vector2(30, 79))
	_check("kapıdan elbiseye geçiliyor", await _hop([19, 79]))


func _effigy() -> void:
	var arena: Node2D = _level.get_node("KaraKusArena")
	_player.health.max_health = 99999.0
	_player.health.reset()
	_player.tin.reset()
	_player.respawn(arena.global_position + Vector2(760, -2))
	await _frames(20)
	_player.respawn(arena.global_position + Vector2(280, -2))
	await _frames(140)
	var chick: Node2D = arena.get_node("Chick1")
	var boss: Node2D = arena.get_node("Boss")
	# Kuşun darbesi hazırlığı kesebilir: oyuncu gibi yeniden dener
	for attempt in 6:
		print("      ruh denemesi %d: %s" % [attempt + 1, _player.state_machine.current.name])
		Input.action_press(&"spirit")
		await _frames(4)
		Input.action_release(&"spirit")
		await _frames(40)
		if _player.is_spirit_out():
			break
	if not _player.is_spirit_out():
		_check("ruh çıktı", false)
		return
	chick.untie()
	_player.spirit.global_position = arena.get_node("Effigy1").global_position + Vector2(0, -24)
	await _frames(40)
	_check("düğüm kartal suretinde kalıyor", chick.is_freed and arena.get_node("Effigy1").is_bound)
	_check("ananın havadaki tüyü inceliyor", boss.chicks_freed == 1)
	_check("kurtulan yavru yeniden bağlanmıyor", not chick.can_be_untied())


func _rewards() -> void:
	var ids := func(list: Array) -> Array: return list.map(func(item: Resource) -> String: return item.id)
	_check("gürz, kam elbisesi, Böri Çağrısı listelerde", ids.call(_player.weapons).has("gurz") and ids.call(_player.armors).has("kam_elbisesi")
			and ids.call(_player.spells).has("bori_cagrisi"))
	var mace: Resource = load("res://data/weapons/gurz.tres")
	_check("gürzün her vuruşu kalkan yarar", (mace.light_combo + [mace.heavy_attack, mace.air_attack, mace.roll_attack]).all(func(a: Resource) -> bool: return a.breaks_guard))
	for name: String in mace.light_combo.map(func(a: Resource) -> String: return a.animation):
		_check("gürz çizimi: %s" % name, mace.frames.has_animation(name + "_windup") and mace.frames.has_animation(name + "_active"))
	for armor: Resource in _player.armors.slice(1):
		_check("%s: her silah için çizim" % armor.id, _player.weapons.all(func(w: Resource) -> bool: return armor.sheets.has(w.id) and ResourceLoader.exists(armor.sheets[w.id])))
	var knot: Node2D = _level.get_node("YelDugumu")
	_player.respawn(Vector2(30 * 16, 112 * 16 - 2))
	_player.facing = -1
	await _frames(5)
	load("res://data/spells/yel_solugu.tres").cast(_player)
	await _frames(60)
	_check("Yel Soluğu yelin düğümünü çözüyor", knot.is_still)
	await _frames(60)
	_check("kara polada yürünüyor", await _hop([16, 112]))
	# Böri Çağrısı öndeki düşmanı serer
	var foe: Node2D = load("res://scenes/enemies/kara_golge/kara_golge.tscn").instantiate()
	foe.position = Vector2(26 * 16, 112 * 16 - 2)
	_level.add_child(foe)
	_stand(Vector2(18, 112))
	await _frames(20)
	_player.facing = 1
	var before: float = foe.health.current
	load("res://data/spells/bori_cagrisi.tres").cast(_player)
	var fell := false
	for i in 360:
		await physics_frame
		fell = fell or foe.state_machine.current.name == &"Fallen"
	_check("Asena'nın gölgesi düşmanı seriyor", fell and foe.health.current < before)


func _reach_knot(seal: Node2D, from: Vector2) -> void:
	var away := seal.global_position.distance_to(from * 16 + Vector2(0, -20))
	_check("%s: dalın ucundan ruh erişiyor (%d px)" % [seal.name, away], away < _player.spirit.tether_length())


func _hurt(limit: int) -> bool:
	var before: float = _player.health.current
	for i in limit:
		await physics_frame
		if _player.health.current < before:
			return true
	return false


func _stand(at: Vector2) -> void:
	_player.respawn(at * 16 + Vector2(0, -2))


func _climb(label: String, stops: Array, tries := TRIES) -> void:
	var last := _player.global_position
	for i in stops.size():
		var done := false
		for attempt in tries:
			if attempt > 0:
				_player.respawn(last)
				await _frames(20)
			if await _hop(stops[i], attempt % 2 == 1):
				done = true
				break
			if i > 0 and stops[i - 1] is String: # Basılan şey yerinde durmuyor: bir önceki duraktan yeniden
				last = _spot(stops[i - 1]) + Vector2(0, -2)
		if not done:
			_check("%s: %s. durak %s, alp %s" % [label, i + 1, stops[i], (_player.global_position / 16.0).round()], false)
			return
		last = _player.global_position
	_check("%s çıkılıyor (%d durak)" % [label, stops.size()], true)


func _spot(stop: Variant) -> Vector2:
	if stop is Array:
		return Vector2(stop[0] * 16 + 8, stop[1] * 16)
	return (stop if stop is Node2D else _level.get_node(stop as String)).global_position


## Alp durağa yürür, gerekince zıplar; vardıysa true.
func _hop(stop: Variant, sprint := false) -> bool:
	var node: Node2D = null if stop is Array else _level.get_node(stop) if stop is String else stop
	var held := 0
	var arrived := false
	for i in 900:
		_player.health.reset()
		var target := _spot(stop)
		var away := target - _player.global_position
		var side := signi(int(away.x))
		var grounded := _player.is_on_floor()
		if grounded and absf(away.y) < 7.0 and absf(away.x) < (22.0 if node != null else 14.0):
			arrived = true
			break
		if away.y < -120.0:
			break # Düştü
		var ready: bool = node == null or not (&"is_lit" in node) or node.is_lit
		var edge := grounded and not _floor_ahead(side)
		var wait := edge and not ready
		_hold(&"move_left", side < 0 and absf(away.x) > 4.0 and not wait)
		_hold(&"move_right", side > 0 and absf(away.x) > 4.0 and not wait)
		_hold(&"roll", sprint and i > 0)
		held -= 1
		if grounded and held < -3 and not wait and (edge and absf(away.x) > 20.0 and away.y < 52.0 or away.y < -8.0 and absf(away.x) < 24.0 or _player.is_on_wall()):
			held = 18
		_hold(&"jump", held > 0)
		await physics_frame
	for action: StringName in [&"move_left", &"move_right", &"roll", &"jump"]:
		_hold(action, false)
	if arrived:
		await _frames(3)
	return arrived


func _hold(action: StringName, down: bool) -> void:
	if down and not Input.is_action_pressed(action):
		Input.action_press(action)
	elif not down and Input.is_action_pressed(action):
		Input.action_release(action)


func _floor_ahead(side: int) -> bool:
	var from := _player.global_position + Vector2(side * 10, -6)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(0, 20), _player.collision_mask)
	query.exclude = [_player.get_rid()]
	return not _player.get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func _open() -> void:
	_level = load(BAYTEREK).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player
	for enemy in get_nodes_in_group(&"enemies"):
		if enemy.scene_file_path.find("kara_kus") < 0:
			enemy.queue_free()
	await _frames(2)


func _close() -> void:
	_level.queue_free()
	await _frames(3)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
