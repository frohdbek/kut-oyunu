extends SceneTree
## Bozkır geçitleri testi: bölge çıkışlarının iki yönü, Kara Orman kapısının tek yönlülüğü, atlı bölge geçişi,
## kazıkları bağlama ve kazıklar arası yolculuk, uyanık düşmanla yola çıkılmaması, ufuktaki Bayterek'in büyümesi,
## yılkının ürkmesi ve atla koşması, gizli kurgan, Yele Bağı ve hikâye parçaları.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_bozkir.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
const AK := "res://scenes/levels/yazi/ak_yazi.tscn"
const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
const YER_UCU := "res://scenes/levels/yer_ucu/yer_ucu.tscn"
const TAMU := "res://scenes/levels/tamu/tamu.tscn"
const BLADE := "res://data/attacks/kara_golge_1.tres"
const PAIRS := [
	[OBA, "ExitToYazi", KURGAN, "ExitToOba"],
	[KURGAN, "ExitToForest", ORMAN, "ExitToYazi"],
	[MAGARA, "ExitToYazi", AK, "ExitToCave"],
	[BAYTEREK, "ExitToYerUcu", YER_UCU, "ExitToBayterek"],
	[YER_UCU, "ExitToTamu", TAMU, "ExitToYerUcu"],
]

const Pilot := preload("res://tests/pilot.gd")

var _failures := 0
var _save: Node
var _game: Node
var _level: Node2D
var _player: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	_test_exits()
	await _test_orman_gate()
	await _test_music()
	await _test_mounted_arrival()
	await _test_posts()
	await _test_awake_enemy()
	await _test_landmark()
	await _test_herd()
	await _test_hidden_kurgan()
	await _test_yele_bagi()
	await _test_story()
	await _test_tepegoz_exit()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


## Her çıkışın karşısında aynı adlı bir çıkış var; varış yeri boşlukta, zeminin üstünde ve çıkış alanının dışında.
func _test_exits() -> void:
	for pair: Array in PAIRS:
		for side in 2:
			var here: Node = load(pair[side * 2]).instantiate()
			var there: Node = load(pair[2 - side * 2]).instantiate()
			var exit: Node2D = here.get_node(pair[side * 2 + 1])
			var other: Node2D = there.get_node(pair[3 - side * 2])
			var label: String = "%s/%s" % [pair[side * 2].get_file(), exit.name]
			_check("%s öbür bölgeye gidiyor" % label, exit.target_level == pair[2 - side * 2] and exit.exit_id == other.exit_id)
			var arrival: Vector2 = other.position + other.arrival_offset
			var tiles: TileMapLayer = there.get_node("Tiles")
			var cell := tiles.local_to_map(arrival + Vector2(0, -8))
			var below := tiles.local_to_map(arrival + Vector2(0, 8))
			_check("%s varış yeri açıkta ve yere basıyor" % label, tiles.get_cell_source_id(cell) == -1
					and tiles.get_cell_source_id(below) != -1 and absf(other.arrival_offset.x) > 20.0)
			here.free()
			there.free()


## Kurgan Yazısı'ndan gelen, Kara Orman'ın kapısını açamaz; ormandan açılınca kayıtta açık kalır.
func _test_orman_gate() -> void:
	await _open(ORMAN)
	var gate: Node2D = _level.get_node("YaziGate")
	var exit: Node2D = _level.get_node("ExitToYazi")
	_player.respawn(exit.position + exit.arrival_offset)
	_check("geçitten gelen kapının dışında kalıyor", _player.global_position.x < gate.global_position.x)
	_player.respawn(gate.position + Vector2(-26, 0))
	await _frames(10)
	_check("kapı geçit tarafından açılmıyor", not gate._is_on_opening_side())
	gate._on_interacted()
	await _frames(5)
	_check("geçit tarafında kapı kapalı kalıyor", not _game.has_flag(gate._flag()))
	_player.respawn(gate.position + Vector2(30, 0))
	await _frames(10)
	_check("ormandan açılıyor", gate._is_on_opening_side())
	_check("Yazı yanında kapı yerine devrik kayın (OD-21)", gate.scene_file_path.ends_with("devrik_kayin_gate.tscn") and gate.topple != 0.0)
	gate._on_interacted()
	await _frames(120)
	_check("açılan kapı kayda geçiyor", _game.has_flag(gate._flag()))
	_check("ormandan itilen kayın devrilip yolu açıyor", gate.is_open and gate.visual.modulate.a < 0.05)
	var steps: Array = [_level.tiles.local_to_map(Vector2(240, 336)), _level.tiles.local_to_map(Vector2(224, 288))]
	_check("kayanın üstüne tahta basamaklarla çıkılıyor", steps.all(func(c: Vector2i) -> bool: return _level.tiles.get_cell_source_id(c) != -1))
	await _close()


