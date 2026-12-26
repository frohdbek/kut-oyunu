class_name KokunDibi
extends Level
## Kökün dibi (docs/uc_son.md): kara düğüm, zincirli han, boş taht ve yüzü boş taş. Üç son da burada, menüsüz seçilir.
## Alp: taşın yanında etkileşimi basılı tut. Han: birlik açıkken boş tahtın önünde basılı tut. Kam: hanın zincirini
## çöz, sonra ruh dışarıdayken ağır saldırıyı basılı tut, ip kesilsin. `hold_time` dolmadan bırakan vazgeçmiş olur.
## Buraya inince oyun kaydedilir ve kayıt buradan sürer: bir sonu gören oyuncu dönüp öbürlerini dener.

signal chosen(id: StringName)

const ENDING := "res://scenes/ui/son_sahnesi.tscn"

@export_group("Seçim")
@export var hold_time := 3.0
@export var release_rate := 2.5 ## Bırakınca halkanın boşalma hızı, dolmanın katı
@export var drum_every := 0.75 ## Basılı tutarken davulun arası, sn
@export var tint_alp := Color(0.96, 0.83, 0.43)
@export var tint_kam := Color(0.62, 0.92, 1.0)
@export var tint_han := Color(0.95, 0.3, 0.18)

@export_group("Sözler")
@export_multiline var throne_line := "Taht boş. Kutu bedeniyle bir olmayan oturamaz.  {unity}"
@export_multiline var bond_line := "Adını bilmediğin borcu ödeyemezsin."
@export_multiline var silent_line := "Borcu veren daha konuşmadı."
@export_multiline var question_line := "Ya sen, ya onlar."
@export_multiline var cut_hint := "{heavy_attack} basılı tut: ruhunu bedenine bağlayan ipi kes"
@export_multiline var leave_hint := "{spirit} ile ruhunu çıkar, {heavy_attack} basılı tut: ipi kes"
@export_multiline var name_line := "Kayın Alp. Ben."

var choice := &"" ## Şu an basılı tutulan son
var progress := 0.0
var words: SceneBars ## Seçim sahnesinin şeritleri
var is_chosen := false

var _armed := &"" ## Tuşa burada basıldı; başka yerde basılıp taşınan tuş sayılmaz
var _drum_left := 0.0
var _held_tin := 0.0
var _asena_x := 0.0
var _stone_rest := Vector2.ZERO
var _cord := Color.WHITE

@onready var han: KokHan = $Han
@onready var stone: Node2D = $BosTas
@onready var stone_look: Interactable = $BosTas/Look
@onready var throne_look: Interactable = $BosTaht/Look
@onready var throne: Node2D = $BosTaht
@onready var knot: Node2D = $KaraDugum
@onready var root_sprite: CanvasItem = $DevKok
@onready var asena: Asena = $Asena
@onready var ring: SecimHalkasi = $Halka
@onready var shade: ColorRect = $Karartma/Fill


func _ready() -> void:
	super()
	_asena_x = asena.position.x
	_stone_rest = stone.position
	_cord = player.spirit.cord_color
	asena.lines = PackedStringArray(["Seni buraya ilk ben getirmedim. Atalarını buradan ben çıkarmıştım.", "Taş, taht, ip. Üçü de senin elinde. Acele etme."])
	asena.spoke.connect(hud.show_subtitle)
	han.spoke.connect(hud.show_subtitle)
	han.freed.connect(_on_han_freed)
	UI.write(stone_look.prompt, "{interact} basılı tut: Taşı düğümün üstüne dik")
	UI.write(throne_look.prompt, "{interact} basılı tut: Tahta otur")
	throne_look.interacted.connect(_on_throne_touched)
	GameManager.resume_level = scene_file_path
	SaveManager.save_game()


