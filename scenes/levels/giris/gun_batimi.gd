class_name GunBatimi
extends Level
## Girişin ilk bölümü: nöbetten önceki gün batımı. Alp obanın yılkısından Boz At'ı alır, güneşe karşı batıya sürer,
## azılı domuzu yener, gözcü ateşinde uyur; aynı ateşin başında, Gözcü Sırtı'nın gecesinde uyanır. Batı soldur: bölüm sağdan sola akar.
## Sözleri `GirisMetni` içindedir. Buradaki hiçbir şey açıklanmaz; ölen alp dövüşün başında, at üstünde uyanır.

const TILE := 16.0
const LEVEL := "res://scenes/levels/giris/gun_batimi.tscn"
const OPENED := "giris:gb:acilis"
const HORSE := "giris:gb:boz_at"
const TAMED := "giris:gb:alisti"
const AT_BOAR := "giris:gb:domuz"
const WIDTH := 1749.0 ## Haritanın eni, karo
## Obadan uzaklık, karo (sağ kenardan sola). `gun_batimi_ot93.js` ile aynıdır.
const AT := {
	basla = 24.0, suru = 92.0, sinir = 130.0, kos = 118.0, yoldas = 150.0, ayril = 268.0, hendek = 330.0, dere = 430.0, sirt = 560.0, sirt_son = 640.0,
	talim = 712.0, talim_son = 806.0, yoldas2 = 822.0, ayril2 = 900.0, hendek2 = 858.0, hendek3 = 925.0, hendek4 = 941.0, urku = 1004.0,
	sessiz = 1018.0, iz = 1064.0, uzak = 1100.0, uzak2 = 1158.0, uzak3 = 1194.0,
	domuz = 1216.0, arena_son = 1310.0, yildiz = 1350.0, gecit = 1660.0, ates = 1741.5,
}
const SIT := 28.0 ## Alp ateşin bu kadar doğusunda oturur, px; Gözcü Sırtı'nda da oradadır
const EMBERS := 0.4 ## Uyurken ateş bu kadar kısılır
const HOURS: Array[Vector2] = [Vector2(24, 0.0), Vector2(130, 0.08), Vector2(560, 0.36), Vector2(640, 0.42), Vector2(1004, 0.6), Vector2(1200, 0.72), Vector2(1310, 0.74), Vector2(1600, 1.0)]

@export var looks: Array[FloorLook] ## İkindi, kızıl, alacakaranlık, gece
@export var look_hours: Array[float] = [0.0, 0.34, 0.68, 0.9]
@export var opening_time := 42.0 ## Açılışta kameranın alp'e inişi, sn
@export var opening_from := Vector2(-1780, -112) ## Kameranın başladığı yer, alp'e göre, px
@export var hand_over := 0.8 ## Kamera varmadan bu kadar önce denetim oyuncuya geçer, sn
@export var skip_after := 1.0 ## Açılış bu süreden sonra tuşla geçilir, sn
@export var fall_shelter := 2.2 ## Attan düşen alp bu kadar süre yaralanmaz, sn
@export var read_speed := 16.0
@export_range(0.0, 1.0) var wary_pace := 0.46 ## Sessiz yolda atın gitmek istediği hızın payı
@export var gallop_layer: AudioStream ## Dörtnalda müziğe eklenen katman

const TORN_ROPE := preload("res://scenes/objects/decor/kopuk_ip.tscn")
const NIGHT_SOUND := preload("res://assets/audio/ambience/yazi_gece.wav")
const BOAR := LEVEL + ":yaban_domuzu"
const DARK_AFTER := 0.86 ## Domuz ölünce günün vardığı saat: korlar karanlıkta görülür

const FIRE_SEEN := 0.7 ## Tutuşan ateş sözden önce bu kadar tek başına görünür, sn

var is_opening := false

