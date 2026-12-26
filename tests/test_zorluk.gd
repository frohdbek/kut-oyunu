extends SceneTree
## Zorluk (OT-156): hasar, can ve uyarı süreleri; eski kayıt Zor; oyun ortasında değişir ve kayda geçer.

const LEVEL := "res://scenes/levels/test_level.tscn"
var _failures := 0
var _game: Node
var _save: Node


func _initialize() -> void:
	_run()


func _check(label: String, ok: bool, extra: Variant = "") -> void:
	print("  TAMAM  " if ok else "  HATA  ", label, "" if ok else " %s" % [extra])
	if not ok:
		_failures += 1


func _run() -> void:
	await process_frame
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_zorluk.json"
	_save.delete_save()
	print("— kayıt")
	_game.from_dict({"kut": 5, "flags": []})
	_check("zorluğu olmayan eski kayıt Zor", _game.difficulty == 2)
	_game.new_game(0)
	_save.save_game()
	_game.from_dict({})
	_save.load_game()
	_check("Kolay kayda geçiyor", _game.difficulty == 0, _game.difficulty)
	var seen := {}
	for level in 3:
		seen[level] = await _measure(level)
		print("  ", _game.RULES[level].display_name, ": hasar %.1f, can %.0f, uyarı %.2f sn, kök %.2f sn" % seen[level])
	for i in 4:
		var grows: bool = seen[0][i] < seen[1][i] and seen[1][i] < seen[2][i]
		var shrinks: bool = seen[0][i] > seen[1][i] and seen[1][i] > seen[2][i]
		_check(["hasar artıyor", "can artıyor", "uyarı kısalıyor", "yerdeki işaret kısalıyor"][i], grows if i < 2 else shrinks, [seen[0][i], seen[1][i], seen[2][i]])
	print("— oyunun ortasında")
	_game.difficulty = 2
	var level: Node2D = await _open()
	var foe := _foe()
	foe.health.take_damage(foe.health.max_health * 0.5)
	var full: float = foe.health.max_health
	_game.set_difficulty(0)
	_check("yarı canlı düşman yarı canlı kalıyor", is_equal_approx(foe.health.current / foe.health.max_health, 0.5) and foe.health.max_health < full)
	_check("uyarısı hemen uzuyor", foe.hitbox.warning > 1.0)
	_game.set_difficulty(2)
	_check("geri dönünce eski canı", is_equal_approx(foe.health.max_health, full), foe.health.max_health)
	_check("alp'in hazırlığı hiç değişmiyor", level.player.hitbox.warning == 1.0)
	level.queue_free()
	await process_frame
	print("— Yelbegen ikinci formda")
	_game.set_difficulty(1)
	var arena: Node2D = load("res://scenes/bosses/yelbegen/yelbegen.tscn").instantiate() if ResourceLoader.exists("res://scenes/bosses/yelbegen/yelbegen.tscn") else null
	if arena != null:
		root.add_child(arena)
		_check("boss canı da ölçekleniyor", is_equal_approx(arena.health.max_health, arena.stats.max_health * 0.85), arena.health.max_health)
		arena.queue_free()
	_save.delete_save()
	print("SONUÇ: ", "BAŞARILI" if _failures == 0 else "%d HATA" % _failures)
	quit(_failures)


func _open() -> Node2D:
	var level: Node2D = load(LEVEL).instantiate()
	root.add_child(level)
	current_scene = level
	for i in 5: await physics_frame
	return level


func _foe() -> Node2D:
	return get_first_node_in_group(&"enemies")


func _measure(difficulty: int) -> Array:
	_game.difficulty = difficulty
	var level: Node2D = await _open()
	var foe := _foe()
	foe.set_physics_process(false)
	var attack: Resource = foe.stats.combo[0]
	var hit: RefCounted = load("res://scripts/combat/hit_info.gd").new()
	hit.attack = attack
	hit.damage = 20.0
	var before: float = level.player.health.current
	level.player._receive_hit(hit)
	var hurt: float = before - level.player.health.current
	foe.hitbox.start(attack, 1)
	var frames := 0
	while foe.hitbox.phase == 1 and frames < 600:
		foe.hitbox.advance(1.0 / 60.0)
		frames += 1
	var spike: Node2D = load("res://scenes/enemies/ulu_arcura/root_spike.tscn").instantiate()
	level.add_child(spike)
	spike.launch(attack, Vector2.DOWN)
	var values := [hurt, foe.health.max_health, frames / 60.0, spike.warn_time]
	level.queue_free()
	await process_frame
	return values
