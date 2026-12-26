class_name YelbegenArena
extends BossArena
## Yelbegen'in açıklığı. İlk gelişte önünde Ulu Arçura bekler (OT-140): canı azalınca yer sarsılır, Yelbegen
## tepesine iner, onu topuzuyla ormana savurur ve asıl savaş başlar. Ulu Arçura bir kez yenilir; sonra Yelbegen
## arenasında uyur, ölen oyuncu doğrudan onunla karşılaşır.

@export var herald: UluArcura ## Yelbegen'den önce dövüşülen iye
@export_range(0.0, 1.0) var herald_ratio := 0.3 ## Canı bu orana inince Yelbegen gelir

@export_group("İniş")
@export var omen := 2.3 ## İlk sarsıntı ile inişin arası, sn
@export var drop_height := 460.0
@export var drop_time := 0.36
@export var pin_time := 1.25 ## Ulu Arçura'nın üstünde durduğu süre
@export var flight := Vector2(180, -34) ## Savrulan gövdenin uçtuğu yer ve yayın doruğu, px
@export var flight_time := 1.05

var _is_landing := false
var _attempt := 0 ## Yarım kalan savaşın bekleyen sahnesi yeni savaşta uyanmasın
var _shadow: Polygon2D
var _flying: Sprite2D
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
	_is_landing = false
	for prop: Node in [_shadow, _flying]:
		if is_instance_valid(prop):
			prop.queue_free()
	if has_herald():
		_hide_boss.call_deferred()


## Kapı kapandı. Ulu Arçura yaşıyorsa önce onun savaşı.
func _begin(player: Player) -> void:
	var came_down := false
	_attempt += 1
	var mine := _attempt
	if has_herald():
		_hud().show_boss(herald.stats.display_name, herald.health)
		herald.wake()
		if _herald_music != null:
			AudioManager.play_music(_herald_music)
		await herald.yielded
		if not is_inside_tree() or not is_fighting or mine != _attempt:
			return
		await _descend(player)
		if not is_inside_tree() or not is_fighting:
			return
		came_down = true
		boss.is_intangible = false
		boss.set_physics_process(true)
		AudioManager.play_at(&"yelbegen_roar", boss.global_position)
		GameFeel.shake(5.0)
	await super(player)
	if came_down and is_fighting and is_instance_valid(boss):
		boss.state_machine.transition_to(&"Chase")


