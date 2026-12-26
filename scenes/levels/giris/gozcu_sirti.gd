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
const URGENT: Array[StringName] = [&"geri_takla", &"bitir", &"bitirici", &"at_sol", &"at_sag"] ## Hikâye sözünü beklemeyen ipuçları
const ASENA := preload("res://scenes/npcs/asena.tscn")
const COLUMN := { ## Bölümün işaretli sütunları, karo
	iskele = 21.0, dar_gecit = 36.0, kutuk = 45.5, manzara = 67.0, kazik = 73.0, balbal = 94.0, kopru = 112.0,
	cadir = 141.0, yarik = 153.0, kiris = 176.0, dusus = 188.0, agac = 216.0, cukur = 233.0, duz = 256.0,
	golgeler = 300.0, oba = 339.0, son = 358.0,
}
## Odaların başı: ağaca kadar ölen alp burada uyanır.
const ROOMS: Array[Vector2] = [Vector2(10, 20), Vector2(37, 21), Vector2(73, 22), Vector2(111, 22), Vector2(142, 22),
		Vector2(152, 22), Vector2(187, 22), Vector2(217, 22)]
const PIT := Vector2(240, 33) ## Çöken yolun dibi: düşen Kut burada parlar

@export var moods: Array[FloorLook] ## Alacakaranlık, gece, yanan ufuk
@export var sky_tints: Array[Color] = [Color(1.0, 0.86, 0.86), Color(0.8, 0.85, 1.0), Color(1.1, 0.62, 0.56)]
@export var steppe_tints: Array[Color] = [Color(0.34, 0.42, 0.75), Color(0.32, 0.45, 0.85), Color.WHITE] ## Yangından önce bozkırın yanıkları sönük
@export var axe_every := 2.4 ## Vadiden gelen balta seslerinin arası, sn
@export var pit_kut := 40 ## Kut'u kalmamış alp'e çukurda düşecek pay
@export var log_width := 34.0 ## İlk kütüğün vuran boyu: takla rahat yetişsin, px
@export var trap_damage := 16.0
@export var slow_tempo := 0.7 ## İlk gölgelerin saldırı hızı
@export var read_speed := 16.0 ## Kısa sahnedeki sözün ekranda kalışı: saniyede okunan harf
@export var kimiz_ratio := 0.65 ## Can bu orandan azalınca kımız ipucu çıkar

var room := 0
var is_scene_playing := false

var _done: Dictionary[StringName, bool] = {}
var _lesson := &""
var _shown := &""
var _stuck := 0.0 ## Aynı engelin önünde geçen süre
var _flash := &"" ## Kısa süre gösterilen söz (dayanıklılık)
var _flash_left := 0.0
var _axe_left := 1.2
var _block_time := 0.0
var _risen: Array[Enemy] = []
var _asena: Asena

@onready var vadi: UzakVadi = $UzakVadi
@onready var bridge: AsmaKopru = $Kopru
@onready var bow: OduncYay = $OduncYay
@onready var taming: AtAlistirma = $AtAlistirma
@onready var guard: Enemy = $KalkanliGolge1
@onready var gate: ShortcutGate = $KopruKapisi
@onready var pit: FalseGround = $CokenYol
@onready var tip_layer: CanvasLayer = $Tip
@onready var tip_box: Control = $Tip/Center/Box
@onready var tip_label: Label = $Tip/Center/Box/Label
@onready var bars: Array[ColorRect] = [$Tip/Top, $Tip/Bottom]
@onready var asena_line: Label = $Tip/Line


func _ready() -> void:
	room = _saved_room()
	spawn_point.global_position = ROOMS[room] * TILE
	super()
	tip_box.modulate.a = 0.0
	guard.died.connect(func(_enemy: Enemy) -> void: gate.open())
	bridge.lowered.connect(_on_bridge_lowered)
	bow.taken.connect(func() -> void: hud.show_subtitle(GirisMetni.YAY))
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


## Akşam bağlanan at gece yoktur: kazıkta kopuk ip kalmıştır. Yarım kalmış eski girişlerde akşam hiç yaşanmadı.
func _remember_dusk() -> void:
	if not GameManager.has_flag(GameManager.SLEPT):
		$KopukIp.queue_free()
		$KopukIpSozu.queue_free()
		return
	$KopukIpSozu.lines = PackedStringArray(GirisMetni.KOPUK_IP)
	taming.expect_rider()
	if room == 0 and not GameManager.has_flag(AWAKE):
		_wake_up()


func _wake_up() -> void:
	GameManager.set_flag(AWAKE)
	hud.set_cinematic(true)
	player.input_locked = true
	player.facing = 1
	player.visual.set_facing(1)
	player.set_physics_process(false)
	player.visual.play(&"Spirit") # Oturduğu yerde uyuyakalmış
	await get_tree().create_timer(1.1, false).timeout
	AudioManager.play_at(&"horse_neigh", player.global_position + Vector2(230, 0)) # Doğuda, karanlıkta
	await get_tree().create_timer(1.3, false).timeout
	player.set_physics_process(true)
	player.visual.play(player.state_machine.current.name)
	player.input_locked = false
	hud.set_cinematic(false)
	hud.show_title(display_name)


