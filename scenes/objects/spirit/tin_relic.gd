class_name TinRelic
extends Pickup
## Ata tılsımı: alınınca Tin kalıcı olarak artar.

@export var relic_id := "" ## Bölüm içinde benzersiz olmalı; kayıtta kullanılır
@export var hover_height := 18.0

var _time := 0.0

@onready var visual: Node2D = $Visual


func _process(delta: float) -> void:
	_time += delta
	visual.position.y = roundf(-hover_height + sin(_time * 2.2) * 2.0)


func flag() -> String:
	return "%s%s:%s" % [GameManager.TIN_RELIC, owner.scene_file_path, relic_id]


func grant(player: Player) -> void:
	player.refresh_tin()
