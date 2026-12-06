class_name HUD
extends CanvasLayer

@onready var health_bar: StatBar = $HealthBar
@onready var stamina_bar: StatBar = $StaminaBar


func bind(player: Player) -> void:
	player.health.changed.connect(health_bar.set_value)
	player.stamina.changed.connect(stamina_bar.set_value)
	health_bar.set_value(player.health.current, player.health.max_health)
	stamina_bar.set_value(player.stamina.current, player.stamina.max_stamina)
