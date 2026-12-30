extends SceneTree
## Boss ve mini boss'ların kızıl saldırıları kalkan dinlemez, takla hepsinden kurtarır (OT-203). Bir sürücü her boss'la
## üç uzaklıkta, bütün formlarında durmadan takla atar; saldırıların dokunulmazlıkla sıyrılıp sıyrılmadığı sayılır.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_takla.gd -- <boss>  (boş: hepsi)

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const TAMU := "res://scenes/levels/tamu/tamu.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const FOES := { ## ad → bölüm, sınanan kızıl saldırılar
	"sari_albasti": [OBA, ["sari_charge"]],
	"balbal_beyi": [OBA, ["balbal_beyi_call"]],
	"albasti": ["res://scenes/levels/oba/mezar_yolu.tscn", ["albasti_dash", "albasti_hair", "albasti_lash", "albasti_slam"]],
	"ulu_arcura": [ORMAN, ["ulu_arcura_erupt", "ulu_arcura_fists", "ulu_arcura_root"]],
	"yelbegen": [ORMAN, ["yelbegen_charge", "yelbegen_pound", "yelbegen_wave", "yelbegen_sweep", "yelbegen_strike", "yelbegen_moon", "yelbegen_crush"]],
	"asci_basi": [MAGARA, ["asci_basi_whirl"]],
	"tepegoz": [MAGARA, ["tepegoz_slam", "tepegoz_stomp", "tepegoz_leap", "tepegoz_throw", "tepegoz_grab"]],
	"kara_kus": ["res://scenes/levels/bayterek/bayterek_dallari.tscn", ["kara_kus_wing"]],
	"temir_kan": [TAMU, ["temir_kan_slam", "temir_kan_stomp", "temir_kan_throw"]],
	"yutpa": [TAMU, ["yutpa_swallow"]],
	"erlik_han": [TAMU, ["erlik_slam", "erlik_rush", "erlik_hand", "erlik_flame"]],
}
const FAR := ["tepegoz_throw", "temir_kan_throw", "ulu_arcura_root", "yelbegen_charge", "erlik_rush", "erlik_hand", "sari_charge"] ## Uzaktaki alp'e yapılan
const SHOTS := ["kara_kus_feather", "tugrul_feather", "kuzgun_feather"] ## Çözümü kalkan olan küçük atışlar: kızıl parlamaz

