extends "res://scenes/enemies/states/enemy_dead.gd"
## Yumak çözülür, çalınan canlar birer birer yükselir, saç onu bırakır; veda (BossFarewell) bu canlara bağlanır.


func enter() -> void:
	super()
	var boss := enemy as Albasti
	boss.lights.release_all()
	AudioManager.play_at(&"yumak_cozulme", boss.global_position)
