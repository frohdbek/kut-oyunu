extends SceneTree
## Ganimet testi: düşmanlar eşya düşürüyor mu, yerdeki eşya E ile alınıp heybeye giriyor mu,
## sahip olunan eşya yeniden düşüyor mu, dinlenince kayboluyor mu? Mızrak, keçe aba ve gölge zırhı çalışıyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_ganimet.gd

const LEVEL := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const SPEAR := "res://data/weapons/spear.tres"
const ABASI := "res://data/armors/abasi.tres"
const GOLGE := "res://data/armors/golge_zirhi.tres"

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
	await _open_level()
	_test_tables()
	await _test_no_luck()
	await _test_spear_drop()
	await _test_owned_not_dropped()
	await _test_spear()
	await _test_armors()
	await _test_rest_clears()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_tables() -> void:
	var shield: Node = _level.get_node("KalkanliGolge1")
	var archer: Node = _level.get_node("AbasiOkcu1")
	var shield_drops: Dictionary = shield.stats.drops
	_check("Kalkanlı Gölge gölge zırhı taşıyor, mızrak taşımıyor (OD-09)", shield_drops.size() == 1
			and not shield_drops.has(load(SPEAR)) and shield_drops.get(load(GOLGE), 0.0) > 0.0)
	# OD-08: silah, zırh ve takı yaklaşık %2; sarf eşyası daha sık düşebilir
	var rare: Array[String] = []
	for path in DirAccess.get_files_at("res://data/enemies"):
		if not path.ends_with(".tres"):
			continue
		var stats: Resource = load("res://data/enemies/" + path)
		if not "drops" in stats:
			continue
		for item: Resource in stats.drops:
			var is_gear: bool = ["/weapons/", "/armors/", "/talismans/"].any(func(folder: String) -> bool: return folder in item.resource_path)
			if is_gear and stats.drops[item] > 0.025:
				rare.append(path)
	_check("silah, zırh ve takı düşme olasılığı en çok %%2,5 %s" % [rare], rare.is_empty())
	_test_average()
	var spear_from: Array[String] = []
	for path in DirAccess.get_files_at("res://data/enemies"):
		if path.ends_with(".tres") and "drops" in load("res://data/enemies/" + path) and load("res://data/enemies/" + path).drops.has(load(SPEAR)):
			spear_from.append(path)
	_check("mızrak hiçbir düşmandan düşmüyor (OD-09) %s" % [spear_from], spear_from.is_empty())
	_check("Abası Okçu keçe aba taşıyor", archer.stats.drops.get(load(ABASI), 0.0) > 0.0)


## OD2-07: her düşman türü 50 kez öldürülür; gerçek düşürme koduyla (Level._drop_items) ortalama ölçülür.
func _test_average() -> void:
	var victim: Node = _level.get_node("KaraGolge1")
	var own: Resource = victim.stats
	var total := 0
	var kills := 0
	var worst := ""
	var most := 0
	_level.drop_rng.seed = 20
	for path in DirAccess.get_files_at("res://data/enemies"):
		var stats: Resource = load("res://data/enemies/" + path) if path.ends_with(".tres") else null
		if stats == null or not "drops" in stats or stats.drops.is_empty():
			continue
		victim.stats = stats
		var dropped := 0
		for i in 50:
			_level._drop_items(victim)
			for drop: Node in get_nodes_in_group(&"item_drops"):
				dropped += 1
				drop.free()
		kills += 50
		total += dropped
		if dropped > most:
			most = dropped
			worst = path
	victim.stats = own
	_check("50 öldürmede en çok 5 eşya düşüyor (%s: %d)" % [worst, most], most <= 5)
	_check("ortalama öldürme başına %%4'ün altında (%d/%d)" % [total, kills], total < kills * 0.04)


func _test_no_luck() -> void:
	_level.drop_rng.seed = 1
	_level.drop_rng.state = 0
	var drops := 0
	# Olasılık 0'a yakınken hiç düşmemeli: 1.0 üstü zar hiç tutmaz.
	var shield: Node = _level.get_node("KalkanliGolge2")
	var saved: Dictionary = shield.stats.drops.duplicate()
	for item: Resource in shield.stats.drops:
		shield.stats.drops[item] = 0.0
	shield.die()
	await _frames(5)
	drops = get_nodes_in_group(&"item_drops").size()
	_check("şans tutmayınca eşya düşmüyor", drops == 0)
	shield.stats.drops.assign(saved)


func _test_spear_drop() -> void:
	var shield: Node = _level.get_node("KalkanliGolge1")
	var spear: Resource = load(SPEAR)
	shield.stats.drops[spear] = 1.0
	shield.stats.drops[load(GOLGE)] = 0.0
	_player.respawn(shield.global_position + Vector2(-120.0, 0.0))
	await _frames(5)
	shield.die()
	await _until(func() -> bool: return _drop() != null and _drop().is_resting, 120)
	var drop: Node2D = _drop()
	_check("Kalkanlı Gölge ölünce mızrak düşüyor", drop != null and drop.item == spear)
	_check("düşen eşya yere oturuyor", drop != null and drop.is_resting
			and absf(drop.global_position.y - shield.global_position.y) < 20.0)
	_player.respawn(drop.global_position + Vector2(-6.0, 0.0))
	await _frames(20)
	_check("yanındayken E yazısı görünüyor", drop.take.prompt.visible)
	await _tap(KEY_E)
	await _frames(5)
	_check("E ile alınıp heybeye giriyor", _game.has_flag("weapon:mizrak") and not is_instance_valid(drop)
			and _player.owned_weapons().size() == 2)
	_check("mızrak heybede duruyor, eldeki kılıç değişmiyor",
			_game.weapon_slots == ["kilic", ""] and _player.weapon.id == "kilic")
	_player.equip(load(SPEAR))
	await _tap(KEY_F)