func _physics_process(delta: float) -> void:
	super(delta)
	if is_chosen:
		return
	var wish := _wish()
	if wish != &"" and (wish == choice or progress <= 0.0):
		choice = wish
		_held_tin = player.tin.current if progress <= 0.0 else _held_tin
		player.tin.gain(maxf(_held_tin - player.tin.current, 0.0)) # Seçim sürerken Tin tükenip onu bölmez
		progress = minf(progress + delta / hold_time, 1.0)
		_drum_left -= delta
		if _drum_left <= 0.0:
			_drum_left = drum_every
			AudioManager.play(&"kam_davul_kalin")
			GameFeel.shake(0.6 + progress * 1.6)
	elif progress > 0.0:
		progress = maxf(progress - delta * release_rate / hold_time, 0.0)
		_drum_left = 0.0
	_preview()
	if progress >= 1.0:
		_choose(choice)
	elif progress <= 0.0:
		choice = &""


## Oyuncunun şu an bilerek tuttuğu seçim; boşsa hiçbiri.
func _wish() -> StringName:
	if player.input_locked or player.is_dead() or ScreenFade.is_busy:
		_armed = &""
		return &""
	if player.is_spirit_out():
		if Input.is_action_just_pressed(&"heavy_attack"):
			_armed = &"kam"
			_refuse_cut()
		if _armed != &"kam" or not Input.is_action_pressed(&"heavy_attack") or not han.is_free:
			return &""
		return &"kam"
	if Input.is_action_just_pressed(&"interact"):
		_armed = _spot()
	if not Input.is_action_pressed(&"interact") or _armed == &"" or _armed != _spot():
		return &""
	return _armed


## Bedenin durduğu yer: taşın yanı ya da (birlik açıkken) tahtın önü.
func _spot() -> StringName:
	if not player.can_interact() or absf(player.velocity.x) > 5.0:
		return &""
	if stone_look.player != null:
		return &"alp"
	if throne_look.player != null and player.is_united:
		return &"han"
	return &""


## İp gerilir ama kopmaz.
func _refuse_cut() -> void:
	if han.is_free:
		return
	AudioManager.play_at(&"kut_stretch", player.spirit.global_position)
	GameFeel.shake(2.0)
	hud.show_subtitle(silent_line if Taniklar.is_complete() else bond_line)


func _on_throne_touched() -> void:
	if not player.is_united:
		hud.show_subtitle(throne_line)
		AudioManager.play(&"ui_move")


## Basılı tutarken olacak olan görünür; bırakınca her şey yerine döner.
func _preview() -> void:
	ring.progress = progress
	shade.color.a = 0.45 * progress
	for look: Interactable in [stone_look, throne_look]: # Halka yazının yerini alır; yazı kızıl ışıkta da okunur
		look.prompt.self_modulate = Color(GameFeel.unlit_color(Color.WHITE), 1.0 if progress <= 0.0 else 0.0)
	var push := progress * progress
	stone.position = _stone_rest
	stone.rotation = 0.0
	player.spirit.cord_color = _cord
	asena.position.x = _asena_x
	match choice:
		&"alp":
			ring.color = tint_alp
			ring.global_position = stone.global_position + Vector2(0, -62)
			stone.position = _stone_rest + Vector2(randf_range(-0.6, 0.6), -10.0 * push)
		&"han":
			ring.color = tint_han
			ring.global_position = throne.global_position + Vector2(0, -124)
			asena.position.x = _asena_x - 60.0 * push # Bozkurt geri geri çekilir
		&"kam":
			ring.color = tint_kam
			ring.global_position = player.spirit.global_position + Vector2(0, -34)
			player.spirit.cord_color = _cord.lerp(Color(1.0, 0.35, 0.25, 1.0), progress)