## Atlı giren alp öbür bölgede atlı başlar; at yoksa yaya.
func _test_mounted_arrival() -> void:
	_game.start_travel("oba_yazi", 100.0, 3, true)
	await _open(KURGAN)
	_check("at bulunmadan geçide yaya varılıyor", _player.horse == null)
	var horse: Node2D = _level.get_node("BozAt")
	_check("at bulunmadan geçitte at yok", not horse.visible)
	await _close()
	_game.set_flag("at:boz_at")
	_game.start_travel("oba_yazi", 100.0, 3, true)
	await _open(KURGAN)
	horse = _level.get_node("BozAt")
	var exit: Node2D = _level.get_node("ExitToOba")
	_check("atlı girilen geçide atlı varılıyor", _player.horse == horse and _player.state_machine.current.name == &"Ride")
	_check("varış yeri çıkışın yanında", _player.global_position.distance_to(exit.position + exit.arrival_offset) < 4.0)
	_check("geçidin bütün yüzeyinde ata binilir", horse.zone.contains(Vector2(100, 310)) and horse.zone.contains(Vector2(5980, 310)))
	await _close()
	for path in [OBA, AK]:
		var level: Node = load(path).instantiate()
		var zone: Node2D = level.get_node("HorseZone")
		var exits: Array = level.get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Exit") and n.get("target_level") in [KURGAN, MAGARA, OBA])
		_check("%s geçide açılan çıkış ata binilen yerde" % path.get_file(), exits.all(func(e: Node2D) -> bool: return zone.contains(e.position + e.arrival_offset + Vector2(0, -10))))
		level.free()


## Kazığa dokunan onu bağlar; at bulunmuşsa ve başka bağlı kazık varsa yola çıkılır. Yolculuk atlı varır, kayda geçer.
func _test_posts() -> void:
	await _open(KURGAN)
	var west: Node2D = _level.get_node("PostWest")
	var tree: Node2D = _level.get_node("PostTree")
	_player.respawn(west.global_position)
	await _frames(10)
	_check("dokunulan kazık bağlanıyor", _game.has_flag("kazik:kurgan_bati"))
	_check("tek bağlı kazıktan yola çıkılmıyor", not west.road.enabled)
	_player.respawn(tree.global_position)
	await _frames(10)
	_check("ikinci kazık da bağlanıyor, yol açılıyor", _game.has_flag("kazik:kurgan_agac") and tree.road.enabled)
	_level._on_travel_requested(tree)
	await process_frame
	var menu: Node = _level.map_screen
	_check("yol menüsü bağlı kazıkları gösteriyor", menu.visible and menu.stops().size() == 1
			and menu.title_label.text == "Kurgan Yazısı: Oba yolu")
	menu.close()
	_check("menü kapanınca oyun sürüyor", not paused and not menu.visible)
	await _close()
	_game.start_post_travel("kurgan_bati", 80.0, 2)
	await _open(KURGAN)
	west = _level.get_node("PostWest")
	var horse: Node2D = _level.get_node("BozAt")
	_check("kazığa atlı varılıyor", _player.horse == horse and _player.global_position.distance_to(west.global_position + west.arrival_offset) < 4.0)
	_check("can ve kımız yolculukta değişmiyor", is_equal_approx(_player.health.current, 80.0) and _player.flask.charges == 2)
	_check("at varılan kazığa bağlanıyor", horse.home.distance_to(west.global_position) < 40.0)
	_save.save_game()
	await _close()
	_game.flags.clear()
	_save.load_game()
	_check("bağlı kazıklar kayıtta kalıyor", _game.has_flag("kazik:kurgan_bati") and _game.has_flag("kazik:kurgan_agac"))


