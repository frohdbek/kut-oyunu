extends TepegozState
## Tükendi: diz çöker, "gözüm, yalnız gözüm" diye inler. Artık yalnızca kınsız kılıç onu öldürür.


func enter() -> void:
	boss.hitbox.cancel()
	boss.skin_open_left = 0.0
	boss.visual.tint = Color.WHITE
	GameFeel.spawn_dust(boss.get_parent(), boss.global_position, 1.6)
	AudioManager.play_at(&"tepegoz_kneel", boss.global_position)
	if boss.arena is TepegozArena:
		boss.arena.set_knot_ready(true)
		boss.arena.ask_name.call_deferred() # Durum değişimi bitsin


func physics_update(delta: float) -> void:
	boss.apply_friction(delta)