var _failures := 0
var _game: Node
var _save: Node
var _p: Node
var _foe: Node
var _tally := {} ## saldırı → [sıyrılan, vuran, bekleyen kare]
var _frame := 0
var _lead := 0.1 ## Taklanın vuruştan önceki payı, sn; her saldırıda değişir
var _held := 0
var _missing: Array = [] ## Henüz sıyrılmamış saldırılar
var _shots := {}
var _before := {} ## Fırlatılanların bir önceki yeri


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	var only := OS.get_cmdline_user_args()
	_save.save_path = "user://test_takla_%s.json" % (only[0] if not only.is_empty() else "hepsi")
	for id: String in SHOTS:
		var shot: Resource = load("res://data/attacks/%s.tres" % id)
		_check(id + ": kalkan tutar, kızıl parlamaz", shot.can_be_blocked and shot.warning() == 1)
	for id: String in FOES:
		if only.is_empty() or id in only:
			await _fight(id)
	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _fight(id: String) -> void:
	seed(7)
	_save.delete_save()
	_save.load_game()
	_game.leave_giris()
	_game.skip_boss_intros = true
	var path: String = FOES[id][0]
	if id == "yelbegen":
		_game.set_flag(path + ":ulu_arcura")
	var level: Node = load(path).instantiate()
	root.add_child(level)
	current_scene = level
	await _frames(10)
	_p = level.player
	var arena: Node = null
	for one: Node in get_nodes_in_group(&"boss_arenas"):
		if one.boss_id == id or id == "ulu_arcura" and one.boss_id == "yelbegen":
			arena = one
	_foe = arena.get_node("Boss") if arena != null and id != "ulu_arcura" else null
	for enemy: Node in get_nodes_in_group(&"enemies"):
		if enemy.once_id == id:
			_foe = enemy
	for enemy: Node in get_nodes_in_group(&"enemies"):
		if enemy != _foe and not (arena != null and arena.is_ancestor_of(enemy)):
			enemy.queue_free()
	_p.health.max_health = 99999.0
	_p.health.reset()
	_p.respawn(arena.get_node("Trigger").global_position if arena != null else _foe.global_position + Vector2(-70, 0))
	_tally.clear()
	_shots.clear()
	var handler: Callable = _p.hurtbox.handler
	_p.hurtbox.handler = func(hit: RefCounted) -> int:
		var rolls: bool = _p.is_invulnerable and _p.state_machine.current.name == &"Roll" and _p._hurt_protection_left <= 0.0
		var result: int = handler.call(hit)
		_note(hit.attack.resource_path.get_file().get_basename(), result, rolls)
		return result
	await _frames(120)
	_missing = FOES[id][1]
	var forms := [1.0, 0.6, 0.3]
	var wanted: Array = FOES[id][1]
	for form in forms:
		if not is_instance_valid(_foe):
			break
		if form < 1.0:
			_foe.health.current = _foe.health.max_health * form
			var tap: RefCounted = load("res://scripts/combat/hit_info.gd").new() # Formlar vuruşla değişir
			tap.attack = load("res://data/attacks/sword_light_1.tres")
			tap.damage = 1.0
			_foe._receive_hit(tap)
		for i in 5400:
			if not is_instance_valid(_foe) or _missing.is_empty():
				break
			if i % 60 == 0:
				_missing = wanted.filter(func(name: String) -> bool: return _dodged(name) < 2)
			await _think(arena)
	if id == "yelbegen": # Boyun yağmuru seyrek gelir: baş alp'in üstüne elle indirilir
		for i in 10:
			var strike: Node2D = load("res://scenes/bosses/yelbegen/head_strike.tscn").instantiate()
			strike.position = Vector2(_p.global_position.x, arena.global_position.y) - arena.global_position
			strike.root = _foe.global_position + Vector2(0, -100)
			arena.add_child(strike)
			for j in 75:
				await _think(arena)
	if id == "yelbegen": # Seyrek hamleler: yeterince görülmediyse deve elle yaptırılır
		for move: Array in [["Pound", "yelbegen_pound"], ["Crush", "yelbegen_crush"]]:
			for i in 14:
				if _dodged(move[1]) >= 2:
					break
				_foe.state_machine.transition_to(StringName(move[0]))
				for j in 190:
					await _think(arena)
	if id in ["albasti", "ulu_arcura"]: # Bu ikisi de seyrek gelir, bot birkaç kez deneyebilsin
		var rare := "albasti_lash" if id == "albasti" else "ulu_arcura_root"
		for i in 20:
			if _dodged(rare) >= 2:
				break
			_missing = [rare]
			if id == "albasti":
				_foe.state_machine.transition_to(&"Lash")
			else:
				_foe._combo.assign([_foe.root_attack])
				_foe.state_machine.transition_to(&"Attack")
			for j in 170:
				await _think(arena)
	if id == "temir_kan": # Çokmar uzaktakine atılır; bot çoğu zaman dibindedir, burada araya mesafe konur
		for i in 14:
			if _dodged("temir_kan_throw") >= 2:
				break
			_missing = ["temir_kan_throw"]
			var side := signf(_p.global_position.x - _foe.global_position.x)
			_p.respawn(_foe.global_position + Vector2(120.0 * (side if side != 0.0 else -1.0), -4))
			_foe._throw_left = 0.0
			for j in 200:
				await _think(null)
	for name: String in wanted:
		var attack: Resource = load("res://data/attacks/%s.tres" % name)
		var row: Array = _tally.get(name, [0, 0, 0])
		_check("%s: takla kurtarıyor (%d sıyrıldı, %d vurdu)" % [name, row[0], row[1]], row[0] > 0)
		_check("%s: kalkan tutmaz, kızıl parlar" % name, not attack.can_be_blocked and attack.warning() == 2)
	for name: String in _tally:
		if name not in wanted:
			print("      %s %s" % [name, _tally[name]])
	Input.action_release(&"roll")
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	level.queue_free()
	await _frames(5)


func _dodged(name: String) -> int:
	return _tally.get(name, [0, 0, 0])[0]


## Dokunulmazlıkla karşılanan vuruş, yarım saniye içinde yine değmezse sıyrılmış sayılır.
func _note(name: String, result: int, rolls: bool) -> void:
	var row: Array = _tally.get_or_add(name, [0, 0, 0])
	if result == 1:
		row[1] += 1
		row[2] = 0
	elif result == 0 and rolls and row[2] == 0:
		row[2] = _frame


