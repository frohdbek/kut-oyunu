extends SceneTree
## Giriş bölümü (OT-78): Gözcü Sırtı baştan sona tuşlarla yürünür; her engel öğrettiği tuşla geçilir, sonu Oba'dır.
## Yeni oyun, atlama ve eski kayıt bağlantıları da burada denetlenir. Gün batımı: `test_gun_batimi.gd`.

const Pilot := preload("res://tests/pilot.gd")
const T := 16.0

var _failures := 0
var _level: Node
var _p: Node2D
var _pilot: RefCounted
var _game: Node
var _save: Node
var _oba_low := 0.0 ## Yanan obanın tepe çizgisinin altında kaldığı en büyük pay, px
var _told := {} ## Hikâye sözü → okunur kaldığı süre, sn
var _covered := {} ## Hikâye sözünün üstüne binen öğretici yazılar


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_giris.json"
	root.get_node("UI").settings_path = "user://test_giris.cfg"
	_save.delete_save()
	_test_starts()
	_game.new_game()
	_game.set_flag(_game.SLEPT) # Gün batımının kendi testi vardır (test_gun_batimi)
	change_scene_to_file(_game.current_level())
	await _frames(20)
	_bind()
	physics_frame.connect(_watch_lines)
	await _test_watch_fire()
	await _test_narrow_pass()
	await _test_posts()
	await _test_guard()
	await _test_bow()
	await _test_spirit()
	await _test_tree_and_pit()
	await _test_horse()
	_test_lines()
	await _test_old_save()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _bind() -> void:
	_level = current_scene
	_p = _level.player
	_pilot = Pilot.new(self, _p)


func _test_starts() -> void:
	_game.new_game()
	_check("yeni oyun girişte başlıyor", _game.current_level() == _game.START_LEVEL)
	_game.from_dict({"kut": 5, "flags": []})
	_check("ağaçsız eski kayıt Oba'da kalıyor", _game.current_level() == _game.OBA)
	_game.new_game()
	_game.from_dict(JSON.parse_string(JSON.stringify(_game.to_dict())))
	_check("yarım girişin kaydı girişte açılıyor", _game.current_level() == _game.START_LEVEL)
	_game.set_flag(_game.SLEPT)
	_check("uyuyan alp Gözcü Sırtı'nda uyanıyor", _game.current_level() == _game.GOZCU)
	_game.leave_giris()
	_check("atlayan Oba'da başlıyor, atı bulunmuş", _game.current_level() == _game.OBA and _game.has_flag("at:boz_at") and not _game.goods.has("ok"))


func _test_watch_fire() -> void:
	_check("kopuk ip ateşin yanında, at yok", _level.get_node("KopukIp").visible)
	await _until(func() -> bool: return not _p.input_locked, 600)
	_check("uyanınca denetim geliyor", not _p.input_locked and _p.is_physics_processing())
	_check("ruh henüz bağlı, tulum boş", _p.is_kut_bound and _p.flask.charges == 0)
	_check("alp kopuştan önceki hâliyle", _look() == "alp_uzun_once")
	_check("balbal ve at yerinde", not _level.get_node("BozAt").is_free())
	await _until(func() -> bool: return _level._shown == &"yuru", 700)
	_check("yürümeyene ipucu çıkıyor", _level._shown == &"yuru" and not _level.tip_label.text.contains("{"))
	await _test_night_walk()
	_check("devrik çamın üstüne çıkılıyor", await _pilot.walk(1, func() -> bool: return _x() > 460.0 and _p.is_on_floor(), 1200) and _p.global_position.y < 17.0 * T)
	Input.action_press(&"move_down")
	await _press(&"jump", 4)
	Input.action_release(&"move_down")
	await _frames(40)
	_check("gövdeden aşağı iniliyor", _p.global_position.y > 20.5 * T)