func _test_owned_not_dropped() -> void:
	var shield: Node = _level.get_node("KalkanliGolge3")
	shield.stats.drops[load(SPEAR)] = 1.0
	shield.die()
	await _frames(10)
	_check("sahip olunan mızrak bir daha düşmüyor", _drop() == null)


func _test_spear() -> void:
	await _tap(KEY_F)
	await _sheet_ready()
	_check("F mızrağa geçiyor, mızraklı alp çiziliyor", _player.weapon.id == "mizrak"
			and _player.visual.sprite.sprite_frames == load("res://assets/sprites/alp_mizrak_frames.tres"))
	var sword: Resource = load("res://data/weapons/sword.tres")
	var spear: Resource = _player.weapon
	var reach := func(weapon: Resource) -> float:
		var attack: Resource = weapon.light_combo[0]
		return attack.offset.x + attack.size.x * 0.5
	_check("mızrak kılıçtan uzağa erişiyor (%.0f > %.0f)" % [reach.call(spear), reach.call(sword)],
			reach.call(spear) > reach.call(sword) + 15.0)
	_check("mızrak dürterek vuruyor, kılıçtan az yaralıyor", spear.light_combo.all(
			func(attack: Resource) -> bool: return attack.slash_thrust and not attack.slash_arc)
			and spear.light_combo[0].damage < sword.light_combo[0].damage)
	_check("mızrağın üçüncü vuruşu yere seriyor", spear.light_combo[2].force == 2)
	var frames: SpriteFrames = spear.frames
	var missing: Array[String] = []
	for attack: Resource in spear.all_attacks():
		for phase in ["_windup", "_active", "_recovery"]:
			if not frames.has_animation(attack.animation + phase):
				missing.append(attack.animation + phase)
	_check("mızrağın bütün saldırı çizimleri var %s" % [missing], missing.is_empty())
	await _frames(10)
	await _tap(KEY_J)
	await _until(func() -> bool: return _player.state_machine.current.name == &"LightAttack", 20)
	_check("mızrakla hafif saldırı yapılıyor", _player.state_machine.current.name == &"LightAttack"
			and _player.visual.sprite.animation.begins_with("light_1"))
	await _frames(60)


func _test_armors() -> void:
	var abasi: Resource = load(ABASI)
	var golge: Resource = load(GOLGE)
	_game.set_flag("armor:abasi")
	_game.set_flag("armor:golge_zirhi")
	_player.wear(abasi)
	await _sheet_ready()
	_check("keçe abayla mızraklı alp yosun rengi keçede", _player.visual.sprite.sprite_frames
			== load("res://assets/sprites/alp_mizrak_abasi_frames.tres"))
	var arrow: Resource = load("res://data/attacks/abasi_okcu_arrow.tres")
	var sword_hit: Resource = load("res://data/attacks/kara_golge_slash_1.tres") if ResourceLoader.exists("res://data/attacks/kara_golge_slash_1.tres") else load("res://data/attacks/sword_light_1.tres")
	var arrow_loss := await _hit(arrow)
	var blade_loss := await _hit(sword_hit)
	_check("keçe aba oka karşı daha çok koruyor (%.1f < %.1f)" % [arrow_loss, blade_loss], arrow_loss < blade_loss * 0.75)
	_player.wear(golge)
	_check("gölge zırhında kut koparmak daha ucuz (%.0f < %.0f)" % [_player.rip_cost(), _player.stats.rip_cost],
			_player.rip_cost() < _player.stats.rip_cost * 0.8)
	_check("gölge zırhı orta ağırlıkta", golge.weight == 1 and abasi.weight == 0)
	for armor: Resource in [abasi, golge, load("res://data/armors/kuyak.tres")]:
		for weapon_id in ["kilic", "balta", "mizrak"]:
			_check("%s ile %s çizimi var" % [armor.id, weapon_id], armor.sheets.has(weapon_id) and load(armor.sheets[weapon_id]) is SpriteFrames)


func _test_rest_clears() -> void:
	var archer: Node = _level.get_node("AbasiOkcu2")
	_game.flags.erase("armor:abasi")
	archer.stats.drops[load(ABASI)] = 1.0
	archer.die()
	await _until(func() -> bool: return _drop() != null, 60)
	_check("Abası Okçu keçe aba düşürüyor", _drop() != null and _drop().item.id == "abasi")
	var tree: Node = get_first_node_in_group(&"sacred_trees")
	_level.rest(tree)
	_level.rest_menu.close()
	await _frames(5)
	_check("dinlenince yerdeki eşya kayboluyor", _drop() == null)


func _drop() -> Node2D:
	for drop: Node2D in get_nodes_in_group(&"item_drops"):
		if not drop.is_queued_for_deletion():
			return drop
	return null


func _hit(attack: Resource) -> float:
	_player.restore()
	await _frames(70)
	var before: float = _player.health.current
	var hit := HitInfo.new()
	hit.attack = attack
	hit.damage = 30.0
	hit.direction = 1
	_player.hurtbox.receive(hit)
	var lost: float = before - _player.health.current
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 120)
	_player.restore()
	return lost


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(10)
	_player = _level.player


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)


## Çizim arka planda yüklenir; testte saat oyundan hızlı aktığı için gerçek zamanla beklenir.
func _sheet_ready() -> void:
	var limit := Time.get_ticks_msec() + 10000
	while _player._sheet != "" and Time.get_ticks_msec() < limit:
		await physics_frame