func _think(arena: Node) -> void:
	_frame += 1
	for row: Array in _tally.values():
		if row[2] > 0 and _frame - row[2] > 30:
			row[0] += 1
			row[2] = 0
	_p.health.reset()
	_p.stamina.reset()
	_foe.health.current = maxf(_foe.health.current, 1.0)
	if arena != null and arena.is_fighting:
		var box: Rect2 = arena.bounds
		_p.global_position.x = clampf(_p.global_position.x, arena.global_position.x + box.position.x + 40.0, arena.global_position.x + box.end.x - 40.0)
	var reach: float = [40.0, 130.0, 230.0][int(_frame / 260.0) % 3]
	var wants_far := _missing.any(func(name: String) -> bool: return name in FAR)
	if wants_far and (int(_frame / 780.0) % 2 == 1 or not _missing.any(func(name: String) -> bool: return name not in FAR)):
		reach = ([120.0, 160.0] if arena == null else [170.0, 240.0])[int(_frame / 260.0) % 2]
	var gap: float = _foe.global_position.x - _p.global_position.x
	var way := signf(gap) if absf(gap) > reach else -signf(gap) if absf(gap) < reach - 40.0 else 0.0
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	if way != 0.0:
		Input.action_press(&"move_right" if way > 0.0 else &"move_left")
	if arena == null and _frame % 240 == 0 and (absf(gap) > 320.0 or absf(_foe.global_position.y - _p.global_position.y) > 60.0):
		_p.respawn(_foe.global_position + Vector2(-70, -4)) # Mini boss'un izi kaybolmasın
	if _held > 0:
		_held -= 1
		if _held == 0:
			Input.action_release(&"roll")
	elif _contact_time(gap) < _lead and _p.state_machine.current.name in [&"Idle", &"Run", &"Sprint"]:
		if randf() < 0.75: # Çoğu zaman saldırının içinden
			Input.action_release(&"move_left")
			Input.action_release(&"move_right")
			Input.action_press(&"move_right" if gap > 0.0 else &"move_left")
		Input.action_press(&"roll")
		_held = 2
		_lead = randf_range(0.04, 0.22)
	await physics_frame


## En yakın kızıl vuruşun alp'e değmesine kalan süre, sn. Oyuncunun gözüyle ölçtüğü şey.
func _contact_time(gap: float) -> float:
	var soonest := INF
	var box: Node = _foe.hitbox
	if box.phase in [1, 2] and not box.attack.can_be_blocked:
		var edge: float = maxf(absf(_p.global_position.x - box.global_position.x) - box.attack.size.x * 0.5 - 8.0, 0.0)
		var speed: float = 165.0 + maxf(absf(_foe.velocity.x), box.attack.lunge_speed)
		soonest = (box.windup_left() if box.phase == 1 else 0.0) + edge / speed
	var now := {}
	for shot: Node in get_nodes_in_group(&"projectiles"):
		if not shot is Node2D:
			continue
		now[shot] = shot.global_position
		_watch(shot)
		var off: Vector2 = _p.global_position + Vector2(0, -20) - shot.global_position
		var step: Vector2 = shot.global_position - _before.get(shot, shot.global_position)
		if "warn_time" in shot and "_age" in shot and absf(off.x) < 34.0:
			soonest = minf(soonest, maxf(shot.warn_time - shot._age, 0.0))
		elif "flight_time" in shot and absf(off.x) < 40.0 and step.y > 0.0:
			soonest = minf(soonest, maxf(off.y - 18.0, 0.0) / (step.y * 60.0))
		elif step.length() > 0.2 and step.dot(off) > 0.0 and absf(off.y) < 60.0:
			soonest = minf(soonest, maxf(absf(off.x) - 20.0, 0.0) / (absf(step.x) * 60.0 + 165.0))
	_before = now
	for id: int in _shots.keys(): # Yanından taklayla geçilen atış da sıyrılmış sayılır
		if not is_instance_id_valid(id):
			var seen: Array = _shots[id]
			if seen[2] and _tally.get(seen[0], [0, 0, 0])[1] == seen[1]:
				_tally.get_or_add(seen[0], [0, 0, 0])[0] += 1
			_shots.erase(id)
	return soonest


## Atış → [saldırı, doğduğunda vurmuş olduğu sayı, takla atan alp'in yanından geçti mi]
func _watch(shot: Node) -> void:
	var attack: Resource = shot.attack if "attack" in shot else shot.hazard.attack if "hazard" in shot else null
	if attack == null or attack.can_be_blocked:
		return
	var name := attack.resource_path.get_file().get_basename()
	var seen: Array = _shots.get_or_add(shot.get_instance_id(), [name, _tally.get(name, [0, 0, 0])[1], false])
	var off: Vector2 = _p.global_position + Vector2(0, -20) - shot.global_position
	if absf(off.x) < 30.0 and absf(off.y) < 50.0 and _p.state_machine.current.name == &"Roll":
		seen[2] = true


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, ok: bool) -> void:
	print("OK    " if ok else "HATA  ", label)
	if not ok:
		_failures += 1
