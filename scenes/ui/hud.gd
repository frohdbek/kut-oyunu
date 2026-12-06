class_name HUD
extends CanvasLayer

@export var pixels_per_point := 1.2 ## Barlar özellik arttıkça uzar
@export var max_bar_width := 300.0

@onready var health_bar: StatBar = $HealthBar
@onready var stamina_bar: StatBar = $StaminaBar
@onready var flask_label: Label = $FlaskLabel
@onready var kut_label: Label = $KutLabel


func bind(player: Player) -> void:
	player.health.changed.connect(_show_bar.bind(health_bar))
	player.stamina.changed.connect(_show_bar.bind(stamina_bar))
	GameManager.kut_changed.connect(_show_kut)
	_show_kut(GameManager.kut)
	player.flask.changed.connect(_show_flask)
	_show_flask(player.flask.charges)
	_show_bar(player.health.current, player.health.max_health, health_bar)
	_show_bar(player.stamina.current, player.stamina.max_stamina, stamina_bar)


func _show_kut(amount: int) -> void:
	kut_label.text = "Kut  %d" % amount


func _show_flask(charges: int) -> void:
	flask_label.text = "Kımız  %d" % charges


func _show_bar(current: float, maximum: float, bar: StatBar) -> void:
	bar.size.x = minf(roundf(maximum * pixels_per_point), max_bar_width)
	bar.set_value(current, maximum)