var _look := -1
var _fired: Dictionary[StringName, bool] = {}
var _shown := &""
var _lesson := &""
var _stuck := 0.0
var _opening: Tween
var _opening_left := 0.0
var _is_sleeping := false
var _is_fast := false
var _hour_floor := 0.0
var _unhorsed_for := 0.0
var _is_horse_called := false
var _is_fallen := false
var _seen_moves := {}
var _boar_hits := 0
var _edge_told := -INF
var _is_way_shown := false
var _far_fire := UzakAtes.new()

@onready var view: BozkirKamerasi = $Kamera
@onready var clock: BozkirSaati = $Saat
@onready var herd: YilkiSurusu = $Yilki
@onready var horse: Horse = $BozAt
@onready var taming: AtAlistirma = $AtAlistirma
@onready var tip_box: Control = $Tip/Center/Box
@onready var tip_label: Label = $Tip/Center/Box/Label
@onready var bars: Array[ColorRect] = [$Tip/Top, $Tip/Bottom]
@onready var line_label: Label = $Tip/Line
@onready var arena: DomuzArenasi = $Domuz
@onready var fade: ColorRect = $Tip/Fade


func _ready() -> void:
	super()
	start_music()
	tip_box.modulate.a = 0.0
	SceneBars.back_with_strip(line_label, bars[1])
	player.is_kut_bound = true
	player.ride_guard_bonus = 1
	add_child(_far_fire)
	arena.embers_shown.connect(_darken)
	(arena.boss as YabanDomuzu).move_started.connect(func(move: StringName) -> void: _seen_moves[move] = _seen_moves.get(move, 0) + 1)
	(arena.boss as YabanDomuzu).health.changed.connect(func(current: float, most: float) -> void: _boar_hits += int(current < most))
	if GameManager.has_flag(BOAR):
		_hour_floor = DARK_AFTER
	hud.get_node(^"TinBar").visible = false
	if not GameManager.has_flag(OPENED):
		_open()
	else:
		hud.show_title("Bozkır")


## Uzaklık, karo: alp batıya gittikçe büyür.
func progress() -> float:
	return WIDTH - player.global_position.x / TILE


static func x_at(distance: float) -> float:
	return (WIDTH - distance) * TILE


func restart() -> void:
	super()
	player.flask.set_charges(0) # Tulum daha bulunmadı
	_fired.clear()
	for id: StringName in AT:
		_fired[id] = false
	if GameManager.has_flag(TAMED):
		var from: float = AT.arena_son + 6.0 if GameManager.has_flag(BOAR) else AT.domuz - 10.0 if GameManager.has_flag(AT_BOAR) else AT.kos
		player.global_position = Vector2(x_at(from), _ground_at(x_at(from)))
		player.facing = -1
		player.mount_horse(horse, true)
	if GameManager.has_flag(AT_BOAR):
		herd.vanish()
	else:
		herd.graze(x_at(AT.suru))
	$Sinir/CollisionShape2D.set_deferred(&"disabled", GameManager.has_flag(TAMED))
	view.snap()
	_set_hour(true)


func _ground_at(x: float) -> float:
	var row := 0
	while row < 40 and _kind_at(Vector2(x, row * TILE + 4.0)) == &"":
		row += 1
	return row * TILE


# --- Akış ----------------------------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	super(delta)
	if player.is_dead() or _is_sleeping:
		_show_lesson(&"", delta)
		return
	_set_hour()
	if is_opening:
		_opening_left -= delta
		return
	_run_events()
	_hold_horse(delta)
	_pace_music()
	_show_lesson(_find_lesson(), delta)