## Yarım kalan oyuna dönünce geride kalanlar açık durur.
func _restore_progress() -> void:
	player.is_kut_bound = not _has_seen(&"dusus")
	hud.get_node(^"TinBar").visible = not player.is_kut_bound
	if _has_seen(&"kesilen_agac"):
		vadi.fell(true)
	var x := player.global_position.x / TILE
	if x > COLUMN.cadir:
		gate.open(true)
	if x > COLUMN.kiris:
		bridge.open(true)
		bow.spend()
		vadi.burn(true)
	if GameManager.has_flag(COLLAPSED):
		pit.by_foot = false
		pit.open(true)
	_set_mood(2 if x > COLUMN.kiris else 1 if _has_seen(&"kesilen_agac") or GameManager.has_flag(GameManager.SLEPT) else 0, 0.0)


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
	_show_lesson(_flash if _flash_left > 0.0 else &"" if hud.title_label.visible else _find_lesson(), delta)
	if not GameManager.has_flag(WATCH) and not hud.title_label.visible:
		GameManager.set_flag(WATCH)
		if room == 0:
			_say(GirisMetni.UYANIS if GameManager.has_flag(GameManager.SLEPT) else GirisMetni.NOBET, false)


## Hikâye sözü ekranda: öğretici yazı onun bitmesini bekler.
func _is_telling() -> bool:
	return asena_line.modulate.a > 0.01 or hud.subtitle_label.visible


## Saat değişir: ışık, hava ve göğün rengi.
func _set_mood(index: int, duration: float) -> void:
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
	if _has_seen(&"kesilen_agac") or is_scene_playing:
		return
	_axe_left -= delta
	if _axe_left <= 0.0:
		_axe_left = axe_every
		AudioManager.play(&"uzak_balta")


func _run_events() -> void:
	var x := column()
	if x > COLUMN.manzara and not _has_seen(&"kesilen_agac") and player.is_on_floor():
		play_scene(&"kesilen_agac")
	elif x > COLUMN.balbal and _risen.is_empty() and room == 2:
		_wake_balbals()
	elif x > COLUMN.dusus and not _is_telling() and not _has_seen(&"dusus") and player.is_on_floor():
		play_scene(&"dusus")
	elif not GameManager.has_flag(COLLAPSED) and player.global_position.y > 25.0 * TILE and absf(x - PIT.x) < 9.0 and player.is_on_floor():
		_bury()
	elif x > COLUMN.oba and taming.step != AtAlistirma.Step.GONE:
		_say(GirisMetni.AT_URKTU, false)
		taming.bolt((COLUMN.son + 30.0) * TILE)
	elif x > COLUMN.son and not _is_telling():
		_finish()
	if player.borrowed == bow.bow and player.arrows <= 0 and not bridge.is_down and get_tree().get_nodes_in_group(&"projectiles").is_empty():
		player.arrows = 5
		hud.show_subtitle(GirisMetni.SADAK)


func _wake_balbals() -> void:
	for balbal: SleepingBalbal in [$Balbal1, $Balbal2]:
		balbal.awaken()
		balbal.risen.died.connect(_on_enemy_died)
		balbal.risen.hitbox.tempo = slow_tempo
		_risen.append(balbal.risen)
	GameFeel.shake(3.0)


## Yol ilk kez çökünce kaya alp'in üstüne iner: ölüm ve Kut'un geri alınışı burada öğrenilir.
func _bury() -> void:
	GameManager.set_flag(COLLAPSED)
	pit.by_foot = false
	if GameManager.kut < pit_kut:
		GameManager.add_kut(pit_kut - GameManager.kut)
	for i in 5:
		GameFeel.spawn_dust(self, player.global_position + Vector2((i - 2) * 16, -10), 1.6)
	GameFeel.shake(9.0)
	AudioManager.play_at(&"boulder_roll", player.global_position)
	player.last_ground_position = (PIT + Vector2(4.5, 0)) * TILE # Tünelin önü: basamaklardan inen görür
	player.die()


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
	_risen.clear()
	for balbal: Node in [$Balbal1, $Balbal2]:
		balbal.reset()
		balbal.seal.hide()
	guard.hitbox.tempo = slow_tempo
	if GameManager.has_flag(COLLAPSED) and not GameManager.has_flag(RETURNED):
		$YalnizAgac.asena.say_next(GirisMetni.DONUS)


func rest(tree: SacredTree) -> void:
	super(tree)
	_done[&"agac"] = true
	_empty_flask()


func _empty_flask() -> void:
	if not GameManager.has_flag(TulumPickup.FLAG):
		player.flask.set_charges(0)


func _on_bridge_lowered() -> void:
	vadi.burn()
	_set_mood(2, 5.0)
	if player.borrowed == bow.bow: # Son ok yayı da götürür
		bow.spend()
		AudioManager.play_at(&"plank_crack", player.global_position)
		_say(GirisMetni.KIRIS, false)


