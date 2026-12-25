class_name DomuzArenasi
extends BossArena
## Domuzun yeri: açık bozkır, kapısı görünmez (Boz At sırtını dönmez). Zafer yazısı yoktur: domuz yıkılır, müzik susar,
## hava kararır, korlar sönmez.

signal embers_shown

@export var hush := 1.7 ## Yıkıldıktan bu kadar sonra kamera ona döner, sn
@export var watch := 5.2 ## Korlara bakılan süre, sn


func _on_boss_died(_enemy: Enemy) -> void:
	GameManager.set_flag(_flag())
	_end_fight()
	SaveManager.save_game.call_deferred()
	await get_tree().create_timer(hush, false).timeout
	if not is_inside_tree():
		return
	embers_shown.emit()
	(boss as YabanDomuzu).embers.show_up(watch * 0.8)
	AudioManager.play_at(&"kor_hiss", boss.global_position)
	if not GameManager.skip_boss_intros and not boss.target.is_dead():
		intro = INTRO_SCENE.instantiate()
		add_child(intro)
		intro.focus = Vector2(0, -34)
		intro.play(boss, boss.target, null, "", "", true, watch)
		await intro.finished
	_open_exit()


## Giriş ya da son sahne oynuyor.
func is_blocked() -> bool:
	return is_instance_valid(intro) and intro.is_blocking()


## Alp görünmez kenara dayandı mı?
func is_at_edge(player: Player) -> bool:
	if not is_fighting:
		return false
	var left := global_position.x + bounds.position.x
	return player.is_on_wall() and (player.global_position.x < left + 60.0 or player.global_position.x > left + bounds.size.x - 60.0)