## Nöbet yerinden çadıra yaya dönüş: aynı bozkır, kızıl ışık büyür, sonu alp'in yanan çadırıdır.
func _test_night_walk() -> void:
	var tent: Node2D = _level.get_node("YananCadir")
	var sizes: Array[float] = []
	var ticks := [0]
	var count := func() -> void: ticks[0] += 1
	physics_frame.connect(count)
	for column: float in [60.0, 170.0, 280.0, 385.0]:
		await _pilot.walk(1, func() -> bool: return _x() > column, 2400)
		sizes.append(tent.spark.scale.x * tent.body.modulate.a if column < 385.0 else tent.body.scale.x * 3.0)
	await _pilot.walk(1, func() -> bool: return _x() > 404.0, 600)
	physics_frame.disconnect(count)
	await _pilot.walk(1, func() -> bool: return _x() > 420.5, 300)
	_check("yanan çadırın yanındaki keçe külü kemerde", _game.quick_slots.has("kece_kulu"))
	_check("yaya dönüş 60–75 sn (%.0f)" % (ticks[0] / 60.0), ticks[0] > 55 * 60 and ticks[0] < 75 * 60)
	_check("kızıl ışık önce yok, sonra büyüyor %s" % [sizes], sizes[0] < 0.05 and sizes[1] > 0.0 and sizes[2] > sizes[1] and sizes[3] > sizes[2])
	await _pilot.walk(1, func() -> bool: return _x() > 409.0, 300)
	_check("çadır yerinde yanıyor, yarım kalan gece oradan sürer", is_equal_approx(tent.body.scale.x, 1.0) and _game.has_flag("giris:cadir") and _level.get_node("CadirKazan").lines.size() == 1)


func _test_narrow_pass() -> void:
	await _pilot.walk(1, func() -> bool: return _x() > 477.6, 1500)
	var log_node: Node = _level.get_node("Kutuk")
	var before: float = _p.health.current
	await _until(func() -> bool: return log_node.body.position.x > 30.0, 400)
	await _until(func() -> bool: return log_node.body.position.x < -6.0, 400) # Ortayı geçerken altından
	Input.action_press(&"move_right")
	await _press(&"roll", 3)
	await _frames(40)
	Input.action_release(&"move_right")
	_check("kütüğün altından takla ile geçiliyor", _x() > 481 and _p.health.current == before)
	before = _p.health.current
	var rock: Node = _level.get_node("TikacKaya")
	_check("çıkmaza varılıyor", await _pilot.walk(1, func() -> bool: return rock.state == 1, 500, false))
	await _frames(12)
	_check("geri takla ipucu hemen çıkıyor", _level._shown == &"geri_takla")
	Input.action_press(&"move_left")
	await _press(&"roll", 3)
	await _frames(20)
	Input.action_release(&"move_left")
	await _frames(70)
	_check("kaya geri taklayla boşa düşüyor", _p.health.current == before)
	_check("kaya örgüyü yıkıyor", _level.get_node("CikmazOrgu").is_broken)
	_check("manzarada kısa sahne başlıyor", await _pilot.walk(1, func() -> bool: return _level.is_scene_playing, 500))
	_check("sahnede tuşlar kilitli", _p.input_locked)
	await _until(func() -> bool: return not _level.is_scene_playing, 900)
	_check("sahne bitiyor, kayın henüz ayakta", not _p.input_locked and is_zero_approx(_level.vadi.tree.rotation))


