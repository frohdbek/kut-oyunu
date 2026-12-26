extends SceneTree
## Beşinci turun hataları (OT-109 – OT-118): boss arenada savaş başlamadan kıpırdamaz, örs yön tuşlarıyla gezilir,
## at ile binicisi tek katmandır, yılkı hendekleri atlar, eşya kendiliğinden kuşanılmaz, Ocak İyesi'nin sesi vardır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_tur5_hatalar.gd

const ARENAS := {
	"res://scenes/levels/oba/yagmalanmis_oba.tscn": "SariArena",
	"res://scenes/levels/oba/mezar_yolu.tscn": "AlbastiArena",
	"res://scenes/levels/orman/kara_orman.tscn": "YelbegenArena",
	"res://scenes/levels/magara/tepegoz_magarasi.tscn": "TepegozArena",
	"res://scenes/levels/bayterek/bayterek_dallari.tscn": "",
	"res://scenes/levels/tamu/tamu.tscn": "ErlikArena",
}
const DUSK := "res://scenes/levels/giris/gun_batimi.tscn"
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"

var _failures := 0
var _game: Node
var _level: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	var save := root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	_game.leave_giris()
	for path: String in ARENAS:
		await _test_waiting(path)
	await _test_smith()
	await _test_pickups()
	await _test_horse()
	await _test_herd()
	_test_sounds()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _open(path: String) -> void:
	if is_instance_valid(_level):
		_level.queue_free()
		await _frames(2)
	_level = load(path).instantiate()
	root.add_child(_level)
	current_scene = _level
	await _frames(8)


## Alp boss'un dibinde dursa bile savaş arenanın eşiğinden başlar.
func _test_waiting(path: String) -> void:
	await _open(path)
	var arena: Node = get_nodes_in_group(&"boss_arenas")[0]
	var boss: Node2D = arena.boss
	arena.trigger.set_deferred(&"monitoring", false)
	await _frames(20)
	var from := boss.global_position
	var player: Node2D = _level.player
	player.respawn(Vector2(arena.clamp_x(from.x - 90.0, 40.0), arena.global_position.y))
	var moved := 0.0
	for i in 150:
		await physics_frame
		moved = maxf(moved, absf(boss.global_position.x - from.x))
	_check("%s: savaş başlamadan boss yerinde (%.0f px, %s)" % [boss.name if boss.name != &"Boss" else arena.name, moved, boss.state_machine.current.name],
			moved < 3.0 and boss.health.current == boss.health.max_health and not arena.is_fighting)
	_check("%s: beklerken vurulmuyor" % arena.name, boss.is_waiting() and boss._receive_hit(_blow()) == 0
			and boss.health.current == boss.health.max_health)


func _blow() -> RefCounted:
	var hit: RefCounted = load("res://scripts/combat/hit_info.gd").new()
	hit.attack = load("res://data/weapons/sword.tres").light_combo[0]
	hit.damage = 10.0
	return hit


## Dört yönün hepsi: iki sütunlu listede her silaha tuşla varılır, Ayrıl'dan geri dönülür.
func _test_smith() -> void:
	await _open("res://scenes/levels/magara/tepegoz_magarasi.tscn")
	var player: Node = _level.player
	for owned: Resource in player.weapons:
		_game.set_flag(owned.save_flag())
	var smith: Node = _level.get_node("TarkanUsta")
	smith.menu.open(smith, player)
	await _frames(4)
	var rows: Array = smith.menu.buttons()
	_check("örs ilk silahta açılıyor", root.gui_get_focus_owner() == rows[0])
	var seen := {}
	for step: StringName in [&"ui_right", &"ui_down", &"ui_left", &"ui_down", &"ui_right"]:
		await _tap(step)
		seen[root.gui_get_focus_owner()] = true
	seen[rows[0]] = true
	_check("yön tuşlarıyla altı silaha da geçiliyor (%d)" % seen.size(), seen.size() == rows.size() and rows.all(func(row: Button) -> bool: return seen.has(row)))
	await _tap(&"ui_down")
	_check("son satırın altı Ayrıl", root.gui_get_focus_owner() == smith.menu.leave_button)
	await _tap(&"ui_up")
	_check("Ayrıl'dan silahlara dönülüyor", root.gui_get_focus_owner() in rows)
	smith.menu.close()


