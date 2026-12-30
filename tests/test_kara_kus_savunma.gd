extends SceneTree
## Kara Kuş'un her saldırısı her formda blok, savuşturma ve takla ile karşılanır: sonunda kuş takılı kalmamalı
## (gece açık, görünmez, dokunulmaz) ve yavruların düğümü çözülünce inip yaralanmalı (OT-199).
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_kara_kus_savunma.gd [-- form]

const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
const ANSWERS: Array[String] = ["block", "parry", "roll"]
const RESULTS: Array[String] = ["sıyrıldı", "vuruldu", "blok", "savuşturma", "kalkan kırıldı"]

var _failures := 0
var _level: Node
var _p: Node
var _arena: Node
var _bird: Node
var _seen := {}


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_kus_savunma.json"
	save.delete_save()
	save.load_game()
	game.skip_boss_intros = true
	_level = load(BAYTEREK).instantiate()
	root.add_child(_level)
	await _frames(10)
	_p = _level.player
	_arena = _level.get_node("KaraKusArena")
	_bird = _arena.get_node("Boss")
	_bird.hitbox.hit_resolved.connect(func(result: int) -> void: _seen[RESULTS[result]] = _seen.get(RESULTS[result], 0) + 1)
	_p.health.max_health = 99999.0
	_p.health.reset()
	_p.respawn(_arena.global_position + Vector2(760, 0))
	await _until(func() -> bool: return _arena.is_fighting, 120)
	await _frames(90)
	var only := OS.get_cmdline_user_args()
	for form in [1, 2, 3]:
		await _reach(form)
		if not only.is_empty() and int(only[0]) != form:
			continue
		var moves: Array = [[&"dives", &"feathers"], _bird.storm_moves, _bird.eclipse_moves][form - 1]
		var done: Array[StringName] = []
		for move: StringName in moves:
			if move in done:
				continue
			done.append(move)
			for answer in ANSWERS:
				await _try(form, move, answer)
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	save.delete_save()
	quit(_failures)


func _reach(form: int) -> void:
	if form == 1:
		return
	_bird.health.current = _bird.health.max_health * [0.66, 0.33][form - 2]
	await _until(func() -> bool: _p.health.reset(); return _bird.phase == form and _bird.mode != 2, 900)
	_check("%d. form başladı" % form, _bird.phase == form)


## Kuş yalnızca bu saldırıyı yapar; alp hep aynı karşılığı verir.
func _try(form: int, move: StringName, answer: String) -> void:
	_seen.clear()
	var only: Array[StringName] = [move]
	if form == 1:
		_bird._attacks = 0 if move == &"dives" else 2
	elif form == 2:
		_bird.storm_moves = only
	else:
		_bird.eclipse_moves = only
	var stuck := 0
	var worst := 0
	for i in 840:
		if form == 1 and move == &"feathers" and _bird.hitbox.phase == 0:
			_bird._attacks = 2
		elif form == 1 and move == &"dives":
			_bird._attacks = 0
		_p.health.reset()
		_p.stamina.reset()
		_answer(answer)
		await physics_frame
		var is_free: bool = _bird.mode == 0 and _bird.hitbox.phase == 0
		stuck = stuck + 1 if is_free and (_bird.is_intangible or not _bird.visible or _bird.visual.visibility < 0.9 or _arena.get_node("Eclipse").night > 0.5) else 0
		worst = maxi(worst, stuck)
	_release()
	var label := "%d. form, %s, %s %s" % [form, move, answer, _seen]
	_check(label + ": takılmıyor", worst < 60, worst)
	# Yavruların düğümü çözülünce iner ve yaralanır
	_p.respawn(_arena.global_position + Vector2(480, 0))
	_arena.retie_chicks()
	for i in 1500:
		_p.health.reset()
		for chick: Node in _arena.chicks:
			if chick.can_be_untied():
				chick.untie()
			if form < 3:
				break
		await physics_frame
		if _bird.is_grounded():
			break
	var before: float = _bird.health.current
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = 20.0
	hit.direction = 1
	_bird.hurtbox.receive(hit)
	_check(label + ": sonra inip yaralanıyor", _bird.is_grounded() and _bird.health.current < before, [_bird.mode, _bird.is_intangible, before - _bird.health.current])
	_bird.health.current = before
	await _until(func() -> bool: _p.health.reset(); return not _bird.is_grounded(), 420)
	await _frames(5)
	_check(label + ": süresi dolunca kalkıyor", not _bird.is_grounded())
	_bird._stand_up()


func _answer(kind: String) -> void:
	var box: Node = _bird.hitbox
	var is_near: bool = box.phase == 1 and box.windup_left() < 0.1 or box.phase == 2
	match kind:
		"block":
			Input.action_press(&"block")
		"parry": # Darbeye bir an kala yeniden basar
			if _bird.mode == 7 and box.phase == 2 and box.progress() > 0.5 and not _seen.has("savuşturma"):
				box.hit_resolved.emit(3) # Ay süzülüşü çok hızlı: savuşturma anı elle verilir
			var gap: float = _p.global_position.distance_to(_bird.global_position + Vector2(0, 20))
			if box.phase == 2 and gap < 90.0 or box.phase == 1 and box.windup_left() < 0.05 and gap < 70.0:
				Input.action_press(&"block")
			else:
				Input.action_release(&"block")
		"roll":
			if is_near and Engine.get_physics_frames() % 6 == 0:
				Input.action_press(&"roll")
			else:
				Input.action_release(&"roll")


func _release() -> void:
	Input.action_release(&"block")
	Input.action_release(&"roll")


func _until(done: Callable, limit: int) -> void:
	for i in limit:
		if done.call():
			return
		await physics_frame


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, ok: bool, extra: Variant = "") -> void:
	print("OK    " if ok else "HATA  ", label, "" if ok else " %s" % [extra])
	if not ok:
		_failures += 1