func _test_posts() -> void:
	var posts: Array = [_level.get_node("KazikHafif"), _level.get_node("KazikAgir"), _level.get_node("KazikHava")]
	await _face_post(posts[0])
	await _press(&"light_attack", 3)
	await _frames(40)
	_check("ince kazığı hafif vuruş kırıyor", posts[0].is_broken)
	await _face_post(posts[1])
	await _press(&"light_attack", 3)
	await _frames(50)
	_check("kuşaklı kazıktan hafif vuruş sekiyor", not posts[1].is_broken)
	await _press(&"heavy_attack", 3)
	await _frames(70)
	_check("ağır vuruş kırıyor", posts[1].is_broken)
	await _pilot.walk(1, func() -> bool: return _p.is_on_wall(), 300)
	await _press(&"light_attack", 3)
	await _frames(50)
	_check("yüksekteki kazığa yerden erişilmiyor", not posts[2].is_broken)
	await _press(&"jump", 14)
	await _press(&"light_attack", 3)
	await _frames(50)
	_check("havadan vuruş kırıyor", posts[2].is_broken)
	var scouts: Array = _level.scouts
	_check("gölgeler baştan yerinde, uzaktan görülüyor", scouts.size() == 3 and scouts.all(func(e: Node2D) -> bool: return e.visible and e.global_position.x > _p.global_position.x))
	_check("önce uzaktan gösteriliyor", await _pilot.walk(1, func() -> bool: return _level.is_scene_playing, 500) and absf(scouts[0].global_position.x - _p.global_position.x) > 140.0)
	await _until(func() -> bool: return not _level.is_scene_playing, 900)
	_check("ilk gölgeler yavaş vuruyor", scouts.all(func(e: Node) -> bool: return e.hitbox.tempo < 1.0))
	# Ağaçtan önce ölüm: odanın başı, Kut düşmüyor
	_p.die()
	await _until(func() -> bool: return not _p.is_dead(), 900)
	await _frames(60)
	_check("odanın başında uyanıyor (%.0f)" % _x(), absf(_x() - 517.0) < 3.0 and _game.dropped_amount == 0)
	await _pilot.walk(1, func() -> bool: return _x() > 541, 900)
	for enemy: Node in _level.scouts.duplicate():
		enemy.die()
	await _frames(20)
	_check("girişte Kut yok, sayacı da görünmüyor", _game.kut == 0 and not _level.hud.kut_label.visible)
	await _pilot.walk(1, func() -> bool: return _x() > 557.4, 600)
	await _frames(12)
	await _press(&"light_attack", 3)
	await _frames(40)
	_check("girişte yarmak çıkmıyor", _game.goods_count("yarmak") == 0)


func _test_guard() -> void:
	var guard: Node = _level.guard
	_check("köprüde bekçinin sahnesi başlıyor", await _pilot.walk(1, func() -> bool: return _level.is_scene_playing, 700))
	await _until(func() -> bool: return not _level.is_scene_playing, 900)
	_check("bekçi alp'e dönmüş, uyanık", guard.facing == -1 and guard.is_physics_processing())
	await _pilot.walk(1, func() -> bool: return _x() > 566, 300)
	await _frames(50)
	_check("kalkana karşı blok ipucu", _level._find_lesson() == &"blok")
	_level._block_time = 1.0
	_check("sonra savuşturma", _level._find_lesson() == &"savustur")
	guard.rip_kut(3.0)
	await _frames(2)
	_check("sersemleyince vur ipucu", _level._find_lesson() == &"bitir")
	guard.die()
	await _frames(90)
	_check("gölge ölünce kapı kalkıyor", _level.gate.is_open)
	_p.health.take_damage(50.0)
	_check("köprü ve kapı geçiliyor", await _pilot.walk(1, func() -> bool: return _x() > 598.8, 900))
	await _frames(20)
	_check("tulum doldu", _p.flask.charges == _p.flask.max_charges)
	_check("yaralıya kımız ipucu", _level._find_lesson() == &"kimiz")
	await _pilot.walk(1, func() -> bool: return _x() > 601.2, 200)
	_p.health.heal(500.0)


