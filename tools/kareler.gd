extends SceneTree
## Bölgelerden sabit yerlerde kare alır: çizim değişikliğinin önce ve sonra karşılaştırması için.
## Çalıştırma: tools/kareler.sh <etiket> [kare adı]... Çıktı build/grafik/<etiket>/<ad>.png

const OBA := "res://scenes/levels/oba/yagmalanmis_oba.tscn"
const KURGAN := "res://scenes/levels/yazi/kurgan_yazisi.tscn"
const AK_YAZI := "res://scenes/levels/yazi/ak_yazi.tscn"
const ORMAN := "res://scenes/levels/orman/kara_orman.tscn"
const MAGARA := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const BAYTEREK := "res://scenes/levels/bayterek/bayterek_dallari.tscn"
const TAMU := "res://scenes/levels/tamu/tamu.tscn"

## Ad → bölüm, yer, kamera kayması. Boss kareleri: bölüm, arena, alp'in arenadaki yeri, bekleme, kamera,
## can payı; yedinci değer varsa o kareden sonraki ilk saldırı hazırlığında, alp boss'un önündeyken çekilir
const SHOTS := {
	oba = [OBA, Vector2(900, 288), Vector2(40, -10)],
	tunel = [OBA, Vector2(2300, 640), Vector2(30, -10)],
	kurgan = [KURGAN, Vector2(1500, 320), Vector2(40, -10)],
	yazit = [KURGAN, Vector2(1590, 304), Vector2(0, -10)],
	dizi = [KURGAN, Vector2(1960, 304), Vector2(0, -10)],
	adak = [TAMU, Vector2(390, 1632), Vector2(0, -10)],
	gizli_oda = [OBA, Vector2(2430, 656), Vector2(0, -10)],
	orman = [ORMAN, Vector2(2680, 384), Vector2(40, -10)],
	dag = [MAGARA, Vector2(200, 384), Vector2(40, -10)],
	magara = [MAGARA, Vector2(2180, 624), Vector2(40, -10)],
	sabah = [AK_YAZI, Vector2(3500, 320), Vector2(40, -10)],
	kaz = [BAYTEREK, Vector2(544, 1440), Vector2(30, 0)],
	tamu = [TAMU, Vector2(1330, 480), Vector2(50, -4)],
	otag = [TAMU, "ErlikArena", 200.0, 200, Vector2(40, -20), 0.0],
	tepegoz = [MAGARA, "TepegozArena", 170.0, 230, Vector2(60, -34), 0.0],
	yelbegen = [ORMAN, "YelbegenArena", 170.0, 200, Vector2(70, -14), 0.0],
	yelbegen2 = [ORMAN, "YelbegenArena", 90.0, 1500, Vector2(70, -30), 0.52, 500],
	yelbegen3 = [ORMAN, "YelbegenArena", 90.0, 900, Vector2(70, -30), 0.0, 180],
	tepegoz2 = [MAGARA, "TepegozArena", 170.0, 900, Vector2(70, -50), 0.0, 180],
}


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	await process_frame
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://kareler.json"
	save.delete_save()
	save.load_game()
	game.skip_boss_intros = true
	root.get_node("GraphicsSettings").effects = 2
	AudioServer.set_bus_mute(0, true)
	var args := OS.get_cmdline_user_args()
	for id: String in SHOTS:
		if args.size() > 1 and id not in args.slice(1):
			continue
		seed(11)
		game.new_game()
		game.leave_giris()
		await _take(SHOTS[id], "res://build/grafik/%s/%s.png" % [args[0], id])
	save.delete_save()
	quit()


func _take(shot: Array, path: String) -> void:
	var level: Node = load(shot[0]).instantiate()
	root.add_child(level)
	current_scene = level
	var player: Node = level.player
	await _frames(4)
	level.hud.visible = false
	var is_boss: bool = shot[1] is String
	for enemy in get_nodes_in_group(&"enemies"):
		if not is_boss or enemy.name != &"Boss":
			enemy.queue_free()
	if is_boss:
		var arena: Node = level.get_node(shot[1])
		player.respawn(arena.global_position + Vector2(shot[2], 0))
		player.camera_rest += shot[4]
		player.camera.position = player.camera_rest
		var ready_for := 0
		for i in shot[3]:
			if shot.size() > 6 and i >= shot[6]:
				if i == shot[6]:
					player.global_position.x = arena.boss.global_position.x - 110.0
					player.facing = 1
				ready_for = ready_for + 1 if arena.boss.hitbox.phase == 1 else 0 # Hitbox.Phase.WINDUP; sınıf adı burada yüklenemez
				if ready_for >= 24:
					break
			player.health.current = player.health.max_health
			if i == 90 and shot[5] > 0.0:
				arena.boss.health.take_damage(arena.boss.health.max_health * shot[5])
			await physics_frame
	else:
		player.respawn(shot[1])
		player.facing = 1
		player.camera.position = player.camera_rest + shot[2]
		player.camera.reset_smoothing()
		await _frames(130)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("KARE ", path)
	level.queue_free()
	await _frames(3)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame
