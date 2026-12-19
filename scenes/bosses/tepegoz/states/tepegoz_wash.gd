extends TepegozState
## Yüzünü ocağa dönüp gölcüğe eğilir, gözünü yıkar. Göz su hizasındadır; kapılan kızgın şiş ona saplanır.
## Kör edilmezse doğrulur, öfkeyle savaşa döner; göz bir daha yaralanınca yine gelir.

var _left := 0.0


func enter() -> void:
	_left = boss.boss_stats().wash_time
	boss.facing = -1
	boss.velocity.x = 0.0
	AudioManager.play_at(&"tepegoz_wash", boss.global_position)
	if boss.arena is TepegozArena:
		boss.arena.set_spit_ready(true)
		boss.arena.hint(&"spit")


func exit() -> void:
	if boss.arena is TepegozArena:
		boss.arena.set_spit_ready(false)


func physics_update(delta: float) -> void:
	_left -= delta
	boss.apply_friction(delta)
	if _left <= 0.0:
		AudioManager.play_at(&"tepegoz_roar", boss.global_position)
		machine.transition_to(&"Chase")