func _test_bow() -> void:
	await _pilot.walk(1, func() -> bool: return _x() > 606.6, 300)
	await _frames(10)
	_check("adı Kırık Yay", _p.borrowed != null and _p.borrowed.display_name == "Kırık Yay")
	_check("ödünç yay elde, heybede değil", _p.borrowed != null and not _game.has_flag("weapon:yay") and _p.arrows == 10)
	_check("ödünç yayla da kopmamış alp", _p.visual.sprite.sprite_frames == load("res://assets/sprites/alp_yay_once_frames.tres"))
	var ropes: Array = _level.bridge.ropes
	await _press(&"switch_weapon", 3)
	await _frames(20)
	_check("F yayı sırta asıyor, yere düşmüyor", _p.borrowed == null and _p.slung == _level.bow.bow and not _level.bow.visible and _p.weapon.id == "kilic")
	await _press(&"switch_weapon", 3)
	await _frames(20)
	_check("F yine eline veriyor, okları aynı", _p.borrowed == _level.bow.bow and _p.slung == null and _p.arrows == 10)
	_check("yayın sözü sürerken tuş ipucu yok", _level.hud.subtitle_label.visible and not str(_level._shown).begins_with("ip_"))
	await _until(func() -> bool: return _level._shown == &"ip_duz", 900)
	_check("yayın sözü bitince tuş ipucu geliyor", _level._shown == &"ip_duz" and not _level.hud.subtitle_label.visible and _told.get(GirisMetni.YAY, 0.0) > 4.0)
	await _press(&"light_attack", 3)
	await _frames(80)
	_check("düz ok ilk ipi kesiyor", ropes[0].is_cut)
	await _go(605.6)
	Input.action_press(&"move_up")
	Input.action_press(&"move_right")
	await _press(&"light_attack", 3)
	await _frames(26)
	Input.action_release(&"move_right")
	Input.action_release(&"move_up")
	await _frames(70)
	_check("çapraz ok ikinciyi kesiyor (%.1f)" % _x(), ropes[1].is_cut)
	await _go(609)
	Input.action_press(&"move_up")
	await _press(&"heavy_attack", 4)
	await _frames(90)
	_check("gevşek ok kalın ipi kesmiyor", not ropes[2].is_cut)
	await _press(&"heavy_attack", 105)
	await _frames(90)
	Input.action_release(&"move_up")
	_check("gerilmiş ok kesiyor (%.1f)" % _x(), ropes[2].is_cut)
	await _frames(60)
	_check("köprü iniyor", _level.bridge.is_down)
	_check("son okla Kırık Yay ayrılıyor", _p.borrowed == null and _p.slung == null and _level.bow.is_spent and not _level.bow.visible)
	await _press(&"switch_weapon", 3)
	await _frames(10)
	_check("F artık yay vermiyor", _p.weapon.id == "kilic")
	_check("köprüden geçiliyor", await _pilot.walk(1, func() -> bool: return _x() > 630, 700))


func _look() -> String:
	return _p.visual.sprite.sprite_frames.resource_path.get_file().trim_suffix("_frames.tres")


func _test_spirit() -> void:
	_check("düşüş sahnesi başlıyor", await _pilot.walk(1, func() -> bool: return _level.is_scene_playing, 500))
	_check("kopuş sahnesinde arayüz gizli", not _level.hud.visible)
	await _until(func() -> bool: return not _level.is_scene_playing, 2700)
	_check("kayın devrildi, ocaklar söndü, ufuk yanıyor", absf(_level.vadi.tree.rotation_degrees) > 80.0 and _level.vadi.lit < 0.05 and _level.vadi.burning > 0.3)
	_check("sahneden sonra arayüz geri geliyor", _level.hud.visible)
	_check("kopunca görünüşü değişiyor, bedeni diz çökmüş", _look() == "alp_uzun" and _p.visual.sprite.animation == &"Spirit")
	_check("sahne bitince ruh dışarıda ve oyuncuda", _p.is_spirit_out() and not _p.input_locked and not _p.is_kut_bound)
	_check("ilk düğüm bedenden erişiliyor", await _untie("Dugum1", 0))
	await _press(&"spirit", 3)
	await _until(func() -> bool: return not _p.is_spirit_out(), 200)
	await _frames(60)
	_check("beden perdeyi geçiyor", await _pilot.walk(1, func() -> bool: return _x() > 655.5, 500))
	var shade: Node = _level.get_node("KaraGolge3")
	_p.tin.gain(100.0)
	await _press(&"spirit", 3)
	await _frames(20)
	_check("gölgenin kutu perdenin ardından koparılıyor", await _fly_to(shade.global_position + Vector2(0, -24), func() -> bool: return _p.spirit.target == shade, 200))
	await _press(&"light_attack", 3)
	await _frames(4)
	_check("bitirici ipucu", shade.is_ripped)
	_check("ikinci düğüm", await _untie("Dugum2", 200))
	await _press(&"spirit", 3)
	await _until(func() -> bool: return not _p.is_spirit_out(), 200)
	shade.die()


