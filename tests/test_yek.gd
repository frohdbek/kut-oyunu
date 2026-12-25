extends "res://tests/dusman.gd"
## Yek testi (OT-101): tavanda bekler, alp'in üstüne düşer (parry edilmez); yerde sıçrar (parry edilir), duvara tutunur;
## sürüde ikisi birden hazırlanmaz; ruh onu tavandan düşürür; tavan yoksa yerde dövüşür.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_yek.gd

const YEK := "res://scenes/enemies/yek/yek.tscn"


func _test() -> void:
	await _on_floor()
	_block(Rect2(-260.0, -190.0, 700.0, 30.0)) # Tavan
	await _above()
	await _ripped()
	await _pack()
	await _on_wall()


func _on_floor() -> void:
	var yek := spawn(YEK, 150.0)
	await frames(10)
	check("tavan yoksa yerde bekliyor", yek.is_on_floor() and not yek.on_ceiling)
	check("alçak duruyor", yek.get_node("CollisionShape2D").shape.size.y <= 20.0)
	yek.target = player
	yek.state_machine.transition_to(&"Chase")
	await until(func() -> bool: return attack_of(yek) == "pounce")
	var wait := 0
	var from: float = yek.global_position.x
	while yek.hitbox.phase == WINDUP:
		wait += 1
		await physics_frame
	check("sıçramadan önce uyarıyor (%d kare)" % wait, wait >= 28 and yek.hitbox.attack.can_be_parried)
	var before: float = player.health.current
	await until(func() -> bool: return player.health.current < before, 40)
	check("sıçrayış yaralıyor (%.0f)" % (before - player.health.current), before - player.health.current > 15.0)
	await until(func() -> bool: return yek.hitbox.phase == IDLE)
	check("boylu boyunca atılıyor (%.0f px)" % absf(yek.global_position.x - from), absf(yek.global_position.x - from) > 60.0)
	yek.queue_free()
	await frames(2)


func _above() -> void:
	place(-160.0)
	var yek := spawn(YEK, 60.0)
	await frames(10)
	check("tavanda asılı bekliyor", yek.on_ceiling and yek.state_machine.current.name == &"Idle" and yek.visual.sprite.animation == &"Cling")
	var y: float = yek.global_position.y
	await frames(40)
	check("yerçekimi onu düşürmüyor", is_equal_approx(yek.global_position.y, y))
	place(-60.0)
	check("alp yaklaşınca tavanda sürünüyor", await until(func() -> bool: return yek.on_ceiling and absf(yek.velocity.x) > 40.0, 60))
	await until(func() -> bool: return attack_of(yek) == "drop")
	check("tepeden düşmeye hazırlanıyor", yek.on_ceiling and absf(yek.global_position.x - player.global_position.x) < 20.0)
	var wait := 0
	while yek.hitbox.phase == WINDUP:
		wait += 1
		await physics_frame
	check("düşmeden önce uzun uyarıyor (%d kare), parry edilmez" % wait, wait >= 40 and not yek.hitbox.attack.can_be_parried)
	var before: float = player.health.current
	await until(func() -> bool: return yek.is_on_floor(), 90)
	check("alp'in üstüne düşüyor (%.0f)" % (before - player.health.current), yek.is_on_floor() and player.health.current < before)
	yek.queue_free()
	await frames(2)
	# Uyarıyı görüp çekilen kurtulur
	place(0.0)
	yek = spawn(YEK, 20.0)
	await until(func() -> bool: return attack_of(yek) == "drop")
	before = player.health.current
	key(KEY_D, true)
	await until(func() -> bool: return yek.is_on_floor(), 120)
	key(KEY_D, false)
	check("yürüyüp çekilen kurtuluyor", player.health.current == before)
	yek.queue_free()
	await frames(2)


func _ripped() -> void:
	place(-200.0)
	var yek := spawn(YEK, 60.0)
	await frames(10)
	yek.rip_kut(2.0)
	check("kutu koparılınca tavandan düşüyor", await until(func() -> bool: return yek.is_on_floor(), 90) and yek.is_ripped)
	check("düşünce sersem (vuruş %.0f)" % hit(yek), yek.state_machine.current.name in [&"Stunned", &"Hurt"])
	hit(yek, 999.0)
	check("ölüyor", yek.is_dead())
	yek.queue_free()
	await frames(2)


func _pack() -> void:
	place(0.0)
	var pack := [spawn(YEK, -120.0), spawn(YEK, 110.0), spawn(YEK, 150.0)]
	var together := 0
	var attacks := 0
	var winding := {}
	for i in 60 * 14:
		await physics_frame
		var ready_ones := pack.filter(func(yek: Node2D) -> bool: return yek.hitbox.phase == WINDUP)
		together += int(ready_ones.size() > 1)
		for yek: Node2D in pack:
			var is_winding: bool = yek.hitbox.phase == WINDUP
			attacks += int(is_winding and not winding.get(yek, false))
			winding[yek] = is_winding
	check("sürü sırayla saldırıyor (%d saldırı, birlikte %d kare)" % [attacks, together], attacks >= 5 and together <= 2)
	for yek: Node2D in pack:
		yek.queue_free()
	await frames(2)


func _on_wall() -> void:
	_block(Rect2(120.0, -100.0, 20.0, 100.0))
	place(100.0)
	var yek := spawn(YEK, 40.0)
	yek.climb_left = 99.0
	await frames(3)
	yek.let_go()
	yek.global_position.y = ARENA.y
	yek.target = player
	yek.facing = 1
	yek.state_machine.transition_to(&"Attack")
	check("duvara varınca tutunuyor", await until(func() -> bool: return yek.state_machine.current.name == &"Wall", 120))
	place(-10.0)
	check("duvardan geri atılıyor", await until(func() -> bool: return attack_of(yek) == "pounce" and yek.facing == -1, 90))


## Alana sağlam bir engel koyar (alanın ortasına göre).
func _block(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = rect.size
	body.position = ARENA + rect.get_center()
	body.add_child(shape)
	level.add_child(body)