func _on_han_freed() -> void:
	await _wait(3.4)
	var carved: Node2D = $Damga
	carved.position = stone.position # Boyun damgası boş taşa kazınır
	carved.modulate = Color(2.2, 2.0, 1.4, 0.0)
	carved.show()
	create_tween().tween_property(carved, "modulate", Color.WHITE, 1.6)
	create_tween().tween_property($BosTas/Sprite, "modulate:a", 0.0, 1.6)
	AudioManager.play_at(&"offering", stone.global_position)
	await _wait(2.4)
	hud.show_subtitle(question_line)
	AudioManager.play(&"erlik_roar")
	GameFeel.shake(4.0)
	await _wait(3.6)
	if not is_chosen:
		player.tin.reset() # Zincir Tin'i tüketmiştir; ip kesilecekken ruh çıkabilsin
		hud.show_subtitle(cut_hint if player.is_spirit_out() else leave_hint)


func _choose(id: StringName) -> void:
	is_chosen = true
	player.input_locked = true
	player.tin.is_draining = false
	player.velocity = Vector2.ZERO
	pause_menu.process_mode = Node.PROCESS_MODE_DISABLED
	heybe.process_mode = Node.PROCESS_MODE_DISABLED
	ring.hide()
	stone_look.enabled = false
	throne_look.enabled = false
	hud.subtitle_label.hide()
	hud.set_cinematic(true)
	chosen.emit(id)
	SonSahnesi.ending = id
	await call("_end_" + id)
	if is_inside_tree():
		ScreenFade.change_scene(ENDING)


## Boş taş kalkar, düğümün üstüne iner; çürüme durur.
func _end_alp() -> void:
	var tween := create_tween()
	tween.tween_property(stone, "position", knot.position + Vector2(0, -110), 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(stone, "position", knot.position + Vector2(0, -34), 0.22).set_ease(Tween.EASE_IN)
	await tween.finished
	GameFeel.slam(self, knot.global_position, 7.0)
	AudioManager.play_at(&"albasti_slam", knot.global_position)
	shade.color.a = 0.0
	knot.get_node(^"Sprite").pause()
	create_tween().tween_property(knot, "modulate", Color(0.45, 0.45, 0.5), 1.2)
	create_tween().tween_property(root_sprite, "modulate", Color(1.15, 1.35, 0.95), 2.2)
	await _wait(3.4)


## Alp adını söyler, ruhunu bedenine bağlayan ip kopar. Beden diz çökmüş kalır, soluğu durur.
func _end_kam() -> void:
	player.set_physics_process(false)
	words = SceneBars.new() # Arayüz gizlidir, alp'in sözü alttaki şeritte
	add_child(words)
	words.open()
	words.say(name_line)
	await _wait(2.6)
	player.spirit.cord_color = Color(1, 1, 1, 0)
	AudioManager.play(&"kut_snap")
	GameFeel.shake(6.0)
	GameFeel.burst(self, player.spirit.home(), tint_kam)
	shade.color.a = 0.0
	player.visual.process_mode = Node.PROCESS_MODE_DISABLED # Beden kıpırdamaz
	await _wait(1.6)
	var tween := create_tween().set_parallel()
	tween.tween_property(player.spirit, "global_position", player.spirit.global_position + Vector2(0, -190), 3.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(player.spirit, "modulate:a", 0.0, 3.2)
	await tween.finished
	await _wait(1.0)


## Alp tahta oturur, boş taş altına girer; bozkurt gider.
func _end_han() -> void:
	player.set_physics_process(false)
	asena.monitoring = false
	asena.sprite.play(&"Vanish")
	var tween := create_tween()
	tween.tween_property(player, "global_position", throne.global_position + Vector2(0, -26), 0.9).set_trans(Tween.TRANS_SINE)
	await tween.finished
	player.visual.process_mode = Node.PROCESS_MODE_DISABLED
	player.visual.sprite.play(&"Ride")
	player.z_index = 1
	tween = create_tween()
	tween.tween_property(stone, "position", throne.position + Vector2(0, 14), 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await tween.finished
	AudioManager.play(&"erlik_roar")
	GameFeel.slam(self, throne.global_position, 5.0)
	create_tween().tween_property(player.visual, "modulate", Color(1.6, 0.45, 0.35), 1.6)
	await _wait(2.6)


func _wait(duration: float) -> void:
	await get_tree().create_timer(duration, false).timeout
