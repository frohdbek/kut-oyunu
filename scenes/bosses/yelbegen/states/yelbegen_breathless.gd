extends "res://scenes/enemies/states/enemy_stunned.gd"
## Soluğu koparıldı: diz çöker, derisi yumuşar. Vuruşlar bu açıklığı kısaltmaz.


func enter() -> void:
	super()
	AudioManager.play_at(&"yelbegen_kneel", enemy.global_position)
	GameFeel.spawn_dust(enemy.get_parent(), enemy.global_position)