func _descend(player: Player) -> void:
	_is_landing = true
	AudioManager.stop_music() # Yelbegen'in gelişi sessizlikte duyulur
	for flying: Node in get_tree().get_nodes_in_group(&"projectiles"):
		flying.queue_free()
	_hud().hide_boss()
	var side := 1 if herald.global_position.x >= player.global_position.x else -1
	var at := Vector2(clamp_x(herald.global_position.x, 90.0), global_position.y)
	var total := omen + drop_time + pin_time + flight_time + 1.0
	player.shelter(total + 0.4)
	if GameManager.skip_boss_intros:
		_cast_out()
		_show_boss(at)
		return
	herald.face_down()
	intro = _new_intro()
	add_child(intro)
	intro.focus = Vector2(side * 24.0, -78)
	intro.holds = true
	intro.play(_mark(at), player, null, "", "", true, total)
	# Yaklaşan ağırlık: her sarsıntı bir öncekinden sert, gölge büyür
	_shadow = Polygon2D.new()
	var rim := PackedVector2Array()
	for i in 20:
		rim.append(Vector2(cos(i * TAU / 20.0) * 62.0, sin(i * TAU / 20.0) * 5.0))
	_shadow.polygon = rim
	_shadow.color = Color(0.0, 0.0, 0.02, 0.0)
	_shadow.z_index = 1
	add_child(_shadow)
	_shadow.global_position = at
	for i in 3:
		await _wait(omen / 3.0 - (0.0 if i < 2 else 0.1))
		if not _is_landing: return
		AudioManager.play_at(&"yelbegen_kneel", at + Vector2(-side * 200.0, 0))
		GameFeel.shake(2.5 + i * 2.0)
		GameFeel.spawn_dust(self, at + Vector2(side * (30.0 - i * 40.0), 0), 0.5 + i * 0.3)
		if i == 0:
			AudioManager.play_at(&"birds_flush", at)
			var grow := create_tween().set_parallel()
			_shadow.scale = Vector2(0.25, 0.6)
			grow.tween_property(_shadow, "scale", Vector2.ONE, omen * 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			grow.tween_property(_shadow, "color:a", 0.62, omen * 0.75)
	# Tepesine iner
	_show_boss(at - Vector2(0, drop_height))
	boss.is_intangible = true
	boss.set_physics_process(false)
	boss.facing = side
	boss.visual.set_facing(side)
	boss.visual.play(&"crush_windup")
	AudioManager.play_at(&"yelbegen_windup", at)
	var drop := create_tween()
	drop.tween_property(boss, "global_position:y", at.y, drop_time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await drop.finished
	if not _is_landing: return
	_shadow.queue_free()
	boss.visual.play(&"crush_recovery")
	herald.visual.play(&"Dead")
	herald.visual.sprite.frame = herald.visual.sprite.sprite_frames.get_frame_count(&"Dead") / 2 # Ayağa kalkmadan ezilir
	herald.global_position = at + Vector2(side * 34.0, 0)
	GameFeel.moment(9.0)
	GameFeel.slam(self, at, 9.0)
	GameFeel.spawn_dust(self, at + Vector2(-46, 0), 2.4)
	GameFeel.spawn_dust(self, at + Vector2(46, 0), 2.4)
	AudioManager.play_at(&"yelbegen_pound", at)
	AudioManager.play_at(&"arcura_death", at)
	_shed_leaves(at, 22)
	if absf(player.global_position.x - at.x) < 150.0:
		player.fling(Vector2(-side * 210.0, -170.0), 0.7)
	await _wait(pin_time * 0.55)
	if not _is_landing: return
	# Topuzunu geri alır, gövdeyi ormanın içine savurur
	boss.visual.play(&"sweep_windup")
	AudioManager.play_at(&"yelbegen_windup", at)
	await _wait(pin_time * 0.45)
	if not _is_landing: return
	boss.visual.play(&"sweep_active")
	AudioManager.play_at(&"yelbegen_pound", at)
	GameFeel.moment(7.0)
	_shed_leaves(at + Vector2(side * 30.0, -30), 16)
	_throw_away(side)
	_cast_out()
	await _wait(0.45)
	if not _is_landing: return
	boss.visual.play(&"sweep_recovery")
	await _wait(flight_time - 0.45)
	if not _is_landing: return
	AudioManager.play_at(&"log_fall", at + Vector2(side * 260.0, 0))
	AudioManager.play_at(&"birds_flush", at + Vector2(side * 260.0, 0))
	GameFeel.shake(3.0)
	await _wait(0.45)
	if not _is_landing: return
	boss.facing = -side
	boss.visual.set_facing(-side)
	boss.visual.play(&"Chase")
	await _wait(0.45)
	if is_instance_valid(intro):
		intro.skip()
	_is_landing = false


## Ulu Arçura yenilmiş sayılır: Kut'u ve ödülleri oyuncunundur.
func _cast_out() -> void:
	GameManager.set_flag(herald.defeat_flag())
	herald.died.emit(herald)
	herald.reset()


## Gövde ormanın derinine uçar: küçülür, döner, kararır, ağaçların ardında kaybolur.
func _throw_away(side: int) -> void:
	var sheet := herald.visual.sprite
	_flying = Sprite2D.new()
	_flying.texture = sheet.sprite_frames.get_frame_texture(sheet.animation, sheet.frame)
	_flying.scale = Vector2(herald.facing, 1)
	_flying.z_index = 2
	add_child(_flying)
	var from := herald.global_position + Vector2(0, -70)
	_flying.global_position = from
	var body := _flying
	var tween := create_tween().set_parallel()
	tween.tween_method(func(t: float) -> void:
		if is_instance_valid(body):
			body.global_position = from + Vector2(side * flight.x * t, flight.y * sin(t * PI) + 26.0 * t)
			if t > 0.4:
				body.z_index = -7, 0.0, 1.0, flight_time)
	tween.tween_property(body, "rotation", side * TAU * 1.15, flight_time)
	tween.tween_property(body, "scale", Vector2(herald.facing, 1) * 0.3, flight_time).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(body, "modulate", Color(0.3, 0.38, 0.42), flight_time).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(func() -> void:
		if is_instance_valid(body):
			GameFeel.spawn_dust(self, body.global_position + Vector2(0, 24), 1.2)
			_shed_leaves(body.global_position + Vector2(0, 40), 10)
			body.queue_free())


func _shed_leaves(at: Vector2, amount: int) -> void:
	var field := GameFeel.debris(self)
	if field != null:
		for side: int in [-1, 1]:
			field.spray(at + Vector2(0, -50), side, Color(0.62, 0.16, 0.08), amount / 2, 1.0)


func _mark(at: Vector2) -> Node2D:
	var mark := Node2D.new()
	add_child(mark)
	mark.global_position = at
	get_tree().create_timer(12.0).timeout.connect(mark.queue_free)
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


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
