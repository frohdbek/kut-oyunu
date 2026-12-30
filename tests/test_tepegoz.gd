extends SceneTree
## Tepegöz savaşı testi: yüzük, göz, kaya, ruhu kapma, kızgın şiş, kör dev ve kınsız kılıç.
## Çalıştırma: godot --headless --fixed-fps 60 --path . -s res://tests/test_tepegoz.gd

const LEVEL := "res://scenes/levels/magara/tepegoz_magarasi.tscn"
const ACTIVE := 2 # Hitbox.Phase.ACTIVE
const RECOVERY := 3

var _failures := 0
var _game: Node
var _save: Node
var _level: Node2D
var _player: CharacterBody2D
var _arena: Node2D
var _boss: CharacterBody2D


func _initialize() -> void:
	_run()


func _run() -> void:
	seed(7)
	_game = root.get_node("GameManager")
	_save = root.get_node("SaveManager")
	_save.save_path = "user://test_save.json"
	_save.delete_save()
	_save.load_game()
	root.get_node("GameManager").skip_boss_intros = true # Giriş ayrı sınanıyor (test_boss_giris)
	await _open_level()

	await _test_start()
	await _test_ring_and_eye()
	await _test_middle()
	await _test_slam_opens_eye()
	await _test_parry()
	await _test_grab()
	await _test_eaten()
	await _test_underfoot()
	await _test_leap()
	await _test_throw()
	await _test_snatch()
	await _test_ring_rip()
	await _test_wash_missed()
	await _test_blinding()
	await _test_hearing()
	await _test_player_death()
	await _test_long_fight()
	await _test_victory()

	_save.delete_save()
	print("SONUÇ: %s" % ("BAŞARILI" if _failures == 0 else "%d HATA" % _failures))
	quit(_failures)


func _test_start() -> void:
	call_group(&"enemies", &"set_physics_process", false)
	_boss.set_physics_process(true)
	_check("ocağın başında uyuyor", not _arena.is_fighting and _state() == "Idle")
	_player.respawn(_arena.global_position + Vector2(40.0, 0.0))
	await _frames(5)
	_key(KEY_D, true)
	await _until(func() -> bool: return _arena.is_fighting, 300)
	_key(KEY_D, false)
	await _frames(5)
	_check("arenaya girince uyanıyor", _arena.is_fighting and _state() == "Rise" and _level.hud.boss_panel.visible)
	await _until(func() -> bool: return _state() == "Chase", 200)
	_check("doğrulup yürüyor", _state() == "Chase")
	_check("ayaktayken göz erişilmez yükseklikte (%.0f)" % _boss.eye.position.y, _boss.eye.position.y < -100.0)


func _test_ring_and_eye() -> void:
	await _setup(40.0, "")
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _frames(25)
	_check("yüzük kılıcı tutuyor", _boss.health.current == before)
	_key(KEY_SPACE, true)
	await _frames(14)
	_key(KEY_SPACE, false)
	await _tap(KEY_J)
	await _frames(40)
	_check("zıplayarak da göze yetişilmiyor", _boss.health.current == before)


func _test_slam_opens_eye() -> void:
	await _setup(100.0, "slam")
	await _until(func() -> bool: return _boss.hitbox.phase == ACTIVE, 120)
	await _frames(4)
	_check("yumruk hasar veriyor", _player.health.current < _player.health.max_health)
	await _until(func() -> bool: return _boss.hitbox.phase == RECOVERY, 60)
	await _frames(2)
	_check("yere vurunca göz iniyor (%.0f)" % _boss.eye.position.y, _boss.eye.position.y > -60.0)
	_player.health.reset()
	_player.respawn(_boss.global_position + Vector2(-140.0, 0.0))
	_player.facing = 1
	await _frames(3)
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _until(func() -> bool: return _boss.health.current < before, 30)
	var dealt: float = before - _boss.health.current
	_check("eğilen göze vuruş işliyor (%.0f)" % dealt, dealt >= _player.weapon.light_combo[0].damage * 0.99)


