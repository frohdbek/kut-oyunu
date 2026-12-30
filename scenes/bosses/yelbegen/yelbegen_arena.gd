class_name YelbegenArena
extends BossArena
## Yelbegen'in açıklığı. İlk gelişte önünde Ulu Arçura bekler (OT-140); kendi girişi ve can barı vardır. Canı azalınca orman
## susar, derinde yedi çift göz açılır: Yelbegen karanlıktan uzanır, onu ağaçların ardına çeker ve yer (OT-207). Sessizlik.
## Sonra sağdan, çamları devirerek koşup gelir, kükrer, adı yazılır. Ulu Arçura bir kez yenilir; sonra Yelbegen arenasında
## uyur, ölen oyuncu doğrudan onunla karşılaşır.

@export var herald: UluArcura ## Yelbegen'den önce dövüşülen iye
@export_range(0.0, 1.0) var herald_ratio := 0.3 ## Canı bu orana inince Yelbegen gelir

@export var herald_runes: Texture2D
@export var herald_epithet := ""

@export_group("Geliş")
@export var hush_time := 1.5 ## Orman susar, sn
@export var eye_time := 0.3 ## Bir çift gözden öbürüne, sn
@export var stare_time := 0.9
@export var drag_time := 0.85
@export var feast_time := 2.7
@export var silence_time := 1.5
@export var rush_time := 1.35 ## Ağaçların arasından açıklığa, sn
@export var rush_from := 90.0 ## Koşunun başladığı yer, arenanın sağ kenarından öteye, px

const GRIP := Vector2(-6, -70) ## Dişlerin geçtiği yer, Ulu Arçura'nın ayağına göre
const LIGHT := preload("res://assets/sprites/light.png")
const HEART := Vector2(4, 4) ## Göğsündeki kor, dişlerin yerine göre

var _is_coming := false
var _attempt := 0 ## Yarım kalan savaşın bekleyen sahnesi yeni savaşta uyanmasın
var _skip: SceneSkip
var _deep: DerinKaralti
var _body: AnimatedSprite2D ## Karanlığa çekilen gövde; dişlerin arasında çırpınır
var _ember: FlickerLight ## Göğsündeki kor; karanlıkta en son o görünür
var _herald_music: AudioStream ## Ulu Arçura'nın müzik yuvası; boşsa savaşı müziksizdir


func _ready() -> void:
	super()
	if herald == null:
		return
	if is_defeated():
		GameManager.set_flag(herald.defeat_flag()) # Eski kayıt: ödülleri yerinde kalsın
		herald.reset()
		return
	herald.keep(self, herald_ratio)
	_herald_music = BossMusic.find("ulu_arcura_1")
	_hide_boss.call_deferred()


func has_herald() -> bool:
	return herald != null and not GameManager.has_flag(herald.defeat_flag())


func reset() -> void:
	super()
	_is_coming = false
	for prop: Node in [_deep, _body, _ember, _skip]:
		if is_instance_valid(prop):
			prop.queue_free()
	if boss != null and is_instance_valid(boss):
		boss.z_index = 0
	if has_herald():
		_hide_boss.call_deferred()


## Kapı kapandı. Ulu Arçura yaşıyorsa önce onun savaşı.
func _begin(player: Player) -> void:
	_attempt += 1
	var mine := _attempt
	if not has_herald():
		await super(player)
		return
	await _greet_herald(player)
	if not _is_on(mine):
		return
	_hud().show_boss(herald.stats.display_name, herald.health)
	herald.wake()
	if herald.state_machine.current.name == &"Rise": # Girişte doğrulmuştu, yeniden çömelmez
		herald.state_machine.transition_to(&"Chase")
	await herald.yielded
	if not _is_on(mine):
		return
	await _arrive(player)
	if not _is_on(mine):
		return
	if is_instance_valid(intro) and GameManager.has_flag(intro_flag()):
		intro.skip()
	_roar()
	await super(player)
	if _is_on(mine) and is_instance_valid(boss):
		boss.state_machine.transition_to(&"Chase")


func _is_on(attempt: int) -> bool:
	return is_inside_tree() and is_fighting and attempt == _attempt