## Uyanık düşman yakındayken yola çıkılmaz.
func _test_awake_enemy() -> void:
	await _open(KURGAN)
	var tree: Node2D = _level.get_node("PostTree")
	_player.respawn(tree.global_position)
	var enemy: Node2D = _level.get_node("KalkanliGolge1")
	enemy.global_position = tree.global_position + Vector2(90, 0)
	await _until(func() -> bool: return enemy.state_machine.current.name != &"Idle", 180)
	_level._on_travel_requested(tree)
	await process_frame
	_check("peşinde düşman varken menü açılmıyor", not _level.map_screen.visible and not paused)
	await _close()


## Bayterek ufukta hep görünür, ilerledikçe büyür; ormanda ve yeraltında görünmez.
func _test_landmark() -> void:
	var steps: Array[float] = []
	for entry: Array in [[OBA, 200.0], [OBA, 2900.0], [KURGAN, 3000.0], [MAGARA, 400.0], [AK, 300.0], [AK, 5800.0]]:
		await _open(entry[0])
		var landmark: Node = _level.get_node("Background/Bayterek")
		steps.append(landmark.near_at(entry[1]))
		await _close()
	var growing := true
	for i in steps.size() - 1:
		growing = growing and steps[i] <= steps[i + 1]
	_check("Bayterek doğuya gittikçe yaklaşıyor %s" % [steps], growing and steps[-1] > 0.9 and steps[0] < 0.05)
	var forest: Node = load(ORMAN).instantiate()
	_check("ormanın arka planında Bayterek yok", not forest.get_node("Background").has_node("Bayterek"))
	forest.free()
	await _open(KURGAN)
	var landmark: Node2D = _level.get_node("Background/Bayterek")
	_player.respawn(Vector2(2900, 480))
	await _frames(70)
	_check("yeraltında Bayterek sönüyor", landmark.modulate.a < 0.2 or not landmark.visible)
	await _close()


## Yaya yaklaşanı yılkı kaçar; dörtnalda geçenle yanında koşar.
func _test_herd() -> void:
	await _open(KURGAN)
	var herd: Node2D = _level.get_node("Herd1")
	_check("yılkı otluyor", not herd.is_running())
	_player.respawn(herd.global_position)
	await _frames(20)
	_check("yaya yaklaşınca yılkı kaçıyor", herd.is_running() and herd.animals.any(func(a: Dictionary) -> bool: return a.mode == herd.Mode.FLEE))
	await _close()
	await _open(KURGAN)
	herd = _level.get_node("Herd2")
	var horse: Node2D = _level.get_node("BozAt")
	_player.respawn(herd.global_position + Vector2(-500, 0))
	horse.global_position = _player.global_position
	await _frames(5)
	_player.mount_horse(horse)
	Input.action_press(&"move_right")
	await _until(func() -> bool: return herd.animals.any(func(a: Dictionary) -> bool: return a.mode == herd.Mode.RUN_WITH and a.speed > 60.0), 600)
	Input.action_release(&"move_right")
	_check("dörtnalda geçenle yılkı yanında koşuyor", herd.animals.any(func(a: Dictionary) -> bool: return a.mode == herd.Mode.RUN_WITH and a.speed > 60.0))
	await _close()
	# OD-20: çevrede az yılkı, uzakta sırtın üstünden dörtnala geçen sürü
	await _open(KURGAN)
	var near_herd: int = _level.get_node("Herd1").count + _level.get_node("Herd2").count
	_check("Kurgan Yazısı'nda yılkı azaldı (%d)" % near_herd, near_herd <= 8)
	var distant: Node2D = _level.get_node("Background/Near/DistantHerd")
	_check("uzak sürü paralaks katmanında", distant.get_parent().get_class() == "Parallax2D" and distant.get_child_count() >= 6)
	distant._time = 5.0
	await _frames(2)
	var runner: Node2D = distant.get_child(0)
	_check("uzak sürü sırtın üstünde dörtnalda", runner.visible and runner.animation == &"Gallop"
			and absf(runner.position.y - distant.ridge_at(runner.position.x)) < 4.0 and distant.ridge_at(100.0) > 150.0)
	distant._time = 40.0
	await _frames(2)
	_check("geçtikten sonra bir süre görünmüyor", not runner.visible)
	await _close()