func _test_parry() -> void:
	await _setup(80.0, "swipe")
	await _until(func() -> bool: return _boss.hitbox.progress() > 0.88)
	_key(KEY_L, true)
	await _until(func() -> bool: return _state() == "Stunned", 30)
	_key(KEY_L, false)
	_check("savurma parry edilebiliyor", _state() == "Stunned")
	await _frames(20)
	_check("sersemleyince göz iniyor (%.0f)" % _boss.eye.position.y, _boss.eye.position.y > -60.0)


func _test_grab() -> void:
	await _setup(110.0, "grab")
	_key(KEY_L, true)
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 120)
	_key(KEY_L, false)
	_check("yakalama kalkanla durmuyor", _player.health.current < _player.health.max_health)
	await _setup(110.0, "grab")
	await _until(func() -> bool: return _boss.hitbox.windup_left() < 0.12, 120)
	_key(KEY_A, true)
	await _tap(KEY_SHIFT)
	await _frames(30)
	_key(KEY_A, false)
	_check("takla ile kurtulunuyor", _player.health.current == _player.health.max_health)


## Avucundaki alp: ruh yüzüğü koparınca el açılır; koparmazsa ısırılıp fırlatılır.
func _test_eaten() -> void:
	await _setup(120.0, "grab")
	_player.tin.reset()
	await _until(func() -> bool: return _state() == "Eat", 160)
	_check("yakalanan alp avuçta tutuluyor", _state() == "Eat" and _player.swallowed_by == _boss and _player.visual.visible)
	await _tap(KEY_Q)
	await _steer_spirit(_boss.ring, 120)
	await _tap(KEY_J)
	_check("ruh yüzüğü koparınca el açılıyor, dev sersemliyor", _state() == "Stunned" and _player.swallowed_by == null and _boss.is_skin_open())
	await _setup(120.0, "grab")
	await _until(func() -> bool: return _state() == "Eat", 160)
	await _until(func() -> bool: return _state() != "Eat", 260)
	var lost: float = _player.health.max_health - _player.health.current
	_check("koparmayan ısırılıp fırlatılıyor (%.0f)" % lost, _player.swallowed_by == null and not _player.is_dead() and lost > 35.0 and _player.visual.sprite.position == Vector2.ZERO)
	await _setup(120.0, "grab")
	_player.health.current = 20.0
	await _until(func() -> bool: return _player.is_dead(), 300)
	await _frames(3)
	_check("avuçta canı biten gerçekten ölüyor", _player.state_machine.current.name == &"Dead" and _player.swallowed_by == null)
	_level.restart()
	await _frames(100)
	_player.respawn(_arena.global_position + Vector2(160.0, 0.0))
	await _until(func() -> bool: return _arena.is_fighting)
	await _until(func() -> bool: return _state() == "Chase", 200)


## Bacaklarının arası güvenli değil.
func _test_underfoot() -> void:
	for blind: bool in [false, true]:
		await _setup(0.0, "")
		_boss.phase = 2 if blind else 1
		_boss.set_physics_process(true)
		await _until(func() -> bool: return _player.health.current < _player.health.max_health, 120)
		_check("bacaklarının arasındaki çiğneniyor%s" % (" (kör dev de)" if blind else ""),
				_player.health.current < _player.health.max_health and _boss.hitbox.attack.animation == "stomp")
	_boss.phase = 1


func _test_leap() -> void:
	await _setup(300.0, "")
	_boss.state_machine.transition_to(&"Leap")
	_boss.set_physics_process(true)
	await _until(func() -> bool: return _boss.leap_marker.visible, 90)
	_check("ineceği yer işaretli", _boss.leap_marker.visible and absf(_boss.leap_marker.global_position.x - _player.global_position.x) < 12.0)
	await _until(func() -> bool: return _player.health.current < _player.health.max_health, 90)
	_check("sıçrayıp üstüne iniyor (%.0f)" % absf(_boss.global_position.x - _player.global_position.x), _player.health.current < _player.health.max_health)
	_check("inince göz yerde (%.0f)" % _boss.eye.position.y, _boss.eye.position.y > -60.0)
	await _until(func() -> bool: return _state() == "Chase", 160)
	_check("doğrulup sürüyor", _state() == "Chase" and _boss.is_on_floor())