## Ulu Arçura'nın kendi girişi: köklerinin arasından doğrulur, adı yazılır. Sonraki gelişlerde kısa ad bandı.
func _greet_herald(player: Player) -> void:
	if _herald_music != null:
		AudioManager.play_music(_herald_music)
	if GameManager.skip_boss_intros:
		return
	var flag := "giris:%s" % herald.defeat_flag()
	var is_first := not GameManager.has_flag(flag)
	GameManager.set_flag(flag)
	intro = _new_intro()
	add_child(intro)
	intro.focus = Vector2(-24, -72)
	intro.play(herald, player, herald_runes, herald.stats.display_name, herald_epithet, is_first, intro_time)
	if not is_first:
		return
	player.shelter(intro_time + 0.4)
	herald.set_physics_process(false)
	herald.facing = 1 if player.global_position.x > herald.global_position.x else -1
	herald.visual.set_facing(herald.facing)
	herald.visual.play(&"Rise")
	AudioManager.play_at(&"root_grow", herald.global_position)
	GameFeel.spawn_dust(self, herald.global_position, 1.6)
	GameFeel.shake(2.5)
	get_tree().create_timer(1.1, false).timeout.connect(func() -> void:
		if is_fighting and is_instance_valid(intro) and intro.is_blocking():
			AudioManager.play_at(&"arcura_alert", herald.global_position)
			_shed_leaves(herald.global_position + Vector2(0, -60), 14)
			GameFeel.shake(3.5))
	await intro.finished
	herald.set_physics_process(true)


## Gözler, boyunlar, şölen, sessizlik, koşu. Basılı tutunca geçilir; sonunda dev açıklıkta, alp'in karşısındadır.
func _arrive(player: Player) -> void:
	_is_coming = true
	AudioManager.stop_music()
	for flying: Node in get_tree().get_nodes_in_group(&"projectiles"):
		flying.queue_free()
	_hud().hide_boss()
	var right := clamp_x(INF, 0.0)
	var goal := Vector2(clampf(player.global_position.x + 170.0, right - 250.0, right - 120.0), global_position.y)
	if GameManager.skip_boss_intros:
		_cast_out()
		_show_boss(goal)
		_is_coming = false
		return
	var total := 2.0 + hush_time + eye_time * 7.0 + stare_time + drag_time + feast_time + silence_time + rush_time + 6.0
	player.shelter(total)
	herald.face_down()
	var place := Vector2(clamp_x(herald.global_position.x + 34.0, 170.0), global_position.y)
	intro = _new_intro()
	add_child(intro)
	intro.focus = Vector2(-20, -92)
	intro.holds = true
	intro.play(_mark(place), player, null, "", "", true, total)
	_skip = SceneSkip.attach(self)
	_deep = DerinKaralti.new()
	add_child(_deep)
	_deep.global_position = place
	_deep.prey = herald.global_position + GRIP - place
	await _hush(place)
	if _is_coming:
		await _grab(place)
	if _is_coming:
		await _feast(place)
	if _is_coming:
		await _rush(player, goal)
	if not _is_coming:
		return
	_is_coming = false
	if _skip.is_skipped:
		player.end_shelter()
	_skip.done()


## Kuşlar kalkar, sonra bütün sesler kesilir. Karanlıkta gözler bir bir açılır.
func _hush(place: Vector2) -> void:
	AudioManager.play_at(&"birds_flush", place + Vector2(60, -120))
	AudioManager.duck(-60.0, hush_time + eye_time * 7.0 + stare_time + drag_time + feast_time + silence_time + 1.5)
	_grow(&"shroud", 1.0, hush_time)
	await _skip.wait(hush_time)
	if not _is_coming: return
	AudioManager.play_at(&"derin_soluk", place + Vector2(0, -120))
	_grow(&"rise", 1.0, eye_time * 6.0)
	_grow(&"opened", 7.0, eye_time * 7.0)
	await _skip.wait(eye_time * 7.0)
	if not _is_coming: return
	# Ulu Arçura arkasındakini sezer: döner, geri çekilemez
	herald.facing = 1
	herald.visual.set_facing(1)
	herald.visual.play(&"Dread")
	AudioManager.play_at(&"arcura_windup", herald.global_position)
	await _skip.wait(stare_time)


