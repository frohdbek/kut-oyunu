class_name KinsizKilic
extends Node2D
## Tepegöz'ün ölümünü getiren kınsız kılıç (Dede Korkut), arenanın ortasında kayaya gömülü (OT-144). Peri anası onu üç bağla
## duvara bağlamış. Her bağ devin bir formunda gevşer; ruh çözdükçe kılıç kayadan biraz daha çıkar, ışığı devi sersemletir.
## Üçüncüsü çözülünce ara sahne: kılıç kayadan sıyrılır, ruha uçar, kuta geçer (`GameManager.SPIRIT_BLADE`). Başı ruh keser;
## o sırada beden vurulmaz, Tin azalmaz, ruh geri dönmez (`PlayerSpirit.is_kept`).

enum Mode { BOUND, FREEING, CARRIED, SEVERING, GONE }

const INTRO_SCENE := "res://scenes/ui/boss_intro.tscn" ## O an yüklenir (BossArena._new_intro)
const GUARD_HEIGHT := 24.0 ## Bağsızken balçağın yarıktan yüksekliği, px
const PULL := 7.0 ## Her bağda kılıcın çıktığı pay, px (duvardaki_kilic.gd `SHOWN`)

@export var behead_range := 96.0 ## Ruh, dev bu kadar yakınken başını keser, px
@export var tremble_time := 1.1 ## Son bağ çözülünce kayanın sarsılması, sn
@export var rise_time := 0.7 ## Kayadan sıyrılıp havada durması, sn
@export var flight_time := 0.5 ## Ruha uçuşu, sn
@export var merge_time := 1.3 ## Ruhun kılıcı kaldırıp beklemesi, sn
@export var raise_time := 0.55 ## Baş kesilmeden önce kılıcın kalkması, sn
@export var light_color := Color(0.62, 0.9, 1.0)

var mode := Mode.BOUND
var loosened := 0 ## Çözülen bağ

var _player: Player
var _form := 0
var _attempt := 0 ## Savaş yeniden kurulunca yarım kalan sahne sürmez
var _flying: AnimatedSprite2D
var _intro: BossIntro
var _glint := 0.0

@onready var blade: AnimatedSprite2D = $Blade
@onready var light: FlickerLight = $Glow
@onready var prompt: Label = $Prompt
@onready var knots: Array[SwordKnot] = [$Knot1, $Knot2, $Knot3]


func _ready() -> void:
	restore()


func _physics_process(delta: float) -> void:
	if GameFeel.is_frozen():
		return
	var wanted := 0.1 + loosened * 0.14 if mode == Mode.BOUND else 0.55 if mode == Mode.FREEING else 0.0
	_glint = move_toward(_glint, 0.0, delta * 1.2)
	light.lit = move_toward(light.lit, wanted + _glint, delta * 2.5)
	prompt.hide()
	if mode == Mode.CARRIED:
		_show_prompt()


## Devin formu: 1 gözü açık, 2 kör, 3 diz çökmüş. O forma kadarki bağlar gevşer.
func open_for(form: int) -> void:
	_form = form
	for knot in knots:
		knot.is_ready = mode == Mode.BOUND and not knot.is_untied and knot.form <= form


## Çözülebilir bir bağ var mı?
func has_ready_knot() -> bool:
	return knots.any(func(knot: SwordKnot) -> bool: return knot.can_be_untied())


func restore() -> void:
	_attempt += 1
	mode = Mode.BOUND
	loosened = 0
	_form = 0
	if is_instance_valid(_player):
		_player.spirit.carries_blade = false
		_player.spirit.pose = Spirit.Pose.NONE
		_keep_player(false)
	_player = null
	if is_instance_valid(_flying):
		_flying.queue_free()
	if is_instance_valid(_intro):
		_intro.skip()
	for knot in knots:
		knot.restore()
		knot.show()
	blade.play(&"Duvar0")


## Başı kesildi (ya da kayıtta yenik): kayada yalnızca boş yarık kalır.
func leave_empty() -> void:
	_attempt += 1
	mode = Mode.GONE
	for knot in knots:
		knot.is_untied = true
		knot.is_ready = false
	blade.play(&"Bos")


