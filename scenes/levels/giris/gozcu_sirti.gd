class_name GozcuSirti
extends Level
## Giriş bölümü (OT-78): alp'in gözcü olduğu gece. Oyunu engellerle öğretir, sonunda Oba'ya açılır.
## Sözler ve kısa sahneler `GirisMetni` içindedir. Dinlenilen ağaçtan önce ölen alp odanın başında uyanır, Kut düşmez.

const TILE := 16.0
const ROOM := "giris:oda:"
const SCENE := "giris:sahne:"
const COLLAPSED := "giris:coktu"
const WATCH := "giris:nobet" ## İlk söz söylendi
const AWAKE := "giris:uyandi" ## Gün batımından gelen alp ateşin başında uyandı
const RETURNED := "giris:donus" ## Asena ilk dirilişte konuştu
const SPIRIT_END := Vector2(-40, -34) ## Kopuşun sonunda ruhun bedene göre yeri, px
const SIT := Vector2(148, 320) ## Alp'in ateşin başında oturduğu yer; gün batımında da oradadır, px
const WAKE_LINE := 203.0 ## Gün batımının kamerasında zeminin yeri, px
const TENT := "giris:cadir" ## Alp yanan çadırına vardı: yarım kalan gece oradan sürer
const MAPS: Dictionary[String, float] = {"giris:harita2": 512.0, "giris:harita3": 1440.0, "giris:harita4": 5280.0} ## Harita uzadıkça çukurun kaydığı yol, px
const BURNING_LOG := preload("res://assets/sprites/yg_tomruk_lit.tres")
const URGENT: Array[StringName] = [&"geri_takla", &"bitir", &"bitirici", &"at_sol", &"at_sag"] ## Hikâye sözünü beklemeyen ipuçları
const SON := "res://scenes/ui/son_sahnesi.tscn"
const ASENA := preload("res://scenes/npcs/asena.tscn")
## Geçilen sahnede de olması gerekenler: adım → karanlıkta yapılan hâli
const QUICK: Dictionary[StringName, StringName] = {
	&"silence_axe": &"silence_axe", &"start_axe": &"start_axe", &"guard_turn": &"guard_turn", &"guard_free": &"guard_free",
	&"fell_tree": &"fell_now", &"tear_kut": &"tear_kut", &"burn_oba": &"burn_now", &"stand_up": &"stand_up", &"greet_asena": &"greet_asena",
}
const COLUMN := { ## Bölümün işaretli sütunları, karo
	cadir_yani = 404.0, orman = 426.0, iskele = 453.0, bozkir = 468.0, dar_gecit = 474.0, kutuk = 483.5, manzara = 511.0, kazik = 517.0,
	golge = 536.0, kopru = 564.5, cadir = 593.0, yarik = 605.0, kiris = 628.0, dusus = 640.0, agac = 668.0, cukur = 685.0, duz = 708.0,
	golgeler = 752.0, kul = 744.0, oba = 791.0, son = 810.0,
}
## Odaların başı: ağaca kadar ölen alp burada uyanır.
const ROOMS: Array[Vector2] = [Vector2(10, 20), Vector2(472, 21), Vector2(517, 22), Vector2(563, 22), Vector2(594, 22),
		Vector2(604, 22), Vector2(639, 22), Vector2(669, 22)]
const DUSUS_ROOM := 6 ## Kopuşun odası
const TENT_SPOT := Vector2(400, 21)
const PIT := Vector2(692, 33) ## Çöken yolun dibi: düşen Kut burada parlar

@export var moods: Array[FloorLook] ## Gece, yanan ufuk, yanan orman, kül
@export var sky_tints: Array[Color] = [Color(0.8, 0.85, 1.0), Color(1.1, 0.62, 0.56), Color(0.86, 0.72, 0.84), Color(1.05, 0.84, 0.86)]
@export var steppe_tints: Array[Color] = [Color(0.32, 0.45, 0.85), Color.WHITE, Color(0.36, 0.42, 0.74), Color.WHITE] ## Yangından önce bozkırın yanıkları sönük
@export var ash_time := 11.0 ## Ormandan çıkınca kızılın küle dönmesi, sn
@export var ash_ambience: AudioStream ## Oba'nın sesi; yangının sesi yerini buna bırakır
@export var gate_view := Vector2(13328, 480) ## Son karede kameranın baktığı yer, zemin; Oba'nın ilk karesiyle aynı
@export var axe_every := 2.4 ## Vadiden gelen balta seslerinin arası, sn
@export var log_width := 34.0 ## İlk kütüğün vuran boyu: takla rahat yetişsin, px
@export var trap_damage := 16.0
@export var slow_tempo := 0.7 ## İlk gölgelerin saldırı hızı
@export var read_speed := 16.0 ## Kısa sahnedeki sözün ekranda kalışı: saniyede okunan harf
@export var kimiz_ratio := 0.65 ## Can bu orandan azalınca kımız ipucu çıkar

var room := 0
var is_scene_playing := false