## Üç ağız açılıp uzanır, dişler geçer, gövdeyi çamların ardına çeker.
func _grab(place: Vector2) -> void:
	_deep.is_near = true
	AudioManager.play_at(&"yelbegen_windup", place)
	_grow(&"reach", 1.0, 0.34, Tween.EASE_IN)
	await _skip.wait(0.34)
	if not _is_coming: return
	_deep.is_shut = true
	AudioManager.play_at(&"yelbegen_bite", herald.global_position)
	AudioManager.play_at(&"arcura_death", herald.global_position)
	GameFeel.moment(7.0)
	_shed_leaves(herald.global_position + Vector2(0, -40), 24)
	_take_body()
	var from := _body.global_position
	var grip := _deep.prey
	var jolt := create_tween()
	for i in 6: # Tutunur, çekiştirilir
		jolt.tween_property(_body, "global_position", from + Vector2(5 if i % 2 == 0 else -2, -4 if i % 2 == 0 else 0), 0.075)
		jolt.parallel().tween_property(_deep, "prey", grip + Vector2(5 if i % 2 == 0 else -2, -4 if i % 2 == 0 else 0), 0.075)
	jolt.set_parallel()
	await _skip.wait(0.5)
	jolt.kill()
	if not _is_coming: return
	AudioManager.play_at(&"surukle", from)
	GameFeel.shake(4.0)
	var pull := func(t: float) -> void:
		if not is_instance_valid(_body) or not is_instance_valid(_deep): return
		_body.global_position = from.lerp(place + Vector2(8, -64), t) + Vector2(0, -26.0 * sin(t * PI))
		_body.rotation = 0.5 * t
		_body.scale = Vector2.ONE * lerpf(1.0, 0.72, t)
		_body.modulate = Color.WHITE.lerp(Color(0.05, 0.07, 0.09), smoothstep(0.15, 0.85, t))
		_ember.global_position = _body.global_position + (HEART * _body.scale).rotated(_body.rotation)
		_deep.prey = grip + (_body.global_position - from)
		if t > 0.42: # Çamların ardına geçti
			_body.z_index = -4
			_deep.front_z = -4
	create_tween().tween_method(pull, 0.0, 1.0, drag_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	for i in 3:
		GameFeel.spawn_dust(self, Vector2(from.x + i * 14.0, global_position.y), 1.3)
		await _skip.wait(drag_time / 3.0)
		if not _is_coming: return


## Kan görünmez: yalnızca inip kalkan başlar, sallanan çamlar, dökülen yapraklar ve ses.
func _feast(place: Vector2) -> void:
	if is_instance_valid(_body):
		create_tween().tween_property(_body, "modulate:a", 0.0, 0.25)
	if is_instance_valid(_ember): # Kor karanlıkta bir an daha yanar, bir ısırıkta söner
		create_tween().tween_property(_ember, "lit", 0.0, 0.12).set_delay(0.75)
	_cast_out()
	_grow(&"reach", 0.0, 0.3)
	_grow(&"feast", 1.0, 0.4)
	AudioManager.play_at(&"orman_yer", place)
	var bites := 6
	for i in bites:
		for tree: FallingTree in _near_trees(place.x, 190.0):
			tree.sway([-1, 1][i % 2] * randf_range(1.0, 2.2), feast_time / bites)
		_shed_leaves(place + Vector2([-50, 40, 0][i % 3], -120), 8)
		GameFeel.shake(2.2 if i % 2 == 0 else 1.2)
		await _skip.wait(feast_time / bites)
		if not _is_coming: return
	# Başlar kalkar, hepsi birden alp'e bakar, gözler birlikte kapanır
	_grow(&"feast", 0.0, 0.3)
	await _skip.wait(1.0)
	if not _is_coming: return
	_grow(&"lids", 1.0, 0.12)
	_grow(&"rise", 0.0, 0.8)
	await _skip.wait(silence_time)


## Adımlar yaklaşır; kaya ağzının ardından, çamların arasından öne koşar, geçtiği çamlar devrilir.
func _rush(player: Player, goal: Vector2) -> void:
	var edge := Vector2(clamp_x(INF, 0.0) + rush_from, global_position.y)
	if is_instance_valid(intro):
		intro.look_to(Vector2(goal.x + 10.0, global_position.y - 92.0), 1.0)
	for i in 4:
		AudioManager.play_at(&"dev_adim", edge + Vector2(200.0 - i * 60.0, 0))
		GameFeel.shake(1.2 + i * 0.9)
		await _skip.wait(0.36 - i * 0.03)
		if not _is_coming: return
	_grow(&"shroud", 0.0, rush_time)
	_show_boss(edge)
	boss.is_intangible = true
	boss.set_physics_process(false)
	boss.facing = -1
	boss.visual.set_facing(-1)
	boss.visual.play(&"charge_active")
	boss.z_index = -4
	var felled: Array[FallingTree] = []
	var run := func(t: float) -> void:
		if not _is_coming: return
		var near := smoothstep(0.1, 0.62, t)
		boss.global_position = Vector2(lerpf(edge.x, goal.x, t), goal.y - 9.0 * (1.0 - near))
		boss.visual.size_scale = lerpf(0.72, 1.0, near)
		boss.visual.modulate = Color(0.1, 0.13, 0.17).lerp(Color.WHITE, near)
		boss.z_index = -4 if t < 0.5 else 0
		for tree: FallingTree in _near_trees(boss.global_position.x - 80.0, 40.0):
			if tree not in felled and tree.global_position.x > goal.x - 40.0:
				felled.append(tree)
				tree.fall(-1 if tree.global_position.x > goal.x + 60.0 else 1)
				_shed_leaves(tree.global_position + Vector2(0, -110), 18)
		if absf(player.global_position.x - boss.global_position.x) < 70.0 and not player.is_flung:
			player.fling(Vector2(-230.0, -170.0), 0.6)
	create_tween().tween_method(run, 0.0, 1.0, rush_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	for i in 4:
		AudioManager.play_at(&"dev_adim", boss.global_position)
		GameFeel.shake(4.5)
		GameFeel.spawn_dust(self, boss.global_position + Vector2(30, 0), 1.4)
		await _skip.wait(rush_time / 4.0)
		if not _is_coming: return
	if _skip.is_skipped:
		run.call(1.0)
		for tree: FallingTree in _near_trees(edge.x, edge.x - goal.x + 40.0):
			tree.fall(-1)
	_deep.queue_free()
	boss.global_position = goal
	boss.visual.size_scale = 1.0
	boss.visual.modulate = Color.WHITE
	boss.z_index = 0
	AudioManager.play_at(&"yelbegen_pound", goal)
	GameFeel.slam(self, goal, 7.0)
	for i in 3:
		GameFeel.spawn_dust(self, goal + Vector2(-30.0 - i * 22.0, 0), 2.0)
	boss.is_intangible = false


## Kükreyen dev; adı bu sırada yazılır.
func _roar() -> void:
	if GameManager.skip_boss_intros:
		return
	boss.visual.play(&"PhaseShift")
	boss.visual.sprite.frame = 10
	AudioManager.play_at(&"yelbegen_roar", boss.global_position)
	GameFeel.shake(6.0)
	GameFeel.rumble(Vector2(0.7, 1.0), 0.9)
	_shed_leaves(boss.global_position + Vector2(-40, -100), 20)


## Ulu Arçura yenilmiş sayılır: Kut'u ve ödülleri oyuncunundur.
func _cast_out() -> void:
	GameManager.set_flag(herald.defeat_flag())
	herald.died.emit(herald)
	herald.reset()


## Gövdenin o andaki görüntüsü; asıl düşman gizlenir.
func _take_body() -> void:
	var sheet := herald.visual.sprite as AnimatedSprite2D
	_body = AnimatedSprite2D.new()
	_body.sprite_frames = sheet.sprite_frames
	_body.centered = false
	_body.offset = sheet.offset - GRIP
	_body.material = sheet.material
	_body.z_index = 1
	add_child(_body)
	_body.global_position = herald.global_position + GRIP
	_body.play(&"Caught")
	_ember = FlickerLight.new()
	_ember.texture = LIGHT
	_ember.scale = Vector2.ONE * 0.38
	_ember.material = CanvasItemMaterial.new()
	(_ember.material as CanvasItemMaterial).blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_ember.modulate = Color(1.0, 0.36, 0.08, 0.32)
	_ember.energy = 0.45
	_ember.z_index = 1
	add_child(_ember)
	_ember.global_position = _body.global_position + HEART
	herald.hide()


func _near_trees(x: float, reach: float) -> Array[FallingTree]:
	var found: Array[FallingTree] = []
	for tree: FallingTree in get_tree().get_nodes_in_group(&"falling_trees"):
		if absf(tree.global_position.x - x) <= reach:
			found.append(tree)
	return found


func _grow(value: StringName, to: float, time: float, ease := Tween.EASE_IN_OUT) -> void:
	_deep.create_tween().tween_property(_deep, NodePath(value), to, time).set_ease(ease).set_trans(Tween.TRANS_SINE)


func _shed_leaves(at: Vector2, amount: int) -> void:
	var field := GameFeel.debris(self)
	if field != null:
		for side: int in [-1, 1]:
			field.spray(at + Vector2(0, -50), side, [Color(0.34, 0.5, 0.2), Color(0.42, 0.31, 0.22)][int(side > 0)], amount / 2, 1.0)


func _mark(at: Vector2) -> Node2D:
	var mark := Node2D.new()
	add_child(mark)
	mark.global_position = at
	get_tree().create_timer(24.0).timeout.connect(mark.queue_free)
	return mark


func _hide_boss() -> void:
	if is_instance_valid(boss) and has_herald():
		boss.hide()
		boss.process_mode = Node.PROCESS_MODE_DISABLED


func _show_boss(at: Vector2) -> void:
	boss.process_mode = Node.PROCESS_MODE_INHERIT
	boss.global_position = at
	boss.is_intangible = false
	boss.set_physics_process(true)
	boss.show()