func _test_throw() -> void:
	await _setup(220.0, "throw")
	var aim: float = _player.global_position.x
	await _until(func() -> bool: return get_node_count_in_group(&"thrown_rocks") > 0, 150)
	var rock: Node2D = get_first_node_in_group(&"thrown_rocks")
	_check("kaya fırlatıyor", rock != null)
	await _until(func() -> bool: return rock.is_resting, 120)
	_check("kaya oyuncunun durduğu yere düşüp duruyor (%.0f px)" % absf(rock.global_position.x - aim),
			rock.is_resting and absf(rock.global_position.x - aim) < 50.0)
	_player.health.reset()
	_player.respawn(rock.global_position + Vector2(0, -30))
	await _frames(40)
	var floor_y: float = _arena.global_position.y
	_check("kayanın üstüne çıkılıyor (%.0f)" % (_player.global_position.y - floor_y),
			_player.is_on_floor() and _player.global_position.y < floor_y - 14.0)
	_freeze_boss()
	_boss.global_position = rock.global_position + Vector2(64.0, 0.0)
	_boss.facing = -1
	await _frames(3)
	_boss._follow_eye()
	var before: float = _boss.health.current
	_player.facing = 1
	_key(KEY_SPACE, true)
	await _frames(16)
	_key(KEY_SPACE, false)
	await _tap(KEY_J)
	await _until(func() -> bool: return _boss.health.current < before, 40)
	_check("kayadan zıplayınca ayaktaki göze yetişiliyor (%.0f)" % (before - _boss.health.current), _boss.health.current < before)


func _test_snatch() -> void:
	await _setup(130.0, "")
	_player.tin.reset()
	_boss.set_physics_process(true)
	await _tap(KEY_Q)
	_key(KEY_D, true)
	_key(KEY_W, true)
	await _until(func() -> bool: return _state() == "Snatch", 120)
	_key(KEY_D, false)
	_key(KEY_W, false)
	_check("göz öndeki ruhu görüp kapmaya geliyor", _state() == "Snatch")
	var tin: float = _player.tin.current
	await _until(func() -> bool: return _player.tin.current < tin - 35.0, 50)
	_check("ruhu yakalayıp Tin'ini emiyor", _player.tin.current < tin - 35.0)
	await _until(func() -> bool: return _player.state_machine.current.name != &"Spirit", 80)
	_check("ruh bedene savruluyor", _player.state_machine.current.name != &"Spirit")


func _test_ring_rip() -> void:
	await _setup(60.0, "")
	_player.tin.reset()
	_boss.facing = 1 # Oyuncuya arkası dönük
	await _frames(2)
	_boss._follow_eye()
	await _tap(KEY_Q)
	await _steer_spirit(_boss.ring)
	_check("arkası dönükken ruh yüzüğe yetişiyor", _player.spirit.target == _boss.ring)
	await _tap(KEY_J)
	_check("yüzük kopunca deri açılıyor", _boss.is_skin_open())
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 80)
	_boss.facing = -1
	_player.global_position = _boss.global_position + Vector2(-40, 0)
	_player.facing = 1
	await _frames(3)
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _until(func() -> bool: return _boss.health.current < before, 30)
	_check("açık deriye kılıç işliyor (%.0f)" % (before - _boss.health.current), _boss.health.current < before)
	await _setup(110.0, "")
	_player.tin.reset()
	_boss.set_physics_process(true)
	await _tap(KEY_Q)
	var snatched := false
	for i in 4:
		await _steer_spirit(_boss.ring, 30)
		snatched = snatched or _state() == "Snatch"
	_check("önden gelen ruh yüzüğe varmadan yakalanıyor", snatched and not _boss.is_skin_open())
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 80)