var _mood := -1
var _ash := KulYagmuru.new()

var _done: Dictionary[StringName, bool] = {}
var _lesson := &""
var _shown := &""
var _stuck := 0.0 ## Aynı engelin önünde geçen süre
var _flash := &"" ## Kısa süre gösterilen söz (dayanıklılık)
var _flash_left := 0.0
var _axe_left := 1.2
var _block_time := 0.0
var _asena: Asena
var _drift: Tween
var _line_tween: Tween
var _scene_tweens: Array[Tween] = []

@onready var vadi: UzakVadi = $UzakVadi
@onready var bridge: AsmaKopru = $Kopru
@onready var bow: OduncYay = $OduncYay
@onready var taming: AtAlistirma = $AtAlistirma
@onready var guard: Enemy = $KalkanliGolge1
@onready var gate: ShortcutGate = $KopruKapisi
@onready var scouts: Array[Enemy] = [$OncuGolge1, $OncuGolge2, $OncuGolge3]
@onready var pit: FalseGround = $CokenYol
@onready var tip_layer: CanvasLayer = $Tip
@onready var tip_box: Control = $Tip/Center/Box
@onready var tip_label: Label = $Tip/Center/Box/Label
@onready var bars: Array[ColorRect] = [$Tip/Top, $Tip/Bottom]
@onready var asena_line: Label = $Tip/Line


func _ready() -> void:
	if GameManager.is_released:
		_relive()
	room = _saved_room() if not GameManager.is_released else DUSUS_ROOM
	_shift_old_kut()
	spawn_point.global_position = (TENT_SPOT if room == 0 and GameManager.has_flag(TENT) and not GameManager.is_released else ROOMS[room]) * TILE
	super()
	tip_box.modulate.a = 0.0
	tip_box.get_parent().add_to_group(UI.TIPS)
	SceneBars.back_with_strip(asena_line, bars[1])
	guard.died.connect(func(_enemy: Enemy) -> void: gate.open())
	bridge.lowered.connect(_on_bridge_lowered)
	bow.taken.connect(func() -> void: hud.queue_subtitle(GirisMetni.YAY))
	player.quick_used.connect(func(_slot: int, is_used: bool) -> void: _done[&"kemer"] = _done.get(&"kemer", false) or is_used)
	for trap: Hazard in [$Kutuk.hazard, $TikacKaya.hazard]: # Öğrenen alp bir hatada ölmesin
		trap.attack = trap.attack.duplicate()
		trap.attack.damage = trap_damage
	var log_shape: CollisionShape2D = $Kutuk.hazard.get_child(0)
	log_shape.shape = log_shape.shape.duplicate()
	log_shape.shape.size.x = log_width
	$YalnizAgac.asena.spoke.connect(func(line: String) -> void:
		if line == GirisMetni.DONUS:
			GameManager.set_flag(RETURNED))
	_restore_progress()
	_remember_dusk()
	_hold_guard()
	if GameManager.is_released:
		pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
		await get_tree().process_frame
		play_scene(&"birakilis")


## Dördüncü son kopuşun gecesine döner: yalnızca bellekte, kayıt yazılmaz (GameManager.is_released).
func _relive() -> void:
	display_name = ""
	for flag: String in [SCENE + "dusus", COLLAPSED, AWAKE]:
		GameManager.clear_flag(flag)
	GameManager.set_flag(SCENE + "manzara")
	GameManager.armor_id = ""
	GameManager.weapon_slots = ["", ""]
	GameManager.active_slot = 0
	GameManager.checkpoint_level = ""
	GameManager.asena_word = ""


## Akşam bağlanan at gece yoktur: kazıkta kopuk ip kalmıştır. Yarım kalmış eski girişlerde akşam hiç yaşanmadı.
func _remember_dusk() -> void:
	for spot: LoreSpot in [$CadirKazan, $CadirAski]:
		spot.lines = PackedStringArray(GirisMetni.CADIR[spot.name])
	if not GameManager.has_flag(GameManager.SLEPT):
		$KopukIp.queue_free()
		$KopukIpSozu.queue_free()
		for id: NodePath in [^"IzSozu", ^"YilkiSozu", ^"DomuzSozu", ^"AksamIzi", ^"AksamIzi2", ^"YilkiIzi", ^"YilkiIzi2", ^"OluDomuz"]:
			get_node(id).queue_free()
		return
	for spot: LoreSpot in [$IzSozu, $YilkiSozu, $DomuzSozu]:
		spot.lines = PackedStringArray(GirisMetni.NOBET_YERI[spot.name])
	$KopukIpSozu.lines = PackedStringArray(GirisMetni.KOPUK_IP)
	taming.expect_rider()
	if room == 0 and not GameManager.has_flag(AWAKE):
		_wake_up()