## Gizli kurganın kapağını ruh çözer; mezar odasının dromos kapısı yalnızca içeriden açılır.
func _test_hidden_kurgan() -> void:
	await _open(KURGAN)
	var plug: Node2D = _level.get_node("Capstone")
	var seal: Node2D = _level.get_node("SealCapstone")
	var gate: Node2D = _level.get_node("KurganGate")
	var shaft: Vector2i = _level.tiles.local_to_map(plug.position + Vector2(0, 8))
	_check("kapak taşı kuyunun ağzında", _level.tiles.get_cell_source_id(shaft) == -1)
	await _ride_over(plug)
	_check("atlı kapak taşının üstünden takılmadan geçiyor", _player.horse != null and _player.global_position.x > plug.position.x + 40.0 and _player.global_position.y < 280.0)
	_player.dismount()
	_player.respawn(gate.position + Vector2(26, 0))
	await _frames(20)
	_check("dromos dışarıdan açılmıyor", not gate._is_on_opening_side())
	gate._on_interacted()
	await _frames(2)
	_check("dışarıdan E: kapı taşı söz söylüyor (OD-22)", not _game.has_flag(gate._flag()) and _level.hud.subtitle_label.text.contains("kapı taşı"))
	_check("kırık zemin kaya düşmeden görünmüyor", not plug.cracks.visible)
	# Demir Asa'sı olmayana taş yol vermez (OD2-15).
	_level.hud.subtitle_label.text = ""
	seal.untie()
	await _frames(30)
	_check("Demir Asa yokken düğüm çözülmüyor, ipucu beliriyor", not seal.is_untied and not plug.is_open
			and _level.hud.subtitle_label.text.contains("demir"))
	var note: Node2D = _level.get_node("CapstoneNote")
	_level.hud.subtitle_label.text = ""
	note._on_look()
	_check("taşa bakınca ipucu sözü", _level.hud.subtitle_label.text.length() > 10)
	_game.set_flag("esya:demir_asa")
	seal.untie()
	await _frames(100)
	_check("taşın ipucu kalkıyor", not _level.has_node("CapstoneNote"))
	_check("ruh düğümü çözülünce kaya kuyudan düşüp zemini kırıyor", plug.has_landed and plug.cracks.visible
			and plug.pivot.position.y > 150.0 and absf(plug.global_position.y + plug.depth - 480.0) < 1.0)
	await _ride_over(plug)
	_check("açık kuyunun üstünden atla geçiliyor", _player.horse != null and _player.global_position.x > plug.position.x + 40.0 and _player.global_position.y < 280.0)
	_player.dismount()
	_player.respawn(plug.position + Vector2(-60, -60))
	_player.global_position.x = plug.position.x
	await _until(func() -> bool: return _player.global_position.y > 470.0 and _player.is_on_floor(), 240)
	_check("kuyudan mezar odasına iniliyor", _player.global_position.y > 470.0)
	_check("mezar odası yeraltı sayılıyor", _level._is_deep)
	for name in ["TinRelic1", "YeleBagi", "KalkanliGolge1"]:
		var thing: Node2D = _level.get_node(name)
		_check("%s mezar odasında" % name, absf(thing.position.y - 480.0) < 4.0 and thing.position.x > 2800.0 and thing.position.x < 3320.0)
	_level.get_node("KalkanliGolge1").process_mode = Node.PROCESS_MODE_DISABLED # Yalnızca yol denetleniyor
	var pilot: RefCounted = Pilot.new(self, _player)
	var is_out: bool = await pilot.walk(1, func() -> bool: return _player.is_on_floor() and _player.global_position.y < 324.0)
	_check("mezar odasına düşen alp dromostan yüzeye yürüyor (OD2-02)", is_out and gate.is_open and _player.global_position.x > gate.position.x)
	await _close()
	await _open(KURGAN)
	plug = _level.get_node("Capstone")
	_check("kayıttan açılınca kaya dipte, zemin kırık", plug.has_landed and plug.cracks.visible and plug.pivot.position.y > 150.0)
	await _close()