func _test_tree_and_pit() -> void:
	_check("ağaca varılıyor", await _pilot.walk(1, func() -> bool: return _x() > 675, 900, false))
	_level.rest(_level.get_node("YalnizAgac"))
	await _frames(5)
	_check("dinlenince kayıt burada", _game.checkpoint_tree == "giris_agac")
	_check("girişte güçlenme menüsü açılmıyor", not _level.rest_menu.visible and not paused)
	await _frames(5)
	_check("yol çöküyor, alp ölüyor", await _pilot.walk(1, func() -> bool: return _p.is_dead(), 900))
	await _until(func() -> bool: return not _p.is_dead(), 900)
	_check("dirilişin sahnesi oynuyor", _level.is_scene_playing)
	await _until(func() -> bool: return _level.asena_line.text.contains(GirisMetni.DONUS), 600)
	_check("Asena sahnenin içinde konuşuyor, arayüz ve ipuçları gizli", _level.is_scene_playing and not _level.hud.visible
			and not root.get_canvas_cull_mask_bit(1) and _level.asena_line.position.y == 228.0)
	await _until(func() -> bool: return not _level.is_scene_playing, 900)
	_check("ağaçta diriliyor (%.0f)" % _x(), absf(_x() - 675.0) < 3.0)
	await _frames(5)
	_check("Asena bir daha söylemiyor, yazılar geri geldi", _game.has_flag("giris:donus") and not _level.hud.subtitle_label.visible and root.get_canvas_cull_mask_bit(1))
	_check("ölünce Kut düşmüyor, yol ikinci kez çökmüyor", _game.dropped_amount == 0)
	_check("çukurun dibinden geçiliyor", await _pilot.walk(1, func() -> bool: return _x() > 695, 900) and not _p.is_dead())
	_check("tünelden düzlüğe çıkılıyor", await _pilot.walk(1, func() -> bool: return _x() > 712, 700))


## Gün batımından gelen alp'in atı: evcilleştirme yok, kutu bağlı at sahibini tanımaz, düğümü çözülünce tanır.
func _test_horse() -> void:
	var horse: Node = _level.get_node("BozAt")
	var taming: Node = _level.taming
	_check("at tanımıyor: düğüm baştan bağlı, yaklaşma oyunu yok", taming.step == 1 and taming.knows_rider and not horse.is_free())
	await _pilot.walk(1, func() -> bool: return _x() > 716, 300)
	await _until(func() -> bool: return _level._shown == &"at_tanimaz", 200)
	_check("at şahlanıyor, ipucu tanımadığını söylüyor", taming._has_shied and _level._shown == &"at_tanimaz")
	await _untie_horse(horse)
	_check("atın düğümü çözüldü, at tanıdı", horse.is_free() and taming.step == 2)
	await _go(horse.global_position.x / T)
	await _frames(90)
	_pilot.tap(&"interact")
	await _until(func() -> bool: return _p.horse != null, 60)
	await _frames(5)
	_check("biniyor, at şahlanmıyor", taming.step == 4 and _p.horse == horse and not _p.input_locked)
	for enemy: Node in [_level.get_node("KaraGolge4"), _level.get_node("KaraGolge5")]:
		enemy.die()
	Input.action_press(&"move_right")
	var stalled := await _climb_ridge()
	_check("at sırta tuşsuz ve durmadan çıkıyor (%d kare yavaşladı)" % stalled, _x() > 778 and stalled <= 5 and _p.horse == horse and _p.global_position.y < 26.5 * T)
	var near: Node2D = _level.get_node("YananOba")
	var hill: Node2D = _level.get_node("YananTepe")
	_check("yanan oba tepenin ardından yükselmiş", _oba_low > 0.0 and _oba_low - near.global_position.y + hill.global_position.y > 45.0)
	_check("sırttan yanan oba görünüyor", near.visible and near.z_index < hill.z_index)
	await _ride(func() -> bool: return taming.step == 5, 600)
	_check("Oba'nın ateşinde at ürküyor, alp iniyor", _p.horse == null)
	var ends := {}
	for pair: Array in [["OnBalbal", "Balbal1"], ["OnTug", "Tug1"], ["OnCadir", "BurntYurt1"], ["OnAgac", "TreeEntrance"], ["OnAtes", "Campfire1"], ["OnSur", "Palisade1"], ["OnSu", "Puddle1"]]:
		ends[pair[1]] = _level.get_node(pair[0]).position
	_game.goods["ok"] = 4
	var oba: String = _game.OBA
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == oba, 1500)
	Input.action_release(&"move_right")
	await _frames(20)
	_check("Gözcü Sırtı'nın son karesi Oba'nın ilk karesiyle aynı kurulu (OT-209)", ends.keys().all(func(id: String) -> bool:
			return ends[id] - current_scene.get_node(id).position == Vector2(12864, 160)))
	_check("bölüm Oba'ya açılıyor", current_scene != null and current_scene.scene_file_path == oba)
	await _until(func() -> bool: return not current_scene.player.input_locked, 1500)
	_check("varış sahnesi bitti, bir daha oynamaz", not current_scene.player.input_locked and not _game.has_flag("giris:varis"))
	print("kilit %s, bayrak %s, x %.0f" % [current_scene.player.input_locked, _game.has_flag("giris:varis"), current_scene.player.global_position.x])
	_check("ödünç ok kalmadı, at bulundu, kayıt Oba'da", not _game.goods.has("ok") and _game.has_flag("at:boz_at") and _game.current_level() == oba)
	_check("Yeni Oyun'da atlanabilir", root.get_node("UI").giris_seen)