## Gün batımının son karesiyle aynı yer, aynı kamera: alp ateşin başında uyur, uzaktan atının sesi gelir, irkilip kalkar.
func _wake_up() -> void:
	GameManager.set_flag(AWAKE)
	var skip := SceneSkip.attach(self)
	hud.set_cinematic(true)
	for bar in bars:
		bar.scale.y = 1.0
	player.input_locked = true
	player.global_position = SIT
	player.facing = -1
	player.visual.set_facing(-1)
	player.set_physics_process(false)
	player.visual.play(&"Uyku" if player.visual.sprite.sprite_frames.has_animation(&"Uyku") else &"Spirit")
	var camera := player.camera
	camera.drag_vertical_enabled = false
	camera.position = Vector2(0, 135.0 - WAKE_LINE)
	camera.reset_smoothing()
	var glow: FlickerLight = $GozcuAtesi/Glow
	var flame: Node2D = $GozcuAtesi/Sprite
	glow.lit = GunBatimi.EMBERS
	flame.scale = Vector2.ONE * (0.55 + GunBatimi.EMBERS * 0.4)
	await skip.wait(3.4)
	AudioManager.play(&"horse_neigh_far") # Doğuda, karanlıkta
	await skip.wait(1.1)
	if player.visual.sprite.animation == &"Uyku":
		player.visual.play(&"Uyan")
	create_tween().tween_property(glow, "lit", 0.75, 2.0)
	create_tween().tween_property(flame, "scale", Vector2.ONE * 0.85, 2.0)
	await skip.wait(1.5)
	var rise := create_tween()
	rise.tween_property(camera, "position", player.camera_rest, 0.0 if UI.is_calm() else 1.6) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_slide_bars(0.0)
	player.facing = 1
	player.visual.set_facing(1)
	player.set_physics_process(true)
	player.visual.play(player.state_machine.current.name)
	await skip.wait(0.0 if UI.is_calm() else 1.7)
	if skip.is_skipped:
		rise.kill()
		camera.position = player.camera_rest
		camera.reset_smoothing()
	skip.done()
	camera.drag_vertical_enabled = true
	player.input_locked = false
	hud.set_cinematic(false)
	hud.show_title(display_name)


## Uzayan haritada eski kaydın düşmüş Kut'u çukurun yeni yerine taşınır.
func _shift_old_kut() -> void:
	for map in MAPS:
		if not GameManager.has_flag(map) and room > 0 and GameManager.dropped_level == scene_file_path:
			GameManager.dropped_position.x += MAPS[map]
		GameManager.set_flag(map)


## Yarım kalan oyuna dönünce geride kalanlar açık durur.
func _restore_progress() -> void:
	player.is_kut_bound = not _has_seen(&"dusus") and not GameManager.is_released # Bu kez alp yaralı hâliyledir
	hud.get_node(^"TinBar").visible = not player.is_kut_bound
	if _has_seen(&"dusus"):
		vadi.fell(true)
		vadi.lit = 0.0
		vadi.burn(true)
	var x := player.global_position.x / TILE
	if x > COLUMN.cadir:
		gate.open(true)
	if x > COLUMN.kiris:
		bridge.open(true)
		bow.spend()
	if GameManager.has_flag(COLLAPSED):
		pit.by_foot = false
		pit.open(true)
	_set_mood(_mood_here(), 0.0)
	add_child(_ash)


func _physics_process(delta: float) -> void:
	super(delta)
	if player.is_dead():
		return
	_mark_room()
	_play_axe(delta)
	if is_scene_playing:
		player.tin.gain(player.tin.max_tin) # Sahne boyunca ruh dışarıda kalabilsin
		_show_lesson(&"", delta)
		return
	_run_events()
	_watch_stamina(delta)
	_show_lesson(_flash if _flash_left > 0.0 else &"" if hud.title_label.visible or player.input_locked else _find_lesson(), delta)
	if not GameManager.has_flag(WATCH) and not hud.title_label.visible:
		GameManager.set_flag(WATCH)
		if room == 0:
			_say(GirisMetni.UYANIS if GameManager.has_flag(GameManager.SLEPT) else GirisMetni.NOBET, false)


## Hikâye sözü ekranda: öğretici yazı onun bitmesini bekler.
func _is_telling() -> bool:
	return asena_line.modulate.a > 0.01 or hud.subtitle_label.visible


func _mood_here() -> int:
	return (3 if column() > COLUMN.kul else 1) if _has_seen(&"dusus") else 2 if column() > COLUMN.orman else 0


## Saat değişir: ışık, hava ve göğün rengi.
func _set_mood(index: int, duration: float) -> void:
	_mood = index
	set_floor_light(moods[index], maxf(duration, 0.01))
	create_tween().tween_property($Background/SkyLayer/Sky, "modulate", sky_tints[index], duration)
	create_tween().tween_property($Background/Steppe, "modulate", steppe_tints[index], duration)


func column() -> float:
	return player.global_position.x / TILE


func _saved_room() -> int:
	var last := 0
	for i in ROOMS.size():
		if GameManager.has_flag(ROOM + str(i)):
			last = i
	return last


func _mark_room() -> void:
	if room + 1 < ROOMS.size() and column() >= ROOMS[room + 1].x and player.is_on_floor():
		room += 1
		GameManager.set_flag(ROOM + str(room))
		spawn_point.global_position = ROOMS[room] * TILE


