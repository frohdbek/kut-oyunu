extends SceneTree
## Sprite testi: her durumun ve saldırının animasyonu var mı, doğru anda doğru kare görünüyor mu?
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_sprites.gd

const PLAYER := "res://scenes/player/player.tscn"
const KARA_GOLGE := "res://scenes/enemies/kara_golge/kara_golge.tscn"
const ENEMIES := ["kara_golge", "kalkanli_golge", "abasi_okcu", "sapanci", "kara_kurt", "arcura", "ulu_arcura"]
const BOSS_SCENES := "res://scenes/bosses/albasti/"
## Havada oynayanlar; saç ve etek ayak noktasının altına sarkabilir.
const AIRBORNE: Array[StringName] = [&"Slam_rise", &"Slam_hover", &"Slam_drop", &"dash_active"]
const LEVEL := "res://scenes/levels/test_level.tscn"
const PHASES := ["_windup", "_active", "_recovery"]

var _failures := 0
var _sheets: Dictionary[Texture2D, Image] = {}
var _level: Node2D
var _player: CharacterBody2D
var _sprite: AnimatedSprite2D


func _initialize() -> void:
	_run()


func _run() -> void:
	var save := root.get_node("SaveManager")
	save.save_path = "user://test_save.json"
	save.delete_save()
	save.load_game()

	var player: Node = load(PLAYER).instantiate()
	for weapon in player.weapons:
		player.get_node("Visual/Sprite").sprite_frames = weapon.frames
		_check_coverage("alp, %s" % weapon.id, player, weapon.all_attacks(),
				["LightAttack", "HeavyAttack", "SprintAttack", "RollAttack", "AirAttack", "Execute", "RideAttack"])
	player.free()
	for id: String in ENEMIES:
		var enemy: Node = load("res://scenes/enemies/%s/%s.tscn" % [id, id]).instantiate()
		_check_coverage(id, enemy, enemy.stats.combo, ["Attack"])
		enemy.free()
	var clone: Node = load(BOSS_SCENES + "golge_klon.tscn").instantiate()
	_check_coverage("golge_klon", clone, clone.stats.combo, ["Attack"])
	clone.free()
	var boss: Node = load(BOSS_SCENES + "albasti.tscn").instantiate()
	var boss_attacks: Array[AttackData] = boss.stats.combo + boss.stats.phase_two_combo
	boss_attacks.append(boss.stats.slam_attack)
	for form in [1, 2, 3]:
		boss.get_node("Visual/Sprite").sprite_frames = load("res://data/enemies/albasti_form_%d.tres" % form).frames
		_check_coverage("albasti, form %d" % form, boss, boss_attacks, ["Attack", "Slam", "Lash", "Dash"] + (["Fade", "Summon"] if form == 1 else ["Fade"] if form == 2 else ["Summon"]) + ["PhaseShift"])
	boss.free()
	var giant: Node = load("res://scenes/bosses/yelbegen/yelbegen.tscn").instantiate()
	var giant_attacks: Array[AttackData] = giant.stats.combo.duplicate()
	giant_attacks.append_array([giant.stats.pound_attack, giant.stats.charge_attack])
	for combo: Array in giant.stats.phase_two_combos:
		for attack: AttackData in combo:
			if attack not in giant_attacks:
				giant_attacks.append(attack)
	for frames: SpriteFrames in [giant.get_node("Visual/Sprite").sprite_frames, giant.stats.wounded_frames]:
		giant.get_node("Visual/Sprite").sprite_frames = frames
		_check_coverage("yelbegen", giant, giant_attacks, ["Attack", "Pound", "Charge", "Crush", "HeadThrow"])
	giant.free()

	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	await _frames(20)
	_player = _level.player
	_sprite = _player.visual.sprite
	await _test_movement()
	await _test_attack()
	await _test_enemy()

	save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _check_coverage(id: String, character: Node, attacks: Array[AttackData], attack_states: Array) -> void:
	var sprite: AnimatedSprite2D = character.get_node("Visual/Sprite")
	var frames := sprite.sprite_frames
	var ground := int(-sprite.offset.y)
	var missing: Array[String] = []
	for state in character.get_node("StateMachine").get_children():
		if state.name not in attack_states and not frames.has_animation(state.name):
			missing.append(state.name)
	for attack in attacks:
		for phase: String in PHASES:
			if not frames.has_animation(attack.animation + phase):
				missing.append(attack.animation + phase)
	_check("%s: her durum ve saldırı çizilmiş %s" % [id, missing], missing.is_empty())

	var bad: Array[String] = []
	for animation in frames.get_animation_names():
		for i in frames.get_frame_count(animation):
			var image := _image(frames.get_frame_texture(animation, i))
			var used := image.get_used_rect()
			# Boş kare, hücre kenarında kesilen parça veya yere gömülen ayak olmamalı.
			var lowest := image.get_height() - 1 if animation in AIRBORNE else ground + 1
			if not used.has_area() or used.position.x == 0 or used.position.y == 0 \
					or used.end.x == image.get_width() or used.end.y > lowest:
				bad.append("%s/%d" % [animation, i])
	_check("%s: kareler dolu, taşmıyor %s" % [id, bad], bad.is_empty())