## Her karede: hangi hikâye sözü okunuyor, öğretici yazı üstüne biniyor mu?
func _watch_lines() -> void:
	if not is_instance_valid(_level) or not _level.is_inside_tree():
		return
	for label: Label in [_level.asena_line, _level.hud.subtitle_label]:
		if label.visible and label.modulate.a > 0.6:
			_told[label.text] = _told.get(label.text, 0.0) + 1.0 / 60.0
			if _level.tip_box.modulate.a > 0.6 and _level._shown != &"" and _level._shown not in _level.URGENT:
				_covered[label.text] = _level._shown


func _test_lines() -> void:
	var lines: Array[String] = [GirisMetni.UYANIS, "Yaraya basılır, kanı durdurur. Kemerde durur.", "Boyun azığından bir tulum. Ağaçta dolar.", GirisMetni.YAY, GirisMetni.KIRIS, GirisMetni.AT_URKTU, "Unutmayan ağaca dokun."]
	for id: StringName in GirisMetni.SCENES:
		if id == &"birakilis": # Dördüncü sonda oynar; sözlerini test_olum ölçer
			continue
		for beat: Dictionary in GirisMetni.SCENES[id]:
			if beat.has("line"):
				lines.append(("— " if beat.has("speaker") else "") + beat.line)
	for line in lines:
		var time: float = _told.get(line, 0.0)
		_check("%.1f sn okunuyor: %s" % [time, line], time >= maxf(2.3, line.length() / 18.0))
	_check("öğretici yazı hikâye sözünün üstüne binmiyor %s" % _covered, _covered.is_empty())


func _x() -> float:
	return _p.global_position.x / T




## Ovadan sırta zıplama tuşu olmadan sürer; hızının yarısının altına indiği kare sayısını döndürür. Obanın tepeye göre en alçak yerini de tutar.
func _climb_ridge() -> int:
	var stalled := 0
	for i in 500:
		if _x() > 778 and _p.is_on_floor():
			break
		stalled += int(_x() > 748 and absf(_p.velocity.x) < 120.0)
		if _level.get_node("YananOba").visible:
			_oba_low = maxf(_oba_low, _level.get_node("YananOba").global_position.y - _level.get_node("YananTepe").global_position.y)
		await _frames(1)
	return stalled