func _ride_over(plug: Node2D) -> void:
	_game.set_flag("at:boz_at")
	_player.respawn(plug.position + Vector2(-60, 0))
	await _frames(5)
	_player.mount_horse(_level.get_node("BozAt"), true)
	await _frames(10)
	Input.action_press("move_right")
	await _until(func() -> bool: return _player.global_position.x > plug.position.x + 42.0, 120)
	Input.action_release("move_right")


## Yele Bağı atlıyken ilk vuruşu tutar, ikinci vuruşta alp düşer; dinlenince yeniden tutar.
func _test_yele_bagi() -> void:
	await _open(KURGAN)
	var horse: Node2D = _level.get_node("BozAt")
	var talisman: Resource = load("res://data/talismans/yele_bagi.tres")
	_check("Yele Bağı takılar arasında", _player.talismans.has(talisman))
	_player.put_on(talisman)
	_player.respawn(horse.global_position)
	await _frames(5)
	_player.mount_horse(horse)
	await _frames(10)
	_check("Yele Bağı bir vuruş tutuyor", _player.ride_guard_left() == 1)
	_hit()
	await _frames(3)
	_check("ilk vuruşta alp attan düşmüyor ama yaralanıyor", _player.horse == horse and _player.health.current < _player.health.max_health)
	_check("Yele Bağı tükeniyor", _player.ride_guard_left() == 0)
	await _frames(60)
	_hit()
	await _frames(3)
	_check("ikinci vuruşta alp düşüyor", _player.horse == null)
	_player.restore()
	_check("dinlenince Yele Bağı yeniden tutuyor", _player.ride_guard_left() == 1)
	await _close()


func _hit() -> void:
	var hit := HitInfo.new()
	hit.attack = load(BLADE)
	hit.damage = 10.0
	hit.direction = 1
	_player.hurtbox.receive(hit)


