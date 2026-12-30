extends SceneTree
## Boss'lardan sonraki sessizlik (OT-154): sahne oynar, alp korunur, zafer yazısı ardından gelir.

const CASES := {
	"sari_albasti": "res://scenes/levels/oba/yagmalanmis_oba.tscn",
	"albasti": "res://scenes/levels/oba/mezar_yolu.tscn",
	"yelbegen": "res://scenes/levels/orman/kara_orman.tscn",
	"tepegoz": "res://scenes/levels/magara/tepegoz_magarasi.tscn",
	"kara_kus": "res://scenes/levels/bayterek/bayterek_dallari.tscn",
}
var _failures := 0


func _initialize() -> void:
	_run()


func _check(label: String, ok: bool, extra: Variant = "") -> void:
	print("  TAMAM  " if ok else "  HATA  ", label, "" if ok else " %s" % [extra])
	if not ok:
		_failures += 1


func _run() -> void:
	await process_frame
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_veda.json"
	for id: String in CASES:
		save.delete_save()
		save.load_game()
		game.leave_giris()
		game.skip_boss_intros = true
		game.set_flag(CASES[id] + ":ulu_arcura")
		var level: Node2D = load(CASES[id]).instantiate()
		root.add_child(level)
		current_scene = level
		for i in 10: await physics_frame
		for enemy: Node in get_nodes_in_group(&"enemies"):
			if enemy.name != "Boss":
				enemy.queue_free()
		var arena: Node2D
		for one: Node2D in get_nodes_in_group(&"boss_arenas"):
			if one.boss_id == id:
				arena = one
		var player: Node2D = level.player
		player.shelter(6.0)
		player.respawn(arena.get_node("Trigger").global_position)
		for i in 140: await physics_frame
		_check(id + ": savaş başladı", arena.is_fighting)
		var farewell: Node2D = arena.farewell
		_check(id + ": iki söz", farewell != null and farewell.lines.size() == 2)
		game.skip_boss_intros = false
		arena.boss.die()
		var seen := false
		var title_early := false
		var hurt := false
		var prize: Node2D = level.get_node("CalinanCan") if id == "albasti" else null
		var prize_early := false
		var hit: RefCounted = load("res://scripts/combat/hit_info.gd").new()
		hit.attack = load("res://data/attacks/boss_grab.tres") if ResourceLoader.exists("res://data/attacks/boss_grab.tres") else load("res://data/attacks/abirga_lash.tres")
		hit.damage = 10.0
		for i in 840:
			await physics_frame
			if prize != null and is_instance_valid(prize) and prize.visible and (not seen or arena.boss.visible or arena.is_parting):
				prize_early = true
			if farewell.visible:
				seen = true
				if arena.intro != null and is_instance_valid(arena.intro) and arena.intro.is_blocking():
					title_early = title_early or level.hud.title_label.visible and level.hud.title_label.text.to_lower().contains(arena.victory_text.to_lower().left(4))
					if i % 60 == 0:
						var before: float = player.health.current
						player._receive_hit(hit)
						hurt = hurt or player.health.current < before
		_check(id + ": iz göründü", seen)
		_check(id + ": sahnede yara almadı", not hurt)
		_check(id + ": zafer yazısı sahneden önce çıkmadı", not title_early)
		_check(id + ": alp yeniden oynuyor", not player.input_locked and not paused)
		if prize != null:
			_check("Çalınan Can beden kaybolup veda bitince beliriyor", not prize_early and (not is_instance_valid(prize) or prize.visible))
		if id == "kara_kus":
			_check("Kara Kuş yuvada kaldı", is_instance_valid(arena.boss) and arena.boss.visible)
		level.queue_free()
		await process_frame
		await process_frame
	print("SONUÇ: ", "BAŞARILI" if _failures == 0 else "%d HATA" % _failures)
	quit(_failures)