## Vadiden gelen balta: kimse açıklamaz, Oba'daki kesik kütük açıklar.
func _play_axe(delta: float) -> void:
	if not _has_seen(&"manzara") or _has_seen(&"dusus") or is_scene_playing and _axe_left > axe_every:
		return
	_axe_left -= delta
	if _axe_left <= 0.0:
		_axe_left = axe_every
		AudioManager.play(&"uzak_balta")


func _run_events() -> void:
	var x := column()
	if (_mood != 1 or _has_seen(&"dusus")) and _mood != _mood_here():
		_set_mood(_mood_here(), 3.0 if _mood_here() != 3 and _mood != 3 else ash_time)
		if _mood == 3:
			AudioManager.play_ambience(ash_ambience, ash_time)
	_ash.amount = smoothstep(COLUMN.duz + 22.0, COLUMN.oba, x)
	if x > COLUMN.cadir_yani and not GameManager.has_flag(TENT):
		GameManager.set_flag(TENT)
		if room == 0:
			spawn_point.global_position = TENT_SPOT * TILE
	if x > COLUMN.manzara and x < COLUMN.kopru and not _has_seen(&"manzara") and player.is_on_floor():
		play_scene(&"manzara")
	elif x > COLUMN.golge and x < COLUMN.kopru and not _has_seen(&"golgeler") and player.is_on_floor() and not _is_telling():
		play_scene(&"golgeler")
	elif x > COLUMN.kopru and x < COLUMN.cadir and not _has_seen(&"bekci") and player.is_on_floor() and not guard.is_dead():
		play_scene(&"bekci")
	elif x > COLUMN.dusus and not _is_telling() and not _has_seen(&"dusus") and player.is_on_floor():
		play_scene(&"dusus")
	elif not GameManager.has_flag(COLLAPSED) and player.global_position.y > 25.0 * TILE and absf(x - PIT.x) < 15.0 and player.is_on_floor():
		_bury()
	elif x > COLUMN.oba and taming.step != AtAlistirma.Step.GONE:
		_say(GirisMetni.AT_URKTU, false)
		taming.bolt((COLUMN.son + 48.0) * TILE)
	elif x > COLUMN.son and not _is_telling():
		_finish()
	if player.borrowed == bow.bow and player.arrows <= 0 and not bridge.is_down and get_tree().get_nodes_in_group(&"projectiles").is_empty():
		player.arrows = 5
		hud.show_subtitle(GirisMetni.SADAK)


## Köprünün bekçisi sırtı dönük durur; sahnesi oynanana kadar alp'i fark etmez.
func _hold_guard() -> void:
	var is_held := not _has_seen(&"bekci")
	guard.start_facing = 1 if is_held else -1
	guard.facing = guard.start_facing
	guard.visual.set_facing(guard.facing)
	guard.set_physics_process(not is_held)
	guard.state_machine.set_physics_process(not is_held)


func guard_step() -> void:
	guard.visual.play(&"Chase")
	guard.visual.set_motion(40.0)
	var step := create_tween()
	step.tween_property(guard, "global_position:x", guard.global_position.x + 9.0, 0.5)
	step.tween_callback(func() -> void:
		guard.visual.set_motion(0.0)
		guard.visual.play(&"Idle"))
	GameFeel.spawn_dust(self, guard.global_position, 0.8)


func guard_turn() -> void:
	guard.start_facing = -1
	guard.facing = -1
	guard.visual.set_facing(-1)


func guard_slam() -> void:
	guard.visual.play(&"Shove")
	GameFeel.spawn_particles(self, guard.global_position + Vector2(-14, -24), -1, Color(1.0, 0.8, 0.4), 12)


func guard_free() -> void:
	guard.visual.play(&"Idle")
	_hold_guard()


## Kıyı ilk kez çökünce yanan bir gövde alp'in üstüne iner: ilk ölüm. Kut ve geri alınışı Oba'da öğrenilir.
func _bury() -> void:
	GameManager.set_flag(COLLAPSED)
	pit.by_foot = false
	play_scene(&"gomulme")


## Yukarıdan kor ve kıymık dökülür: üstteki ağaç yanarak kopmaktadır.
func trickle() -> void:
	for i in 4:
		GameFeel.spawn_dust(self, player.global_position + Vector2((i - 1.5) * 18, -96 + (i % 2) * 14), 0.7)
	var field := GameFeel.debris(self)
	if field != null:
		field.shards(player.global_position + Vector2(0, -110), 1, [Color("b23a17"), Color("ee7a22"), Color("2b2328")] as Array[Color], 7)