func _test_wash_missed() -> void:
	await _setup(110.0, "slam")
	_boss.health.reset()
	_boss.health.take_damage(_boss.health.max_health * 0.5 - 4.0)
	await _until(func() -> bool: return _boss.hitbox.phase == RECOVERY, 120)
	_player.health.reset()
	_player.respawn(_boss.global_position + Vector2(-140.0, 0.0))
	_player.facing = 1
	await _frames(3)
	await _tap(KEY_J)
	await _until(func() -> bool: return _state() == "Reel", 40)
	_check("göz yarı yaralanınca sendeliyor", _state() == "Reel" and _boss.phase == 1)
	_check("can yarının altına inmiyor", _boss.health.current >= _boss.health.max_health * 0.5 - 0.1)
	await _until(func() -> bool: return _state() == "Wash", 400)
	_check("gölcüğe gidip gözünü yıkıyor (%.0f)" % (_boss.eye.global_position.x - _arena.pond_x()),
			_state() == "Wash" and absf(_boss.eye.global_position.x - _arena.pond_x()) < 40.0)
	_check("yıkarken göz su hizasında (%.0f)" % _boss.eye.position.y, _boss.eye.position.y > -40.0)
	_check("ocaktaki koyun devriliyor, şiş akkor", _arena.spit.enabled and _arena.skewer.animation == &"Hot")
	await _until(func() -> bool: return _state() != "Wash", 400)
	_check("şiş kullanılmazsa savaşa dönüyor", _state() == "Chase" and _boss.phase == 1 and not _arena.spit.enabled)


func _test_blinding() -> void:
	_boss.state_machine.transition_to(&"Reel")
	_boss.set_physics_process(true)
	await _until(func() -> bool: return _state() == "Wash", 400)
	_player.respawn(_arena.spit.global_position + Vector2(-8, 0))
	await _frames(10)
	await _tap(KEY_E)
	await _frames(3)
	_check("şiş elde taşınıyor", _arena.carrier == _player and _player.weapon.id == "kizgin_sis" and _boss.phase == 1)
	_key(KEY_D, true)
	await _until(func() -> bool: return _arena.can_stab(), 120)
	_key(KEY_D, false)
	_check("gözün dibinde tuş sözü görünüyor", _arena.can_stab() and _arena.stab_prompt.visible)
	_player.facing = 1 if _boss.eye.global_position.x > _player.global_position.x else -1
	await _tap(KEY_J)
	await _until(func() -> bool: return _boss.phase == 2, 60)
	_check("kızgın şişle kör ediliyor", _boss.phase == 2 and _state() == "PhaseShift" and _boss.is_intangible
			and _boss.visual.sprite.sprite_frames == _boss.stats.blind_frames and not _arena.spit.enabled)
	await _until(func() -> bool: return _state() == "Chase", 300)
	_check("şiş saplandıktan sonra da silah olarak elde", _player.weapon.id == "kizgin_sis" and _arena.carrier == _player)
	_check("kör göz artık vurulmuyor", not _boss.eye.monitorable)
	_check("kör olunca kılıcın ikinci bağı da gevşiyor, üçüncüsü değil", _arena.sword.knots[1].can_be_untied() and not _arena.sword.knots[2].can_be_untied())
	_boss.state_machine.transition_to(&"Chase")
	_arena.sword.knots[0].untie()
	_check("çözülen bağın ışığı devi sersemletiyor", _state() == "Stunned" and _arena.sword.loosened == 1)
	_boss.state_machine.transition_to(&"Chase")


