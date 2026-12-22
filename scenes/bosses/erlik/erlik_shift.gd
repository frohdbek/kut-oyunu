extends EnemyState
## Erlik'in form değişimi (BossArena.play_shift ara sahnesiyle).
## İkinci forma geçerken hanın zincirli kutunu çekip üstüne giyer. Üçüncüye geçerken alp'in kutuna uzanır:
## bağ gerilir, kopmaz, kut geri fırlayıp bedenle bir olur ve yeni yetenek açılır.

var _elapsed := 0.0
var _duration := 0.0
var _turned := false
var _is_shown := false ## Ara sahne oynuyor; oyuncu geçerse doruğa atlanır
var _pull: KutPull

@onready var boss: ErlikHan = owner


func enter() -> void:
	_elapsed = 0.0
	_turned = false
	boss.is_intangible = true
	boss.kneel_left = 0.0
	boss.hitbox.cancel()
	boss._clear_field()
	boss.facing = 1 if boss.target.global_position.x > boss.global_position.x else -1
	var own := boss.boss_stats()
	_duration = own.shift_two_time if boss.phase == 2 else own.shift_three_time
	if boss.phase == 3 and GameManager.has_flag(GameManager.UNITY_SEEN):
		_duration *= 0.6 # Daha önce görüldü
	var partner: Vector2 = boss.arena.get_node(^"HanChain").global_position if boss.phase == 2 else boss.target.global_position
	boss.arena.shift_focus = Vector2(clampf((partner.x - boss.global_position.x) * 0.5, -150.0, 150.0), -84.0)
	boss.arena.play_shift(_duration)
	_is_shown = _is_cutscene_on()
	AudioManager.play_at(&"erlik_roar", boss.global_position)
	if boss.phase == 2:
		boss.facing = 1 if partner.x > boss.global_position.x else -1
		boss.arena.get_node(^"HanChain").be_taken(boss, _duration * own.snap_moment)
		return
	var gap := boss.target.global_position.x - boss.global_position.x
	if absf(gap) < 130.0:
		boss.target.shove(1 if gap >= 0.0 else -1, 260.0, 0.4)
	boss.target.unite(false)
	_pull = KutPull.new()
	boss.arena.add_child(_pull)
	_pull.begin(boss.target, boss, _duration * own.snap_moment)


func exit() -> void:
	boss.is_intangible = false
	if is_instance_valid(_pull):
		_pull.queue_free()


func physics_update(delta: float) -> void:
	_elapsed += delta
	boss.apply_friction(delta)
	var moment := _duration * boss.boss_stats().snap_moment
	if not _turned and (_elapsed >= moment or (_is_shown and not _is_cutscene_on())):
		_elapsed = maxf(_elapsed, moment)
		_turned = true
		if boss.phase == 2:
			_wear_han()
		else:
			_snap_back()
	if _elapsed < _duration and not (_turned and _is_shown and not _is_cutscene_on()):
		return
	if boss.phase == 2:
		boss.summon_servants()
	else:
		boss.target.tin.reset()
		boss._say("Kutun bedeninle bir oldu. {unity}: birleş, ayrıl. Birken Tin akar.")
	machine.transition_to(&"Chase")


func _is_cutscene_on() -> bool:
	var intro := boss.arena.intro
	return is_instance_valid(intro) and intro.is_blocking()


## Form 2: hanın kutu zırh olur.
func _wear_han() -> void:
	boss.arena.set_rage(true)
	boss._apply_form()
	boss.visual.flash()
	GameFeel.moment(5.0)
	GameFeel.burst(boss.arena, boss.hurtbox.global_position, boss.shroud.color())
	AudioManager.play_at(&"kut_rip", boss.global_position)


## Form 3: kut lastik gibi geri fırlar, bedenle bir olur; Erlik geriye savrulur ve içindeki ocak dışarı vurur.
func _snap_back() -> void:
	var player := boss.target
	if is_instance_valid(_pull):
		_pull.release()
	GameManager.set_flag(GameManager.UNITY)
	GameManager.set_flag(GameManager.UNITY_SEEN)
	AudioManager.play(&"kut_snap")
	player.tin.reset()
	player.health.reset() # Kut yaşam gücüdür: dönünce can da gelir
	player.unite(true)
	GameFeel.moment(7.0)
	GameFeel.rumble(Vector2(0.8, 1.0), 0.5)
	boss.arena.set_rage(true)
	boss._apply_form()
	boss.visual.flash(0.3, Color(1.0, 0.5, 0.2))
	boss.visual.held_pose = &""
	boss.velocity.x = -boss.facing * 190.0
	# Fırlayışın dalgası alp'i otağın öbür yanına savurur
	var away := 1 if player.global_position.x > boss.global_position.x else -1
	var speed := boss.boss_stats().snap_fling
	var goal := player.global_position.x + away * boss.boss_stats().snap_room
	if not is_equal_approx(boss.arena.clamp_x(goal, 0.0), goal): # Ardı duvar: Erlik'in üstünden öbür yana
		away = -away
		speed = boss.boss_stats().snap_fling_over
	player.fling(Vector2(away * speed.x, -speed.y), 1.1)
	GameFeel.burst(boss.arena, boss.hurtbox.global_position, Color(1.0, 0.45, 0.18))