## Bölümün sonu: Oba'nın başına geçilir, dönüş yoktur.
func _finish() -> void:
	if ScreenFade.is_busy:
		return
	GameManager.leave_giris()
	UI.mark_giris_seen()
	SaveManager.save_game()
	ScreenFade.sweep_scene(GameManager.OBA, 1)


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
		return &"yuru" if x < 13.0 else &"zipla"
	if x < COLUMN.dar_gecit:
		return &"in_asagi" if player.global_position.y < 16.0 * TILE else &""
	if x < COLUMN.manzara:
		if $TikacKaya.state == FallingStalactite.State.WARNING:
			return &"geri_takla"
		return &"takla" if x < COLUMN.kutuk else &""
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
		if GameManager.dropped_amount > 0 and GameManager.dropped_level == scene_file_path:
			return &"kut_geri"
		return &"agac" if x < COLUMN.cukur and not _done.get(&"agac", false) and GameManager.checkpoint_level != scene_file_path else &""
	if player.horse != null and taming.step == AtAlistirma.Step.RIDE:
		return &"at_vur" if x > COLUMN.golgeler else &"at_dortnal"
	return taming.lesson


func _wants_kimiz() -> bool:
	return player.flask.charges > 0 and player.health.current < player.health.max_health * kimiz_ratio and player.can_interact()


func _find_post_lesson(x: float) -> StringName:
	for post: CurukKazik in [$KazikHafif, $KazikAgir, $KazikHava]:
		if not post.is_broken and x < post.global_position.x / TILE:
			return [&"hafif", &"agir", &"hava"][post.kind]
	return &"golge" if _risen.any(func(enemy: Enemy) -> bool: return is_instance_valid(enemy) and not enemy.is_dead()) else &""


func _find_guard_lesson() -> StringName:
	if guard.is_dead():
		return &""
	if guard.state_machine.current.name == &"Stunned":
		return &"bitir"
	return &"blok" if _block_time < 0.5 else &"savustur"


func _find_bow_lesson() -> StringName:
	if bridge.is_down or player.borrowed != bow.bow:
		return &""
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
	if x < 200.0:
		return &"ruh_don" if is_out else &""
	return &"ruh_cik" if not is_out else &"ruh_uc" if shade.is_dead() else &"kopar"


func _show_lesson(id: StringName, delta: float) -> void:
	if id != _lesson:
		_lesson = id
		_stuck = 0.0
	if id in URGENT or not _is_telling():
		_stuck += delta
	elif _shown != &"":
		_stuck = 0.0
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
	for beat: Dictionary in GirisMetni.SCENES[id]:
		await get_tree().create_timer(beat.at, false).timeout
		if not is_inside_tree():
			return
		if beat.has("do"):
			call(beat.do)
		if beat.has("sound"):
			AudioManager.play(StringName(beat.sound))
		if beat.has("shake"):
			GameFeel.shake(beat.shake)
		if beat.has("look"):
			create_tween().tween_property(player.camera, "position", player.camera_rest + beat.look, 0.0 if UI.is_calm() else 1.2) \
					.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if beat.has("close"):
			create_tween().tween_property(player.camera, "close_up", beat.close, 0.0 if UI.is_calm() else 1.1) \
					.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		if beat.has("line"):
			_say(beat.line, beat.get("speaker", false))
	_slide_bars(0.0)
	hud.set_cinematic(false)
	player.input_locked = false
	is_scene_playing = false


func _slide_bars(share: float) -> void:
	var tween := create_tween().set_parallel()
	for bar in bars:
		tween.tween_property(bar, "scale:y", share, 0.0 if UI.is_calm() else 0.4)


func _say(line: String, is_speech: bool) -> void:
	asena_line.text = ("— " if is_speech else "") + line
	asena_line.theme_type_variation = &"StatLabel" if is_speech else &"LoreLabel"
	var tween := create_tween()
	tween.tween_property(asena_line, "modulate:a", 1.0, 0.5)
	tween.tween_interval(maxf(2.4, line.length() / read_speed))
	tween.tween_property(asena_line, "modulate:a", 0.0, 0.5)


func silence_axe() -> void:
	_axe_left = INF


func fell_tree() -> void:
	vadi.fell()
	AudioManager.play(&"agac_devrilme")


func scare_birds() -> void:
	for flock: GroundBirds in [$Birds1]:
		flock.scatter(player)


func turn_night() -> void:
	_set_mood(1, 2.5)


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
	hud.get_node(^"TinBar").visible = true
	player.tin.gain(player.tin.max_tin)
	player.state_machine.transition_to(&"Spirit")
	player.visual.play_rift()
	create_tween().tween_property(player.spirit, "global_position", player.spirit.home() + Vector2(-40, -34), 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	GameFeel.burst(self, player.spirit.home(), player.spirit.target_color)


func show_asena() -> void:
	_asena = ASENA.instantiate()
	_asena.position = player.global_position + Vector2(58, 0)
	_asena.monitoring = false
	add_child(_asena)
	_asena.appear()
	AudioManager.play_at(&"asena", _asena.global_position)


func hide_asena() -> void:
	_asena.sprite.play(&"Vanish")