## Hikâye parçaları: hanın yazıtı, kesik kayın, kök kapısı, kırık tamga.
func _test_story() -> void:
	await _open(KURGAN)
	_check("Kurgan Yazısı inişli çıkışlı (düz y 20 payı %75'in altında)", _flat_share(_level.tiles, 20) < 0.75)
	_check("Kurgan Yazısı'nda yaya her yükseltiyi aşıyor", _max_rise(_level.tiles, 6, 185) <= 3 and [[192, 276], [281, 347], [351, 375]].all(func(part: Array) -> bool: return _max_rise(_level.tiles, part[0], part[1]) <= 3)) # Aralar çöken zemin: test_kurgan_zinciri
	var offerings := _level.get_children().filter(func(n: Node) -> bool: return n.scene_file_path.ends_with("offering.tscn"))
	_check("Kurgan Yazısı'nda adaklar var (taş, ok, saçı)", offerings.size() >= 3)
	var stele: Node = _level.get_node("Inscription")
	_player.respawn(stele.global_position)
	await _frames(10)
	stele._on_look()
	await _frames(2)
	_check("hanın yazıtı okunuyor ve kayda geçiyor", _game.has_flag("yazi:han_yazit") and "balbal" in _level.hud.subtitle_label.text)
	var balbals := _level.get_children().filter(func(n: Node) -> bool: return n.name.begins_with("Balbal"))
	_check("yazıtın ardında balbal dizisi", balbals.size() >= 9)
	await _close()
	var oba: Node = load(OBA).instantiate()
	_check("Oba'da kesik kayın ve yankısı var", oba.has_node("CutBirch") and oba.has_node("CutBirchLore")
			and "kayın" in oba.get_node("SpiritEchoBirch").line)
	oba.free()
	await _open(AK)
	var tamga: Node2D = _level.get_node("KirikTamga")
	_check("kırık tamga sırtta, hendeğin ötesinde", tamga.position.y < 320.0 and tamga.position.x > 1904.0)
	_player.respawn(tamga.global_position)
	await _frames(10)
	_check("kırık tamga alınıyor", _game.has_flag("esya:kirik_tamga"))
	var ditch: Vector2i = _level.tiles.local_to_map(Vector2(1840, 336))
	_check("sırtın önünde hendek var", _level.tiles.get_cell_source_id(ditch) == -1)
	_check("hendekten yaya çıkılıyor (hiçbir yükselti 3 karoyu geçmiyor)", _max_rise(_level.tiles, 6, 375) <= 3)
	_check("Ak Yazı inişli çıkışlı (düz y 20 payı %75'in altında)", _flat_share(_level.tiles, 20) < 0.75)
	_check("sırtın altındaki kurgana basamaklarla inilip çıkılıyor", _level.tiles.get_cell_source_id(Vector2i(190, 21)) != -1
			and _level.tiles.get_cell_source_id(Vector2i(190, 24)) != -1 and _level.has_node("KurganOdaLore"))
	_check("kök kapısı Bayterek'in dibinde", _level.has_node("RootGate") and _level.has_node("RootGateLore"))
	await _close()


func _test_tepegoz_exit() -> void:
	var cave: Node = load(MAGARA).instantiate()
	var arena: Node = cave.get_node("TepegozArena")
	_check("Tepegöz'ün yatağında zaferle açılan kapı var", arena.has_node("ExitDoor"))
	var tiles: TileMapLayer = cave.get_node("Tiles")
	_check("yatağın doğusunda tünel açık", tiles.get_cell_source_id(Vector2i(153, 70)) == -1)
	cave.free()


## OD-19: bozkır geçitlerinde sakin kopuz müziği çalar, savaş bölgeleri sessizdir.
func _test_music() -> void:
	var audio: Node = root.get_node("AudioManager")
	for path: String in [KURGAN, AK]:
		await _open(path)
		_check("%s: bozkır müziği çalıyor" % path.get_file(), audio.music != null
				and audio.music.resource_path.ends_with("music/bozkir.wav"))
		_close()
		await _frames(2)
	await _open("res://scenes/levels/oba/yagmalanmis_oba.tscn")
	_check("Oba'da müzik yok", audio.music == null)
	_close()
	await _frames(2)


func _open(path: String) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _close() -> void:
	paused = false
	_level.queue_free()
	await _frames(2)


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)


## Yüzeyin x0–x1 arasında soldan sağa yürürken karşılaşılan en büyük yükselti, karo.
func _max_rise(tiles: TileMapLayer, x0: int, x1: int) -> int:
	var rect := tiles.get_used_rect()
	var worst := 0
	var previous := -1
	for x in range(x0, x1 + 1):
		var top := -1
		for y in range(rect.position.y, rect.end.y):
			if tiles.get_cell_source_id(Vector2i(x, y)) != -1:
				top = y
				break
		if top != -1 and previous != -1:
			worst = maxi(worst, previous - top)
		previous = top
	return worst


## Yüzey karolarının kaçta kaçı tam bu satırda (düzlük ölçüsü).
func _flat_share(tiles: TileMapLayer, row: int) -> float:
	var rect := tiles.get_used_rect()
	var flat := 0
	for x in range(rect.position.x, rect.end.x):
		for y in range(rect.position.y, rect.end.y):
			if tiles.get_cell_source_id(Vector2i(x, y)) != -1:
				flat += int(y == row)
				break
	return float(flat) / rect.size.x