func _set_hour(instant := false) -> void:
	var at := progress()
	var hour := HOURS[-1].y
	for i in HOURS.size() - 1:
		if at < HOURS[i + 1].x:
			hour = lerpf(HOURS[i].y, HOURS[i + 1].y, clampf(inverse_lerp(HOURS[i].x, HOURS[i + 1].x, at), 0.0, 1.0))
			break
	hour = maxf(hour, _hour_floor)
	clock.hour = maxf(clock.hour, hour) if not instant else hour # Geri dönünce gün geri gelmez
	clock.distance = clampf(at / WIDTH, 0.0, 1.0)
	var look := 0
	for i in look_hours.size():
		if clock.hour >= look_hours[i]:
			look = i
	if look != _look:
		set_floor_light(looks[look], 0.01 if instant or _look < 0 else 9.0)
		_look = look


## Bir kez: alp bu uzaklığa varınca.
func _reach(id: StringName) -> bool:
	if _fired.get(id, false) or progress() < AT[id]:
		return false
	_fired[id] = true
	return true


func _run_events() -> void:
	if taming.step == AtAlistirma.Step.RIDE:
		$Sinir/CollisionShape2D.set_deferred(&"disabled", true)
	if not GameManager.has_flag(AT_BOAR):
		if _reach(&"yoldas") and player.horse != null:
			herd.run_with(player, -1)
		if _reach(&"ayril"):
			herd.bolt(-1)
		if _reach(&"yoldas2") and player.horse != null:
			herd.run_with(player, -1, player.global_position.x + 480.0)
		if _reach(&"ayril2"):
			herd.bolt(-1)
	if _reach(&"urku"):
		_foretell()
	_run_silence()
	if _reach(&"domuz") and not GameManager.has_flag(AT_BOAR):
		GameManager.set_flag(AT_BOAR)
		SaveManager.save_game()
	if arena.is_fighting:
		_bring_horse(get_physics_process_delta_time())
	if _reach(&"yildiz"):
		start_music()
	if GameManager.has_flag(BOAR) and not _is_way_shown and not arena.is_blocked() and not arena.is_fighting:
		_is_way_shown = true
		_show_way()
	_far_fire.share = clampf(inverse_lerp(AT.arena_son, AT.gecit, progress()), 0.0, 1.0)
	if progress() > AT.gecit - 12.0:
		_far_fire.strength = move_toward(_far_fire.strength, 0.0, 0.02)
	_try_sleep()


## Yılkı kaçtıktan sonra: müzik, kuş, sürü yok; yalnız yel ve atın soluğu. İzler sıklaşır, uzaktaki vuruş yaklaşır.
func _run_silence() -> void:
	if GameManager.has_flag(arena.intro_flag()):
		return
	if _reach(&"sessiz"):
		AudioManager.stop_music()
		_is_fast = false
	if _reach(&"iz"):
		AudioManager.play_at(&"horse_snort", player.global_position)
	for step: StringName in [&"uzak", &"uzak2", &"uzak3"]:
		if _reach(step):
			var near := inverse_lerp(AT.uzak - 60.0, AT.domuz, AT[step])
			AudioManager.play_at(&"domuz_uzak", player.global_position + Vector2(lerpf(-520.0, -190.0, near), 0))
			GameFeel.shake(lerpf(0.8, 3.2, near))
			if step == &"uzak2":
				await get_tree().create_timer(1.3, false).timeout
				AudioManager.play_at(&"horse_breath", player.global_position)
			elif step == &"uzak3":
				await get_tree().create_timer(0.9, false).timeout
				AudioManager.play_at(&"horse_neigh", player.global_position)


## Ürken at ağırlaşır: domuz görünene kadar dörtnala kalkmaz.
func _hold_horse(delta: float) -> void:
	var is_wary := progress() > AT.sessiz and not GameManager.has_flag(arena.intro_flag())
	player.ride_pace = move_toward(player.ride_pace, wary_pace if is_wary else 1.0, delta * 0.45)


