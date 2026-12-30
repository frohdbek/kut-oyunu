class_name ErlikArena
extends BossArena
## Erlik Han'ın otağı. Han yenilince (basılı tutunca geçilir) kılıcı elinden düşer, son sözünü söyler, ateşler kapıdan tahta
## doğru söner, sessizlik olur. Tahtın ardındaki yarık açılır; kamera ona bakar, ışığıyla birlikte alp'e döner. Oyun orada
## bitmez: menü açılmaz, yol yarıktan kökün dibine sürer.

@export var hush := Color(0.36, 0.42, 0.6) ## Ateşler sönünce otağın rengi
@export var fall_time := 2.0 ## Hanın diz çöküşü
@export var dim_every := 0.36
@export var word_time := 5.6 ## Son sözü en az 5 saniye okunur
@export var hush_time := 1.4 ## Ateşler sönünce, yarık açılmadan önceki sessizlik
@export var look_time := 1.2 ## Kameranın yarığa kayışı
@export var rift_time := 3.0 ## Yarığa bakış, kayışla birlikte
@export var return_time := 1.5 ## Kameranın ışıkla birlikte alp'e dönüşü


var _is_cold := false ## Alp soğumuş otağın içinde

@onready var rift: OtagYarigi = $Rift


func _ready() -> void:
	super()
	if is_defeated():
		rift.amount = 1.0


## Yenilen hanın otağı soğuk kalır, yarığın ışığı seçilsin; alp batıya çıkınca Tamu kendi rengine döner.
func _process(delta: float) -> void:
	super(delta)
	if rift.amount < 1.0:
		return
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or player.input_locked:
		return
	var cold := bounds.grow_individual(0.0, 0.0, 300.0, 40.0).has_point(to_local(player.global_position))
	if cold != _is_cold:
		_cool(player, cold, 1.2)


func _cool(player: Player, cold: bool, duration: float) -> void:
	var level := owner as Level
	_is_cold = cold
	player.set_ambient(hush if cold else level.deep_ambient, duration)
	if level.atmosphere != null:
		level.atmosphere.set_chill(1.0 if cold else 0.0, duration)


func _on_boss_died(enemy: Enemy) -> void:
	super(enemy)
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if GameManager.skip_boss_intros or player == null or player.is_dead():
		_kindle(true, true)
		rift.amount = 1.0
		boss.speak_beaten()
		return
	_play_end(player)


## Zaferden sonra otağı yalnızca yarığın soğuk ışığı aydınlatır.
func _kindle(lit: bool, instant := false) -> void:
	if not is_defeated():
		super(lit, instant)
		return
	for fire: Node2D in $Fires.get_children():
		fire.set_lit(false, true)


func _play_end(player: Player) -> void:
	var fires: Array[Node] = $Fires.get_children()
	var total := fall_time + fires.size() * dim_every + word_time + hush_time + rift_time + look_time + return_time + 1.0 # Pay: sahneyi kendisi bitirir
	player.shelter(total)
	intro = _new_intro()
	add_child(intro)
	intro.focus = Vector2(boss.facing * 26.0, -78)
	intro.boss_height = 150.0
	intro.holds = true
	intro.play(boss, player, null, "", "", true, total)
	var skip := SceneSkip.attach(self)
	await skip.wait(fall_time * 0.45)
	if not skip.is_skipped:
		AudioManager.play_at(&"temir_clang", boss.global_position)
		GameFeel.shake(4.0)
	await skip.wait(fall_time * 0.55)
	if not is_instance_valid(intro):
		return
	intro.caption(boss.last_word())
	await skip.wait(word_time)
	if is_instance_valid(intro):
		intro.caption("")
	_cool(player, true, fires.size() * dim_every + 0.8)
	for fire: Node2D in fires:
		fire.set_lit(false)
		if not skip.is_skipped:
			AudioManager.play_at(&"seal_untie", fire.global_position)
		await skip.wait(dim_every)
	await skip.wait(hush_time)
	if is_instance_valid(intro):
		intro.look_to(rift.global_position + Vector2(-70, -70), look_time)
	if not skip.is_skipped:
		GameFeel.shake(3.0)
		GameFeel.rumble(Vector2(0.4, 0.6), 1.2)
	await skip.wait(look_time * 0.6) # Kamera varsın: çatlağın yürüyüşü görülsün
	rift.open(2.0)
	await skip.wait(rift_time)
	rift.pulse()
	if is_instance_valid(intro):
		intro.look_to(player.global_position + player.camera_rest, return_time)
	await skip.wait(return_time)
	boss.speak_beaten(false)
	if is_instance_valid(intro):
		intro.skip()
	player.end_shelter()
	skip.done()