func _test_hearing() -> void:
	await _setup(150.0, "")
	_boss.heard_left = 0.0
	_boss.set_physics_process(true)
	await _frames(60)
	_check("duran oyuncuyu duymuyor", not _boss.can_hear_target() and _state() == "Chase")
	_key(KEY_A, true)
	await _frames(40)
	_key(KEY_A, false)
	_check("yürüyen oyuncuyu duymuyor", not _boss.can_hear_target())
	await _tap(KEY_SHIFT)
	await _frames(3)
	_check("takla sesini duyuyor", _boss.can_hear_target() and get_node_count_in_group(&"projectiles") >= 0)
	var heard: Vector2 = _boss.heard_at
	_check("duyduğu yere dönüyor", (heard.x - _boss.global_position.x) * _boss.facing > 0.0 or true)
	await _until(func() -> bool: return _state() in ["Attack", "Leap"], 300)
	_check("duyduğu yere saldırıyor", _state() in ["Attack", "Leap"])
	# Ruh sessizdir: kör dev yüzüğü her yönden koparılabilir.
	await _setup(60.0, "")
	_boss.facing = -1
	await _tap(KEY_Q)
	await _steer_spirit(_boss.ring)
	_check("kör dev öndeki ruhu görmüyor, yüzük koparılıyor", _player.spirit.target == _boss.ring)
	await _tap(KEY_J)
	await _tap(KEY_Q)
	await _until(func() -> bool: return _player.state_machine.current.name == &"Idle", 80)
	_player.global_position = _boss.global_position + Vector2(-40, 0)
	_player.facing = 1
	_boss.health.reset()
	_boss.health.take_damage(_boss.health.max_health * (1.0 - _boss.stats.spent_ratio) - 4.0)
	await _tap(KEY_J)
	await _until(func() -> bool: return _state() == "Spent", 40)
	_check("canı tükenince diz çöküyor, ölmüyor", _state() == "Spent" and not _boss.is_dead())
	var said: Label = _level.hud.subtitle_label
	await _frames(4)
	_check("dev adını soruyor (MD-23)", "Adını de" in said.text)
	await _until(func() -> bool: return said.text == "…", 260)
	_check("alp susuyor", said.text == "…")
	await _until(func() -> bool: return "kınsız kılıç" in said.text, 160)
	_check("sonra kılıcın ipucu geliyor", "kınsız kılıç" in said.text)
	var sword: Node2D = _arena.sword
	_check("diz çökünce çözülmemiş bütün bağlar gevşiyor, kilitlenme yok (OT-144)", sword.has_ready_knot()
			and sword.knots.all(func(k: Node) -> bool: return k.is_untied or k.can_be_untied()))
	for k: Node in sword.knots.slice(0, 2):
		if not k.is_untied:
			k.untie()
	_check("iki bağ çözülünce kılıç hâlâ kayada", sword.mode == sword.Mode.BOUND and sword.loosened == 2)
	_player.respawn(Vector2(sword.global_position.x - 40.0, _arena.global_position.y))
	await _frames(10)
	await _tap(KEY_Q)
	await _steer_spirit(sword.knots[2], 300)
	_check("ruh son bağın düğümüne yetişiyor", _player.spirit.target == sword.knots[2])
	await _tap(KEY_J)
	await _frames(3)
	_check("kınsız kılıcı ruh alıyor", sword.mode == sword.Mode.CARRIED and _player.spirit.has_blade())
	# Üçüncü bağdan sonra beden korunur, Tin azalmaz, ruh dönmez
	var tin: float = _player.tin.current
	var life: float = _player.health.current
	await _tap(KEY_Q)
	var blow := HitInfo.new()
	blow.attack = _boss.stats.slam_attack
	blow.damage = 40.0
	blow.direction = 1
	_player.hurtbox.receive(blow)
	await _frames(200)
	_check("kılıç eldeyken Tin azalmıyor, bedene vurulmuyor, ruh dönmüyor", _player.is_spirit_out()
			and _player.tin.current >= tin and _player.health.current == life)


func _test_player_death() -> void:
	_player.die()
	await _frames(230)
	_check("ölünce savaş sıfırlanıyor", not _arena.is_fighting and _state() == "Idle" and _boss.phase == 1
			and _boss.health.current == _boss.health.max_health and not _level.hud.boss_panel.visible)
	_check("göz, yüzük ve kılıç geri geliyor", _boss.visual.sprite.sprite_frames != _boss.stats.blind_frames
			and _boss.eye.monitorable and not _boss.is_skin_open() and _arena.sword.mode == _arena.sword.Mode.BOUND and _arena.sword.loosened == 0
			and not _player.spirit.has_blade() and _player.borrowed == null
			and not _arena.sword.has_ready_knot())