## Bir bağ çözüldü.
func loosen() -> void:
	loosened += 1
	_glint = 0.7
	blade.play(StringName("Duvar%d" % loosened))
	GameFeel.burst(get_parent(), global_position + Vector2(0, -GUARD_HEIGHT), light_color)
	_crumble(6 + loosened * 4)
	GameFeel.hit_stop(5)
	GameFeel.shake(3.0 + loosened)
	AudioManager.play_at(&"sword_loosen", global_position)
	if loosened < knots.size():
		var giant := _giant()
		if giant != null:
			giant.dazzle()
		var arena := get_parent() as TepegozArena
		if arena != null:
			arena.hint(&"loose_1" if loosened == 1 else &"loose_2")
		return
	mode = Mode.FREEING
	_free_blade()


## Üçüncü bağ: kaya çatlar, kılıç sıyrılır, ruha uçup kuta geçer.
func _free_blade() -> void:
	_player = get_tree().get_first_node_in_group(&"player") as Player
	_attempt += 1
	var mine := _attempt
	_keep_player(true)
	_player.spirit.pose = Spirit.Pose.STILL
	if GameManager.skip_boss_intros:
		blade.play(&"Bos")
		_take()
		return
	var total := tremble_time + rise_time + flight_time + merge_time
	_intro = (load(INTRO_SCENE) as PackedScene).instantiate()
	get_parent().add_child(_intro)
	_intro.focus = Vector2(0, -20)
	_intro.holds = true
	_intro.play(self, _player, null, "", "", true, total)
	AudioManager.play_at(&"sword_wake", global_position)
	for i in 4:
		_crumble(5 + i * 3)
		GameFeel.shake(1.5 + i)
		await _wait(tremble_time / 4.0)
		if mine != _attempt: return
	# Sıyrılır: kayada boş yarık kalır, kılıç kendi ışığıyla havada durur
	blade.play(&"Bos")
	_crumble(26)
	GameFeel.moment(7.0)
	AudioManager.play_at(&"sword_free", global_position)
	_flying = AnimatedSprite2D.new()
	_flying.sprite_frames = blade.sprite_frames
	_flying.centered = false
	_flying.offset = Vector2(-56, -88 + 30) # Dönüş ortasından
	_flying.z_index = 11
	_flying.play(&"Cikan")
	get_parent().add_child(_flying)
	_flying.global_position = global_position + Vector2(0, -30)
	var rise := create_tween()
	rise.tween_property(_flying, "global_position:y", global_position.y - 58.0, rise_time * 0.7) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _wait(rise_time)
	if mine != _attempt: return
	# Ruha uçar; yaklaştıkça demiri erir, kut kalır
	AudioManager.play_at(&"swing_heavy", _flying.global_position)
	var spirit := _player.spirit
	var from := _flying.global_position
	var turn := signf(spirit.global_position.x - from.x)
	var flight := create_tween()
	flight.tween_method(func(t: float) -> void:
			if not is_instance_valid(_flying): return
			var bow := Vector2(0, -34.0 * sin(t * PI))
			_flying.global_position = from.lerp(spirit.global_position, t) + bow
			_flying.rotation = turn * t * TAU
			_flying.scale = Vector2.ONE * lerpf(1.0, 0.6, t)
			_flying.modulate = Color.WHITE.lerp(Color(1.4, 2.2, 3.0, 0.8), t)
			, 0.0, 1.0, flight_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _wait(flight_time)
	if mine != _attempt: return
	_flying.queue_free()
	_take()
	spirit.pose = Spirit.Pose.RAISED
	GameFeel.moment(6.0)
	AudioManager.play_at(&"sword_kut", spirit.global_position)
	GameFeel.burst(get_parent(), spirit.global_position + Vector2(0, -10), light_color)
	await _wait(merge_time)
	if mine != _attempt: return
	spirit.pose = Spirit.Pose.NONE


## Kılıç artık ruhun.
func _take() -> void:
	mode = Mode.CARRIED
	_player.spirit.carries_blade = true
	_player.spirit.pose = Spirit.Pose.NONE


## Ruh diz çökmüş devin yanındaysa başını keser.
func try_behead(spirit: Spirit) -> bool:
	var boss := _giant()
	if mode == Mode.SEVERING:
		return true
	if mode != Mode.CARRIED or spirit.pose != Spirit.Pose.NONE or boss == null or not boss.can_be_beheaded():
		return false
	if boss.eye.global_position.distance_to(spirit.global_position) > behead_range:
		return false
	mode = Mode.SEVERING
	_sever(spirit, boss)
	return true


## Ruh boynun önüne süzülür, kılıcı kaldırır, bir an durur, bir boydan öbürüne biçer.
func _sever(spirit: Spirit, boss: Tepegoz) -> void:
	_attempt += 1
	var mine := _attempt
	var neck := boss.eye.global_position + Vector2(-boss.facing * 16.0, -6.0)
	var side := 1 if spirit.global_position.x >= neck.x else -1
	spirit.pose = Spirit.Pose.RAISED
	spirit.face(-side)
	_open_last_scene(neck)
	var glide := create_tween()
	glide.tween_property(spirit, "global_position", neck + Vector2(side * 40.0, -20.0), 0.3) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	AudioManager.play_at(&"sword_wake", neck)
	await _wait(raise_time)
	if mine != _attempt: return
	spirit.pose = Spirit.Pose.SWING
	AudioManager.play_at(&"swing_heavy", neck)
	var cut := create_tween()
	cut.tween_property(spirit, "global_position", neck + Vector2(-side * 46.0, 14.0), 0.13).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await _wait(0.07)
	if mine != _attempt or not is_instance_valid(boss): return
	_draw_cut(neck, side)
	_throw_head(boss, side)
	boss.behead(-side)
	leave_empty()
	await _wait(1.6)
	if not is_instance_valid(_player): return
	spirit.pose = Spirit.Pose.NONE
	_player.spirit.carries_blade = false # Artık bayrakla kalıcı
	_keep_player(false)


## Kılıcın kalkışından vedaya kadar tek sahnedir: arayüz ve yazılar arada geri gelmez.
func _open_last_scene(neck: Vector2) -> void:
	var arena := get_parent() as TepegozArena
	if GameManager.skip_boss_intros or arena == null:
		return
	var scene: BossIntro = (load(INTRO_SCENE) as PackedScene).instantiate()
	arena.add_child(scene)
	arena.intro = scene
	scene.focus = Vector2(neck.x - global_position.x, arena.global_position.y - 74.0 - global_position.y)
	scene.holds = true
	var gap := arena.farewell.wait + 0.5 if arena.farewell != null else 1.6
	scene.play(self, _player, null, "", "", true, raise_time + 0.07 + gap)


## Biçilen yolun ışığı: ince, uzun, bir anda sönen çizgi.
func _draw_cut(at: Vector2, side: int) -> void:
	for wide: Array in [[9.0, Color(light_color, 0.5)], [3.0, Color.WHITE]]:
		var line := Line2D.new()
		line.points = PackedVector2Array([Vector2(side * 74.0, -30.0), Vector2(side * 20.0, -7.0), Vector2(-side * 26.0, 8.0), Vector2(-side * 78.0, 20.0)])
		line.width = wide[0]
		line.default_color = wide[1]
		line.z_index = 12
		var shape := Curve.new()
		shape.add_point(Vector2(0, 0))
		shape.add_point(Vector2(0.55, 1))
		shape.add_point(Vector2(1, 0))
		line.width_curve = shape
		get_parent().add_child(line)
		line.global_position = at
		var fade := line.create_tween()
		fade.tween_interval(0.12)
		fade.tween_property(line, "width", 0.0, 0.3)
		fade.tween_callback(line.queue_free)


## Kopan baş: savrulur, yere iki kez vurur, yuvarlanır, bedenle birlikte dağılır.
func _throw_head(boss: Tepegoz, side: int) -> void:
	var frames := boss.visual.sprite.sprite_frames
	if not frames.has_animation(&"Head"):
		return
	var head := SeveredGiantHead.new()
	head.texture = frames.get_frame_texture(&"Head", 0)
	head.flip_h = boss.facing < 0
	head.velocity = Vector2(-side * 175.0, -200.0)
	head.floor_y = (get_parent() as Node2D).global_position.y
	head.z_index = 5
	get_parent().add_child(head)
	head.global_position = boss.eye.global_position + Vector2(-boss.facing * 8.0, 6.0)


func _keep_player(on: bool) -> void:
	_player.keep_spirit_out(on)


func _giant() -> Tepegoz:
	return get_tree().get_first_node_in_group(&"tepegoz") as Tepegoz


func _crumble(amount: int) -> void:
	GameFeel.spawn_particles(get_parent(), global_position + Vector2(randf_range(-14, 14), 4), [-1, 1].pick_random(), Color("675651"), amount)
	GameFeel.spawn_dust(get_parent(), global_position + Vector2(0, 14), 0.5)


func _show_prompt() -> void:
	var boss := _giant()
	prompt.visible = boss != null and boss.can_be_beheaded() and _player.spirit.pose == Spirit.Pose.NONE
	if prompt.visible:
		prompt.global_position = boss.eye.global_position + Vector2(-70.0, -92.0)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