## Domuzdan sonra: kamera batıya döner, ufukta gözcü ateşi tutuşur. Söz ancak ateş bütünüyle görününce gelir.
func _show_way() -> void:
	if progress() > AT.gecit - 60.0:
		_far_fire.appear()
		return
	var look := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var turns := not UI.is_calm() and not player.is_dead()
	if turns:
		look.tween_property(player.camera, "position:x", player.camera_rest.x - 96.0, 1.5)
	look.tween_callback(_far_fire.appear)
	look.tween_interval(UzakAtes.KINDLE_TIME + FIRE_SEEN)
	look.tween_callback(_say.bind(GirisMetni.ATES_UZAK))
	if turns:
		look.tween_interval(2.2)
		look.tween_property(player.camera, "position:x", player.camera_rest.x, 1.6)


## Attan düşen alp'e Boz At kendi gelir; domuz o arada saldırmaz.
func _bring_horse(delta: float) -> void:
	if player.horse != null or player.state_machine.current.name == &"Hurt":
		_unhorsed_for = 0.0
		if player.horse == null and not _is_fallen:
			player.shelter(fall_shelter) # Yerdeki alp'e yarım kalan hamle işlemez
		_is_fallen = player.horse == null
		_is_horse_called = _is_horse_called and _is_fallen
		return
	_unhorsed_for += delta
	if _unhorsed_for > 0.5 and not _is_horse_called:
		_is_horse_called = true
		horse.summon(player)


## Domuz yıkıldı: gün hızla kararır.
func _darken() -> void:
	create_tween().tween_property(self, "_hour_floor", DARK_AFTER, 3.6).from(clock.hour).set_trans(Tween.TRANS_SINE)


## Domuzdan önce yılkı karşıdan, alp'e doğru kaçar; at kişner, yer titrer.
func _foretell() -> void:
	if GameManager.has_flag(AT_BOAR):
		return
	AudioManager.play(&"yilki_rumble")
	AudioManager.play_at(&"horse_neigh", player.global_position)
	GameFeel.shake(2.5)
	herd.bolt(1, player.global_position.x - 420.0)


## Dörtnalda müziğe toynak davulu biner; durunca çekilir.
func _pace_music() -> void:
	var fast := player.horse != null and absf(player.velocity.x) > 170.0 and (progress() < AT.urku or progress() > AT.yildiz)
	if fast != _is_fast:
		_is_fast = fast
		AudioManager.set_music_intensity(fast)


func start_music() -> void:
	AudioManager.play_music(music, gallop_layer)
	_is_fast = false


func _on_player_died() -> void:
	AudioManager.stop_music()
	AudioManager.play(&"player_death")
	await death_screen.play()
	restart()
	start_music()
	death_screen.finish()


# --- Açılış --------------------------------------------------------------------------------------------------------