## CanvasTexture kendi resmini vermez; kare, renk sayfasından kesilir.
func _image(texture: AtlasTexture) -> Image:
	var source := texture.atlas
	if source is CanvasTexture:
		_check_normal(source)
		source = source.diffuse_texture
	if not _sheets.has(source):
		_sheets[source] = source.get_image()
	# Kare yanlarından kırpılmıştır; boşluğu geri konur.
	var region := Rect2i(texture.region)
	var full := Image.create_empty(int(texture.get_width()), int(texture.get_height()), false, _sheets[source].get_format())
	full.blit_rect(_sheets[source], region, Vector2i(texture.margin.position))
	return full


func _check_normal(source: CanvasTexture) -> void:
	if not _sheets.has(source.diffuse_texture) and source.normal_texture.get_size() != source.diffuse_texture.get_size():
		_check("normal map çizimle aynı boyda: %s" % source.diffuse_texture.resource_path, false)


func _test_movement() -> void:
	_check("dururken Idle oynuyor", _sprite.animation == &"Idle" and _sprite.is_playing())
	_key(KEY_D, true)
	await _frames(20)
	_check("yürürken Run oynuyor", _sprite.animation == &"Run" and _sprite.is_playing())
	_key(KEY_D, false)
	_key(KEY_L, true)
	await _frames(40)
	_check("blokta kalkan kalkıyor", _sprite.animation == &"Block")
	_key(KEY_A, true)
	await _frames(20)
	_check("blokta geri yürürken adımlar ters oynuyor", _sprite.animation == &"Block_move"
			and _sprite.get_playing_speed() < 0.0)
	_key(KEY_A, false)
	_key(KEY_L, false)
	await _frames(40)


func _test_attack() -> void:
	_key(KEY_J, true)
	var seen: Array[StringName] = []
	for i in 40:
		await physics_frame
		if seen.is_empty() or seen[-1] != _sprite.animation:
			seen.append(_sprite.animation)
	_key(KEY_J, false)
	seen.erase(&"Idle")
	_check("hafif saldırı üç fazıyla oynuyor %s" % [seen],
			seen.slice(0, 3) == [&"light_1_windup", &"light_1_active", &"light_1_recovery"])
	await _frames(20)
	_check("saldırıdan sonra Idle'a dönüyor", _sprite.animation == &"Idle" and _sprite.is_playing())


func _test_enemy() -> void:
	var enemy: CharacterBody2D
	for other in get_nodes_in_group(&"enemies"):
		if other.scene_file_path == KARA_GOLGE:
			enemy = other
			break
	var sprite: AnimatedSprite2D = enemy.visual.sprite
	_player.respawn(enemy.global_position - Vector2(90.0, 0.0))
	await _frames(30)
	_check("Kara Gölge kovalarken yürüyor", sprite.animation == &"Chase_move")
	for i in 200:
		if sprite.animation == &"slash_1_windup":
			break
		await physics_frame
	_check("Kara Gölge saldırı hazırlığı görünüyor", sprite.animation == &"slash_1_windup")
	enemy.state_machine.transition_to(&"Stunned")
	await _frames(5)
	_check("sersemleyince diz çöküyor", sprite.animation == &"Stunned")
	enemy.die()
	await _frames(60)
	_player.respawn(_level.spawn_point.global_position)
	enemy.reset()
	await _frames(3)
	_check("yeniden doğunca Idle", enemy.visible and sprite.animation == &"Idle")


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(label: String, passed: bool) -> void:
	print("%s  %s" % ["OK  " if passed else "HATA", label])
	_failures += int(not passed)
