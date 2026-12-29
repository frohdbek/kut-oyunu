class_name ErlikArena
extends BossArena
## Erlik Han'ın otağı. Han yenilince kısa bir sessizlik (basılı tutunca geçilir): kılıcı elinden düşer, ateşler kapıdan tahta
## doğru söner, son sözünü söyler, tahtın ardındaki yarık açılır. Sonra zafer ekranı (`VictoryScreen`).

@export var hush := Color(0.36, 0.42, 0.6) ## Ateşler sönünce otağın rengi
@export var fall_time := 2.0 ## Hanın diz çöküşü
@export var dim_every := 0.36
@export var word_time := 5.6 ## Son sözü en az 5 saniye okunur
@export var rift_time := 3.4

const SCENE := "veda:erlik_han"

@onready var rift: OtagYarigi = $Rift


func _ready() -> void:
	super()
	if is_defeated():
		rift.amount = 1.0


func _on_boss_died(enemy: Enemy) -> void:
	super(enemy)
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if GameManager.skip_boss_intros or UI.has_scene(SCENE) or player == null or player.is_dead():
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
	var level := owner as Level
	var fires: Array[Node] = $Fires.get_children()
	var total := fall_time + fires.size() * dim_every + word_time + rift_time
	player.shelter(total + 0.6)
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
	player.set_ambient(hush, fires.size() * dim_every + 0.8)
	for fire: Node2D in fires:
		fire.set_lit(false)
		if not skip.is_skipped:
			AudioManager.play_at(&"seal_untie", fire.global_position)
		await skip.wait(dim_every)
	if not is_instance_valid(intro):
		return
	intro.caption(boss.last_word())
	await skip.wait(word_time)
	if is_instance_valid(intro):
		intro.caption("")
		intro.look_to(rift.global_position + Vector2(-70, -70), 1.3)
	if not skip.is_skipped:
		GameFeel.shake(3.0)
		GameFeel.rumble(Vector2(0.4, 0.6), 1.2)
	rift.open(1.8)
	await skip.wait(rift_time)
	player.set_ambient(level.deep_ambient, 1.5)
	boss.speak_beaten(false)
	UI.mark_scene(SCENE)
	if skip.is_skipped:
		if is_instance_valid(intro):
			intro.skip()
		player.end_shelter()
		get_tree().create_timer(1.6, false).timeout.connect(show_victory)
	skip.done()