## Kamera otlayan yılkının üstünden, doğuya, obanın önünde duran alp'e iner. Aynı kamera oyunda da sürer.
func _open() -> void:
	is_opening = true
	_opening_left = opening_time
	hud.set_cinematic(true)
	player.input_locked = true
	player.facing = -1
	for bar in bars:
		bar.scale.y = 1.0
	player.camera.position = opening_from
	player.camera.reset_smoothing()
	fade.color.a = 1.0
	_opening = create_tween()
	_opening.tween_property(fade, "color:a", 0.0, 2.2)
	_opening.parallel().tween_property(player.camera, "position:x", player.camera_rest.x, opening_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_opening.parallel().tween_property(player.camera, "position:y", player.camera_rest.y, opening_time * 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_opening.parallel().tween_callback(_say.bind(GirisMetni.AKSAM)).set_delay(opening_time - 5.6)
	_opening.parallel().tween_callback(_hand_over).set_delay(opening_time - hand_over)
	if UI.has_scene(OPENED):
		skip_opening()


func _unhandled_input(event: InputEvent) -> void:
	if not is_opening or opening_time - _opening_left < skip_after or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventAction or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		skip_opening()


## Kamera açılışın elinde mi?
func is_framing() -> bool:
	return _opening != null and _opening.is_running()


func skip_opening() -> void:
	_opening.kill()
	_opening = create_tween().set_parallel()
	_opening.tween_property(fade, "color:a", 0.0, 0.3)
	_opening.tween_property(player.camera, "position", player.camera_rest, 0.0 if UI.is_calm() else 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if line_label.modulate.a < 0.01:
		_say(GirisMetni.AKSAM)
	_hand_over()


func _hand_over() -> void:
	is_opening = false
	GameManager.set_flag(OPENED)
	UI.mark_scene(OPENED)
	SaveManager.save_game()
	player.input_locked = false
	hud.set_cinematic(false)
	slide_bars(0.0)


# --- Gözcü ateşi ---------------------------------------------------------------------------------------------------

## Alp ateşin yanında attan inince at bağlanır, alp oturur, uyuyakalır. Gece aynı kamerada ilerler; at ürküp ipini koparır.
## Ekran hiç kararmaz: Gözcü Sırtı aynı yerin gecesidir ve son karenin altında açılır.
func _try_sleep() -> void:
	if _is_sleeping or absf(progress() - AT.ates) > 5.5 or not player.is_on_floor():
		return
	if player.horse != null:
		return
	_sleep()


func _sleep() -> void:
	_is_sleeping = true
	var skip := SceneSkip.attach(self)
	player.input_locked = true
	hud.set_cinematic(true)
	slide_bars(1.0)
	ScreenFade.preload_scene(GameManager.GOZCU)
	_far_fire.strength = 0.0
	var peg: Node2D = $AtKazigi
	horse.lead(peg.global_position.x + 26.0, 46.0, func() -> void:
		horse._wait()
		horse.take.enabled = false
		horse.sprite.play(&"Graze"))
	var fire: Node2D = $GozcuAtesi
	await _walk_to(fire.global_position.x + SIT, skip)
	AudioManager.play_at(&"equip", peg.global_position)
	AudioManager.stop_music()
	player.facing = -1
	player.visual.set_facing(-1)
	player.visual.play(&"Otur")
	await skip.wait(3.4 if not UI.has_scene(GozcuSirti.NIGHT) else 1.4)
	if UI.has_scene(GozcuSirti.NIGHT) and not skip.is_skipped: # Önceki bir oyunda izlendi: yalnızca oturur
		skip.cut()
		await skip.skipped
	player.visual.play(&"Dal")
	AudioManager.play_ambience(NIGHT_SOUND)
	# Ateş çöker, obanın ocakları tek tek söner, yıldızlar artar
	var night := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	night.tween_property(self, "_hour_floor", 1.0, 4.0).from(clock.hour)
	night.tween_property(clock, "asleep", 1.0, 6.5).set_delay(1.0)
	night.tween_property(fire.get_node(^"Glow"), "lit", EMBERS, 6.0).set_delay(1.0)
	night.tween_property(fire.get_node(^"Sprite"), "scale", Vector2.ONE * (0.55 + EMBERS * 0.4), 6.0).set_delay(1.0)
	await skip.wait(3.4)
	player.visual.play(&"Uyku")
	await skip.wait(4.6)
	if not skip.is_skipped:
		await _break_loose(peg, skip)
	GameManager.set_flag(GameManager.SLEPT)
	SaveManager.save_game()
	ScreenFade.melt_scene(GameManager.GOZCU, 0.0 if UI.is_calm() else 0.9)


## Alp oturacağı yere kendi yürür.
func _walk_to(x: float, skip: SceneSkip) -> void:
	await skip.wait(0.5)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	var side := -1 if x < player.global_position.x else 1
	player.facing = side
	player.visual.set_facing(side)
	player.visual.play(&"Run")
	var way := create_tween()
	var time := absf(x - player.global_position.x) / 92.0
	way.tween_property(player, "global_position:x", x, time)
	await skip.wait(time)
	way.kill()
	player.global_position.x = x


## Uyuyan alp duymaz: at başını kaldırır, bir şeyden ürker, ipi koparıp doğuya, obaya doğru kaçar.
func _break_loose(peg: Node2D, skip: SceneSkip) -> void:
	horse._face(1)
	horse.sprite.play(&"Idle")
	AudioManager.play_at(&"horse_snort", horse.global_position)
	await skip.wait(1.5)
	horse.sprite.play(&"Rear")
	AudioManager.play_at(&"horse_neigh", horse.global_position)
	await skip.wait(0.75)
	AudioManager.play_at(&"ip_kopma", peg.global_position)
	var torn: Node2D = TORN_ROPE.instantiate()
	torn.position = peg.position
	peg.add_sibling(torn)
	peg.hide()
	await skip.wait(0.35)
	horse.lead(horse.global_position.x + 620.0, 290.0, horse.leave)
	await skip.wait(2.8)


# --- İpuçları ------------------------------------------------------------------------------------------------------

func _find_lesson() -> StringName:
	var at := progress()
	if taming.step != AtAlistirma.Step.RIDE:
		return taming.lesson if taming.lesson != &"" else &"yilki" if at > AT.sinir - 8.0 or (at < 20.0) else &""
	if arena.is_fighting:
		return _fight_lesson()
	if player.horse == null:
		return &"bin" if horse.mode == Horse.Mode.WAITING and at < AT.ates - 8.0 else &""
	if absf(at - AT.ates) < 5.0:
		return &"bagla"
	if at < AT.yoldas and absf(player.velocity.x) < 60.0:
		return &"kos"
	for id: StringName in [&"hendek"]:
		if at > AT[id] - 17.0 and at < AT[id]:
			return &"atla"
	if at > AT.talim - 14.0 and at < AT.talim_son and not get_tree().get_nodes_in_group(&"talim").any(func(post: TalimKazigi) -> bool: return post.is_struck):
		return &"vur"
	return &""


func _fight_lesson() -> StringName:
	if arena.is_blocked():
		return &""
	if player.horse == null:
		return &"bin"
	if arena.is_at_edge(player) and _time_now() - _edge_told > 12.0:
		_edge_told = _time_now()
		_say(GirisMetni.DOMUZ_KENAR)
	var state := arena.boss.state_machine.current.name
	if state in [&"Charge", &"Gore"] and _seen_moves.get(state, 0) <= 1 and arena.boss.hitbox.phase != Hitbox.Phase.RECOVERY:
		return &"domuz_atla"
	return &"domuz" if _boar_hits < 3 else &""


func _time_now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _show_lesson(id: StringName, delta: float) -> void:
	if id != _lesson:
		_lesson = id
		_stuck = 0.0
	_stuck += delta
	var lesson: Array = GirisMetni.SUNSET_LESSONS.get(id, GirisMetni.LESSONS.get(id, []))
	var wanted := id if id != &"" and _stuck >= float(lesson[0]) else &""
	if wanted == _shown:
		return
	_shown = wanted
	if wanted != &"":
		UI.write(tip_label, lesson[1])
		AudioManager.play(&"ui_move")
	create_tween().tween_property(tip_box, "modulate:a", 1.0 if wanted != &"" else 0.0, 0.0 if UI.is_calm() else 0.18)


func slide_bars(share: float, seconds := 0.6) -> void:
	var tween := create_tween().set_parallel()
	for bar in bars:
		tween.tween_property(bar, "scale:y", share, 0.0 if UI.is_calm() else seconds)


func _say(line: String) -> void:
	line_label.text = line
	line_label.position.y = SceneBars.SCREEN.y - SceneBars.BOTTOM - (22.0 if arena.is_fighting and hud.visible else 0.0) # Dövüşte domuzun can barının üstünde
	var tween := create_tween()
	tween.tween_property(line_label, "modulate:a", 1.0, 0.5)
	tween.tween_interval(maxf(2.6, line.length() / read_speed))
	tween.tween_property(line_label, "modulate:a", 0.0, 0.5)
