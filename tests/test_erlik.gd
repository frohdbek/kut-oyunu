extends SceneTree
## Erlik Han testi: otağa girilince savaş başlar; borç ödenmeden kılıç az işler; ruh hanın zincirini çözünce
## Erlik diz çöker ve tam yaralanır; can yarıya inince iki Yek çağırır; yenilince kayda geçer.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_erlik.gd

const TAMU := "res://scenes/levels/tamu/tamu.tscn"

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var game: Node = root.get_node("GameManager")
	var save: Node = root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()
	root.get_node("GameManager").skip_boss_intros = true # Giriş ayrı sınanıyor (test_boss_giris)
	var level: Node = load(TAMU).instantiate()
	root.add_child(level)
	await _frames(10)
	for name in ["Yek1", "Yek2", "Yek3", "Yek4"]:
		level.get_node(name).queue_free()
	var player: CharacterBody2D = level.player
	var arena: Node = level.get_node("ErlikArena")
	var erlik: Node = arena.get_node("Boss")
	var chain: Node = arena.get_node("HanChain")
	_check("savaştan önce zincir çözülmez", not chain.can_be_untied())
	var fires: Array = arena.get_node("Fires").get_children()
	_check("savaştan önce otağın mangalları sönük (OD-16)", fires.size() >= 4 and fires.all(func(fire: Node) -> bool: return not fire.is_lit and fire.glow.lit < 0.01))
	player.health.max_health = 99999.0
	player.health.reset()
	player.respawn(arena.global_position + Vector2(110, 0))
	await _frames(20)
	_check("savaş başlıyor", arena.is_fighting)
	await _frames(90)
	_check("savaşla mangallar sırayla tutuşuyor", fires.all(func(fire: Node) -> bool: return fire.is_lit and fire.glow.lit > 0.9))
	_check("Erlik ayakta, yerde", erlik.is_on_floor() and not erlik.is_collecting())
	_check("Erlik kendi çiziminde (OD-11g)", erlik.visual.sprite.sprite_frames.resource_path.ends_with("erlik_frames.tres") and erlik.visual.scale.y == 1.0)
	var before: float = erlik.health.current
	_hit(erlik, 100.0)
	var loss: float = before - erlik.health.current
	_check("borç ödenmeden kılıç az işliyor (%.0f)" % loss, loss > 0.0 and loss <= 30.0)
	await _frames(60)
	_check("hanın zinciri çözülebilir", chain.can_be_untied())
	chain.untie()
	await _frames(5)
	_check("Erlik borcunu almaya diz çöküyor", erlik.is_collecting())
	_check("zincir yeniden bağlanana dek çözülmez", not chain.can_be_untied())
	before = erlik.health.current
	_hit(erlik, 100.0)
	_check("diz çökmüşken tam yaralanıyor (%.0f)" % (before - erlik.health.current), before - erlik.health.current >= 100.0)
	erlik.health.take_damage(erlik.health.current - erlik.health.max_health * 0.45)
	await _frames(5)
	_check("faz 2", erlik.phase == 2)
	var yeks := level.get_tree().get_nodes_in_group(&"enemies").filter(func(n: Node) -> bool: return String(n.name).begins_with("ErlikYek"))
	_check("iki Yek çağırıyor (%d)" % yeks.size(), yeks.size() == 2)
	erlik.die()
	await _frames(200)
	_check("yenilince kayda geçiyor", game.has_flag(TAMU + ":erlik_han"))
	_check("savaş bitiyor", not arena.is_fighting)
	level.queue_free()
	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _hit(target: Node, damage: float) -> void:
	var hit := HitInfo.new()
	hit.attack = load("res://data/attacks/sword_heavy.tres")
	hit.damage = damage
	hit.direction = 1
	target.hurtbox.receive(hit)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
