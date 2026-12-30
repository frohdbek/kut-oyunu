extends SceneTree
## Alp'in savrulması (OT-205): hafif sarsar, ağır kaydırır, en ağır yerden koparıp çarptırır; kontrol üçünde de aynı
## sürede döner, doğrulma alp yürüyünce kesilir, dar dalda yerden kopmaz.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_savrulma.gd

var _failures := 0
var _p: Node2D


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var game := root.get_node("GameManager")
	root.get_node("SaveManager").save_path = "user://test_savrulma.json"
	game.leave_giris()
	game.skip_boss_intros = true
	var level: Node2D = load("res://scenes/levels/oba/yagmalanmis_oba.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	await _frames(20)
	_p = level.player
	var light := await _hit("kara_golge_1", 1, -1)
	var back := await _hit("kara_golge_1", 1, 1)
	var heavy := await _hit("erlik_1", 1, 1)
	var launch := await _hit("tepegoz_slam", 1, -1)
	_check("hafif vuruş sarsar", light.pose == &"Hurt" and not light.flew)
	_check("arkadan gelen öne sarsar", back.pose == &"Hurt_back")
	_check("ağır vuruş vurana döndürüp kaydırır (%.0f px)" % heavy.slid, heavy.pose == &"Hurt_heavy" and heavy.slid > light.slid and not heavy.flew and heavy.facing == -1)
	_check("en ağırı yerden koparıp çarptırır", launch.pose == &"Hurt_launch" and launch.flew and launch.slid > heavy.slid)
	for one: Dictionary in [light, back, heavy, launch]:
		_check("%s: kontrol 0,35 sn'de döner (%.2f)" % [one.pose, one.time], one.time <= 0.37)
	_check("savrulan alp doğrularak kalkıyor", _p.visual.sprite.animation == &"Rise")
	await _frames(40)
	_check("doğrulma bitince duruyor", _p.visual.sprite.animation == &"Idle")
	await _hit("tepegoz_slam", 1, 1)
	Input.action_press(&"move_right")
	await _frames(4)
	_check("yürüyünce doğrulma kesiliyor", _p.visual.sprite.animation == &"Run")
	Input.action_release(&"move_right")
	await _frames(30)
	var narrow: Resource = load("res://data/attacks/tepegoz_slam.tres").duplicate()
	narrow.spares_footing = true
	var kept := await _hit(narrow, 1, -1)
	_check("dar dalda yerden kopmuyor", not kept.flew)
	for sheet: String in ["alp_uzun", "alp_uzun_once", "alp_yay_once", "alp_balta_kuyak", "alp_mizrak_golge", "alp_yay", "alp_sis"]:
		var frames: SpriteFrames = load("res://assets/sprites/%s_frames.tres" % sheet)
		_check("%s: savrulma çizimleri var" % sheet, ["Hurt", "Hurt_back", "Hurt_heavy", "Hurt_launch", "Rise"].all(func(id: String) -> bool: return frames.has_animation(id)))
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _hit(attack: Variant, facing: int, direction: int) -> Dictionary:
	await _frames(45)
	_p.health.reset()
	_p.facing = facing
	var hit: RefCounted = load("res://scripts/combat/hit_info.gd").new()
	hit.attack = load("res://data/attacks/%s.tres" % attack) if attack is String else attack
	hit.damage = 4.0
	hit.direction = direction
	var from := _p.global_position.x
	_p.hurtbox.receive(hit)
	var result := {pose = _p.visual.sprite.animation, facing = _p.facing, flew = false, time = 0.0}
	while _p.state_machine.current.name == &"Hurt":
		await physics_frame
		result.time += 1.0 / 60.0
		result.flew = result.flew or not _p.is_on_floor()
	result.slid = absf(_p.global_position.x - from)
	await process_frame
	return result


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, ok: bool) -> void:
	print("OK    " if ok else "HATA  ", label)
	if not ok:
		_failures += 1
