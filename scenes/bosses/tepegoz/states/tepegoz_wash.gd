extends TepegozState
## Gölcüğe eğilip gözünü yıkar. Göz su hizasındadır; ocaktaki kızgın şiş bu arada kullanılabilir.
## Kör edilmezse doğrulur, öfkeyle savaşa döner; göz bir daha yaralanınca yine gelir.

var _left := 0.0


func enter() -> void:
	_left = boss.boss_stats().wash_time
	AudioManager.play_at(&"tepegoz_wash", boss.global_position)
	if boss.arena is TepegozArena:
		boss.arena.set_spit_ready(true)


func exit() -> void:
	if boss.arena is TepegozArena:
		boss.arena.set_spit_ready(false)


func physics_update(delta: float) -> void:
	_left -= delta
	boss.apply_friction(delta)
	if _left <= 0.0:
		AudioManager.play_at(&"tepegoz_roar", boss.global_position)
		machine.transition_to(&"Chase")