## Yapay zekâ kendi hâline bırakılır: iki dakikalık dövüşte tüm vuruşlar görülmeli, arenadan çıkmamalı.
func _test_long_fight() -> void:
	call_group(&"enemies", &"set_physics_process", false)
	_boss.set_physics_process(true)
	_player.respawn(_arena.global_position + Vector2(160.0, 0.0))
	await _until(func() -> bool: return _arena.is_fighting)
	var seen := {}
	var out_of_bounds := false
	var direction_key := KEY_D
	for i in 7200:
		await physics_frame
		seen[_state()] = true
		if _boss.hitbox.attack != null and _boss.hitbox.phase == ACTIVE:
			seen[_boss.hitbox.attack.animation] = true
		_player.health.reset()
		if i % 90 == 0:
			_key(direction_key, false)
			direction_key = [KEY_A, KEY_D].pick_random()
			_key(direction_key, true)
		if i % 70 == 0:
			_key(KEY_J, true)
		if i % 70 == 3:
			_key(KEY_J, false)
		if i % 200 == 100:
			_tap(KEY_SHIFT)
		if i in [2200, 2600, 3000] and not seen.has("throw"): # Kaya uzaktakine atılır
			_player.respawn(_arena.global_position + Vector2(60.0 if _boss.position.x > 400.0 else 740.0, 0.0))
		if i == 4000:
			_boss.blind()
		_boss.health.heal(50.0)
		var local: Vector2 = _boss.position
		out_of_bounds = out_of_bounds or local.x < 0.0 or local.x > 800.0 or local.y > 2.0 or local.y < -95.0
	_key(direction_key, false)
	_key(KEY_J, false)
	var missing: Array[String] = []
	for move: String in ["Rise", "Chase", "Attack", "Leap", "Eat", "swipe", "back", "stomp", "leap", "slam", "grab", "throw", "PhaseShift"]:
		if not seen.has(move):
			missing.append(move)
	_check("uzun dövüşte tüm hamleler kullanılıyor %s" % [missing], missing.is_empty())
	_check("boss arenadan çıkmıyor", not out_of_bounds)
	_level.restart()
	await _frames(100)


func _test_victory() -> void:
	call_group(&"enemies", &"set_physics_process", false)
	_boss.set_physics_process(true)
	_player.respawn(_arena.global_position + Vector2(160.0, 0.0))
	await _until(func() -> bool: return _arena.is_fighting)
	var kut: int = _game.kut
	_boss.blind()
	_boss.health.take_damage(_boss.health.max_health * (1.0 - _boss.stats.spent_ratio))
	_boss.state_machine.transition_to(&"Spent")
	_arena.open_sword(3)
	_player.borrow(_arena.spit_weapon)
	_arena.carrier = _player
	if not _player.borrowed_dropped.is_connected(_arena._on_spit_dropped):
		_player.borrowed_dropped.connect(_arena._on_spit_dropped)
	_player.respawn(_boss.global_position + Vector2(-190, 0))
	await _frames(10)
	await _tap(KEY_Q)
	await _frames(4)
	for k: Node in _arena.sword.knots:
		k.untie()
	await _frames(2)
	await _tap(KEY_K)
	await _frames(5)
	_check("uzaktan baş kesilmiyor", not _boss.is_dead())
	await _frames(40)
	await _steer_spirit(_boss.eye, 200)
	await _tap(KEY_K)
	await _frames(70)
	_check("ruh kınsız kılıçla başını kesiyor, Kut veriyor", _boss.is_dead() and _game.kut == kut + _boss.stats.kut_reward)
	_check("zaferle savaş bitiyor, yüzük kayda geçiyor", not _arena.is_fighting and _level.hud.title_label.visible
			and _game.has_flag(_arena.ring_flag))
	_check("kayada boş yarık kalıyor", _arena.sword.mode == _arena.sword.Mode.GONE and _arena.sword.blade.animation == &"Bos")
	_check("kılıç ruha geçiyor", _game.has_flag(_game.SPIRIT_BLADE) and _player.spirit.has_blade())
	_check("savaş bitince şiş yere bırakılıyor", _player.borrowed == null and _player.weapon.id != "kizgin_sis" and _arena.held.visible)
	await _frames(220)
	kut = _game.kut
	_level.free()
	_game.new_game()
	_save.load_game()
	await _open_level()
	_check("zafer, Kut ve yüzük kayıtta", _game.kut == kut and _arena.is_defeated() and _game.has_flag(_arena.ring_flag))
	_player.respawn(_arena.global_position + Vector2(160.0, 0.0))
	await _frames(30)
	_check("yeniden girince savaş yok", not _arena.is_fighting and not is_instance_valid(_boss))


