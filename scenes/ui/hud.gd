class_name HUD
extends CanvasLayer

@onready var health_bar: StatBar = $HealthBar
@onready var stamina_bar: StatBar = $StaminaBar
@onready var kut_label: Label = $KutLabel


func bind(player: Player) -> void:
	player.health.changed.connect(health_bar.set_value)
	player.stamina.changed.connect(stamina_bar.set_value)
	GameManager.kut_changed.connect(_show_kut)
	_show_kut(GameManager.kut)
	health_bar.set_value(player.health.current, player.health.max_health)
	stamina_bar.set_value(player.stamina.current, player.stamina.max_stamina)


func _show_kut(amount: int) -> void:
	kut_label.text = "Kut  %d" % amount
