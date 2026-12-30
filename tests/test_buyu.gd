extends SceneTree
## Büyülerin gücü (OT-204): her büyünün tam isabeti kıpırdamayan bir düşmanda ölçülür. Saldırı büyüleri kılıcın ağır
## vuruşunun 1,5–2,5 katıdır; iten ve sersemletenler daha az vurur. Bir boss yalnız büyüyle uzun sürer.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_buyu.gd

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const MEZAR := "res://scenes/levels/oba/mezar_yolu.tscn"
const GOLGE := "res://scenes/enemies/kara_golge/kara_golge.tscn"
const SPELLS := "res://data/spells/%s.tres"

var _failures := 0
var _game: Node
var _save: Node
var _level: Node2D
var _p: Node2D
var _heavy := 0.0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_buyu.json"
	_save.delete_save()
	_save.load_game()
	_game.leave_giris()
	_game.skip_boss_intros = true
	_game.set_flag("kam:davul")
	await _open(OBA)
	_heavy = load("res://data/attacks/sword_heavy.tres").damage
	print("kılıç: hafif %.0f, ağır %.0f" % [load("res://data/attacks/sword_light_1.tres").damage, _heavy])
	var fire := await _measure("alazlama", 72.0, 300)
	var wolf := await _measure("bori_cagrisi", 90.0, 420)
	var drum := await _measure("davul", 46.0, 160, 3)
	var wind := await _measure("yel_solugu", 60.0, 100)
	var wall := await _measure("yel_solugu", 60.0, 100, 1, true)
	var bear := await _measure("aba_toz", 40.0, 220)
	for one: Array in [["Alazlama", fire], ["Böri Çağrısı", wolf]]:
		_check("%s ağır vuruşun 1,5–2,5 katı (%.2f)" % [one[0], one[1] / _heavy], one[1] >= _heavy * 1.5 and one[1] <= _heavy * 2.5)
	for one: Array in [["Davul", drum], ["Yel Soluğu", wind], ["Yel Soluğu, duvara", wall], ["Aba Töz", bear]]:
		_check("%s saldırı büyüsünden az, ama hissediliyor (%.0f)" % one, one[1] >= 15.0 and one[1] < _heavy * 1.7)
	_level.queue_free()
	await _frames(5)
	await _boss_alone()
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _measure(id: String, away: float, frames: int, beats := 1, has_wall := false) -> float:
	_p.restore()
	_p.facing = 1
	var foe: Node2D = load(GOLGE).instantiate()
	_level.add_child(foe)
	foe.global_position = _p.global_position + Vector2(away, 0)
	foe.health.max_health = 5000.0
	foe.health.reset()
	foe.set_physics_process(false)
	var wall: StaticBody2D = null
	if has_wall:
		wall = StaticBody2D.new()
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = Vector2(16, 120)
		wall.add_child(shape)
		_level.add_child(wall)
		wall.global_position = _p.global_position + Vector2(away + 60.0, -40)
	await _frames(3)
	var spell: Resource = load(SPELLS % id)
	for beat in beats:
		if beats > 1:
			spell.cast(_p, beat)
			await _frames(30)
		else:
			spell.cast(_p)
	if id == "aba_toz":
		for i in 3:
			await _frames(60)
			var hit: RefCounted = load("res://scripts/combat/hit_info.gd").new()
			hit.attack = load("res://data/attacks/kara_golge_1.tres")
			hit.damage = 1.0
			hit.direction = -1
			_p.hurtbox.receive(hit)
	await _frames(frames)
	var total: float = 5000.0 - foe.health.current
	print("%-14s tam isabet %5.1f  (Tin %.0f, bekleme %.0f sn)" % [id + ("+duvar" if has_wall else ""), total, spell.tin_cost * beats, spell.cooldown])
	foe.queue_free()
	if wall != null:
		wall.queue_free()
	await _frames(5)
	return total


## Albastı'ya bir dakika yalnızca büyü yapılır: yere bağlı kalmadan, Tin ve bekleme izin verdikçe.
func _boss_alone() -> void:
	await _open(MEZAR)
	var arena: Node2D
	for one: Node2D in get_nodes_in_group(&"boss_arenas"):
		if one.boss_id == "albasti":
			arena = one
	_p.health.max_health = 99999.0
	_p.health.reset()
	_p.respawn(arena.get_node("Trigger").global_position)
	await _frames(60)
	var boss: Node = arena.boss
	var most: float = boss.health.max_health
	for id: String in ["alazlama", "bori_cagrisi", "davul"]:
		_game.set_flag("kam:" + id)
	var waits := {"alazlama": 0.0, "bori_cagrisi": 0.0, "davul": 0.0}
	var second := 0.0
	while second < 60.0 and is_instance_valid(boss) and not boss.is_dead():
		second += 1.0 / 60.0
		_p.health.reset()
		for id: String in waits:
			waits[id] -= 1.0 / 60.0
			var spell: Resource = load(SPELLS % id)
			if waits[id] <= 0.0 and _p.tin.current >= spell.tin_cost and absf(boss.global_position.x - _p.global_position.x) < 80.0:
				_p.tin.drain(spell.tin_cost)
				spell.cast(_p)
				waits[id] = spell.cooldown + spell.cast_duration
		if absf(boss.global_position.x - _p.global_position.x) > 70.0:
			_p.global_position.x = move_toward(_p.global_position.x, boss.global_position.x, 1.8)
		await physics_frame
	var done: float = most - boss.health.current if is_instance_valid(boss) else most
	print("Albastı'ya yalnız büyüyle 60 sn: %.0f / %.0f can" % [done, most])
	_check("Albastı yalnız büyüyle bir dakikada bitmiyor", done < most * 0.75)


func _open(path: String) -> void:
	_level = load(path).instantiate()
	root.add_child(_level)
	current_scene = _level
	await _frames(10)
	_p = _level.player


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, ok: bool) -> void:
	print("OK    " if ok else "HATA  ", label)
	if not ok:
		_failures += 1