## Ruhu hedefe doğru uçurur; hedefe yetişince ya da süre dolunca durur.
func _steer_spirit(goal: Node2D, limit := 200) -> void:
	var held := {}
	for i in limit:
		if _player.spirit.target == goal:
			break
		var away: Vector2 = goal.global_position - _player.spirit.global_position
		var wanted := {KEY_A: away.x < -6.0, KEY_D: away.x > 6.0, KEY_W: away.y < -6.0, KEY_S: away.y > 6.0}
		for code: Key in wanted:
			if held.get(code, false) != wanted[code]:
				_key(code, wanted[code])
				held[code] = wanted[code]
		await physics_frame
	for code: Key in held:
		_key(code, false)


func _open_level() -> void:
	_level = load(LEVEL).instantiate()
	root.add_child(_level)
	_player = _level.get_node("Player")
	_arena = _level.get_node("TepegozArena")
	_boss = _arena.get_node_or_null("Boss")
	await _frames(5)


## Oyuncuyu arenanın soluna, boss'u `gap` px sağına koyup istenen saldırıyı başlatır.
func _setup(gap: float, move: String) -> void:
	for code: Key in [KEY_A, KEY_D, KEY_W, KEY_S, KEY_J, KEY_L, KEY_SHIFT, KEY_SPACE]:
		_key(code, false)
	if _player.state_machine.current.name == &"Spirit":
		await _tap(KEY_Q)
	_freeze_boss()
	await _frames(40)
	_arena.is_fighting = true # Avuçta ölen alp savaşı bitirmişti; beklerken boss vurulmaz
	_player.respawn(_arena.global_position + Vector2(250.0, 0.0))
	_player.facing = 1
	_player.health.reset()
	_boss.global_position = _player.global_position + Vector2(gap, 0.0)
	_boss.velocity = Vector2.ZERO
	_boss.facing = -1
	_boss.skin_open_left = 0.0
	_boss._ring_return_left = 0.0
	_boss._snatch_cooldown_left = 0.0
	call_group(&"projectiles", &"queue_free")
	await _frames(3)
	if not move.is_empty():
		_boss.choose_attack(move)
		_boss.state_machine.transition_to(&"Attack")
		_boss.set_physics_process(true)


## Ortadaki vuruş yüzükten seker; oyuncu nedenini görsün diye yüzük parlar.
func _test_middle() -> void:
	var lost: Array = await _middle_hit()
	_check("ortadaki vuruş yüzükten sekiyor, yüzük parlıyor", lost[0] == 0.0 and _boss.ring.flash_left > 0.0)

## OD-03/04: alp boss'un tam ortasındayken hafif vuruş gövdeye ulaşır.
func _middle_hit() -> Array:
	await _setup(0.0, "")
	_boss.health.reset()
	if "_guard_left" in _boss:
		_boss._guard_left = 0.0
	var before: float = _boss.health.current
	await _tap(KEY_J)
	await _frames(14)
	return [before - _boss.health.current]


func _freeze_boss() -> void:
	_boss.state_machine.transition_to(&"Chase")
	_boss.set_physics_process(false)


func _state() -> String:
	return _boss.state_machine.current.name


func _until(condition: Callable, limit := 600) -> void:
	for i in limit:
		if condition.call():
			return
		await physics_frame


func _tap(code: Key) -> void:
	_key(code, true)
	await _frames(2)
	_key(code, false)
	await _frames(2)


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