## Bulunan silah, zırh, takı ve büyü heybeye girer; hiçbiri kendiliğinden kuşanılmaz.
func _test_pickups() -> void:
	_game.new_game()
	_game.leave_giris()
	await _open("res://scenes/levels/magara/tepegoz_magarasi.tscn")
	var player: Node = _level.player
	for path: String in ["res://data/weapons/axe.tres", "res://data/talismans/muska.tres", "res://data/spells/alazlama.tres"]:
		load(path).grant(player)
	player.respawn(_level.get_node("FallenKuyak").global_position)
	await _frames(30)
	_check("eşya bulundu %s" % [_game.flags.keys()], _game.has_flag("weapon:balta") and _game.has_flag("armor:kuyak") and _game.has_flag("taki:muska"))
	_check("silah, zırh, takı ve büyü kendiliğinden kuşanılmıyor", player.weapon.id == "kilic" and player.armor.id == "kaftan"
			and _game.weapon_slots == ["kilic", ""] and _game.talisman_slots == ["", ""] and _game.spell_slots == ["", "", ""])
	_check("söz nereden kuşanılacağını söylüyor", _level.hud.subtitle_label.text.contains("Heybe'den giy"))
	player.equip(load("res://data/weapons/axe.tres"))
	_check("Heybe'den seçilen balta ele alınıyor, kılıç öbür yuvada", player.weapon.id == "balta" and _game.weapon_slots == ["kilic", "balta"])


## At, alp'in hemen gerisinde ve aynı katmanda çizilir: arada kalan bir şey olamaz.
func _test_horse() -> void:
	_game.new_game()
	_game.leave_giris()
	_game.set_flag("at:boz_at")
	await _open(KURGAN)
	var player: Node2D = _level.player
	var horse: Node2D = get_nodes_in_group(&"horses")[0]
	player.respawn(Vector2(horse.global_position.x, player.global_position.y))
	await _frames(20)
	player.mount_horse(horse)
	await _frames(3)
	_check("binince at alp'in hemen arkasında, aynı katmanda (%d < %d, z %d %d)" % [horse.get_index(), player.get_index(), horse.z_index, player.z_index], horse.z_index == player.z_index and horse.get_index() == player.get_index() - 1)
	player.dismount()
	await _frames(3)
	_check("inince de aynı katmanda", horse.z_index == player.z_index and horse.get_index() < player.get_index())


## Sürü bütün hendeklerde: ayağının altı boşken her at sıçrayışının içindedir.
func _test_herd() -> void:
	_game.new_game()
	await _open(DUSK)
	_level.skip_opening()
	_level.set_physics_process(false) # Bölümün kendi sürü olayları karışmasın
	var herd: Node2D = _level.herd
	for ditch: String in ["hendek", "hendek2", "hendek3", "hendek4"]:
		var spot: float = _level.x_at(_level.AT[ditch])
		_level.player.global_position.x = spot
		_level.player.camera.reset_smoothing()
		await _frames(80) # Kamera otursun: ekran dışında kalan sürü silinir
		_level.player.camera.reset_smoothing()
		var hung := 0
		var leapt := {}
		var top := 0.0
		herd.bolt(-1, spot + 420.0)
		for i in 300:
			await physics_frame
			_level.player.global_position.x = spot
			for k: int in herd._heads.size():
				var head: Dictionary = herd._heads[k]
				var below: float = herd._ground(head.x) - head.y
				if head.leap.is_empty():
					hung += int(below > 20.0 and absf(head.speed) > 120.0)
				else:
					leapt[k] = true
					top = maxf(top, minf(head.leap.low, head.leap.high) - head.y)
		_check("%s: sürünün hepsi atlıyor (%d at, %.0f px yükseliyor, havada kayan %d kare)" % [ditch, leapt.size(), top, hung],
				leapt.size() == herd._heads.size() and hung == 0 and top > 18.0)


func _test_sounds() -> void:
	var stats: Resource = load("res://data/enemies/ocak_iyesi.tres")
	var names: Array[StringName] = [stats.alert_sound, stats.death_sound, &"ocak_murmur_1", &"ocak_hurt_1", &"ocak_calm"]
	for path: String in ["ocak_alev", "ocak_kul"]:
		var attack: Resource = load("res://data/attacks/%s.tres" % path)
		names.append_array([attack.windup_sound, attack.swing_sound])
	_check("Ocak İyesi'nin her anının kendi sesi var %s" % [names],
			names.all(func(id: StringName) -> bool: return String(id).begins_with("ocak_") and ResourceLoader.exists("res://assets/audio/sfx/%s.wav" % id)))


func _tap(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)
		await process_frame
		await process_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s: %s" % ["GEÇTİ" if passed else "HATA", label])
	if not passed:
		_failures += 1