## Atı doğuya sürer; basamağa dayanınca zıplatır.
func _ride(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call():
			return true
		if _p.is_on_floor() and _p.is_on_wall():
			await _press(&"jump", 12)
		await _frames(1)
	return false


## Verilen sütuna yürür, sonra sağa döner.
func _go(column: float) -> void:
	var side := 1 if column > _x() else -1
	await _pilot.walk(side, func() -> bool: return (_x() - column) * side >= -0.15, 500, false)
	if side < 0:
		Input.action_press(&"move_right")
		await _frames(1)
		Input.action_release(&"move_right")
	await _frames(15)


func _face_post(post: Node2D) -> void:
	await _pilot.walk(1, func() -> bool: return _x() > post.global_position.x / T - 1.9, 500)
	await _frames(12)


func _untie(seal_name: String, _salt: int) -> bool:
	var seal: Node2D = _level.get_node(seal_name)
	_p.tin.gain(100.0)
	await _fly_to(seal.global_position, func() -> bool: return _p.spirit.target == seal, 300)
	await _press(&"light_attack", 3)
	await _frames(3)
	return seal.is_untied


func _fly_to(goal: Vector2, done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call():
			break
		var gap: Vector2 = goal - _p.spirit.global_position
		_hold(&"move_right", gap.x > 6.0)
		_hold(&"move_left", gap.x < -6.0)
		_hold(&"move_down", gap.y > 6.0)
		_hold(&"move_up", gap.y < -6.0)
		await physics_frame
	for action: StringName in [&"move_right", &"move_left", &"move_down", &"move_up"]:
		Input.action_release(action)
	return done.call()


func _hold(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _press(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _frames(frames)
	Input.action_release(action)


func _until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)


func _untie_horse(horse: Node2D) -> void:
	_p.tin.gain(100.0)
	await _frames(20)
	await _press(&"spirit", 3)
	await _frames(20)
	await _fly_to(horse.global_position + Vector2(0, -34), func() -> bool: return _p.spirit.target != null, 200)
	await _press(&"light_attack", 3)
	await _frames(5)
	await _press(&"spirit", 3)
	await _until(func() -> bool: return not _p.is_spirit_out(), 200)


## Gün batımından önceki yarım giriş kaydı: at eskisi gibi Yılkı düzünde evcilleştirilir, kopuk ip yoktur.
func _test_old_save() -> void:
	var flags := ["giris:basladi", "giris:nobet", "giris:sahne:kesilen_agac", "giris:sahne:dusus", "giris:coktu", "giris:donus"]
	for i in 8:
		flags.append("giris:oda:%d" % i)
	_game.from_dict({"flags": flags})
	_check("eski yarım giriş Gözcü Sırtı'ndan sürüyor", _game.current_level() == _game.GOZCU)
	change_scene_to_file(_game.current_level())
	await _until(func() -> bool: return current_scene != null and current_scene.scene_file_path == _game.GOZCU, 300)
	await _frames(20)
	_bind()
	_check("eski kayıtta kopuk ip yok", _level.get_node_or_null("KopukIp") == null)
	_p.respawn(Vector2(712, 33) * T)
	await _frames(20)
	var horse: Node = _level.get_node("BozAt")
	var taming: Node = _level.taming
	var at: float = horse.global_position.x
	Input.action_press(&"roll")
	Input.action_press(&"move_right")
	await _until(func() -> bool: return horse.mode == 5, 300)
	Input.action_release(&"roll")
	Input.action_release(&"move_right")
	_check("koşandan kaçıyor", horse.mode == 5 and taming.calms == 0)
	await _until(func() -> bool: return horse.mode == 0, 400)
	_check("uzaklaştı", horse.global_position.x > at + 60.0)
	for i in 4:
		if taming.step != 0:
			break
		var side := 1 if horse.global_position.x > _p.global_position.x else -1
		var calms: int = taming.calms
		await _pilot.walk(side, func() -> bool: return taming.calms > calms, 900)
		await _until(func() -> bool: return horse.mode != 5, 400)
	_check("yürüyene üç yaklaşmada izin veriyor", taming.step == 1)
	await _untie_horse(horse)
	_check("atın düğümü çözüldü", horse.is_free() and taming.step == 2)
	await _go(horse.global_position.x / T)
	await _frames(90)
	_pilot.tap(&"interact")
	await _until(func() -> bool: return taming.step == 3, 60)
	_check("ilk binişte şahlanıyor", taming.step == 3 and _p.input_locked)
	await _until(func() -> bool: return taming.step != 3, 300)
	_check("asılmayan düşüyor, canı gitmiyor", _p.horse == null and _p.health.current == _p.health.max_health)
	await _frames(80)
	await _go(horse.global_position.x / T)
	await _frames(20)
	_pilot.tap(&"interact")
	for i in 3:
		await _until(func() -> bool: return taming._count == i and taming._left > 0.0 and taming._left < 1.1, 200)
		await _press(&"move_left" if taming.BUCK_SIDES[i] > 0 else &"move_right", 3)
	await _until(func() -> bool: return taming.step == 4, 120)
	_check("tersine asılan ata alışıyor", taming.step == 4 and _p.horse == horse and not _p.input_locked)