func drop_boulder() -> void:
	var rock := Sprite2D.new()
	rock.texture = BURNING_LOG
	rock.scale = Vector2(1.15, 1.3)
	rock.rotation_degrees = -34.0
	rock.z_index = 3
	rock.position = player.global_position + Vector2(-18, -210)
	AudioManager.play_at(&"dal_kirilma", player.global_position)
	add_child(rock)
	var fall := create_tween()
	fall.tween_property(rock, "position", player.global_position + Vector2(0, -15), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.parallel().tween_property(rock, "rotation_degrees", -3.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_callback(_crush)
	fall.tween_interval(3.0)
	fall.tween_callback(rock.queue_free)


func _crush() -> void:
	for i in 5:
		GameFeel.spawn_dust(self, player.global_position + Vector2((i - 2) * 16, -10), 1.6)
	GameFeel.shake(9.0)
	AudioManager.play_at(&"wood_break", player.global_position)
	GameFeel.spawn_particles(self, player.global_position + Vector2(0, -14), 1, Color(1.0, 0.5, 0.16), 18)
	GameFeel.burst(self, player.global_position + Vector2(0, -20), Color(1.0, 0.82, 0.4)) # Kut savrulur
	player.last_ground_position = (PIT + Vector2(4.5, 0)) * TILE
	player.die()


## Ağacın dibinde ilk diriliş: alp diz çökmüş uyanır, kutu ağaçtan göğsüne döner. Ardından Asena konuşur.
func _come_back() -> void:
	var asena: Asena = $YalnizAgac.asena
	asena.monitoring = false
	asena.lines = asena.lines.slice(1) # Sözünü sahne söyler, bir daha söylenmez
	is_scene_playing = true
	player.set_physics_process(false)
	player.visual.play(&"Spirit")
	await play_scene(&"donus")
	GameManager.set_flag(RETURNED)
	asena.monitoring = true


## İlk dirilişte ağacın Asena'sı alp'e bakar; sözü alttaki şeritte okunur.
func greet_asena() -> void:
	var asena: Asena = $YalnizAgac.asena
	asena.visual.scale.x = signf(player.global_position.x - asena.global_position.x)
	asena.appear()
	AudioManager.play_at(&"asena", asena.global_position)


func return_kut() -> void:
	var tree := $YalnizAgac as Node2D
	var home := player.spirit.home()
	for i in 14:
		var mote := Sprite2D.new()
		mote.texture = KutGocu.LIGHT
		mote.scale = Vector2.ONE * 0.11
		mote.modulate = player.spirit.target_color
		mote.z_index = 4
		mote.position = tree.global_position + Vector2(randf_range(-46, 46), randf_range(-120, -60))
		add_child(mote)
		var way := create_tween()
		way.tween_interval(i * 0.06)
		way.tween_property(mote, "position", home, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		way.tween_callback(mote.queue_free)


func stand_up() -> void:
	GameFeel.burst(self, player.spirit.home(), player.spirit.target_color)
	player.set_physics_process(true)
	player.visual.play(player.state_machine.current.name)


func _on_player_died() -> void:
	if GameManager.checkpoint_level == scene_file_path:
		await super()
	else: # Ağaçtan önce: yalnızca odanın başı, Kut yerinde kalır
		AudioManager.stop_music()
		AudioManager.play(&"player_death")
		await death_screen.play()
		restart()
		death_screen.finish()


func restart() -> void:
	super()
	_empty_flask()
	_hold_guard()
	for scout in scouts:
		scout.hitbox.tempo = slow_tempo
	guard.hitbox.tempo = slow_tempo
	if GameManager.has_flag(COLLAPSED) and not GameManager.has_flag(RETURNED):
		$YalnizAgac.asena.say_next(GirisMetni.DONUS)
		if is_node_ready() and GameManager.checkpoint_level == scene_file_path:
			_come_back()


func rest(tree: SacredTree) -> void:
	super(tree)
	_done[&"agac"] = true
	_flash = &"dinlendin"
	_flash_left = 3.5
	_empty_flask()


func _empty_flask() -> void:
	if not GameManager.has_flag(TulumPickup.FLAG):
		player.flask.set_charges(0)


func _on_bridge_lowered() -> void:
	if not bow.is_spent and bow.is_taken(): # Son ok yayı da götürür; elde ya da sırtta
		bow.spend()
		AudioManager.play_at(&"plank_crack", player.global_position)
		hud.queue_subtitle(GirisMetni.KIRIS) # Yayın kendi sözü okunuyorsa ardından


## Bölümün sonu: alp yanan kapıdan içeri yürür, Oba'nın varış sahnesi (ObaVaris) açılır. Dönüş yoktur.
func _finish() -> void:
	if ScreenFade.is_busy or player.input_locked:
		return
	player.input_locked = true
	hud.set_cinematic(true)
	_slide_bars(1.0)
	ScreenFade.preload_scene(GameManager.OBA)
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	player.facing = 1
	player.visual.set_facing(1)
	player.visual.play(&"Run")
	# Kamera alp'in önüne geçer: kapı, tuğ ve dilek ağacı görünür
	var rig := ObaVaris.RemoteCamera.new()
	rig.setup(player, player.camera.get_screen_center_position())
	add_child(rig)
	rig.glide(gate_view + Player.CAMERA_REST, 3.0)
	AudioManager.play_ambience(ash_ambience, 3.0)
	AudioManager.play(&"oba_varis")
	var goal := gate_view.x + ObaVaris.ENTER_X
	var walk := create_tween()
	walk.tween_property(player, "global_position:x", goal, absf(goal - player.global_position.x) / 92.0)
	await walk.finished
	player.visual.play(&"Idle")
	await get_tree().create_timer(1.0, false).timeout
	GameManager.leave_giris()
	GameManager.set_flag(ObaVaris.FLAG)
	UI.mark_giris_seen()
	SaveManager.save_game()
	ScreenFade.melt_scene(GameManager.OBA, 0.4 if UI.is_calm() else 1.6)


# --- İpuçları -------------------------------------------------------------------------------------------------------

func _watch_stamina(delta: float) -> void:
	_flash_left -= delta
	if player.stamina.is_empty() and not _done.has(&"dayaniklilik"):
		_done[&"dayaniklilik"] = true
		_flash = &"dayaniklilik"
		_flash_left = 4.5
	if player.state_machine.current.name == &"Block":
		_block_time += delta


## Şu an önünde durulan engelin ipucu; engel geçilince boşalır.
func _find_lesson() -> StringName:
	var x := column()
	if player.horse == null and x < COLUMN.duz and _wants_kimiz():
		return &"kimiz"
	if x < COLUMN.iskele:
		return &"yuru" if x < 14.0 else &"zipla" if x > COLUMN.iskele - 8.0 else &""
	if x < COLUMN.bozkir:
		return &"in_asagi" if player.global_position.y < 16.0 * TILE else &""
	if x < COLUMN.manzara:
		if $TikacKaya.state == FallingStalactite.State.WARNING:
			return &"geri_takla"
		return &"takla" if x < COLUMN.kutuk and x > COLUMN.kutuk - 8.0 else &""
	if x < COLUMN.kopru:
		return _find_post_lesson(x)
	if x < COLUMN.cadir:
		return _find_guard_lesson()
	if x < COLUMN.yarik:
		var has_ash := GameManager.quick_slots[0] == "kece_kulu" and GameManager.goods_count("kece_kulu") > 0
		return &"kemer" if has_ash and not _done.get(&"kemer", false) and player.health.current < player.health.max_health else &""
	if x < COLUMN.dusus:
		return _find_bow_lesson()
	if x < COLUMN.agac:
		return _find_spirit_lesson(x)
	if x < COLUMN.duz:
		return &"agac" if x < COLUMN.cukur and x > COLUMN.agac + 2.5 and not _done.get(&"agac", false) and GameManager.checkpoint_level != scene_file_path else &""
	if player.horse != null and taming.step == AtAlistirma.Step.RIDE:
		return &"at_vur" if x > COLUMN.golgeler else &"at_dortnal"
	return taming.lesson


func _wants_kimiz() -> bool:
	return player.flask.charges > 0 and player.health.current < player.health.max_health * kimiz_ratio and player.can_interact()


func _find_post_lesson(x: float) -> StringName:
	for post: CurukKazik in [$KazikHafif, $KazikAgir, $KazikHava]:
		var gap := post.global_position.x / TILE - x
		if not post.is_broken and gap > 0.0 and gap < 7.0:
			return [&"hafif", &"agir", &"hava"][post.kind]
	return &"golge" if scouts.any(func(enemy: Enemy) -> bool: return is_instance_valid(enemy) and not enemy.is_dead() and absf(enemy.global_position.x / TILE - x) < 7.0) else &""


func _find_guard_lesson() -> StringName:
	if guard.is_dead() or not _has_seen(&"bekci"):
		return &""
	if guard.state_machine.current.name == &"Stunned":
		return &"bitir"
	return &"blok" if _block_time < 0.5 else &"savustur"


func _find_bow_lesson() -> StringName:
	if bridge.is_down or not bow.is_taken():
		return &""
	if player.borrowed != bow.bow:
		return &"ip_yay"
	return [&"ip_duz", &"ip_capraz", &"ip_yukari"][bridge.ropes.find_custom(func(rope: KopruIpi) -> bool: return not rope.is_cut)]


func _find_spirit_lesson(x: float) -> StringName:
	var is_out := player.is_spirit_out()
	var next_veil := 0
	for veil: SpiritVeil in [$Perde1, $Perde2]:
		if not veil.is_open:
			next_veil = 1 if veil == $Perde1 else 2
			break
	var shade: Enemy = $KaraGolge3
	if shade.state_machine.current.name == &"Stunned" and not shade.is_dead():
		return &"bitirici" if not is_out else &"ruh_don"
	if next_veil == 0:
		return &"ruh_don" if is_out else &""
	if next_veil == 1:
		return &"ruh_uc" if is_out else &"ruh_cik"
	if x < 652.0:
		return &"ruh_don" if is_out else &""
	return &"ruh_cik" if not is_out else &"ruh_uc" if shade.is_dead() else &"kopar"


func _show_lesson(id: StringName, delta: float) -> void:
	if id != _lesson:
		_lesson = id
		_stuck = 0.0
	if id in URGENT or not _is_telling():
		_stuck = maxf(_stuck, 0.0) + delta
	else:
		_stuck = -1.0
	var wanted := id if id != &"" and _stuck >= float(GirisMetni.LESSONS[id][0]) else &""
	if wanted == _shown:
		return
	_shown = wanted
	if wanted != &"":
		UI.write(tip_label, GirisMetni.LESSONS[wanted][1])
		AudioManager.play(&"ui_move")
	create_tween().tween_property(tip_box, "modulate:a", 1.0 if wanted != &"" else 0.0, 0.0 if UI.is_calm() else 0.18)


# --- Kısa sahneler --------------------------------------------------------------------------------------------------

func _has_seen(id: StringName) -> bool:
	return GameManager.has_flag(SCENE + id)


## `GirisMetni.SCENES` içindeki adımları sırayla oynatır; bu sırada alp tuşlara tepki vermez.
func play_scene(id: StringName) -> void:
	is_scene_playing = true
	hud.subtitle_label.hide()
	GameManager.set_flag(SCENE + id)
	player.input_locked = true
	player.velocity.x = 0.0
	hud.set_cinematic(true)
	_slide_bars(1.0)
	_hold_enemies(true)
	_scene_tweens.clear()
	var beats: Array = GirisMetni.SCENES[id]
	var is_last := id == &"birakilis"
	var skip: SceneSkip = null if id == &"gomulme" or is_last and Tutanlar.ENDING not in UI.endings_seen else SceneSkip.attach(self) # Çukurdaki ölüm üç saniyedir, geçilmez
	for beat: Dictionary in beats:
		if skip == null:
			await get_tree().create_timer(beat.at, false).timeout
		else:
			await skip.wait(beat.at)
		if not is_inside_tree():
			return
		if skip != null and skip.is_skipped:
			if is_last:
				break
			if QUICK.has(StringName(beat.get("do", ""))):
				call(QUICK[StringName(beat.do)])
			continue
		if beat.has("do"):
			call(beat.do)
		if beat.has("sound"):
			AudioManager.play(StringName(beat.sound))
		if beat.has("shake"):
			GameFeel.shake(beat.shake)
		if beat.has("look"):
			_scene_tween().tween_property(player.camera, "position", player.camera_rest + beat.look, 0.0 if UI.is_calm() else 1.2) \
					.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if beat.has("close"):
			_scene_tween().tween_property(player.camera, "close_up", beat.close, 0.0 if UI.is_calm() else 1.1) \
					.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if beat.has("line"):
			_say(beat.line, beat.get("speaker", false))
	if is_last: # Taşların karesi son sahnesindedir
		SonSahnesi.ending = Tutanlar.ENDING
		ScreenFade.change_scene(SON)
		return
	if skip != null:
		if skip.is_skipped:
			_settle()
			if id == &"dusus":
				fell_now()
		skip.done()
	create_tween().tween_property(player, "spirit_follow", 1.0, 0.0 if UI.is_calm() else 0.8)
	_slide_bars(0.0)
	_hold_enemies(false)
	hud.set_cinematic(false)
	player.input_locked = false
	is_scene_playing = false


func _scene_tween() -> Tween:
	var tween := create_tween()
	_scene_tweens.append(tween)
	return tween


## Geçilen sahnenin ardından kamera, söz, ruh ve Asena sahnenin sonundaki yerine oturur.
func _settle() -> void:
	for tween in _scene_tweens:
		tween.kill()
	if _line_tween != null:
		_line_tween.kill()
	asena_line.modulate.a = 0.0
	player.camera.set(&"close_up", 0.0)
	if is_instance_valid(_asena):
		_asena.queue_free()
	if _drift != null:
		_drift.kill()
	if player.is_spirit_out():
		player.spirit.global_position = player.spirit.home() + SPIRIT_END
	else:
		player.camera.position = player.camera_rest
	player.camera.reset_smoothing()


## Sahne oynarken alp'in ardından gelen gölgeler olduğu yerde kalır, vurmaz.
func _hold_enemies(is_held: bool) -> void:
	for enemy: Node in get_tree().get_nodes_in_group(&"enemies"):
		if enemy != guard:
			enemy.process_mode = Node.PROCESS_MODE_DISABLED if is_held else Node.PROCESS_MODE_INHERIT


func _slide_bars(share: float) -> void:
	var tween := create_tween().set_parallel()
	for bar in bars:
		tween.tween_property(bar, "scale:y", share, 0.0 if UI.is_calm() else 0.4)


func _say(line: String, is_speech: bool) -> void:
	hud.clear_subtitle() # İki söz aynı yerdedir; hikâyeninki öne geçer
	asena_line.text = ("— " if is_speech else "") + tr(line)
	asena_line.theme_type_variation = &"SpeakerLabel" if is_speech else &"SpeechLabel"
	if _line_tween != null:
		_line_tween.kill()
	var tween := create_tween()
	_line_tween = tween
	tween.tween_property(asena_line, "modulate:a", 1.0, 0.5)
	tween.tween_interval(maxf(2.4, tr(line).length() / read_speed))
	tween.tween_property(asena_line, "modulate:a", 0.0, 0.5)


func silence_axe() -> void:
	_axe_left = INF


func fell_tree() -> void:
	vadi.fell()
	AudioManager.play(&"agac_devrilme")


func fell_now() -> void:
	vadi.fell(true)


func burn_now() -> void:
	vadi.lit = 0.0
	vadi.burn(true)
	_set_mood(1, 0.0)


func start_axe() -> void:
	_axe_left = 0.0


func raise_kuts() -> void:
	vadi.rise_kuts()


func burn_oba() -> void:
	vadi.burn()
	_set_mood(1, 4.0)


## Göğe çekilen ruh ulumayla durur, bedene geri iner.
func howl() -> void:
	if _drift != null:
		_drift.kill()
	GameFeel.burst(self, player.spirit.global_position, player.spirit.target_color)
	_drift = create_tween()
	_drift.tween_interval(0.5)
	_drift.tween_property(player.spirit, "global_position", player.spirit.home() + SPIRIT_END, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Kutu çekilmeye başlar: alp göğsünü tutar, ayak uçlarına kalkar, yüzünden kan çekilir.
func pull_kut() -> void:
	player.visual.play(&"Kopus")
	AudioManager.play_at(&"kut_stretch", player.global_position)
	var glow := create_tween()
	glow.tween_interval(0.6)
	glow.tween_callback(func() -> void: GameFeel.spawn_particles(self, player.spirit.home(), -player.facing, player.spirit.target_color, 10))
	glow.tween_interval(0.4)
	glow.tween_callback(func() -> void: GameFeel.spawn_particles(self, player.spirit.home(), player.facing, player.spirit.target_color, 14))


## Kut bedenden kopar: ruh ilk kez dışarı çıkar ve sahne bitince oyuncunun elinde kalır.
func tear_kut() -> void:
	player.is_kut_bound = false
	player.spirit_follow = 0.5 # Yükselen ruh da diz çöken beden de ekranda kalsın
	hud.get_node(^"TinBar").visible = true
	player.tin.gain(player.tin.max_tin)
	player.state_machine.transition_to(&"Spirit")
	player.visual.play_rift()
	_drift = create_tween() # Öbür ışıkların ardından göğe
	_drift.tween_property(player.spirit, "global_position", player.spirit.home() + Vector2(-26, -128), 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	GameFeel.burst(self, player.spirit.home(), player.spirit.target_color)


## Ulumanın geldiği yer: bu kez ses yok, ruh asılı kalır, bozkır susar.
func hold_breath() -> void:
	player.keep_spirit_out(true)
	if _drift != null:
		_drift.kill()
	AudioManager.play_ambience(null)


## Ruhu bedene bağlayan ip kopar, kopan uç bedenden yukarı çözülür.
func cut_cord() -> void:
	GameFeel.burst(self, player.spirit.home(), player.spirit.target_color)
	create_tween().tween_property(player.spirit, "cord", 0.0, 1.5).from(0.98).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## Tutan yok: alp'in kutu ötekiler gibi göğe çekilir, yükseldikçe bir ışığa döner.
func rise_away() -> void:
	AudioManager.play(&"kut_goc")
	var spirit := player.spirit
	var mote := Sprite2D.new()
	mote.texture = KutGocu.LIGHT
	mote.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mote.modulate = Color(spirit.target_color, 0.0)
	mote.scale = Vector2.ONE * 0.5
	mote.z_index = 5
	mote.position = spirit.global_position
	add_child(mote)
	var way := create_tween().set_parallel()
	for node: Node2D in [spirit, mote]:
		way.tween_property(node, "global_position", spirit.global_position + Vector2(-34, -330), 4.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	way.tween_property(spirit.sprite, "modulate:a", 0.0, 1.8).set_delay(1.0)
	way.tween_property(mote, "modulate:a", 0.9, 1.4).set_delay(0.7)
	way.tween_property(mote, "scale", Vector2.ONE * 0.16, 2.6).set_delay(1.8)


## Boş beden yana devrilir; ruhun gördüğü gök rengi dünyadan çekilir.
func fall_empty() -> void:
	player.set_spirit_sight(false)
	player.visual.play(&"Dead")
	AudioManager.play_at(&"body_fall", player.global_position)


## Asena başını kaldırıp ulur; sesi çıkmaz.
func howl_mute() -> void:
	_asena.sprite.play(&"Howl")


func show_asena() -> void:
	_asena = ASENA.instantiate()
	_asena.position = player.global_position + Vector2(58, 0)
	_asena.monitoring = false
	add_child(_asena)
	_asena.appear()
	_asena.visual.scale.x = -1.0
	AudioManager.play_at(&"asena", _asena.global_position)


func hide_asena() -> void:
	_asena.sprite.play(&"Vanish")
