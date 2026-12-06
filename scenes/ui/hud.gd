class_name HUD
extends CanvasLayer

@export var pixels_per_point := 1.2 ## Barlar özellik arttıkça uzar
@export var max_bar_width := 300.0
@export var title_fade := 0.8
@export var title_hold := 1.8

var _title_tween: Tween

@onready var health_bar: StatBar = $HealthBar
@onready var stamina_bar: StatBar = $StaminaBar
@onready var flask_label: Label = $FlaskLabel
@onready var kut_label: Label = $KutLabel
@onready var title_label: Label = $TitleLabel
@onready var boss_panel: Control = $BossPanel
@onready var boss_name: Label = $BossPanel/Name
@onready var boss_bar: StatBar = $BossPanel/Bar


func bind(player: Player) -> void:
	player.health.changed.connect(_show_bar.bind(health_bar))
	player.stamina.changed.connect(_show_bar.bind(stamina_bar))
	GameManager.kut_changed.connect(_show_kut)
	_show_kut(GameManager.kut)
	player.flask.changed.connect(_show_flask)
	_show_flask(player.flask.charges)
	_show_bar(player.health.current, player.health.max_health, health_bar)
	_show_bar(player.stamina.current, player.stamina.max_stamina, stamina_bar)


## Bölgeye girince ekran ortasında beliren bölge adı.
func show_title(text: String) -> void:
	title_label.text = text
	title_label.modulate.a = 0.0
	title_label.show()
	if _title_tween != null:
		_title_tween.kill()
	_title_tween = create_tween()
	_title_tween.tween_property(title_label, "modulate:a", 1.0, title_fade)
	_title_tween.tween_interval(title_hold)
	_title_tween.tween_property(title_label, "modulate:a", 0.0, title_fade)
	_title_tween.tween_callback(title_label.hide)


func show_boss(display_name: String, health: HealthComponent) -> void:
	boss_name.text = display_name
	if not health.changed.is_connected(boss_bar.set_value):
		health.changed.connect(boss_bar.set_value)
	boss_bar.set_value(health.current, health.max_health)
	boss_panel.show()


func hide_boss() -> void:
	boss_panel.hide()


func _show_kut(amount: int) -> void:
	kut_label.text = "Kut  %d" % amount


func _show_flask(charges: int) -> void:
	flask_label.text = "Kımız  %d" % charges


func _show_bar(current: float, maximum: float, bar: StatBar) -> void:
	bar.size.x = minf(roundf(maximum * pixels_per_point), max_bar_width)
	bar.set_value(current, maximum)
