extends AlbastiState
## Form geçişi, olduğu yerde ve gözün önünde (OT-215); alp bu sırada yaralanmaz (BossArena.play_shift).
## 1 → 2: kemikleri çatırdar, dirsekleri ters döner, giysisi yırtılır, düşer; ışıklar söner, karanlıkta önce gözleri ve ağzı görünür.
## 2 → 3: yere yığılır, bir an ses çıkmaz; saçı kabarır, onu havaya kaldırır, hayalet olur.

const CRACKS: Array[float] = [0.42, 0.86, 1.2, 1.55] ## Kemik sesleri, sn
const DARK_CRACKS: Array[float] = [2.05, 2.4] ## Karanlıkta yerine oturan dirsekler

var _elapsed := 0.0
var _swapped := false
var _done: Dictionary[StringName, bool] = {}
var _start_x := 0.0
var _falling := false


func enter() -> void:
	_elapsed = 0.0
	_swapped = false
	_done.clear()
	_start_x = boss.global_position.x
	boss.is_intangible = true
	boss.hitbox.cancel()
	boss.velocity = Vector2.ZERO
	boss.lights.settle(0.0)
	boss.target.shelter(1.5)
	# Havada vurulduysa önce yere düşer
	_falling = boss.global_position.y < boss.floor_y() - 6.0
	if _falling:
		boss.visual.play(&"Slam_drop")
	else:
		_start()


func _start() -> void:
	boss.visual.play(&"Shift_out")
	boss.arena.play_shift(_length())
	AudioManager.play_at(&"albasti_yarilma" if boss.phase == 2 else &"albasti_death", boss.global_position)


func exit() -> void:
	boss.is_intangible = false
	boss.is_casting = false
	boss.shade = 0.0
	boss.lights.strength = 1.0
	if boss.shown_form != boss.phase: # Yarıda kesilirse form yine yerine otursun
		boss.show_form(boss.phase)


func physics_update(delta: float) -> void:
	if _falling:
		boss.velocity = Vector2(0, boss.boss_stats().slam_drop_speed)
		if not boss.is_on_floor() and boss.global_position.y < boss.floor_y() - 1.0:
			return
		_falling = false
		GameFeel.spawn_dust(boss.arena, boss.global_position, 1.6)
		_start()
	_elapsed += delta
	boss.velocity.x = 0.0
	# Duvara gömülmesin: dibinde değişiyorsa içeri kayar
	var goal := boss.arena.clamp_x(_start_x, 120.0)
	boss.global_position.x = lerpf(_start_x, goal, smoothstep(0.0, _swap_time(), _elapsed))
	if boss.phase == 2:
		_to_crawler()
	else:
		_to_ghost()
	if _elapsed >= _length():
		machine.transition_to(&"Summon" if boss.can_summon() else &"Chase")


func _length() -> float:
	var times := boss.boss_stats().phase_shift_times
	return times.x if boss.phase == 2 else times.y


func _swap_time() -> float:
	return 1.8 if boss.phase == 2 else 1.75


func _to_crawler() -> void:
	for i in CRACKS.size():
		if _at(CRACKS[i], StringName("kemik%d" % i)):
			_crack(2.0 + i * 0.8)
			if i == 1:
				GameFeel.burst(boss.arena, boss.global_position + Vector2(0, -70), Color(0.62, 0.12, 0.12))
				AudioManager.play_at(&"giysi_yirtik", boss.global_position)
	if _at(1.05, &"karanlik"): # Ateşler bir bir kısılır, arena kararır
		boss.arena.set_darkness(true)
		create_tween().tween_property(boss.lights, "strength", 0.0, 0.8)
	boss.shade = smoothstep(1.35, _swap_time(), _elapsed) * (1.0 - smoothstep(3.3, 3.9, _elapsed))
	if _at(_swap_time(), &"form"):
		_swap()
		boss.enter_form()
		boss.is_casting = true # Karanlıkta önce gözleri ve ağzı
		GameFeel.shake(4.0)
		GameFeel.spawn_dust(boss.arena, boss.global_position, 2.0)
	for i in DARK_CRACKS.size():
		if _at(DARK_CRACKS[i], StringName("dirsek%d" % i)):
			_crack(2.0)
	if _at(2.75, &"ciglik"):
		AudioManager.play_at(&"albasti_scream", boss.global_position)
		GameFeel.moment(5.0)
	if _at(3.3, &"isiklar"):
		boss.lights.gather()
		create_tween().tween_property(boss.lights, "strength", 1.0, 0.6)


func _to_ghost() -> void:
	# Sessizlikte bir an karanlığa gömülür; ışık dönünce saçı başka türlü yığılmıştır
	boss.shade = 0.94 * smoothstep(1.2, _swap_time() - 0.05, _elapsed) * (1.0 - smoothstep(_swap_time() + 0.1, 2.5, _elapsed))
	if _at(1.0, &"yigilma"):
		AudioManager.duck(-22.0, 1.7) # Sessizlik
		GameFeel.shake(2.0)
		GameFeel.spawn_dust(boss.arena, boss.global_position, 1.4)
	if _at(1.05, &"isik_sondu"):
		create_tween().tween_property(boss.lights, "strength", 0.0, 0.5)
	if _at(_swap_time(), &"form"):
		_swap()
		boss.enter_form()
	if _at(2.4, &"kabarma"):
		AudioManager.play_at(&"sac_kabarma", boss.global_position)
		boss.lights.gather()
		create_tween().tween_property(boss.lights, "strength", 1.4, 1.2)
	if _at(3.95, &"ciglik"):
		boss.become_ghost()
		boss.is_casting = true
		AudioManager.play_at(&"albasti_scream", boss.global_position)
		GameFeel.burst(boss.arena, boss.global_position + Vector2(0, -90), Color(0.55, 0.8, 1.0))
		GameFeel.moment(5.0)


## Çizim öbür formunkiyle aynı duruşta değişir: göz atlamayı görmez.
func _swap() -> void:
	boss.show_form(boss.phase)
	boss.visual.play(&"Shift_in")


func _crack(force: float) -> void:
	AudioManager.play_at(&"kemik_kirilma", boss.global_position)
	GameFeel.shake(force)


func _at(moment: float, id: StringName) -> bool:
	if _elapsed < moment or _done.has(id):
		return false
	_done[id] = true
	return true
